-- PP-LOBBY-FIX-004. Contact seats; the server owns contact and occupancy.
local Contact=require(script.Parent.ParallaxHazardService).contact
local Continuous=require(script.Parent.Continuous.Runtime)
local Seating={};Seating.__index=Seating
function Seating.new(context)
    return setmetatable({context=context,occupants={},records={},samples={},blocked={}},Seating)
end
local function releaseGuard(guard)
    if guard then for _,pair in guard.pairs do pair:Destroy() end end
end
function Seating:busy(player) return self.records[player]~=nil end
function Seating:clear(player,keepExitGuard)
    self.samples[player]=nil
    if not keepExitGuard then
        for _,guard in self.blocked[player] or {} do releaseGuard(guard) end
        self.blocked[player]=nil
    end
    local r=self.records[player];if not r then return end
    self.records[player]=nil
    if self.occupants[r.anchor]==player then self.occupants[r.anchor]=nil end
    if r.anchor.Parent then r.anchor:SetAttribute("OccupantUserId",nil) end
    if r.track then pcall(function()r.track:Stop(.06);r.track:Destroy()end) end
    if r.clip then r.clip:Destroy() end
    if r.furniture then r.furniture:Destroy() end
    if r.physics.seat then r.physics:clearSeat() end
end
function Seating:stand(player,jump)
    local r=self.records[player];if not r then return false end
    if r.track then r.track:Stop(.06) end
    return r.physics:stand(jump)
end
function Seating:sit(player,anchor,data,stage)
    if self.records[player] or self.occupants[anchor] then return false end
    local physical=data.continuous.physics
    local base=physical.base;local root=base.root
    if root.Anchored or base.humanoid.Health<=0 then return false end
    local seated=anchor.Position+anchor.CFrame.UpVector*(root.Size.Y*.5+.12)
    local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Include
    local solids={}
    for _,part in stage.room:GetDescendants() do
        if part:IsA("BasePart") and part.CanCollide and not part:IsDescendantOf(anchor.Parent) then table.insert(solids,part) end
    end
    overlap.FilterDescendantsInstances=solids;overlap.RespectCanCollide=true
    if #workspace:GetPartBoundsInRadius(seated,base.height-.1,overlap)>0 then return false end
    local animate=root.Parent:FindFirstChild("Animate")
    local folder=animate and animate:FindFirstChild("sit")
    local source=folder and folder:FindFirstChildWhichIsA("Animation",true)
    local animator=base.humanoid:FindFirstChildOfClass("Animator")
    if not source or not animator then return false end
    local clip=source:Clone();clip.Parent=root.Parent
    local ok,track=pcall(animator.LoadAnimation,animator,clip)
    if not ok then clip:Destroy();return false end
    track.Name="ParallaxSocialSit";track.Looped=true;track.Priority=Enum.AnimationPriority.Action
    -- Contact takes over a sphere hold and invalidates its in-flight packets.
    Continuous.reticket(data)
    local pairs={}
    for _,part in anchor.Parent:GetDescendants() do
        if part:IsA("BasePart") and part.CanCollide then
            local pair=Instance.new("NoCollisionConstraint");pair.Name="SocialSeatClearance"
            pair.Part0=base.body;pair.Part1=part;pair.Parent=base.body;table.insert(pairs,pair)
        end
    end
    if not physical:sit(anchor.CFrame) then releaseGuard({pairs=pairs});track:Destroy();clip:Destroy();return false end
    require(script.Parent.ParallaxMovementGuard).reset(data,root)
    data.continuous.protocol.frame=physical.frame
    root:SetAttribute("ParallaxContinuousFrame",physical.frame)
    root:SetAttribute("ParallaxContinuousUp",base.up)
    data.gravityInput,data.jumpUntil=nil,nil
    local furniture=Instance.new("ObjectValue");furniture.Name="ParallaxSeatFurniture";furniture.Value=anchor.Parent;furniture.Parent=root.Parent
    self.records[player]={anchor=anchor,root=root,physics=physical,track=track,clip=clip,furniture=furniture}
    self.blocked[player]=self.blocked[player] or {}
    self.blocked[player][anchor.Parent]={body=base.body,furniture=anchor.Parent,pairs=pairs}
    self.occupants[anchor]=player;anchor:SetAttribute("OccupantUserId",player.UserId)
    track:Play(.06)
    return true
end
function Seating:step(player)
    local data,stage,allowed=self.context(player)
    local physical=data and data.continuous and data.continuous.physics
    local r=self.records[player]
    if not allowed or not physical or data.stage~=0 or not stage
        or physical.base.humanoid.Health<=0 or not physical.base.root:IsDescendantOf(workspace) then
        self:clear(player);return
    end
    if r then
        if r.physics~=physical or not r.anchor:IsDescendantOf(stage.room) then self:clear(player)
        elseif not physical.seat then self:clear(player,true) end
        return
    end
    local body=physical.base.body
    local position,radius=body.Position,body.Size.X/2
    local seats=stage.socialSeats or {}
    local guards=self.blocked[player]
    if guards then for furniture,guard in guards do
        if guard.body~=body or not furniture:IsDescendantOf(stage.room) then
            releaseGuard(guard);guards[furniture]=nil
        else
            -- Collision clearance and seating rearm are independent. Restore
            -- physical furniture contact as soon as the sphere clears its solids.
            local overlap=false
            for _,pair in guard.pairs do
                local part=pair.Part1
                if part and part.Parent and Contact(part,position,position,radius+.03) then overlap=true;break end
            end
            if not overlap then releaseGuard(guard);table.clear(guard.pairs) end
            local touching=false
            for _,seat in seats do
                if seat.anchor.Parent==furniture and seat.region.Parent
                    and Contact(seat.region,position,position,radius+.1) then touching=true;break end
            end
            local base=physical.base
            if not touching and physical.support and base.supportSince
                and base.supportNormal and base.supportNormal:Dot(base.up)>.65
                and math.abs(base.root.AssemblyLinearVelocity:Dot(base.supportNormal))<5 then
                releaseGuard(guard);guards[furniture]=nil
                self.samples[player]=nil -- Do not replay the outbound sweep as a new entry.
            end
        end
    end end
    local previous=self.samples[player]
    local from=previous and previous.body==body and previous.stage==stage and previous.position or position
    self.samples[player]={body=body,stage=stage,position=position}
    -- Reuse the exact spherical-body/box sweep used by stationary hazards.
    -- This only queries contact: it never invokes hazard damage or a client claim.
    for _,seat in seats do
        if seat.region.Parent and not self.occupants[seat.anchor]
            and not (guards and guards[seat.anchor.Parent])
            and Contact(seat.region,from,position,radius)
            and self:sit(player,seat.anchor,data,stage) then return end
    end
end
function Seating:prepare(stage)
    stage.socialSeats={}
    for _,anchor in stage.room:GetDescendants() do
        if anchor:IsA("BasePart") and anchor:GetAttribute("NexusSeat")==true then
            local region=anchor:FindFirstChild("SeatingRegion")
            assert(region and region:IsA("BasePart"),"Seat requires an authored seating region")
            table.insert(stage.socialSeats,{anchor=anchor,region=region})
        end
    end
end
return Seating
