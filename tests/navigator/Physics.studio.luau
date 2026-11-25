-- Execute on the client in a solo Studio Play session. Poll NavigatorPhysicsResult.
local player = game.Players.LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local orientation = require(storage.NavigatorOrientation)
local rig = require(storage.NavigatorRig)
local camera = require(storage.NavigatorCameraProfile)
local remote = storage:WaitForChild("NavigatorIntent")
local http = game:GetService("HttpService")
local startingGravity = workspace.Gravity

local function waitFor(predicate, label, seconds)
    local deadline = os.clock() + (seconds or 5)
    repeat
        local result = predicate()
        if result then return result end
        task.wait(0.03)
    until os.clock() > deadline
    error(label)
end

local function read()
    local character = player.Character
    if not character then return nil end
    local frame, revision, view = orientation.decode(character:GetAttribute("NavigatorState"))
    return frame, revision, view, character:FindFirstChild("HumanoidRootPart")
end

local function fire(kind, a, b, c)
    remote:FireServer(kind, player:GetAttribute("NavigatorEpoch"), a, b, c)
end

local samples, seen, directions, animations = {}, {}, {}, {}
local function turn(axis, sign)
    local frame, revision = read()
    local destination = assert(orientation.rotate(frame, axis, sign))
    local t = os.clock()
    fire("Shift", revision, axis, sign)
    waitFor(function()
        local reached, nextRevision = read()
        return reached == destination and nextRevision == revision + 1
    end, "Shift timed out on " .. axis .. " from frame " .. frame, 2)
    table.insert(samples, (os.clock() - t) * 1000)
    return destination
end

local function settle()
    local id, _, _, root = read()
    local frame = orientation.frames[id]
    local ray = RaycastParams.new()
    ray.FilterDescendantsInstances = { player.Character }
    ray.RespectCanCollide = true
    waitFor(function()
        local hit = workspace:Raycast(root.Position, -frame.up * 5.5, ray)
        return hit and hit.Instance:IsDescendantOf(workspace.NavigatorChamber) and hit.Normal:Dot(frame.up) > 0.94
            and root.CFrame.UpVector:Dot(frame.up) > 0.96 and root.CFrame.LookVector:Dot(frame.forward) > 0.93
            and math.abs(root.AssemblyLinearVelocity:Dot(frame.up)) < 3
            and player.Character:GetAttribute("NavigatorCanTurn") == true
    end, "Could not stand on " .. orientation.describe(frame.down), 7)
    task.wait(0.34)
    return root, frame
end

local function recordAnimation()
    local value = player.Character:GetAttribute("ParallaxGravityAnimation")
    if value then animations[value:match("^%a+")] = true end
end

local function travel(x, y, seconds)
    local _, revision, _, root = read()
    local before = root.Position
    local deadline = os.clock() + seconds
    repeat
        fire("Move", revision, x, y)
        recordAnimation()
        task.wait(0.07)
    until os.clock() >= deadline
    return root.Position - before
end

local function surfaceTrial(root, frame)
    local _, revision, view = read()
    local ahead = orientation.movement(frame, camera.angle(rig.view, view), 0, 1)
    local side = root.Position:Dot(ahead) > 0 and -1 or 1
    assert(travel(0, side, 0.52):Dot(ahead) * side > 1.6, "Could not walk on " .. orientation.describe(frame.down))
    assert(travel(0, -side, 0.65):Dot(ahead) * -side > 1.2, "Could not reverse")
    fire("Move", revision, 0, 0)
    waitFor(function() return root.AssemblyLinearVelocity.Magnitude < 1.2 end, "Motor did not brake", 2)
    settle()
    local height = root.Position:Dot(frame.up)
    fire("Jump", revision)
    waitFor(function()
        recordAnimation()
        return root.Position:Dot(frame.up) - height > 2
    end, "Jump did not move along local up", 2)
    local airborneUntil = os.clock() + 0.5
    repeat
        recordAnimation()
        task.wait(0.03)
    until os.clock() > airborneUntil
    settle()
end

local function pathToUnseen(start)
    local queue = { { id = start, path = {} } }
    local visited = { [start] = true }
    local cursor = 1
    while cursor <= #queue do
        local source = queue[cursor]
        for _, axis in orientation.axisNames do
            for _, sign in { 1, -1 } do
                local destination = orientation.rotate(source.id, axis, sign)
                if visited[destination] then continue end
                visited[destination] = true
                local path = table.clone(source.path)
                table.insert(path, { axis, sign })
                if not seen[destination] then return path end
                table.insert(queue, { id = destination, path = path })
            end
        end
        cursor += 1
    end
    return nil
end

local function run()
    waitFor(read, "No authoritative Navigator state")
    assert(read() == orientation.home)
    settle()
    local homeCharacter = player.Character
    local _, revision = read()
    local epoch = player:GetAttribute("NavigatorEpoch")
    fire("Shift", revision, Vector3.xAxis, 1)
    fire("Shift", revision, "W", 1)
    fire("Shift", revision, "X", 2)
    fire("Shift", revision + 1, "X", 1)
    remote:FireServer("Shift", epoch - 1, revision, "X", 1)
    fire("Complete", 16)
    task.wait(0.25)
    assert(select(2, read()) == revision and not player:FindFirstChild("leaderstats"))

    -- Spin about world Y while on the floor. The avatar heading should change
    -- while continuous floor contact prevents a false jump or fall.
    local heading = turn("Y", 1)
    local headingRevision = select(2, read())
    fire("Shift", headingRevision, "Y", 1)
    task.wait(0.10)
    assert(select(2, read()) == headingRevision, "Cooldown allowed an immediate turn")
    local _, headingFrame = settle()
    assert(headingFrame.down == orientation.frames[orientation.home].down and heading ~= orientation.home)
    local quiet = player.Character:GetAttribute("ParallaxGravityAnimation")
    assert(not quiet or not quiet:find("fall", 1, true))
    turn("Y", -1)
    settle()
    assert(read() == orientation.home)

    -- Four consecutive world-X turns while the body is still in transit.
    for _ = 1, 4 do
        turn("X", 1)
        task.wait(0.305)
    end
    local _, airRevision = read()
    assert(read() == orientation.home and player.Character:GetAttribute("NavigatorCanTurn") == false,
        "Sequence did not remain airborne through its four turns")
    fire("Shift", airRevision, "X", 1)
    task.wait(0.12)
    assert(select(2, read()) == airRevision, "Fifth airborne shift was accepted")
    settle()

    local count = 0
    repeat
        local id = read()
        local root, frame = settle()
        if not seen[id] then
            seen[id] = true
            count += 1
            if not directions[frame.down] then
                recordAnimation()
                surfaceTrial(root, frame)
                directions[frame.down] = true
            end
        end
        if count == 24 then break end
        for _, step in assert(pathToUnseen(id)) do
            turn(step[1], step[2])
            settle()
        end
    until false
    assert(#samples >= 25 and animations.jump and (animations.walk or animations.run))
    assert(workspace.Gravity == startingGravity)

    local _, beforeReset = read()
    local oldToken = player:GetAttribute("NavigatorEpoch")
    fire("Shift", beforeReset, "X", 1)
    fire("Reset")
    waitFor(function() return player.Character ~= homeCharacter and read() == orientation.home end,
        "Reset did not restore the floor frame")
    local newRoot = waitFor(function()
        local root = select(4, read())
        return root and root:FindFirstChild("ParallaxGravity")
            and player.Character:FindFirstChild("ParallaxGravityBody") and root
    end, "New body and constraint attachment did not replicate")
    local constraints, bodies = 0, 0
    for _, child in player.Character:GetDescendants() do
        if child.Name == "ParallaxGravity" then constraints += 1 end
        if child.Name == "ParallaxGravityBody" then bodies += 1 end
    end
    assert(constraints == 1 and bodies == 1, "Duplicate gravity assembly")
    remote:FireServer("Shift", oldToken, 0, "X", 1)
    task.wait(0.2)
    assert(read() == orientation.home and select(2, read()) == 0, "Old character token crossed respawn")
    settle()
    local replacement = player.Character
    local chute = Vector2.new(-23, -23)
    local expires = os.clock() + 7
    while player.Character == replacement and os.clock() < expires do
        local distance = chute - Vector2.new(newRoot.Position.X, newRoot.Position.Z)
        local input = distance.Magnitude >= 0.65 and distance.Unit or Vector2.zero
        fire("Move", 0, input.X, -input.Y)
        task.wait(0.07)
    end
    waitFor(function() return player.Character ~= replacement and read() == orientation.home end,
        "Chute did not recover to the floor")
    table.sort(samples)
    local observed = {}
    for animation in animations do table.insert(observed, animation) end
    return { frames = count, surfaces = 6, shiftSamples = #samples, medianShiftMs = samples[math.ceil(#samples / 2)],
        p95ShiftMs = samples[math.ceil(#samples * 0.95)], animationStates = observed,
        airLimit = true, cooldown = true, respawn = true, chute = true,
        invalidRequests = true, singleAssembly = true }
end

workspace:SetAttribute("NavigatorPhysicsResult", "Running")
task.spawn(function()
    local ok, result = pcall(run)
    workspace:SetAttribute("NavigatorPhysicsResult", http:JSONEncode(ok and result or { error = tostring(result) }))
end)
return "Navigator physics trial started"
