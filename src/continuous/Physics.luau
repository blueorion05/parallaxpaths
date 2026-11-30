-- Continuous adapter around the production constraint assembly. No second body.
local Base = require(script.Parent.Parent.ParallaxGravityController)
local Physics = {}
Physics.__index = Physics
local AIR_BUDGET = 1.25

function Physics.new(character)
    local root = character:WaitForChild("HumanoidRootPart")
    local humanoid = character:WaitForChild("Humanoid")
    local self = setmetatable({base = Base.new(character, humanoid, root), frame = CFrame.identity,
        target = CFrame.identity, airRemaining = AIR_BUDGET, lastEnd = -100}, Physics)
    self.base.continuousSupport=true
    root:SetNetworkOwner(nil)
    local hold = Instance.new("AlignPosition")
    hold.Name = "SphereSuspension"
    hold.Mode = Enum.PositionAlignmentMode.OneAttachment
    hold.Attachment0 = self.base.attachment
    hold.ApplyAtCenterOfMass = true
    hold.Responsiveness, hold.MaxVelocity = 80, 30
    hold.Enabled = false
    hold.Parent = self.base.attachment
    self.hold = hold
    return self
end

function Physics:begin(now)
    if self.seat then return false, "Unavailable" end
    if self.holding then return false, "AlreadyHolding" end
    if now-self.lastEnd < 0.25 then return false, "Cooldown" end
    if self.base.humanoid.Health <= 0 then return false, "Unavailable" end
    if not self.support and self.airRemaining <= 0 then return false, "AirBudget" end
    self.holding, self.started, self.lastPacket = true, now, now
    self.deadline = now + (if self.support then 12 else self.airRemaining)
    self.airborneHold = not self.support
    self.hold.Position = self.base.root.Position
    self.holdRotation = self.base.root.CFrame.Rotation
    self.hold.MaxForce = self.base.root.AssemblyMass * math.max(workspace.Gravity, 1) * 8
    self.hold.Enabled, self.base.motor.Enabled = true, false
    self.base.jumpUntil = now + 0.2
    self.support, self.groundedSince = nil, nil
    return true
end

-- Social seating shares this assembly; no native Seat weld, root teleport,
-- second gravity controller, anchoring or alteration of the sphere frame.
function Physics:sit(anchor, exitPosition, clearance)
    if self.seat or self.holding then return false end
    local base=self.base
    local position=Instance.new("AlignPosition")
    position.Name="ParallaxSeatPosition";position.Mode=Enum.PositionAlignmentMode.OneAttachment
    position.Attachment0=base.attachment;position.ApplyAtCenterOfMass=true
    position.MaxForce=base.root.AssemblyMass*math.max(workspace.Gravity,1)*8
    position.MaxVelocity=6;position.Responsiveness=22
    position.Position=anchor.Position+anchor.UpVector*(base.root.Size.Y*.5+.12)
    position.Parent=base.attachment
    self.seat={anchor=anchor,position=position,exit=exitPosition,phase="Seated",clearance=clearance,bodyCollision=base.body.CanCollide}
    base.body.CanCollide=false;base.motor.Enabled=false
    base.root.Parent:SetAttribute("ParallaxSeated",true)
    base.root.Parent:SetAttribute("ParallaxSeatPhase","Seated")
    return true
end

function Physics:stand(jump)
    local s=self.seat;if not s then return false end
    s.jump=s.jump or jump==true
    if s.phase~="Standing" then
        s.phase="Standing";s.position.Position=s.exit
        self.base.root.Parent:SetAttribute("ParallaxSeatPhase","Standing")
    end
    return true
end

function Physics:clearSeat()
    local s=self.seat;if not s then return end
    self.seat=nil;s.position:Destroy()
    self.base.body.CanCollide=s.bodyCollision
    self.base.motor.Enabled=true
    local character=self.base.root.Parent
    if character then
        character:SetAttribute("ParallaxSeated",nil)
        character:SetAttribute("ParallaxSeatPhase",nil)
    end
end

function Physics:finish(frame, now)
    if not self.holding then return false end
    if self.airborneHold then self.airRemaining = math.max(0, self.airRemaining-(now-self.started)) end
    self.holding, self.hold.Enabled, self.base.motor.Enabled = false, false, true
    self.lastEnd, self.target = now, frame or self.target
    self.base.jumpUntil = now + 0.15
    return true
end

function Physics:step(dt, direction, jump, now, speed, jumpMultiplier)
    local base = self.base
    speed = speed or 16
    local seat=self.seat
    if seat then
        if jump then self:stand(true) end
        base.force.Force=Vector3.yAxis*workspace.Gravity*base.root.AssemblyMass
        base.orientation.CFrame=seat.anchor.Rotation
        base.facing=seat.anchor.LookVector
        if seat.phase=="Standing" and (base.root.Position-seat.exit).Magnitude<.5
            and base.root.AssemblyLinearVelocity.Magnitude<1.5
            and #workspace:GetPartBoundsInRadius(base.root.Position,base.height-.1,seat.clearance)==0 then
            local launch=seat.jump
            self:clearSeat()
            self.seatJumpUntil=launch and now+.35 or nil
            return nil,false
        end
        return nil,false
    end
    local reason
    if self.holding then
        if base.humanoid.Health <= 0 then reason = "Unavailable"
        elseif (base.root.Position-self.hold.Position).Magnitude > 6 then reason = "Displacement"
        elseif now > self.deadline then reason = self.airborneHold and "AirBudget" or "HoldLimit"
        elseif now-self.lastPacket > 0.6 then reason = "Watchdog" end
    end
    if reason then
        self:finish(nil, now)
        self.expired = reason
    end
    if self.holding then
        -- Cancel global gravity while the bounded positional constraint settles.
        base.force.Force = Vector3.yAxis * workspace.Gravity * base.root.AssemblyMass
        base.orientation.CFrame = self.holdRotation
        return nil, false
    end
    local frame = self.frame:Lerp(self.target, 1-math.exp(-dt*18)):Orthonormalize()
    -- The sphere owns gravity, not idle heading. Transport the previous heading
    -- onto the new tangent plane before movement optionally replaces it.
    local up = frame.UpVector
    local facing = base.facing - up * base.facing:Dot(up)
    if facing.Magnitude < 1e-5 then
        -- A nearly parallel projection has no usable heading. Carry the previous
        -- orientation through this gravity delta rather than choosing a world axis.
        local carried = (frame * self.frame:Inverse()):VectorToWorldSpace(base.facing)
        facing = carried - up * carried:Dot(up)
    end
    self.frame = frame
    base.up, base.facing = up, facing.Unit
    local support, launched = base:step(direction, jump or (self.seatJumpUntil and now<self.seatJumpUntil) or false, speed, jumpMultiplier)
    if launched then self.seatJumpUntil=nil end
    if support then
        if base.supportNormal then
            local normal=base.supportNormal
            local forward=base.facing-normal*base.facing:Dot(normal)
            if forward.Magnitude<0.01 then forward=base.up:Cross(normal) end
            if forward.Magnitude>=0.01 then
                forward=forward.Unit
                local right=forward:Cross(normal).Unit
                local move=direction-normal*direction:Dot(normal)
                local target=move/math.max(1,move.Magnitude)*speed
                base.motor.PrimaryTangentAxis,base.motor.SecondaryTangentAxis=forward,right
                base.motor.PlaneVelocity=Vector2.new(target:Dot(forward),target:Dot(right))
            end
        end
    end
    self.support = support
    if support then
        self.groundedSince = self.groundedSince or now
        if now-self.groundedSince >= 0.35 and now-self.lastEnd >= 0.5 then self.airRemaining = AIR_BUDGET end
    else self.groundedSince = nil end
    -- Bounded terminal speed through drag, without assigning assembly velocity.
    local velocity = base.root.AssemblyLinearVelocity
    if velocity.Magnitude > 110 then
        base.force.Force -= velocity.Unit * (velocity.Magnitude-110) * base.root.AssemblyMass * 8
    end
    return support, launched
end

function Physics:destroy()
    self:clearSeat()
    self:finish(nil, os.clock())
    self.base:destroy()
end

return Physics
