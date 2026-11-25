-- This simulation is loaded by both sides of the isolated lab.
local RunService = game:GetService("RunService")
local Shift = require(script.Parent.ParallaxGravityShift)
local Simulation = {}

Simulation.keys = {
    {"Forward", Enum.KeyCode.W}, {"Back", Enum.KeyCode.S},
    {"Left", Enum.KeyCode.A}, {"Right", Enum.KeyCode.D},
    {"Jump", Enum.KeyCode.Space}, {"ShiftRight", Enum.KeyCode.R}, {"ShiftLeft", Enum.KeyCode.F},
}

local Z_PLANE = { plane = "Z" }

function Simulation.bind(root, context, chamber, attachment, body, rejectShifts)
    local actions = {}
    for i, pair in Simulation.keys do
        actions[i] = context:WaitForChild(pair[1])
    end
    local force = attachment:FindFirstChildWhichIsA("VectorForce")
    local motor = attachment:FindFirstChildWhichIsA("LinearVelocity")
    local align = attachment:FindFirstChildWhichIsA("AlignOrientation")
    local radius = body.Size.X / 2
    local gravity = workspace.Gravity
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = { chamber }
    params.RespectCanCollide = true

    return RunService:BindToSimulation(function()
        local now = time()
        local orientation = root:GetAttribute("LabGravity") or "Ground"
        local cooldown = root:GetAttribute("LabShiftTime") or 0
        local airShifts = root:GetAttribute("LabAirShifts") or 0
        local supportSince = root:GetAttribute("LabSupportTime") or 0
        local contactGate = root:GetAttribute("LabContactGate") or 0
        local jumpExpiry = root:GetAttribute("LabJumpExpiry") or 0
        local last = root:GetAttribute("LabButtons") or 0
        local buttons = (actions[5]:GetState() == true and 1 or 0)
            + (actions[6]:GetState() == true and 2 or 0)
            + (actions[7]:GetState() == true and 4 or 0)
        local pressed = bit32.band(buttons, bit32.bnot(last))
        local turn = (bit32.btest(pressed, 2) and 1 or 0) - (bit32.btest(pressed, 4) and 1 or 0)
        if turn ~= 0 and now >= cooldown and airShifts < 4 and not rejectShifts() then
            orientation = Shift.transition(Z_PLANE, orientation, turn)
            airShifts += 1
            cooldown, contactGate, supportSince = now + 0.30, now + 0.12, 0
        end
        if bit32.btest(pressed, 1) then jumpExpiry = now + 0.12 end

        local up = Shift.up(orientation)
        local velocity = root.AssemblyLinearVelocity
        local mass = root.AssemblyMass
        local hit = workspace:Raycast(root.CFrame.Position, -up * (radius + 0.45), params)
        local supported = hit ~= nil and hit.Normal:Dot(up) > 0.65
            and now >= contactGate and math.abs(velocity:Dot(up)) < 5
        if supported then
            if supportSince == 0 then supportSince = now end
            if now - supportSince >= 0.1 then airShifts = 0 end
            if jumpExpiry > now then
                root:ApplyImpulse(up * (math.sqrt(2 * gravity * 6) - velocity:Dot(up)) * mass)
                root:SetAttribute("LabLaunchTime", now)
                jumpExpiry, contactGate, supportSince, supported = 0, now + 0.2, 0, false
            end
        else
            supportSince = 0
        end
        if jumpExpiry ~= 0 and now >= jumpExpiry then jumpExpiry = 0 end

        local x = (actions[4]:GetState() == true and 1 or 0) - (actions[3]:GetState() == true and 1 or 0)
        local forward = (actions[1]:GetState() == true and 1 or 0) - (actions[2]:GetState() == true and 1 or 0)
        local direction = Shift.direction(math.pi / 2, orientation, x, forward)
        local facing = root:GetAttribute("LabFacing") or -Vector3.zAxis
        facing -= up * facing:Dot(up)
        if facing.Magnitude < 0.01 then facing = -Vector3.zAxis end
        facing = direction.Magnitude > 0.01 and direction.Unit or facing.Unit
        local right = facing:Cross(up)
        motor.PrimaryTangentAxis = facing
        motor.SecondaryTangentAxis = right
        motor.PlaneVelocity = 16 * Vector2.new(direction:Dot(facing), direction:Dot(right))
        motor.MaxForce = mass * (supported and 240 or 55)
        align.CFrame = CFrame.lookAlong(Vector3.zero, facing, up)
        force.Force = (Vector3.yAxis - up) * gravity * mass

        root:SetAttribute("LabGravity", orientation)
        root:SetAttribute("LabShiftTime", cooldown)
        root:SetAttribute("LabAirShifts", airShifts)
        root:SetAttribute("LabSupportTime", supportSince)
        root:SetAttribute("LabContactGate", contactGate)
        root:SetAttribute("LabJumpExpiry", jumpExpiry)
        root:SetAttribute("LabButtons", buttons)
        root:SetAttribute("LabFacing", facing)
        root:SetAttribute("LabSupported", supported)
    end, Enum.StepFrequency.Hz60)
end

return Simulation
