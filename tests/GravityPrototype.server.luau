local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GravityController = require(script.Parent.GravityController)
local GravityShift = require(script.Parent.GravityShift)

local function platform(name, position, size)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Parent = workspace
    return part
end

local floor = platform("Floor", Vector3.new(0, -1, 0), Vector3.new(64, 2, 64))
local wall = platform("Wall", Vector3.new(13, 10, 0), Vector3.new(2, 30, 64))
local oppositeWall = platform("OppositeWall", Vector3.new(-13, 10, 0), Vector3.new(2, 30, 64))
local ceiling = platform("Ceiling", Vector3.new(0, 19, 0), Vector3.new(64, 2, 64))
local spawn = Instance.new("SpawnLocation")
spawn.Position = Vector3.new(0, 0.5, 0)
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Parent = workspace

local function run(player, character)
    local root = character:WaitForChild("HumanoidRootPart")
    local humanoid = character:WaitForChild("Humanoid")
    while not root:IsDescendantOf(workspace) do task.wait() end
    RunService.Heartbeat:Wait()
    root:SetNetworkOwner(nil)
    root.CFrame = CFrame.new(0, 6, 0)
    root.AssemblyLinearVelocity = Vector3.zero
    local controller = GravityController.new(character, humanoid, root)
    local direction = Vector3.zero
    local support, jump
    local connection = RunService.PreSimulation:Connect(function()
        if root:GetNetworkOwner() then root:SetNetworkOwner(nil) end
        support = controller:step(direction, jump, 12)
        jump = false
    end)

    local function waitFor(label, predicate, timeout)
        local deadline = os.clock() + timeout
        repeat
            task.wait()
            if predicate() then
                print("Gravity prototype passed", label)
                return
            end
        until os.clock() > deadline
        error(string.format("%s failed at %s (up %s, velocity %s, support %s)", label,
            tostring(root.Position), tostring(root.CFrame.UpVector),
            tostring(root.AssemblyLinearVelocity), tostring(support)))
    end

    local function walk(label, surface)
        local axis = surface == wall and Vector3.yAxis or -Vector3.zAxis
        local start = root.Position:Dot(axis)
        direction = axis
        waitFor(label, function()
            return root.Position:Dot(axis) > start + 4 and support == surface
        end, 4)
        direction = Vector3.zero
    end

    local function land(label, up, surface)
        waitFor(label, function()
            return support == surface and root.CFrame.UpVector:Dot(up) > 0.95
                and math.abs(root.AssemblyLinearVelocity:Dot(up)) < 4
                and controller.supportSince and os.clock() - controller.supportSince >= 0.1
                and controller.airShifts == 0
        end, 5)
    end

    local function testJump(label, up, surface)
        waitFor(label .. " ready", function()
            return support == surface and root.AssemblyLinearVelocity.Magnitude < 2
        end, 2)
        local start = root.Position:Dot(up)
        jump = true
        waitFor(label, function()
            return not support and root.Position:Dot(up) > start + 2
        end, 2)
        waitFor(label .. " landing", function() return support == surface end, 3)
    end

    local function testGroundMotor()
        local axis = -Vector3.zAxis
        direction = axis
        waitFor("ground accelerates", function()
            return root.AssemblyLinearVelocity:Dot(axis) >= 10.8
        end, 0.3)
        assert(root.AssemblyLinearVelocity:Dot(axis) <= 12.5, "Ground motor overshot commanded speed")
        direction = -axis
        waitFor("ground reverses", function()
            return root.AssemblyLinearVelocity:Dot(axis) <= -10.8
        end, 0.35)
        direction = Vector3.zero
        waitFor("ground brakes", function()
            return math.abs(root.AssemblyLinearVelocity:Dot(axis)) < 1
        end, 0.3)
        local stopped = root.Position
        task.wait(0.2)
        assert(math.abs((root.Position - stopped):Dot(axis)) < 0.15, "Ground motor kept sliding")
    end

    local config = { plane = "Z" }
    local orientation = "Ground"
    local surfaces = { Ground = floor, Wall = wall, Ceiling = ceiling, LeftWall = oppositeWall }
    local function turn(label, key, expected)
        local previous = orientation
        orientation = GravityShift.transition(config, previous, key)
        assert(orientation == expected, label .. " selected the wrong orientation")
        assert(GravityShift.transition(config, orientation, -key) == previous, "The opposite key could not reverse a turn")
        local up = GravityShift.up(orientation)
        local velocity = root.AssemblyLinearVelocity
        assert(controller:shift(up), label .. " was rejected")
        assert((root.AssemblyLinearVelocity - velocity).Magnitude < 0.01, "Shift changed world momentum")
        land(label, up, surfaces[orientation])
    end

    local ok, result = pcall(function()
        land("normal gravity", Vector3.yAxis, floor)
        testGroundMotor()
        walk("normal walk", floor)
        turn("R 90° first wall", 1, "Wall")
        walk("wall walk", wall)
        testJump("wall jump", -Vector3.xAxis, wall)
        turn("R 180° ceiling", 1, "Ceiling")
        walk("ceiling walk", ceiling)
        testJump("ceiling jump", -Vector3.yAxis, ceiling)
        turn("R 270° opposite wall", 1, "LeftWall")
        walk("opposite wall walk", oppositeWall)
        testJump("opposite wall jump", Vector3.xAxis, oppositeWall)
        turn("R wraps to floor", 1, "Ground")
        turn("F wraps to opposite wall", -1, "LeftWall")
        turn("F 180° ceiling", -1, "Ceiling")
        turn("F 90° first wall", -1, "Wall")
        turn("F 0° floor", -1, "Ground")

        local otherPlane = { plane = "X" }
        assert(GravityShift.transition(otherPlane, "Ground", 1) == "NorthWall")
        assert(GravityShift.transition(otherPlane, "NorthWall", 1) == "CeilingX")
        assert(GravityShift.transition(otherPlane, "CeilingX", 1) == "SouthWall")
        assert(GravityShift.transition(otherPlane, "SouthWall", 1) == "Ground")
        assert(GravityShift.transition(otherPlane, "Wall", 1) == nil)
        assert(GravityShift.frame("CeilingX").LookVector.Z > 0.95)

        assert(controller:shift(Vector3.zAxis), "Supported avatar could not shift")
        waitFor("fall without support", function() return root.Position.Z < -34 end, 4)
        local velocity = root.AssemblyLinearVelocity
        for _, up in { -Vector3.xAxis, -Vector3.yAxis, Vector3.xAxis } do
            assert(controller:shift(up), "Airborne shift was rejected within the budget")
        end
        assert((root.AssemblyLinearVelocity - velocity).Magnitude < 0.01, "Shift changed world momentum")
        assert(not controller:canShift() and not controller:shift(Vector3.yAxis), "Fifth shift was accepted without a landing")
    end)

    connection:Disconnect()
    controller:destroy()
    if not ok then error(result) end
    player:LoadCharacterAsync()
    local recovered = player.Character:WaitForChild("HumanoidRootPart")
    waitFor("respawn with stock physics", function()
        return recovered.Position.Y > 0 and recovered.CFrame.UpVector.Y > 0.95
            and not recovered:FindFirstChild("ParallaxGravity")
    end, 3)
    workspace:SetAttribute("GravityPrototypePassed", true)
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Once(function(character) run(player, character) end)
end)
