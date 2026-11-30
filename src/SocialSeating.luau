-- PP-LOBBY-FIX-001. Server-authoritative, reusable furniture occupancy.
local Seating={};Seating.__index=Seating
function Seating.new(context)
    return setmetatable({context=context,occupants={},records={},cooldowns={}},Seating)
end
function Seating:busy(player) return self.records[player]~=nil end
function Seating:clear(player)
    self.cooldowns[player]=nil
    local r=self.records[player];if not r then return end
    self.records[player]=nil
    if self.occupants[r.anchor]==player then self.occupants[r.anchor]=nil end
    if r.anchor.Parent then r.anchor:SetAttribute("OccupantUserId",nil) end
    if r.track then pcall(function()r.track:Stop(.15);r.track:Destroy()end) end
    if r.clip then r.clip:Destroy() end
    if r.furniture then r.furniture:Destroy() end
    if r.physics.seat then r.physics:clearSeat() end
end
function Seating:stand(player,jump)
    local r=self.records[player];if not r then return false end
    if r.track then r.track:Stop(.15) end
    return r.physics:stand(jump)
end
function Seating:step(player)
    local r=self.records[player];if not r then return end
    local data,stage,allowed=self.context(player)
    local humanoid=r.root.Parent and r.root.Parent:FindFirstChildOfClass("Humanoid")
    if not data or data.stage~=0 or not stage or not r.anchor:IsDescendantOf(stage.room)
        or not humanoid or humanoid.Health<=0 or not data.continuous
        or data.continuous.physics~=r.physics or not r.physics.seat or not allowed then
        self:clear(player)
    end
end
function Seating:interact(player,anchor)
    local own=self.records[player]
    if own then if own.anchor==anchor then return self:stand(player,false) end;return false end
    local now=os.clock()
    if now-(self.cooldowns[player] or -100)<.4 then return false end
    self.cooldowns[player]=now
    local data,stage,allowed=self.context(player)
    local physical=data and data.continuous and data.continuous.physics
    if not allowed or not physical or data.stage~=0 or not stage or not anchor:IsDescendantOf(stage.room)
        or anchor:GetAttribute("NexusSeat")~=true or self.occupants[anchor] then return false end
    local base=physical.base;local root=base.root
    if root.Anchored or base.humanoid.Health<=0 or physical.holding
        or (root.Position-anchor.Position).Magnitude>8.5 or root.AssemblyLinearVelocity.Magnitude>8
        or base.up:Dot(anchor.CFrame.UpVector)<.96 then return false end
    local exit=anchor:FindFirstChild("StandingExit")
    if not exit then return false end
    local destination=exit.WorldPosition+base.up*(base.height+.6)
    local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Include
    overlap.FilterDescendantsInstances={stage.room};overlap.RespectCanCollide=true
    -- The standing apron is reserved before collision is restored.
    if #workspace:GetPartBoundsInRadius(destination,base.height-.1,overlap)>0 then return false end
    local animate=root.Parent:FindFirstChild("Animate")
    local folder=animate and animate:FindFirstChild("sit")
    local source=folder and folder:FindFirstChildWhichIsA("Animation",true)
    local animator=base.humanoid:FindFirstChildOfClass("Animator")
    if not source or not animator then return false end
    local clip=source:Clone();clip.Parent=root.Parent
    local ok,track=pcall(animator.LoadAnimation,animator,clip)
    if not ok then clip:Destroy();return false end
    track.Name="ParallaxSocialSit";track.Looped=true;track.Priority=Enum.AnimationPriority.Action
    if not physical:sit(anchor.CFrame,destination,overlap) then track:Destroy();clip:Destroy();return false end
    local furniture=Instance.new("ObjectValue");furniture.Name="ParallaxSeatFurniture";furniture.Value=anchor.Parent;furniture.Parent=root.Parent
    self.records[player]={anchor=anchor,root=root,physics=physical,track=track,clip=clip,furniture=furniture}
    self.occupants[anchor]=player;anchor:SetAttribute("OccupantUserId",player.UserId)
    track:Play(.2)
    return true
end
function Seating:prepare(stage)
    for _,anchor in stage.room:GetDescendants() do
        if anchor:IsA("BasePart") and anchor:GetAttribute("NexusSeat")==true then
            local prompt=Instance.new("ProximityPrompt")
            prompt.Name="SocialSeat";prompt.ActionText="Sit / Stand"
            prompt.ObjectText=anchor:GetAttribute("SeatLabel") or "Celestial seating"
            prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=false;prompt.HoldDuration=.12
            prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
            prompt.Triggered:Connect(function(player) self:interact(player,anchor) end)
            prompt.Parent=anchor
        end
    end
end
return Seating
