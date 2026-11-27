-- Local appearance only. Never writes the authoritative character's CFrame,
-- velocities, joints, collisions, gravity or network ownership.
local Hold={}
local Camera=require(script.Parent.Camera)
Hold.__index=Hold
local ownerPresentation
Hold.ownerChanged=Instance.new("BindableEvent")
local RELEASE_TIME=0.28
local function effect(v)
    return v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Light")
        or v:IsA("Sparkles") or v:IsA("Fire") or v:IsA("Smoke")
end

function Hold.new() return setmetatable({},Hold) end

-- One presentation owner in this client VM. A live client restart hands off
-- explicitly; never search Workspace by name or touch another player's rig.
function Hold:bind(owner,gui)
    if ownerPresentation and ownerPresentation~=self then ownerPresentation:destroy() end
    ownerPresentation=self
    self.owner,self.gui=owner,gui
    self.ownerLinks={
        owner.Destroying:Connect(function() self:destroy() end),
        owner:GetPropertyChangedSignal("Enabled"):Connect(function() if not owner.Enabled then self:clear() end end),
        gui.Destroying:Connect(function() self:destroy() end),
    }
    Hold.ownerChanged:Fire()
end

-- Register from the independent lifecycle script: callbacks attached by the
-- controller itself can be skipped when Roblox destroys that script's threads.
function Hold.observeOwner()
    local links={}
    local function changed()
        for _,link in links do link:Disconnect() end
        table.clear(links)
        local current=ownerPresentation
        if not current then return end
        table.insert(links,current.owner.Destroying:Connect(function() current:destroy() end))
        table.insert(links,current.owner:GetPropertyChangedSignal("Enabled"):Connect(function()
            if not current.owner.Enabled then current:destroy() end
        end))
        table.insert(links,current.gui.Destroying:Connect(function() current:destroy() end))
    end
    local observer=Hold.ownerChanged.Event:Connect(changed)
    changed()
    return function()
        observer:Disconnect()
        for _,link in links do link:Disconnect() end
    end
end

function Hold:destroy()
    self:clear()
    for _,link in self.ownerLinks or {} do link:Disconnect() end
    self.ownerLinks=nil
    self.destroyed=true
    if ownerPresentation==self then ownerPresentation=nil;Hold.ownerChanged:Fire() end
end

function Hold:clear(keepFraming)
    for _,link in self.characterLinks or {} do link:Disconnect() end
    self.characterLinks=nil
    for part,value in self.hidden or {} do
        if part.Parent then part.LocalTransparencyModifier=value end
    end
    for effect,value in self.effects or {} do if effect.Parent then effect.Enabled=value end end
    if self.folder then self.folder:Destroy() end
    self.folder,self.character,self.visual,self.parts,self.pose=nil,nil,nil,nil,nil
    self.hidden,self.effects,self.held,self.releaseFrom=nil,nil,nil,nil
    self.lines,self.relative,self.lastCamera=nil,nil,nil
    if not keepFraming then self.framing,self.framingHeld,self.lastView,self.framingCharacter=nil,nil,nil,nil end
end

function Hold:displayed(character)
    if self.character==character and self.visual and self.visual.Parent==self.folder
        and self.folder.Parent==workspace then return self.visual end
    return character
end

function Hold:cameraPose(character,pose,held,down,dt)
    if self.framingCharacter and self.framingCharacter~=character then self:clear() end
    self.framingCharacter=character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health<=0 then self:clear();return pose end
    if held then
        if not self.framingHeld then
            self.framingFrom=self.lastView and pose.Rotation:Inverse()*self.lastView.Rotation or CFrame.identity
            self.framingAge=0
        end
        self.framingAge+=dt
        local t=math.min(1,self.framingAge/0.10);t=t*t*(3-2*t)
        local aimed=Camera.aim(pose,self.position or root.Position,-down)
        self.framing=self.framingFrom:Lerp(pose.Rotation:Inverse()*aimed.Rotation,t)
    elseif self.framing then
        if self.framingHeld then self.framingFrom,self.framingAge=self.framing,0 end
        self.framingAge+=dt
        local t=math.min(1,self.framingAge/RELEASE_TIME);t=t*t*(3-2*t)
        self.framing=self.framingFrom:Lerp(CFrame.identity,t)
        if t>=1 then self.framing=nil end
    end
    self.framingHeld=held
    self.lastView=pose*(self.framing or CFrame.identity)
    return self.lastView
end

function Hold:begin(character,root,camera)
    self:clear(true)
    local archivable=character.Archivable
    character.Archivable=true
    local ok,visual=pcall(function() return character:Clone() end)
    character.Archivable=archivable
    if not ok or not visual then return false end
    self.character,self.visual,self.parts,self.hidden,self.effects=character,visual,{},{},{}
    -- Match before removing scripts/effects. Sibling names can repeat on avatars.
    local function pair(original,copy)
        if original:IsA("BasePart") then
            table.insert(self.parts,{actual=original,visual=copy,offset=root.CFrame:ToObjectSpace(original.CFrame)})
            self.hidden[original]=original.LocalTransparencyModifier
            copy.LocalTransparencyModifier=original.LocalTransparencyModifier
        elseif effect(original) then
            self.effects[original]=original.Enabled
        end
        local children=copy:GetChildren()
        local used={}
        for _,child in original:GetChildren() do
            for i,candidate in children do
                if not used[i] and candidate.Name==child.Name and candidate.ClassName==child.ClassName then
                    used[i]=true;pair(child,candidate);break
                end
            end
        end
    end
    pair(character,visual)
    for _,v in visual:GetDescendants() do
        if v:IsA("BaseScript") or v:IsA("Animator") or effect(v) or v:IsA("Sound") or v:IsA("Tool")
            or v.Name=="ParallaxGravity" or v.Name=="ParallaxGravityBody" or v.Name=="ParallaxSphereHold" then
            v:Destroy()
        elseif v:IsA("BasePart") then
            v.Anchored,v.CanCollide,v.CanQuery,v.CanTouch,v.CastShadow=true,false,false,false,false
        elseif v:IsA("Humanoid") then
            v.EvaluateStateMachine,v.AutoRotate=false,false
            v.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
        end
    end
    self.folder=Instance.new("Folder")
    self.folder.Name,self.folder.Parent="SphereHoldPresentation",workspace
    self.folder:SetAttribute("PresentationOwner",game.Players.LocalPlayer.UserId)
    visual.Name,visual.Parent="HeldAvatar",self.folder
    visual:SetAttribute("CosmeticOnly",true)
    self.lines={}
    for i=1,3 do
        local line=Instance.new("Part")
        line.Name,line.Anchored,line.CanCollide,line.CanQuery,line.CanTouch="ProposedDown",true,false,false,false
        line.Material,line.Color,line.Transparency,line.CastShadow=Enum.Material.Neon,Color3.fromRGB(118,226,211),0.45,false
        line.Parent=self.folder;self.lines[i]=line
    end
    self.pose,self.position=root.CFrame,root.Position
    local humanoid=character:FindFirstChildOfClass("Humanoid")
    self.characterLinks={
        humanoid.Died:Connect(function() self:clear() end),
        character.AncestryChanged:Connect(function() if not character:IsDescendantOf(workspace) then self:clear() end end),
    }
    return true
end

-- Called before changing the displayed camera. Preserve the complete apparent
-- orientation (including roll), and the displayed limb pose on a quick regrab.
function Hold:prepare(character,camera,held)
    if self.destroyed then return end
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health<=0 or not camera then self:clear();return end
    if self.character and (self.character~=character or (self.lastCamera and self.lastCamera~=camera)
        or not self.folder or not self.folder.Parent or not self.visual.Parent) then self:clear() end
    if held and not self.visual then if not self:begin(character,root,camera) then return end end
    if held and self.visual and not self.held then
        self.position=self.pose.Position
        self.relative=camera.CFrame.Rotation:Inverse()*self.pose.Rotation
        for _,pair in self.parts do
            if pair.visual.Parent then pair.offset=self.pose:ToObjectSpace(pair.visual.CFrame) end
        end
        self.releaseFrom=nil
        self.held=true
    end
    self.lastCamera=camera
end

function Hold:update(character,camera,held,down,dt)
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health<=0 or not camera then self:clear();return end
    self:prepare(character,camera,held)
    if not self.visual then return end
    self.held=held
    local blend=0
    if held then
        self.pose=CFrame.new(self.position)*camera.CFrame.Rotation*self.relative
    else
        if not self.releaseFrom then
            self.releaseFrom,self.releaseOffset,self.elapsed=self.pose.Rotation,self.pose.Position-root.Position,0
        end
        self.elapsed+=dt
        local t=math.min(1,self.elapsed/RELEASE_TIME);blend=t*t*(3-2*t)
        self.pose=CFrame.new(root.Position+self.releaseOffset*(1-blend))*self.releaseFrom:Lerp(root.CFrame.Rotation,blend)
        if t>=1 then self:clear();return end
    end
    for part in self.hidden do if part.Parent then part.LocalTransparencyModifier=1 end end
    for effect in self.effects do if effect.Parent then effect.Enabled=false end end
    for _,pair in self.parts do
        if pair.visual.Parent and pair.actual.Parent then
            local offset=pair.offset
            if not held then offset=offset:Lerp(root.CFrame:ToObjectSpace(pair.actual.CFrame),blend) end
            pair.visual.CFrame=self.pose*offset
        end
    end
    self.visual:SetAttribute("Holding",held)
    local origin=self.pose.Position+camera.CFrame.RightVector*3.25
    local tip=origin+down*3
    local function line(part,a,b)
        part.Transparency=held and 0.45 or 1
        part.Size=Vector3.new(0.055,0.055,math.max(0.001,(b-a).Magnitude))
        part.CFrame=CFrame.lookAt((a+b)/2,b)
    end
    line(self.lines[1],origin,tip)
    line(self.lines[2],tip,tip-down*0.5+camera.CFrame.RightVector*0.24)
    line(self.lines[3],tip,tip-down*0.5-camera.CFrame.RightVector*0.24)
end

return Hold
