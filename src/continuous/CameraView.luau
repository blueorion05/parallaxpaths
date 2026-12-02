-- PP-CAMERA-003. One local presentation owner; gameplay and optical rays remain
-- reconstructed from the authoritative sphere frame, never from free look.
-- Optical cameras retain their exact authored ray origin. Lens/framing changes
-- are deliberately excluded from both the server evaluator and route previews.
local Theme=require(game.ReplicatedStorage.ParallaxTheme)
local Camera=require(script.Parent.Camera)
local ObjectIsolation=require(game.ReplicatedStorage.ParallaxObjectIsolation)
local Framing=require(script.Parent.Framing)
local View={}
View.__index=View
function View.optical(level)
    return level.puzzle~=nil or (level.opticalBridges~=nil and #level.opticalBridges>0)
end
function View.new()
    local self=setmetatable({value=1,target=1,lookYaw=0,lookPitch=0,
        targetYaw=0,targetPitch=0,stick=Vector2.zero,touches={}},View)
    self.overlap=OverlapParams.new()
    self.overlap.FilterType=Enum.RaycastFilterType.Include
    self.overlap.RespectCanCollide=true
    self.ray=RaycastParams.new()
    self.ray.FilterType=Enum.RaycastFilterType.Include
    self.ray.RespectCanCollide=true
    return self
end
local function point(input) return Vector2.new(input.Position.X,input.Position.Y) end
function View:resetView()
    self.targetYaw,self.targetPitch=0,0
end
function View:cancelInput()
    local input=game:GetService("UserInputService")
    if self.mouseRestore then
        input.MouseBehavior=self.mouseRestore.behavior
        input.MouseIconEnabled=self.mouseRestore.icon
        self.mouseRestore=nil
    end
    self.pointer,self.previous,self.pinchPair,self.touchBlocked=nil,nil,nil,nil
    self.stick=Vector2.zero
    table.clear(self.touches)
end
-- Only eligible touch starts enter this table. One distance path owns pinch;
-- the engine TouchPinch event must not apply a second zoom to the same fingers.
function View:touchBegin(id,position)
    if self.touchBlocked then return end
    if self.touches[id] then return end
    local count=0
    for _ in self.touches do count+=1 end
    if count>=2 then return end
    self.touches[id]=position
    if count==0 then self.pointer,self.previous=id,position
    else
        local other
        for key in self.touches do if key~=id then other=key end end
        local distance=(position-self.touches[other]).Magnitude
        self.pinchPair={a=other,b=id,distance=math.max(8,distance),target=self.target}
        self.pointer,self.previous=nil,nil
    end
end
function View:touchMove(id,position)
    if not self.touches[id] then return end
    self.touches[id]=position
    local pair=self.pinchPair
    if pair then
        local distance=(self.touches[pair.a]-self.touches[pair.b]).Magnitude
        local low,high=self:limits()
        self.target=math.clamp(pair.target*pair.distance/math.max(8,distance),low,high)
        return true
    end
    return false
end
function View:touchEnd(id)
    if self.pinchPair and (self.pinchPair.a==id or self.pinchPair.b==id) then
        -- The survivor stays consumed until release. No resumed one-finger jump.
        self.pinchPair=nil
        self.touchBlocked=true
        self.pointer,self.previous=nil,nil
    elseif self.pointer==id then self.pointer,self.previous=nil,nil end
    self.touches[id]=nil
    if next(self.touches)==nil then self.touchBlocked=nil end
end
function View:routeDistance(room,position,section,active)
    if self.routeRoom~=room or os.clock()>=(self.routeRefresh or 0) then
        self.routeRoom,self.routeRefresh=room,os.clock()+1
        self.routeParts={}
        for _,part in room:GetDescendants() do
            if part:IsA("BasePart") and part.CanCollide and part:GetAttribute("ContinuousRoute") then
                table.insert(self.routeParts,part)
            end
        end
    end
    local closest=math.huge
    for _,part in self.routeParts do
        local index=part:GetAttribute("ContinuousRoute")
        if part.Parent and active[index] and (not section or part:GetAttribute("DuoSection")==section) then
            local p=part.CFrame:PointToObjectSpace(position)
            local h=part.Size/2
            local gap=Vector3.new(math.max(0,math.abs(p.X)-h.X),math.max(0,math.abs(p.Y)-h.Y),math.max(0,math.abs(p.Z)-h.Z)).Magnitude
            closest=math.min(closest,gap)
        end
    end
    return closest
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
        self.opticalDepth=nil
    end
    return not (self.zone and self.zone.mode=="Follow") and View.optical(level)
end
function View:limits(level)
    return Framing.minZoom,Framing.maxZoom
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
    self:cancelInput()
    self.root,self.room,self.level,self.aim,self.distance=nil,nil,nil,nil,nil
    self.pinchFrom=nil
    self.opticalDepth,self.opticalMode,self.restoreAt=nil,nil,nil
    self.zone,self.candidate,self.candidateAt,self.displayed,self.transitionFrom=nil,nil,nil,nil,nil
    self.routeRoom,self.routeParts,self.followCrossing,self.renderOptical=nil,nil,nil,nil
end
function View:zoom(steps,processed)
    local s=self.inputState and self.inputState()
    if not s or not s.enabled or not s.level or game:GetService("UserInputService"):GetFocusedTextBox()
        or processed then return false end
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
    local function overControl(p,s)
        local grip=s.grip
        if grip and grip.Visible then
            local radius=grip.AbsoluteSize.X/2
            local center=grip.AbsolutePosition+grip.AbsoluteSize/2
            if radius>0 and (p-center).Magnitude<=radius*(Input.PreferredInput==Enum.PreferredInput.Touch and 1.38 or 1.22) then return true end
        end
        for _,object in game:GetService("Players").LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(p.X,p.Y) do
            if object:IsA("GuiButton") or object:IsA("TextBox") or object:IsA("ScrollingFrame") then return true end
        end
        return false
    end
    local function release(input)
        if input.UserInputType==Enum.UserInputType.Touch then self:touchEnd(input)
        elseif self.pointer==input then self:cancelInput() end
    end
    table.insert(self.links,Input.InputBegan:Connect(function(input,processed)
        if input.UserInputType~=Enum.UserInputType.MouseButton2 and input.UserInputType~=Enum.UserInputType.Touch then return end
        local ok,s=allowed()
        if not ok or processed or s.gesture or s.spherePad then return end
        local p=point(input)
        if overControl(p,s) then return end
        if input.UserInputType==Enum.UserInputType.Touch then self:touchBegin(input,p);return end
        if self.pointer then return end
        self.pointer,self.previous=input,p
        self.mouseRestore={behavior=Input.MouseBehavior,icon=Input.MouseIconEnabled}
        Input.MouseBehavior=Enum.MouseBehavior.LockCurrentPosition
        Input.MouseIconEnabled=false
    end))
    table.insert(self.links,Input.InputChanged:Connect(function(input)
        if input.UserInputState==Enum.UserInputState.Cancel then release(input);return end
        local ok,s=allowed()
        if not ok or s.gesture or s.spherePad then self:cancelInput();return end
        if input.UserInputType==Enum.UserInputType.Touch and self:touchMove(input,point(input)) then return end
        if not self.pointer then return end
        if input~=self.pointer and not (self.pointer.UserInputType==Enum.UserInputType.MouseButton2
            and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
        local p=point(input)
        local delta=p-self.previous
        if input.UserInputType==Enum.UserInputType.MouseMovement
            and Input.MouseBehavior~=Enum.MouseBehavior.Default then
            delta=Vector2.new(input.Delta.X,input.Delta.Y)
        end
        self.previous=p
        local sensitivity=math.clamp(s.sensitivity or 1,.3,3)
        self.targetYaw=(self.targetYaw-delta.X*.004*sensitivity+math.pi)%(2*math.pi)-math.pi
        self.targetPitch=math.clamp(self.targetPitch-delta.Y*.004*sensitivity,math.rad(-70),math.rad(70))
    end))
    table.insert(self.links,Input.InputEnded:Connect(release))
    table.insert(self.links,Input.InputChanged:Connect(function(input,processed)
        if input.UserInputType~=Enum.UserInputType.MouseWheel then return end
        self:zoom(input.Position.Z,processed)
    end))
    Actions:BindActionAtPriority("ParallaxCameraZoom",function(_,phase,input)
        local ok,s=allowed()
        if not ok or s.gamepadBlocked or s.spherePad then return Enum.ContextActionResult.Pass end
        if phase==Enum.UserInputState.Begin then
            self:adjust(input.KeyCode==Enum.KeyCode.DPadUp and 1 or -1,s.level)
        end
        return Enum.ContextActionResult.Sink
    end,false,4000,Enum.KeyCode.DPadUp,Enum.KeyCode.DPadDown)
    Actions:BindActionAtPriority("ParallaxCameraLook",function(_,phase,input)
        local ok,s=allowed()
        if not ok or s.gesture or s.spherePad or s.gamepadBlocked then self.stick=Vector2.zero;return Enum.ContextActionResult.Pass end
        if phase==Enum.UserInputState.End or phase==Enum.UserInputState.Cancel then self.stick=Vector2.zero
        else self.stick=Vector2.new(input.Position.X,input.Position.Y) end
        return Enum.ContextActionResult.Sink
    end,false,4000,Enum.KeyCode.Thumbstick2)
    Actions:BindActionAtPriority("ParallaxResetView",function(_,phase)
        local ok,s=allowed()
        if not ok or s.gamepadBlocked then return Enum.ContextActionResult.Pass end
        if phase==Enum.UserInputState.Begin then self:resetView() end
        return Enum.ContextActionResult.Sink
    end,false,4000,Enum.KeyCode.V,Enum.KeyCode.ButtonL3)
    local resetGroup=Instance.new("CanvasGroup")
    resetGroup.Name,resetGroup.BackgroundTransparency="ResetViewHelper",1
    resetGroup.Size,resetGroup.AnchorPoint=UDim2.fromOffset(100,30),Vector2.new(.5,0)
    resetGroup.Visible,resetGroup.GroupTransparency=false,1
    resetGroup.Parent=parent
    self.resetGroup=resetGroup
    local reset=Instance.new("TextButton")
    reset.Name,reset.Text,reset.Size="ResetView","Reset View",UDim2.fromOffset(100,30)
    reset.AnchorPoint,reset.Position=Vector2.zero,UDim2.fromOffset(0,0)
    reset.BackgroundColor3,reset.TextColor3=Theme.colors.surface,Theme.colors.text
    reset.TextSize,reset.Font,reset.BorderSizePixel=12,Theme.fonts.bodyEnum,0
    reset.Selectable,reset.Visible=true,true
    reset.Parent=resetGroup
    local resetCorner=Instance.new("UICorner");resetCorner.CornerRadius=UDim.new(0,8);resetCorner.Parent=reset
    require(game.ReplicatedStorage.ParallaxInterface).contextAction(reset,"Reset")
    table.insert(self.links,reset.Activated:Connect(function() self:resetView() end))
    self.resetButton=reset
    local marker=Instance.new("TextLabel")
    marker.Name,marker.Size,marker.AnchorPoint="CharacterLocation",UDim2.fromOffset(58,20),Vector2.one/2
    marker.BackgroundColor3,marker.BackgroundTransparency=Theme.colors.surface,0
    marker.TextColor3,marker.TextSize,marker.Font=Theme.colors.text,11,Theme.fonts.bodyEnum
    marker.BorderSizePixel,marker.Visible,marker.Active=0,false,false
    marker.Parent=parent
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=marker
    self.marker=marker
    table.insert(self.links,Input.WindowFocusReleased:Connect(function() self:cancelInput() end))
    table.insert(self.links,Input.TextBoxFocused:Connect(function() self:cancelInput() end))
    table.insert(self.links,game:GetService("GuiService").MenuOpened:Connect(function() self:cancelInput() end))
    table.insert(self.links,game:GetService("Players").LocalPlayer.CharacterRemoving:Connect(function() self:cancelInput() end))
    table.insert(self.links,game:GetService("RunService").Heartbeat:Connect(function()
        local ok,s=allowed()
        if not ok or s.gesture or s.spherePad or self.inputContext~=s.context then self:cancelInput() end
        self.inputContext=s.context
    end))
end
function View:mark(camera,root,obscured,visual)
    if not self.marker then return end
    local p,onScreen=camera:WorldToViewportPoint(root.Position)
    local height=camera.ViewportSize.Y*5/(2*math.max(.1,p.Z)*math.tan(math.rad(camera.FieldOfView/2)))
    self.marker.Visible=not onScreen
    self.marker.BackgroundTransparency=1
    local parent=self.marker.Parent
    local size,origin=parent.AbsoluteSize,parent.AbsolutePosition
    local point=Vector2.new(p.X,p.Y)-origin
    if p.Z<0 then point=size-point end
    local x,y=math.clamp(point.X,32,math.max(32,size.X-32)),math.clamp(point.Y-24,20,math.max(20,size.Y-20))
    self.marker.Position=UDim2.fromOffset(x,y)
    self.marker.Text=onScreen and "" or (point.X<32 and "<" or (point.X>size.X-32 and ">" or (point.Y<20 and "^" or "v")))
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
    self:cancelInput()
    for _,link in self.links or {} do link:Disconnect() end
    game:GetService("ContextActionService"):UnbindAction("ParallaxCameraZoom")
    game:GetService("ContextActionService"):UnbindAction("ParallaxCameraLook")
    game:GetService("ContextActionService"):UnbindAction("ParallaxResetView")
    if self.marker then self.marker:Destroy() end
    if self.resetGroup then self.resetGroup:Destroy() end
    self:clearNearAvatar()
end
function View:clearNearAvatar()
    for p,value in self.nearAvatar or {} do if p.Parent then p.LocalTransparencyModifier=value end end
    self.nearAvatar=nil
    self.avatarFade=0
end
function View:presentReset(useful,dt,reduced)
    if not self.resetGroup then return end
    self.resetAlpha=math.clamp((self.resetAlpha or 0)+(useful and 1 or -1)*(dt or 0)/.14,0,1)
    if reduced then self.resetAlpha=useful and 1 or 0 end
    self.resetGroup.Visible=self.resetAlpha>0
    self.resetGroup.GroupTransparency=1-self.resetAlpha
    self.resetButton.Interactable=useful
    self.resetButton.Selectable=useful
    if not useful and game:GetService("GuiService").SelectedObject==self.resetButton then
        game:GetService("GuiService").SelectedObject=self.resetFocusReturn
    end
end
function View:anchorReset(navigation,overflow)
    local group=self.resetGroup
    self.resetFocusReturn=navigation:FindFirstChild("CurrentLevel")
    local function place()
        local parent=group.Parent
        local compact=parent.AbsoluteSize.X<400
        group.Size=UDim2.fromOffset(compact and 70 or 100,30)
        self.resetButton.Size=UDim2.fromScale(1,1)
        self.resetButton.Text=compact and "Reset"or "Reset View"
        local p,s=navigation.AbsolutePosition,navigation.AbsoluteSize
        local x=p.X+s.X/2-parent.AbsolutePosition.X
        local y=p.Y+s.Y+5-parent.AbsolutePosition.Y
        if overflow and overflow.Visible then
            local op,os=overflow.AbsolutePosition-parent.AbsolutePosition,overflow.AbsoluteSize
            if x+50>op.X and x-50<op.X+os.X and y<op.Y+os.Y and y+30>op.Y then
                y=op.Y+os.Y+5
            end
        end
        group.Position=UDim2.fromOffset(math.floor(math.clamp(x,52,math.max(52,parent.AbsoluteSize.X-52))+.5),math.max(0,math.floor(y+.5)))
    end
    for _,object in {navigation,group.Parent}do for _,key in {"AbsolutePosition","AbsoluteSize"}do
        table.insert(self.links,object:GetPropertyChangedSignal(key):Connect(place))
    end end
    if overflow then
        for _,key in {"AbsolutePosition","AbsoluteSize","Visible"}do table.insert(self.links,overflow:GetPropertyChangedSignal(key):Connect(place))end
    end
    place()
end
function View:hideControls()
    self:presentReset(false,0,true)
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
function View:pose(level,canonical,authoredAim,root,room,frame,dt,active,section,reduceMotion)
    if self.root~=root or self.room~=room or self.level~=level then self:resetFraming() end
    self.root,self.room,self.level=root,room,level
    local optical=self:context(level,room,root.Position,os.clock())
    local s=self.inputState and self.inputState()
    if s and s.enabled and not s.spherePad and not s.gesture and self.stick.Magnitude>.18 then
        local magnitude=math.clamp((self.stick.Magnitude-.18)/.82,0,1)
        local speed=2.2*magnitude*math.clamp(s.sensitivity or 1,.3,3)*math.min(dt,.05)
        self.targetYaw=(self.targetYaw-self.stick.X*speed+math.pi)%(2*math.pi)-math.pi
        self.targetPitch=math.clamp(self.targetPitch+self.stick.Y*speed,math.rad(-70),math.rad(70))
    end
    local lookAlpha=reduceMotion and 1 or 1-math.exp(-math.min(dt,.1)*14)
    local yawDelta=(self.targetYaw-self.lookYaw+math.pi)%(2*math.pi)-math.pi
    self.lookYaw=(self.lookYaw+yawDelta*lookAlpha+math.pi)%(2*math.pi)-math.pi
    self.lookPitch+=(self.targetPitch-self.lookPitch)*lookAlpha
    self:presentReset(s~=nil and s.enabled and (math.abs(self.targetYaw)>0.02 or math.abs(self.targetPitch)>0.02
        or math.abs(self.lookYaw)>0.02 or math.abs(self.lookPitch)>0.02),dt,reduceMotion)
    local activeRoute=false
    for _,on in active or {} do if on then activeRoute=true;break end end
    local nearRoute=activeRoute and self:routeDistance(room,root.Position,section,active)<18
    if nearRoute then self.followCrossing=true end
    local inspecting=math.abs(self.lookYaw)+math.abs(self.lookPitch)+math.abs(self.targetYaw)+math.abs(self.targetPitch)>0.015
    if self.followCrossing or inspecting then optical=false end
    if self.renderOptical~=nil and self.renderOptical~=optical then
        self.transitionFrom,self.transitionFov,self.transitionAge=self.displayed,self.displayedFov,0
        self.distance=nil
    end
    self.renderOptical=optical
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
    local pose,fov,desired,clearDistance
    -- The same ray and roll on both sides of a zone. Architecture must never
    -- choose a second orbit, up vector, or sphere-navigation basis.
    local aimed=Camera.aim(canonical,self.aim,frame.UpVector)
    local rotation=CFrame.fromAxisAngle(frame.UpVector,self.lookYaw)*aimed.Rotation*CFrame.Angles(self.lookPitch,0,0)
    if optical then
        pose=aimed
        self.opticalDepth=self.opticalDepth or math.max(1,-aimed:PointToObjectSpace(root.Position).Z)
        fov=Framing.opticalFov(self.value,self.opticalDepth,level.fov)
    else
        local relevant=ObjectIsolation.include(room,root.Parent)
        self.overlap.FilterDescendantsInstances=relevant
        self.overlap.CollisionGroup=root.CollisionGroup
        self.ray.FilterDescendantsInstances=relevant
        self.ray.CollisionGroup=root.CollisionGroup
        local direction=-rotation.LookVector
        desired=Framing.followDistance(self.value)
        -- Intervening architecture is faded by Visibility. Only the camera's
        -- own clearance volume retracts the boom; a wall across the sightline
        -- no longer forces a close-up of the avatar. Overlap handles initially
        -- intersecting shapes, which a spherecast alone misses.
        local function occupied(distance)
            local point=self.aim+direction*distance
            for _,p in workspace:GetPartBoundsInRadius(point,1,self.overlap) do
                local localPoint=p.CFrame:PointToObjectSpace(point)
                local half=p.Size/2
                local closest=Vector3.new(math.clamp(localPoint.X,-half.X,half.X),
                    math.clamp(localPoint.Y,-half.Y,half.Y),math.clamp(localPoint.Z,-half.Z,half.Z))
                if (localPoint-closest).Magnitude<1 then return true end
            end
            return false
        end
        clearDistance=function(distance)
            local hit=workspace:Spherecast(self.aim,.75,direction*distance,self.ray)
            if hit and hit.Distance<distance then distance=math.max(Framing.minDistance,hit.Distance-.5) end
            while distance>Framing.minDistance and occupied(distance) do
                distance=math.max(Framing.minDistance,distance-1)
            end
            return distance
        end
        local safe=clearDistance(desired)
        if safe<desired then self.restoreAt=os.clock()+.2 end
        if safe<(self.distance or safe) then self.distance=safe
        elseif os.clock()>=(self.restoreAt or 0) then
            self.distance=(self.distance or safe)+(safe-(self.distance or safe))*(1-math.exp(-dt*8))
        end
        self.distance=self.distance or safe
        -- Recheck the eased position too; it may lie in a wall between two
        -- otherwise clear endpoints. Keep the fallback on the same sphere ray.
        self.distance=clearDistance(self.distance)
        pose=CFrame.new(self.aim+direction*self.distance)*rotation
        fov=Framing.followFov
    end
    if self.transitionFrom then
        self.transitionAge+=dt
        local t=math.min(1,self.transitionAge/.6);t=t*t*(3-2*t)
        -- Blend actual origins while using the current gravity-relative roll.
        if t<1 then pose=CFrame.new(self.transitionFrom.Position:Lerp(pose.Position,t))*rotation end
        fov=(self.transitionFov or fov)+(fov-(self.transitionFov or fov))*t
        if t>=1 then self.transitionFrom=nil end
    end
    self.displayed,self.displayedFov=pose,fov
    self.last={optical=optical,presentationOptical=optical and self.transitionFrom==nil,
        transitioning=self.transitionFrom~=nil,origin=canonical.Position,renderOrigin=pose.Position,
        fov=fov,distance=(pose.Position-root.Position).Magnitude,value=self.value,target=self.target,
        requestedDistance=desired,referenceDepth=self.opticalDepth}
    return pose,self.aim,fov
end
return View
