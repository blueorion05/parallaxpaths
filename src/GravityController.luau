-- Server-owned character assembly with a local gravity axis and physical contact.
local GravityController = {}
local ObjectIsolation=require(game.ReplicatedStorage.ParallaxObjectIsolation)
GravityController.__index = GravityController

local UP = Vector3.yAxis
local AIR_SHIFT_LIMIT = 4
local GROUND_ACCELERATION = 240
local AIR_ACCELERATION = 55

local function tangent(vector, up)
    return vector - up * vector:Dot(up)
end

local function contactCone(normals, up)
    -- Contact forces add with nonnegative magnitudes. Weighting each normal by
    -- its dot with up only works for orthogonal faces; an acute wedge needs
    -- unequal forces on both walls. In 3D at most three generators are needed.
    local function supported(vector)
        return (vector - up).Magnitude < 0.025
    end
    for i, a in normals do
        for j = i + 1, #normals do
            local b = normals[j]
            local ab = a:Dot(b)
            local determinant = 1 - ab * ab
            if determinant > 1e-4 then
                local x = (a:Dot(up) - ab * b:Dot(up)) / determinant
                local y = (b:Dot(up) - ab * a:Dot(up)) / determinant
                if x >= 0 and y >= 0 and supported(a*x + b*y) then
                    return (a*x + b*y).Unit
                end
            end
            for k = j + 1, #normals do
                local c = normals[k]
                local volume = a:Dot(b:Cross(c))
                if math.abs(volume) > 1e-4 then
                    local x = up:Dot(b:Cross(c)) / volume
                    local y = a:Dot(up:Cross(c)) / volume
                    local z = a:Dot(b:Cross(up)) / volume
                    if x >= 0 and y >= 0 and z >= 0 then
                        return (a*x + b*y + c*z).Unit
                    end
                end
            end
        end
    end
    return nil
end

local function collider(root, radius)
    local part = Instance.new("Part")
    part.Name = "ParallaxGravityBody"
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.one * (2 * radius)
    part.CFrame = root.CFrame
    part.Transparency = 1
    part.CanCollide = true
    part.Massless = true
    part.CollisionGroup = root.CollisionGroup
    part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.05, 0, 100, 100)
    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1 = root, part
    weld.Parent = part
    part.Parent = root.Parent
    return part
end

function GravityController.new(character, humanoid, root)
    local self = setmetatable({}, GravityController)
    self.root = root
    self.humanoid = humanoid
    self.up = UP
    local heading = tangent(root.CFrame.LookVector, UP)
    if heading.Magnitude < 1e-5 then heading = root.CFrame.RightVector:Cross(UP) end
    self.facing = heading.Unit
    self.jumpUntil = 0
    self.airShifts = 0
    self.evaluateStateMachine = humanoid.EvaluateStateMachine
    self.autoRotate = humanoid.AutoRotate
    humanoid.EvaluateStateMachine = false
    humanoid.AutoRotate = false

    self.collisions = {}
    local function disableCollision(part)
        if part:IsA("BasePart") then
            if self.collisions[part] == nil then self.collisions[part] = part.CanCollide end
            part.CanCollide = false
        end
    end
    for _, part in character:GetDescendants() do disableCollision(part) end
    local height = root.Size.Y * 0.5 + humanoid.HipHeight
    local leg = character:FindFirstChild("Left Leg")
    if leg then height += leg.Size.Y end
    self.height = math.max(root.Size.X * 0.55, height)
    self.body = collider(root, self.height)
    self.added = character.DescendantAdded:Connect(function(part)
        if part ~= self.body then disableCollision(part) end
    end)

    local attachment = Instance.new("Attachment")
    attachment.Name = "ParallaxGravity"
    attachment.Parent = root
    local force = Instance.new("VectorForce")
    force.RelativeTo = Enum.ActuatorRelativeTo.World
    force.ApplyAtCenterOfMass = true
    force.Attachment0 = attachment
    force.Parent = attachment
    self.attachment = attachment
    self.force = force

    local motor = Instance.new("LinearVelocity")
    motor.Attachment0 = attachment
    motor.RelativeTo = Enum.ActuatorRelativeTo.World
    motor.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
    motor.ForceLimitsEnabled = true
    motor.ForceLimitMode = Enum.ForceLimitMode.Magnitude
    motor.Parent = attachment
    self.motor = motor

    local orientation = Instance.new("AlignOrientation")
    orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    orientation.Attachment0 = attachment
    orientation.MaxTorque = 100000
    orientation.Responsiveness = 30
    orientation.Parent = attachment
    self.orientation = orientation

    local query = RaycastParams.new()
    query.FilterDescendantsInstances = { character }
    query.RespectCanCollide = true
    self.query = query
    return self
end

function GravityController:setUp(up)
    self.up = up
    local facing = tangent(self.facing, up)
    if facing.Magnitude < 0.01 then
        facing = tangent(Vector3.zAxis, up)
        if facing.Magnitude < 0.01 then facing = Vector3.xAxis end
    end
    self.facing = facing.Unit
    self.jumpUntil = os.clock() + 0.12
    self.supportSince = nil
end

function GravityController:canShift()
    return self.airShifts < AIR_SHIFT_LIMIT
end

function GravityController:shift(up, heading)
    -- One full turn is available in the air. Sustained contact restores it.
    if not self:canShift() then return false end
    self.airShifts += 1
    if up ~= self.up or not heading then
        self:setUp(up)
    elseif heading then
        self.facing = heading
    end
    -- Keep world momentum. The new gravity and the planar motor act on it normally.
    return true
end

function GravityController:probeSupport()
    self.query.FilterDescendantsInstances=ObjectIsolation.exclude(self.root.Parent)
    if self.continuousSupport then
        -- A center ray misses both faces when the spherical collider rests in
        -- a corner under diagonal gravity. Sweep a slightly smaller body and
        -- retain the hit's actual face normal for the same support-angle test.
        local hit = workspace:Spherecast(self.root.Position, self.height * 0.9,
            -self.up * (self.height * 0.1 + 0.45), self.query)
        if hit and hit.Normal:Dot(self.up) > 0.65 then return hit, hit.Normal end
        -- In a three-face corner gravity may lie inside the contact cone while
        -- every individual face is too steep. Collect only nearby contacts;
        -- distant walls must never create support or replenish an air hold.
        local normals, support = {}, nil
        for _, axis in {Vector3.xAxis, Vector3.yAxis, Vector3.zAxis} do
            for _, sign in {-1, 1} do
                local direction = axis * sign
                local candidate = workspace:Spherecast(self.root.Position, self.height * 0.9,
                    direction * (self.height * 0.1 + 0.18), self.query)
                if candidate and candidate.Normal:Dot(self.up) > 0.05
                    and candidate.Distance * -direction:Dot(candidate.Normal) <= self.height * 0.1 + 0.12 then
                    local duplicate = false
                    for _, normal in normals do if normal:Dot(candidate.Normal) > 0.98 then duplicate = true end end
                    if not duplicate then
                        table.insert(normals, candidate.Normal.Unit)
                        support = support or candidate
                    end
                end
            end
        end
        local normal = contactCone(normals, self.up)
        if normal then return support, normal end
        return hit, hit and hit.Normal
    end
    return workspace:Raycast(self.root.Position, -self.up * (self.height + 0.45), self.query)
end

function GravityController:step(direction, jump, speed, jumpMultiplier)
    local root, up = self.root, self.up
    local mass = root.AssemblyMass
    local velocity = root.AssemblyLinearVelocity
    self.query.CollisionGroup = root.CollisionGroup
    local hit, supportNormal = self:probeSupport()
    self.supportNormal = supportNormal or (hit and hit.Normal)
    local now = os.clock()
    local contactVelocity = if self.continuousSupport and self.supportNormal
        then velocity:Dot(self.supportNormal) else velocity:Dot(up)
    local contact = hit and self.supportNormal:Dot(up) > 0.65
        and now >= self.jumpUntil and math.abs(contactVelocity) < 5
    if contact then
        self.supportSince = self.supportSince or now
        if now - self.supportSince >= 0.1 then self.airShifts = 0 end
    else
        self.supportSince = nil
    end
    local launched = contact and jump
    if launched then
        local jumpSpeed = math.sqrt(2 * workspace.Gravity * 6) * (jumpMultiplier or 1)
        root:ApplyImpulse(up * (jumpSpeed - velocity:Dot(up)) * mass)
        self.jumpUntil = now + 0.2
        self.supportSince = nil
    end

    local move = tangent(direction, up)
    if move.Magnitude > 0.01 then self.facing = move.Unit end
    self.orientation.CFrame = CFrame.lookAlong(Vector3.zero, self.facing, up)
    local target = move * (speed / math.max(1, move.Magnitude))
    local right = self.facing:Cross(up)
    self.motor.PrimaryTangentAxis = self.facing
    self.motor.SecondaryTangentAxis = right
    self.motor.PlaneVelocity = Vector2.new(target:Dot(self.facing), target:Dot(right))
    self.motor.MaxForce = mass * (contact and not launched and GROUND_ACCELERATION or AIR_ACCELERATION)
    self.force.Force = (UP - up) * workspace.Gravity * mass
    return contact and not launched and hit.Instance or nil, launched == true
end

function GravityController:destroy()
    self.added:Disconnect()
    self.body:Destroy()
    self.attachment:Destroy()
    for part, canCollide in self.collisions do
        if part.Parent then part.CanCollide = canCollide end
    end
    self.humanoid.EvaluateStateMachine = self.evaluateStateMachine
    self.humanoid.AutoRotate = self.autoRotate
end

return GravityController
