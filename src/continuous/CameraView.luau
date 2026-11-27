-- PP-CAMERA-001. Local presentation only: never sends gameplay/sphere requests.
-- Optical cameras retain their exact authored ray origin. Lens/framing changes
-- are deliberately excluded from both the server evaluator and route previews.
local Camera=require(script.Parent.Camera)
local View={}
View.__index=View
local MIN_DISTANCE,MAX_DISTANCE=8,40
local MIN_FOV,MAX_FOV=20,85
function View.optical(level)
    return level.puzzle~=nil or (level.opticalBridges~=nil and #level.opticalBridges>0)
end
function View.new()
    local self=setmetatable({value=1,target=1,zoomByMode={}},View)
    self.query=RaycastParams.new()
    self.query.FilterType=Enum.RaycastFilterType.Include
    self.query.RespectCanCollide=true
    return self
end
-- Boxes are relative to an existing authored part; no geometry is created.
-- Ordered zones allow optical islands within follow areas. Retention padding
-- and dwell time prevent boundary chatter. An optical zone uses canonical rays.
function View:context(level,room,position,now)
    local function inside(zone,padding)
        local anchor=room:FindFirstChild(zone.reference)
        if not anchor then return false end
        local p=(anchor.CFrame*zone.frame):PointToObjectSpace(position)
        local h=zone.size/2+Vector3.one*padding
        return math.abs(p.X)<=h.X and math.abs(p.Y)<=h.Y and math.abs(p.Z)<=h.Z
    end
    local candidate
    for _,zone in (level.camera or {}).zones or {} do
        if inside(zone,-(zone.enterInset or 1)) then candidate=zone;break end
    end
    if self.zone and not candidate and inside(self.zone,self.zone.exitPadding or 3) then candidate=self.zone end
    if candidate~=self.candidate then self.candidate,self.candidateAt=candidate,now end
    if candidate~=self.zone and now-(self.candidateAt or now)>=(candidate and candidate.dwell or .18) then
        self.zone=candidate
        self.transitionFrom,self.transitionFov,self.transitionAge=self.displayed,self.displayedFov,0
        self.distance=nil
    end
    return not (self.zone and self.zone.mode=="Follow") and View.optical(level)
end
function View:limits(level)
    if View.optical(level) and not (self.zone and self.zone.mode=="Follow") then
        local base=math.tan(math.rad(level.fov/2))
        return math.tan(math.rad(MIN_FOV/2))/base,math.tan(math.rad(MAX_FOV/2))/base
    end
    return MIN_DISTANCE/20,MAX_DISTANCE/20
end
function View:adjust(steps,level)
    if type(steps)~="number" or steps~=steps then return end
    local low,high=self:limits(level)
    self.target=math.clamp(self.target*math.exp(-math.clamp(steps,-20,20)*.14),low,high)
end
function View:pinch(scale,phase,level)
    if phase==Enum.UserInputState.Begin then self.pinchFrom=self.target end
    if self.pinchFrom and type(scale)=="number" and scale>0 and scale<100 then
        local low,high=self:limits(level)
        self.target=math.clamp(self.pinchFrom/scale,low,high)
    end
    if phase==Enum.UserInputState.End or phase==Enum.UserInputState.Cancel then self.pinchFrom=nil end
end
function View:resetFraming()
    self.root,self.room,self.aim,self.distance=nil,nil,nil,nil
    self.pinchFrom=nil
    self.boomDirection=nil
    self.zone,self.candidate,self.candidateAt,self.displayed,self.transitionFrom=nil,nil,nil,nil,nil
end
function View:zoom(steps,processed)
    local s=self.inputState and self.inputState()
    if not s or not s.enabled or not s.level or game:GetService("UserInputService"):GetFocusedTextBox()
        or (processed and not s.gesture) then return false end
    self:adjust(steps,s.level)
    return true
end
function View:bind(parent,getState)
    local Input=game:GetService("UserInputService")
    local Actions=game:GetService("ContextActionService")
    self.links={}
    self.inputState=getState
    local function allowed()
        local s=getState()
        return s.enabled and s.level and not Input:GetFocusedTextBox(),s
    end
    table.insert(self.links,Input.InputChanged:Connect(function(input,processed)
        if input.UserInputType~=Enum.UserInputType.MouseWheel then return end
        self:zoom(input.Position.Z,processed)
    end))
    table.insert(self.links,Input.TouchPinch:Connect(function(_,scale,_,phase,processed)
        local ok,s=allowed()
        if processed or not ok or s.gesture then self.pinchFrom=nil;return end
        self:pinch(scale,phase,s.level)
    end))
    Actions:BindActionAtPriority("ParallaxCameraZoom",function(_,phase,input)
        local ok,s=allowed()
        if not ok then return Enum.ContextActionResult.Pass end
        if phase==Enum.UserInputState.Begin then
            self:adjust(input.KeyCode==Enum.KeyCode.DPadUp and 1 or -1,s.level)
        end
        return Enum.ContextActionResult.Sink
    end,false,4000,Enum.KeyCode.DPadUp,Enum.KeyCode.DPadDown)
    local marker=Instance.new("TextLabel")
    marker.Name,marker.Size,marker.AnchorPoint="CharacterLocation",UDim2.fromOffset(58,20),Vector2.one/2
    marker.BackgroundColor3,marker.BackgroundTransparency=Color3.fromRGB(19,32,57),.25
    marker.TextColor3,marker.TextSize,marker.Font=Color3.fromRGB(103,247,225),11,Enum.Font.GothamBold
    marker.BorderSizePixel,marker.Visible,marker.Active=0,false,false
    marker.Parent=parent
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=marker
    self.marker=marker
    table.insert(self.links,Input.WindowFocusReleased:Connect(function() self.pinchFrom=nil end))
end
function View:mark(camera,root,obscured,visual)
    if not self.marker then return end
    local p,onScreen=camera:WorldToViewportPoint(root.Position)
    local height=camera.ViewportSize.Y*5/(2*math.max(.1,p.Z)*math.tan(math.rad(camera.FieldOfView/2)))
    self.marker.Visible=not onScreen or height<14 or obscured==true
    local parent=self.marker.Parent
    local size,origin=parent.AbsoluteSize,parent.AbsolutePosition
    local point=Vector2.new(p.X,p.Y)-origin
    if p.Z<0 then point=size-point end
    local x,y=math.clamp(point.X,32,math.max(32,size.X-32)),math.clamp(point.Y-24,20,math.max(20,size.Y-20))
    self.marker.Position=UDim2.fromOffset(x,y)
    self.marker.Text=onScreen and "YOU" or (point.X<32 and "< YOU" or (point.X>size.X-32 and "YOU >" or (point.Y<20 and "^ YOU" or "YOU v")))
    if not self.outline then
        local h=Instance.new("Highlight")
        h.Name,h.FillTransparency,h.OutlineTransparency="CharacterLocationOutline",1,.3
        h.OutlineColor,h.DepthMode=Color3.fromRGB(103,247,225),Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent=self.marker
        self.outline=h
    end
    self.outline.Adornee=visual or root.Parent
    self.outline.Enabled=obscured==true and onScreen
end
function View:destroy()
    for _,link in self.links or {} do link:Disconnect() end
    game:GetService("ContextActionService"):UnbindAction("ParallaxCameraZoom")
    if self.marker then self.marker:Destroy() end
    self:clearNearAvatar()
end
function View:clearNearAvatar()
    for p,value in self.nearAvatar or {} do if p.Parent then p.LocalTransparencyModifier=value end end
    self.nearAvatar=nil
    self.avatarFade=0
end
function View:avatarClearance(camera,character,visual)
    visual=visual or character
    if self.nearCharacter~=visual then self:clearNearAvatar();self.nearCharacter=visual end
    self.nearAvatar=self.nearAvatar or {}
    -- Clearance and environment fading run first. If the camera still enters
    -- the avatar, fade its entire silhouette equally, never isolated accessories
    -- or body sections. Keep a visible silhouette even at the closest range.
    local fade=0
    if visual then for _,p in visual:GetDescendants() do
        if p:IsA("BasePart") and p.Transparency<1 then
            local gap=(camera.CFrame.Position-p.Position).Magnitude-p.Size.Magnitude/2
            fade=math.max(fade,.65*math.clamp((1.5-gap)/1.5,0,1))
        end
    end end
    if fade>0 and visual then for _,p in visual:GetDescendants() do
        if p:IsA("BasePart") and p.Transparency<1 then
            if self.nearAvatar[p]==nil then self.nearAvatar[p]=p.LocalTransparencyModifier end
            local baseline=self.nearAvatar[p]
            p.LocalTransparencyModifier=baseline+(1-baseline)*fade
        end
    end end
    if fade==0 then self:clearNearAvatar() end
    self.avatarFade=fade
end
function View:pose(level,canonical,authoredAim,root,room,frame,dt)
    if self.root~=root or self.room~=room then self:resetFraming() end
    self.root,self.room=root,room
    local optical=self:context(level,room,root.Position,os.clock())
    if self.opticalMode~=nil and self.opticalMode~=optical then
        self.zoomByMode[self.opticalMode]=self.target
        self.target=self.zoomByMode[optical] or self.target
    end
    self.opticalMode=optical
    local low,high=self:limits(level)
    self.target=math.clamp(self.target,low,high)
    self.value+=(self.target-self.value)*(1-math.exp(-math.min(dt,.1)*16))
    self.value=math.clamp(self.value,low,high)
    local target=root.Position+frame.UpVector*1.1
    self.aim=(self.aim or target):Lerp(target,1-math.exp(-math.min(dt,.1)*18))
    -- A rapid respawn/transfer is a new framing context; ordinary walking follows
    -- smoothly. Never interpolate an optical ray origin or a sphere orientation.
    if (self.aim-target).Magnitude>12 then self.aim=target end
    local pose,fov
    if optical then
        pose=Camera.aim(canonical,self.aim,frame.UpVector)
        fov=math.deg(2*math.atan(math.tan(math.rad(level.fov/2))*self.value))
    else
        self.query.FilterDescendantsInstances={room}
        self.query.CollisionGroup=root.CollisionGroup
        local arm=self.zone and self.zone.arm
        local anchor=self.zone and room:FindFirstChild(self.zone.reference)
        local direction=frame:VectorToWorldSpace(arm and anchor.CFrame:VectorToWorldSpace(arm) or Camera.base(level).Position).Unit
        local desired=20*self.value
        local function clearance(d)
            local hit=workspace:Spherecast(target,.9,d*desired,self.query)
            return hit and math.max(.5,hit.Distance-.45) or desired
        end
        -- Prefer the selected orbit. When it is buried against a wall, find
        -- clearance away from the support plane without touching sphere/gravity.
        local best=clearance(direction)
        if best<math.min(desired,8) then
            for _,lift in {.6,1.2,2.4} do
                local candidate=(direction+frame.UpVector*lift).Unit
                local distance=clearance(candidate)
                if distance>best+1 then direction,best=candidate,distance end
            end
            -- Confined corners sometimes have no clearance above the selected
            -- arm. Search either side before accepting a camera inside the rig.
            if best<math.min(desired,8) then
                for _,side in {-1,1} do
                    local candidate=(direction+canonical.RightVector*side*1.5+frame.UpVector*.6).Unit
                    local distance=clearance(candidate)
                    if distance>best+1 then direction,best=candidate,distance end
                end
            end
        end
        self.boomDirection=(self.boomDirection or direction):Lerp(direction,1-math.exp(-dt*10)).Unit
        direction=self.boomDirection
        local hit=workspace:Spherecast(target,.75,direction*desired,self.query)
        local safe=hit and math.max(.5,hit.Distance-.3) or desired
        -- Retract immediately to stay in front of a wall; ease out without jitter.
        self.distance=math.min(safe,(self.distance or safe)+(safe-(self.distance or safe))*(1-math.exp(-dt*12)))
        pose=Camera.aim(CFrame.new(target+direction*self.distance)*canonical.Rotation,self.aim,frame.UpVector)
        fov=level.fov
    end
    if self.transitionFrom then
        self.transitionAge+=dt
        local t=math.min(1,self.transitionAge/.6);t=t*t*(3-2*t)
        local blended=self.transitionFrom:Lerp(pose,t)
        -- Follow transitions stay on the avatar's side of opaque architecture.
        -- An optical restoration reaches the authored origin exactly at t=1.
        if not optical then
            local delta=blended.Position-target
            local hit=workspace:Spherecast(target,.75,delta,self.query)
            if hit then blended=CFrame.new(target+delta.Unit*math.max(.5,hit.Distance-.3))*blended.Rotation end
        end
        pose=Camera.aim(blended,self.aim,frame.UpVector)
        fov=(self.transitionFov or fov)+(fov-(self.transitionFov or fov))*t
        if t>=1 then self.transitionFrom=nil end
    end
    self.displayed,self.displayedFov=pose,fov
    self.last={optical=optical,transitioning=self.transitionFrom~=nil,origin=canonical.Position,renderOrigin=pose.Position,
        fov=fov,distance=(pose.Position-root.Position).Magnitude,value=self.value,target=self.target}
    return pose,self.aim,fov
end
return View
