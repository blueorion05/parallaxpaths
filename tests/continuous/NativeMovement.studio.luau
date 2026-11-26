-- Run on the Studio server during Play. Isolated cloned rig; no level edits.
assert(game:GetService("RunService"):IsStudio())
local Run = game:GetService("RunService")
assert(Run:IsRunning(), "Start a memory-profile Studio playtest")
local Physics = require(game.ServerScriptService.Continuous.Physics)
local Camera = require(game.ReplicatedStorage.Continuous.Camera)
local profile = require(game.ReplicatedStorage.ParallaxLevelRegistry)[1]
local frames = {}
for _, up in {Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis} do
    for _, forward in {Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis} do
        if up:Dot(forward) == 0 then table.insert(frames, CFrame.lookAlong(Vector3.zero, forward, up)) end
    end
end
local random = Random.new(197)
for _ = 1, 128 do
    table.insert(frames, CFrame.fromAxisAngle(Vector3.new(random:NextNumber(), random:NextNumber(), random:NextNumber()).Unit,
        random:NextNumber(-math.pi, math.pi)))
end
for _, frame in frames do
    for _, input in {Vector2.xAxis, -Vector2.xAxis, Vector2.yAxis, -Vector2.yAxis, Vector2.new(0.4, 0.7)} do
        local direction = Camera.direction(frame, profile, input, frame.UpVector)
        assert(math.abs(direction:Dot(frame.UpVector)) < 1e-5, "Native intent left the gravity plane")
        assert(direction.Magnitude > 0.1 and direction.Magnitude <= 1.001, "Invalid movement magnitude")
    end
end

local folder = Instance.new("Folder")
folder.Name, folder.Parent = "NativeMovementReview", workspace
local original = game.Players:GetPlayers()[1].Character
local archivable = original.Archivable
original.Archivable = true
local rig = original:Clone()
original.Archivable = archivable
for _, node in rig:GetDescendants() do
    if node:IsA("BaseScript") or node:IsA("Accessory") or node:IsA("ParticleEmitter")
        or node.Name == "ParallaxGravity" or node.Name == "ParallaxGravityBody" then node:Destroy() end
end
rig.Name, rig.Parent = "NativeMovementProbe", folder
local root = rig.HumanoidRootPart
local physics = Physics.new(rig)
local floor = Instance.new("Part")
floor.Anchored, floor.Size, floor.Parent = true, Vector3.new(60, 2, 60), folder
local center = Vector3.new(500, 500, 500)
local direction, jump = Vector3.zero, false
local launched = false
local connection = Run.PreSimulation:Connect(function(dt)
    local _, didJump = physics:step(dt, direction, jump, os.clock())
    launched = launched or didJump
    jump = false
end)
local function waitFor(name, predicate)
    local deadline = os.clock() + 3
    repeat
        if predicate() then return end
        task.wait()
    until os.clock() > deadline
    error(name .. " timed out")
end
local results = {}
local ok, issue = xpcall(function()
    local physicalFrames = {CFrame.identity, CFrame.Angles(0, 0, math.pi),
        CFrame.Angles(0, 0, math.pi/2), CFrame.Angles(0, 0, -math.pi/2),
        CFrame.Angles(math.pi/2, 0, 0), CFrame.Angles(-math.pi/2, 0, 0),
        CFrame.fromAxisAngle(Vector3.new(1, 0, 1).Unit, 0.63)}
    for index, frame in physicalFrames do
        direction, jump, launched = Vector3.zero, false, false
        physics.frame, physics.target, physics.base.facing = frame, frame, frame.LookVector
        floor.CFrame = CFrame.new(center) * frame
        root.CFrame = CFrame.new(center + frame.UpVector * (physics.base.height + 1.05)) * frame
        root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
        waitFor("support " .. index, function() return physics.support == floor end)
        local from = root.Position
        direction = Camera.direction(frame, profile, Vector2.yAxis, frame.UpVector)
        waitFor("move " .. index, function() return (root.Position-from):Dot(direction.Unit) > 2 end)
        direction = Vector3.zero
        waitFor("stop " .. index, function() return root.AssemblyLinearVelocity.Magnitude < 1 end)
        local before = root.Position
        jump = true
        waitFor("jump " .. index, function() return launched and (root.Position-before):Dot(frame.UpVector) > 2 end)
        waitFor("land " .. index, function() return physics.support == floor end)
        table.insert(results, "move/stop/jump/land: " .. tostring(frame.UpVector))
    end
end, debug.traceback)
connection:Disconnect()
physics:destroy()
folder:Destroy()
assert(ok, issue)
return {directionFrames = #frames, physical = results, cleaned = folder.Parent == nil}
