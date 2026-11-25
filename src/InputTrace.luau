-- Bounded, per-DataModel tracing. Read snapshot() in the Studio Client or Server.
local Trace = {}
local RunService = game:GetService("RunService")
Trace.enabled = RunService:IsStudio()
    and workspace:GetAttribute("ParallaxTraceInput") == true

local capacity = 512
local events = {}
local nextIndex = 1

function Trace.mark(name, detail, subject)
    if not Trace.enabled then return end
    events[nextIndex] = { time = os.clock(), name = name, detail = detail, subject = subject }
    nextIndex = nextIndex % capacity + 1
end

function Trace.snapshot()
    local ordered = {}
    for offset = 0, capacity - 1 do
        local event = events[(nextIndex + offset - 1) % capacity + 1]
        if event then table.insert(ordered, table.clone(event)) end
    end
    return ordered
end

local thresholds = {
    {"displacement.02", 0.02},
    {"displacement.05", 0.05},
    {"displacement.18", 0.18},
}

function Trace.motion(root, previous, desired, speed, aim)
    local wasMoving, moving = previous.Magnitude > 0.01, desired.Magnitude > 0.01
    local kind
    if wasMoving and not moving then
        kind = "stop"
    elseif moving and not wasMoving then
        kind = "start"
    elseif moving and previous.Unit:Dot(desired.Unit) < -0.5 then
        kind = "reverse"
    end
    if not kind then return nil end
    local axis = moving and desired.Unit or previous.Unit
    return {
        root = root, axis = axis, kind = kind, position = root.Position, aim = aim,
        initialSpeed = root.AssemblyLinearVelocity:Dot(axis),
        targetSpeed = speed * desired.Magnitude * 0.9,
        expires = os.clock() + 0.85, reached = {},
    }
end

function Trace.observe(probe, phase, aim, subject)
    if not probe.root.Parent or os.clock() >= probe.expires then return nil end
    local function record(name, reached)
        if reached and not probe.reached[name] then
            probe.reached[name] = true
            Trace.mark(phase .. "." .. name, probe.kind, subject)
        end
    end
    local velocity = probe.root.AssemblyLinearVelocity:Dot(probe.axis)
    if probe.kind == "stop" then
        record("slowing", velocity < probe.initialSpeed - 0.5)
        record("stopped", math.abs(velocity) < 1)
    else
        record("velocity", velocity >= 0.35)
        record("speed90", velocity >= probe.targetSpeed)
        if probe.kind == "start" then
            local displacement = (probe.root.Position - probe.position):Dot(probe.axis)
            for _, threshold in thresholds do
                record(threshold[1], displacement >= threshold[2])
            end
            if aim and probe.aim then
                record("camera", (aim - probe.aim):Dot(probe.axis) >= 0.02)
            end
        end
    end
    return probe
end

-- A release can reach the client before the first replicated displacement.
-- Sample starts, stops and reversals independently within the bounded window.
function Trace.track(probes, probe, phase, subject)
    if not probe then return probes end
    probes = probes or {}
    local previous = probes[probe.kind]
    if previous and not previous.reached["displacement.18"] and previous.kind == "start" then
        Trace.mark(phase .. ".start.superseded", nil, subject)
    end
    probes[probe.kind] = probe
    return probes
end

function Trace.sample(probes, root, phase, aim, subject)
    for kind, probe in probes do
        local active = probe.root == root and Trace.observe(probe, phase, aim, subject) or nil
        if not active then
            if kind == "start" and not probe.reached["displacement.18"] then
                local suffix = probe.root == root and root.Parent and ".start.timeout" or ".start.cancelled"
                Trace.mark(phase .. suffix, nil, subject)
            end
            probes[kind] = nil
        end
    end
    return next(probes) and probes or nil
end

if Trace.enabled then
    -- Studio commands can run in a separate Luau VM from the gameplay scripts.
    -- A local bindable exposes the original ring without sending trace over a remote.
    local parent = RunService:IsServer() and game:GetService("ServerStorage")
        or game:GetService("Players").LocalPlayer:WaitForChild("PlayerScripts")
    if not parent:FindFirstChild("ParallaxInputTraceSnapshot") then
        local snapshot = Instance.new("BindableFunction")
        snapshot.Name = "ParallaxInputTraceSnapshot"
        snapshot.OnInvoke = Trace.snapshot
        snapshot.Parent = parent
    end
end

return Trace
