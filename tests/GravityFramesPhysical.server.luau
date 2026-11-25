-- Local Studio fixture. Disable the normal server, client and animation
-- scripts for this Play session. Remove the fixture before saving the place.
local Run = game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId == 0)

local Players = game:GetService("Players")
local Orientation = require(game.ReplicatedStorage.ParallaxGravityOrientation)
local Controller = require(game.ServerScriptService.ParallaxGravityController)
local center = Vector3.new(0, 800, 0)
local testRoom = Instance.new("Folder")
testRoom.Name, testRoom.Parent = "Phase5FrameFixture", workspace
local surfaces = {}
for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
    for _, sign in { -1, 1 } do
        local down = axis * sign
        local part = Instance.new("Part")
        part.Size = Vector3.one * 44 - axis * 42
        part.Position = center + down * 21
        part.Anchored, part.Parent = true, testRoom
        surfaces[-down] = part
    end
end

local function waitFor(predicate, detail, limit)
    local deadline = os.clock() + limit
    repeat
        if predicate() then return end
        task.wait(0.03)
    until os.clock() > deadline
    error(detail)
end

local function nextUnvisited(id, visited)
    local queue, seen = { { id = id } }, { [id] = true }
    for index = 1, #Orientation.frames do
        local item = queue[index]
        if not item then break end
        for _, axis in Orientation.axisNames do
            for _, quarter in { -1, 1 } do
                local target = Orientation.rotate(item.id, axis, quarter)
                if not seen[target] then
                    local step = item.step or target
                    if not visited[target] then return step end
                    seen[target] = true
                    table.insert(queue, { id = target, step = step })
                end
            end
        end
    end
end

local function exercise(character)
    local root = character:WaitForChild("HumanoidRootPart")
    local humanoid = character:WaitForChild("Humanoid")
    Run.Heartbeat:Wait()
    root.CFrame, root.AssemblyLinearVelocity = CFrame.new(center), Vector3.zero
    root:SetNetworkOwner(nil)
    local controller = Controller.new(character, humanoid, root)
    local direction, jump, support = Vector3.zero, false, nil
    local connection = Run.PreSimulation:Connect(function()
        if root:GetNetworkOwner() then root:SetNetworkOwner(nil) end
        support = controller:step(direction, jump, 14)
        jump = false
    end)
    local ok, problem = pcall(function()
        local visited, directions, current = {}, {}, Orientation.home
        while current do
            local frame = Orientation.frames[current]
            waitFor(function()
                return support == surfaces[frame.up] and controller.airShifts == 0
                    and root.CFrame.UpVector:Dot(frame.up) > 0.95
            end, "Surface support for frame " .. current, 5)
            if not visited[current] then
                local origin = root.Position
                direction = frame.forward
                if (origin - center):Dot(direction) > 0 then direction = -direction end
                assert(direction:Dot(frame.up) == 0)
                waitFor(function() return (root.Position - origin):Dot(direction) > 0.9 end,
                    "Physical movement in frame " .. current, 2)
                direction = Vector3.zero
                waitFor(function() return root.AssemblyLinearVelocity.Magnitude < 1.2 end, "Braking", 2)
                if not directions[frame.up] then
                    local height = root.Position:Dot(frame.up)
                    jump = true
                    waitFor(function() return root.Position:Dot(frame.up) - height > 1.5 end, "Local jump", 2)
                    waitFor(function() return support == surfaces[frame.up] end, "Local landing", 3)
                    directions[frame.up] = true
                end
                visited[current] = true
            end
            current = nextUnvisited(current, visited)
            if current then
                local target = Orientation.frames[current]
                assert(controller:shift(target.up, target.up == frame.up and target.forward or nil))
            end
        end
        for id in Orientation.frames do assert(visited[id], id) end
        for up in surfaces do assert(directions[up], tostring(up)) end
    end)
    connection:Disconnect()
    controller:destroy()
    assert(ok, problem)
    workspace:SetAttribute("ParallaxPhase5FramesPassed", true)
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Once(exercise)
end)
