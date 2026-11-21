-- PARALLAX PATHS v0.7
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")

local registry = require(ReplicatedStorage:WaitForChild("ParallaxLevelRegistry"))
local Camera = require(ReplicatedStorage:WaitForChild("ParallaxCameraProfile"))
local Progress = require(script.Parent:WaitForChild("ParallaxProgression"))
local PuzzleRules = require(script.Parent:WaitForChild("ParallaxPuzzleRules"))
local progressStore = DataStoreService:GetDataStore("ParallaxPaths_Progress_v1")
local templates = ServerStorage:WaitForChild("ParallaxStages")
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")
local controlRemote = remoteFolder:FindFirstChild("ControlSync")
if not controlRemote then
    controlRemote = Instance.new("RemoteEvent")
    controlRemote.Name = "ControlSync"
    controlRemote.Parent = remoteFolder
end
local rooms = workspace:WaitForChild("ParallaxRooms")
local levels, levelIds, levelsById = {}, {}, {}
local previousId = 0
local registeredTemplates = {}
local releaseBlocked = false
for _, level in ipairs(registry) do
    assert(type(level.id) == "number" and level.id > previousId
        and level.id <= 9007199254740991 and level.id % 1 == 0, "Level IDs must be increasing integers")
    assert(type(level.template) == "string" and type(level.name) == "string"
        and type(level.available) == "boolean" and type(level.hint) == "string"
        and type(level.chapter) == "string" and type(level.description) == "string"
        and type(level.difficulty) == "string"
        and type(level.radius) == "number" and level.radius > 0 and level.radius < math.huge
        and type(level.height) == "number" and math.abs(level.height) < math.huge
        and type(level.fov) == "number" and level.fov >= 1 and level.fov <= 120,
        "Invalid registry metadata for level " .. level.id)
    assert(level.mechanic == "Bridge" or level.mechanic == "Walk" or level.mechanic == "Seam" or level.mechanic == "Puzzle",
        "Unknown mechanic for level " .. level.id)
    assert(not registeredTemplates[level.template], "Duplicate template " .. level.template)
    registeredTemplates[level.template] = true
    previousId = level.id
    if level.available then
        local template = templates:FindFirstChild(level.template)
        local required = {"StartPad", "CameraFocus", "GoalPad", "FallZone"}
        if level.mechanic == "Seam" then
            table.insert(required, "SeamStart")
            table.insert(required, "SeamEnd")
            table.insert(required, "SeamTrigger")
        end
        local problem
        if not template or not template:IsA("Model") then
            problem = "missing model " .. level.template
        else
            for _, name in ipairs(required) do
                local part = template:FindFirstChild(name)
                if not part or not part:IsA("BasePart") then
                    problem = "missing BasePart " .. name
                    break
                end
            end
            for _, part in ipairs(template:GetDescendants()) do
                local view = part:GetAttribute("RequiredView")
                if view ~= nil and (not part:IsA("BasePart") or type(view) ~= "number"
                    or view % 1 ~= 0 or view < 0 or view > 3) then
                    problem = "invalid RequiredView on " .. part:GetFullName()
                    break
                end
            end
            if not problem and level.mechanic == "Puzzle" then
                local ok, issue = pcall(PuzzleRules.compile, template, level.puzzle)
                if not ok then problem = tostring(issue) end
            end
        end
        if problem then
            warn("[PARALLAX] Level " .. level.id .. ": " .. problem .. ". Later releases are blocked.")
            releaseBlocked = true
        elseif not releaseBlocked then
            table.insert(levels, level)
            table.insert(levelIds, level.id)
            levelsById[level.id] = level
        end
    end
end
assert(levelIds[1] == 1, "Parallax requires an available Level 1")
Players.CharacterAutoLoads = false

local nextLevel = {}
for index, level in ipairs(levels) do
    nextLevel[level.id] = levelIds[index + 1]
end
local SEAM_TOLERANCE_DEGREES = 0.8
local INVITE_LIFETIME = 20
local MAX_CONTROL_SECONDS = 90
local INVITE_COOLDOWN = 8
local PING_COOLDOWN = 4

-- Players share the physical room so friends remain visible, but each has an
-- independent view and collides only with bridges required by that view.
-- A Control Sync explicitly links exactly one owner with their consenting driver.
local stages = {} -- Occupied rooms only, shared by all players on the same level.
local usedSlots = {}
local playerStates = {} -- player -> {stage, view, ...}
local pending = {} -- avatar owner -> { driver = Player, expires = time }
local controlledBy = {} -- avatar owner -> driver
local controlling = {} -- driver -> avatar owner
local sessions = {} -- avatar owner -> session data
local lastInvitation = {} -- owner -> last invitation request timestamp
local lastPing = {} -- player -> last teammate ping timestamp
-- Legacy view groups coexist with one reusable route group for latched puzzles.
local CHARACTER_GROUPS = {}
local BRIDGE_GROUPS = {}
local SOLVED_CHARACTER_GROUP = "ParallaxPuzzleSolved"
local PUZZLE_ROUTE_GROUP = "ParallaxPuzzleRoute"
for _, group in { SOLVED_CHARACTER_GROUP, PUZZLE_ROUTE_GROUP } do
    if not PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:RegisterCollisionGroup(group) end
end
for view = 0, 3 do
    local characterGroup = "ParallaxCharacter" .. view
    local bridgeGroup = "ParallaxBridge" .. view
    CHARACTER_GROUPS[view + 1] = characterGroup
    BRIDGE_GROUPS[view + 1] = bridgeGroup
    if not PhysicsService:IsCollisionGroupRegistered(characterGroup) then
        PhysicsService:RegisterCollisionGroup(characterGroup)
    end
    if not PhysicsService:IsCollisionGroupRegistered(bridgeGroup) then
        PhysicsService:RegisterCollisionGroup(bridgeGroup)
    end
end
for view = 0, 3 do
    local characterGroup = CHARACTER_GROUPS[view + 1]
    -- Preserve normal interaction with the floor, walls and other players.
    PhysicsService:CollisionGroupSetCollidable(characterGroup, "Default", true)
    for otherView = 0, 3 do
        PhysicsService:CollisionGroupSetCollidable(characterGroup, CHARACTER_GROUPS[otherView + 1], true)
        PhysicsService:CollisionGroupSetCollidable(
            characterGroup, BRIDGE_GROUPS[otherView + 1], view == otherView
        )
        PhysicsService:CollisionGroupSetCollidable(
            BRIDGE_GROUPS[view + 1], BRIDGE_GROUPS[otherView + 1], false
        )
    end
    -- Neutral world parts should never collide with an invisible puzzle bridge.
    PhysicsService:CollisionGroupSetCollidable(BRIDGE_GROUPS[view + 1], "Default", false)
    PhysicsService:CollisionGroupSetCollidable(characterGroup, PUZZLE_ROUTE_GROUP, false)
    PhysicsService:CollisionGroupSetCollidable(BRIDGE_GROUPS[view + 1], PUZZLE_ROUTE_GROUP, false)
    PhysicsService:CollisionGroupSetCollidable(BRIDGE_GROUPS[view + 1], SOLVED_CHARACTER_GROUP, false)
end
PhysicsService:CollisionGroupSetCollidable(PUZZLE_ROUTE_GROUP, "Default", false)
PhysicsService:CollisionGroupSetCollidable(PUZZLE_ROUTE_GROUP, PUZZLE_ROUTE_GROUP, false)
PhysicsService:CollisionGroupSetCollidable(PUZZLE_ROUTE_GROUP, SOLVED_CHARACTER_GROUP, true)

local function characterGroup(data)
    return data.puzzleSolved and SOLVED_CHARACTER_GROUP or CHARACTER_GROUPS[data.view + 1]
end

local function setCharacterGroup(player)
    local data = playerStates[player]
    local character = player.Character
    if not data or not character then return end
    local group = characterGroup(data)
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") then descendant.CollisionGroup = group end
    end
end

local function loadProgress(player)
    if RunService:IsStudio() and ServerStorage:GetAttribute("ParallaxTestStage") ~= nil then
        local id = ServerStorage:GetAttribute("ParallaxTestStage")
        local progress = Progress.read(nil)
        if levelsById[id] then
            progress.highest = id
            for _, earlierId in ipairs(levelIds) do
                if earlierId >= id then break end
                progress.completed[earlierId] = true
            end
        end
        return progress, false
    end
    local ok, result = pcall(function()
        return progressStore:GetAsync("user_" .. player.UserId)
    end)
    if not ok then
        warn("[PARALLAX] Progress load failed:", player.UserId, result)
        return Progress.read(nil), false
    end
    return Progress.read(result), true
end

local activeSaves = 0
local function saveProgress(player, data)
    data = data or playerStates[player]
    if not data or not data.canSave then return end
    local snapshot = { highest = data.progress.highest, completed = table.clone(data.progress.completed) }
    activeSaves += 1
    local ok, err
    for attempt = 1, 2 do
        ok, err = pcall(function()
            progressStore:UpdateAsync("user_" .. player.UserId, function(old)
                return Progress.merge(old, snapshot, levels)
            end)
        end)
        if ok then break end
        if attempt == 1 then task.wait(1) end
    end
    activeSaves -= 1
    if not ok then warn("[PARALLAX] Progress save failed:", player.UserId, err) end
end

local function seamAngle(room, view, level)
    if level.mechanic ~= "Seam" then return nil end
    local focus = room:FindFirstChild("CameraFocus")
    local a = room:FindFirstChild("SeamStart")
    local b = room:FindFirstChild("SeamEnd")
    if not (focus and a and b) then return nil end
    -- Stage4 geometry was built for this exact camera origin; keep it fixed.
    local cameraPos = Camera.endpoint(level, focus.Position, view).Position
    local da = a.Position - cameraPos
    local db = b.Position - cameraPos
    if da.Magnitude < 0.01 or db.Magnitude < 0.01 then return nil end
    return math.deg(math.acos(math.clamp(da.Unit:Dot(db.Unit), -1, 1)))
end

local function configureBridges(room)
    for _, part in ipairs(room:GetDescendants()) do
        if part:IsA("BasePart") then
            local requiredView = part:GetAttribute("RequiredView")
            if typeof(requiredView) == "number" then
                assert(requiredView % 1 == 0 and requiredView >= 0 and requiredView <= 3,
                    "Invalid RequiredView on " .. part:GetFullName())
                part.CollisionGroup = BRIDGE_GROUPS[requiredView + 1]
                -- Every bridge is physically solid; collision groups select
                -- WHICH character can stand on it. Clients hide other views.
                part.Transparency = 0
                part.CanCollide = true
                part.CanTouch = false
                part.CanQuery = true
            end
        end
    end
end

local function sendState(player, includeProgress, entered, completion)
    local data = playerStates[player]
    if not data then return end
    local stage = stages[data.stage]
    if not stage then return end
    local room = stage.room
    local focus = room:FindFirstChild("CameraFocus")
    if not focus then return end
    local seamA = room:FindFirstChild("SeamStart")
    local seamB = room:FindFirstChild("SeamEnd")
    local angle = seamAngle(room, data.view, levelsById[data.stage])
    local visiblePuzzle = playerStates[controlling[player]] or data
    local progression
    if includeProgress then
        local furthest, allCompleted = Progress.resolve(data.progress, levels)
        local completed = {}
        for _, id in ipairs(levelIds) do
            if data.progress.completed[id] then table.insert(completed, id) end
        end
        progression = { levels = levelIds, completed = completed, furthest = furthest,
            allCompleted = allCompleted, saveAvailable = data.canSave }
    end
    stateRemote:FireClient(player, {
        stage = data.stage,
        progression = progression,
        entered = entered,
        completion = completion,
        view = data.view,
        focus = focus.Position,
        completed = data.finished == true,
        puzzleSolved = visiblePuzzle.puzzleSolved == true,
        dialTurned = visiblePuzzle.dialTurned == true,
        seamStart = seamA and seamA.Position or nil,
        seamEnd = seamB and seamB.Position or nil,
        seamError = angle,
        seamLinked = angle ~= nil and angle <= SEAM_TOLERANCE_DEGREES,
        seamCrossed = data.seamCrossed == true,
        shared = controlledBy[player] ~= nil or controlling[player] ~= nil,
    })
end

local function setPlayerView(player, view, deferState)
    local data = playerStates[player]
    if not data then return end
    data.view = view % 4
    setCharacterGroup(player)
    if not deferState then sendState(player) end
end

local function teleportToStart(player, entered)
    local data = playerStates[player]
    if not data then return end
    local stage = stages[data.stage]
    local spawn = stage and stage.room:FindFirstChild("StartPad")
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (spawn and root) then return end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    local horizontalSeparation = ((player.UserId % 5) - 2) * 0.9
    root.CFrame = spawn.CFrame + Vector3.new(horizontalSeparation, 5, 0)
    sendState(player, true, entered)
end

local function isAlive(player)
    local char = player.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return humanoid ~= nil and root ~= nil and humanoid.Health > 0, humanoid, root
end

local function discoverPuzzle(player, root)
    local data = playerStates[player]
    local stage = data and stages[data.stage]
    local puzzle = stage and stage.puzzle
    if not puzzle or data.puzzleSolved or data.finished
        or not PuzzleRules.near(puzzle.observation, root.Position, Vector3.new(2, 3, 2)) then return false end
    local level = levelsById[data.stage]
    local camera = Camera.endpoint(level, stage.room.CameraFocus.Position, data.view)
    if not PuzzleRules.matches(puzzle, level, camera, data.dialTurned) then return false end
    data.puzzleSolved = true
    setCharacterGroup(player)
    return true
end

local function sendPuzzleState(player)
    sendState(player)
    local driver = controlledBy[player]
    if driver then sendState(driver) end
end

local function resetPuzzle(data)
    data.puzzleSolved, data.dialTurned, data.lastDial = nil, nil, nil
end

local function notify(player, message)
    if player and player.Parent == Players then
        controlRemote:FireClient(player, "Notice", { message = message })
    end
end

local function stopControl(owner, message)
    local session = sessions[owner]
    if not session then return end
    local driver = session.driver
    sessions[owner] = nil
    controlledBy[owner] = nil
    controlling[driver] = nil
    if session.driverRoot and session.driverRoot.Parent then
        session.driverRoot.Anchored = session.wasAnchored
    end
    if session.driverHumanoid and session.driverHumanoid.Parent then
        session.driverHumanoid.WalkSpeed = session.walkSpeed
        session.driverHumanoid.JumpPower = session.jumpPower
        session.driverHumanoid.JumpHeight = session.jumpHeight
    end
    local alive, humanoid, root = isAlive(owner)
    if alive then
        humanoid:Move(Vector3.zero, false)
        pcall(function() root:SetNetworkOwnershipAuto() end)
    end
    -- The owner keeps their new viewpoint; the helper returns to the POV
    -- they had before accepting the request.
    if playerStates[driver] then
        setPlayerView(driver, session.driverPreviousView)
    end
    if owner.Parent == Players then
        controlRemote:FireClient(owner, "Stopped", { message = message or "Control Sync ended." })
        sendState(owner)
    end
    if driver.Parent == Players then
        controlRemote:FireClient(driver, "Stopped", { message = message or "Control Sync ended." })
    end
end

local function clearConnections(player)
    if controlledBy[player] then stopControl(player, "Sync ended: player changed or left.") end
    if controlling[player] then stopControl(controlling[player], "Sync ended: player changed or left.") end
    pending[player] = nil
    for owner, invite in pairs(pending) do
        if invite.driver == player then pending[owner] = nil end
    end
end

local loadRoom

local function releaseRoom(id)
    local stage = stages[id]
    if not stage then return end
    stage.players -= 1
    if stage.players == 0 then
        stages[id] = nil
        usedSlots[stage.slot] = nil
        stage.room:Destroy()
    end
end

local function enterLevel(player, id, resetView)
    local data = playerStates[player]
    local previous = data.stage
    if previous == id then
        if data.finished then
            clearConnections(player)
            data.finished = false
            data.seamCrossed = false
            data.lastTransfer = -100
            resetPuzzle(data)
            if resetView then setPlayerView(player, 0, true) end
            teleportToStart(player, true)
        else
            sendState(player, true, true)
        end
        return
    end
    clearConnections(player)
    local stage = loadRoom(id)
    stage.players += 1
    data.stage = id
    data.seamCrossed = false
    data.lastTransfer = -100
    data.finished = false
    resetPuzzle(data)
    if resetView then data.view = 0 end
    setCharacterGroup(player)
    local stats = player:FindFirstChild("leaderstats")
    local stageStat = stats and stats:FindFirstChild("Stage")
    if stageStat then stageStat.Value = id end
    teleportToStart(player, true)
    if previous then releaseRoom(previous) end
end

local function completeLevel(player, id)
    local data = playerStates[player]
    if not data or data.stage ~= id or data.finished then return end
    if levelsById[id].mechanic == "Seam" and not data.seamCrossed then return end
    local stage = stages[id]
    if stage.puzzle then
        local alive, _, root = isAlive(player)
        if not data.puzzleSolved or not alive
            or not PuzzleRules.near(stage.room.GoalPad, root.Position, Vector3.new(3, 7, 3)) then return end
    end
    local firstClear = not data.progress.completed[id]
    data.finished = true
    data.progress.completed[id] = true
    local furthest = Progress.resolve(data.progress, levels)
    data.progress.highest = math.max(data.progress.highest, furthest)
    local successor = nextLevel[id]
    clearConnections(player)
    sendState(player, true, nil, {
        id = id,
        successor = successor and successor <= furthest and successor or nil,
    })
    if firstClear then task.spawn(saveProgress, player, data) end
end

local function traverseSeam(player, room, hit)
    local data = playerStates[player]
    if not data or not stages[data.stage] or stages[data.stage].room ~= room or not player.Character
        or not hit:IsDescendantOf(player.Character) then return end
    local alive, _, root = isAlive(player)
    local entry = room:FindFirstChild("SeamStart")
    local destinationPart = room:FindFirstChild("SeamEnd")
    if not (alive and entry and destinationPart) then return end
    if os.clock() - (data.lastTransfer or -100) < 2 then return end
    if (root.Position - entry.Position).Magnitude > 11 then return end
    local angle = seamAngle(room, data.view, levelsById[data.stage])
    if not angle or angle > SEAM_TOLERANCE_DEGREES then return end
    data.lastTransfer = os.clock()
    data.seamCrossed = true
    local forward = Vector3.new(1, 0, -1).Unit
    local destination = destinationPart.Position + Vector3.new(0, 4.5, 0) + forward * 3
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    root.CFrame = CFrame.lookAt(destination, destination + forward)
    sendState(player)
end

-- The folder is reserved for transient rooms. Templates stay in ServerStorage.
for _, child in ipairs(rooms:GetChildren()) do child:Destroy() end

loadRoom = function(id)
    if stages[id] then return stages[id] end
    local level = levelsById[id]
    local room = templates[level.template]:Clone()
    room.Name = "SharedStage" .. id
    room:SetAttribute("ParallaxLevelId", id)
    -- Preserve the legacy room positions and reuse slots for additional levels.
    local slot = id <= 4 and id or 5
    while usedSlots[slot] do slot += 1 end
    usedSlots[slot] = true
    local offset = Vector3.new((slot - 1) * 360, 0, 0)
    room:PivotTo(room:GetPivot() + offset)
    configureBridges(room)
    local puzzle = level.puzzle and PuzzleRules.compile(room, level.puzzle)
    if puzzle then
        for _, part in puzzle.route:GetChildren() do
            part.CollisionGroup = PUZZLE_ROUTE_GROUP
            part.CanCollide, part.CanTouch, part.CanQuery = true, false, false
        end
    end
    local stage = { room = room, slot = slot, players = 0, puzzle = puzzle }
    stages[id] = stage

    local function playerTouching(hit)
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        local data = player and playerStates[player]
        if stages[id] == stage and data and data.stage == id and isAlive(player) then
            return player
        end
    end

    room.GoalPad.Touched:Connect(function(hit)
        local player = playerTouching(hit)
        if player then completeLevel(player, id) end
    end)
    if level.mechanic == "Seam" then
        room.SeamTrigger.Touched:Connect(function(hit)
            local player = playerTouching(hit)
            if player then traverseSeam(player, room, hit) end
        end)
    end
    if puzzle then
        puzzle.observation.Touched:Connect(function(hit)
            local player = playerTouching(hit)
            local root = player and player.Character:FindFirstChild("HumanoidRootPart")
            if root and discoverPuzzle(player, root) then sendPuzzleState(player) end
        end)
    end
    room.FallZone.Touched:Connect(function(hit)
        local player = playerTouching(hit)
        if player then
            local _, humanoid = isAlive(player)
            humanoid.Health = 0
        end
    end)
    room.Parent = rooms
    return stage
end

local function beginControl(owner, driver)
    if controlledBy[owner] or controlling[owner] or controlledBy[driver] or controlling[driver] then
        notify(driver, "One of you is already in a Control Sync session.")
        return
    end
    local a, _, ownerRoot = isAlive(owner)
    local b, driverHumanoid, driverRoot = isAlive(driver)
    local ownerData = playerStates[owner]
    local driverData = playerStates[driver]
    if not (a and b and ownerData and driverData and ownerData.stage == driverData.stage) then
        notify(driver, "Both players must be alive in the same chamber.")
        return
    end
    local session = {
        driverPreviousView = driverData.view,
        driver = driver,
        expires = os.clock() + MAX_CONTROL_SECONDS,
        lastInput = os.clock(),
        x = 0, z = 0, jumping = false,
        driverHumanoid = driverHumanoid,
        driverRoot = driverRoot,
        wasAnchored = driverRoot.Anchored,
        walkSpeed = driverHumanoid.WalkSpeed,
        jumpPower = driverHumanoid.JumpPower,
        jumpHeight = driverHumanoid.JumpHeight,
    }
    sessions[owner] = session
    controlledBy[owner] = driver
    controlling[driver] = owner
    driverRoot.AssemblyLinearVelocity = Vector3.zero
    driverRoot.Anchored = true
    driverHumanoid:Move(Vector3.zero, false)
    pcall(function() ownerRoot:SetNetworkOwner(nil) end)
    -- Only this consenting pair shares a viewpoint during Sync.
    setPlayerView(driver, ownerData.view)
    sendState(owner)
    controlRemote:FireClient(owner, "Started", {
        role = "Owner", partnerName = driver.DisplayName, partnerId = driver.UserId,
        seconds = MAX_CONTROL_SECONDS,
    })
    controlRemote:FireClient(driver, "Started", {
        role = "Driver", partnerName = owner.DisplayName, partnerId = owner.UserId,
        seconds = MAX_CONTROL_SECONDS,
    })
end

controlRemote.OnServerEvent:Connect(function(player, action, arg1, arg2, arg3)
    if type(action) ~= "string" then return end
    if action == "Request" then
        if typeof(arg1) ~= "number" then return end
        local driver = Players:GetPlayerByUserId(arg1)
        if not driver or driver == player then return end
        local ownerData = playerStates[player]
        local driverData = playerStates[driver]
        if not (ownerData and driverData and ownerData.stage == driverData.stage) then
            notify(player, "Your friend must be in the same chamber.")
            return
        end
        if controlledBy[player] or controlling[player] or controlledBy[driver] or controlling[driver] then
            notify(player, "A player is already in a Control Sync session.")
            return
        end
        local now = os.clock()
        local existing = pending[player]
        if existing and existing.expires > now then
            notify(player, "You already have a pending request.")
            return
        end
        if now - (lastInvitation[player] or -100) < INVITE_COOLDOWN then
            notify(player, "Wait a few seconds before sending another invite.")
            return
        end
        lastInvitation[player] = now
        pending[player] = { driver = driver, expires = now + INVITE_LIFETIME }
        controlRemote:FireClient(driver, "Invite", {
            ownerId = player.UserId, ownerName = player.DisplayName, seconds = INVITE_LIFETIME,
        })
        notify(player, "Request sent to " .. driver.DisplayName .. ".")
    elseif action == "Accept" or action == "Decline" then
        if typeof(arg1) ~= "number" then return end
        local owner = Players:GetPlayerByUserId(arg1)
        local invite = owner and pending[owner]
        if not invite or invite.driver ~= player then return end
        pending[owner] = nil
        if action == "Decline" then
            notify(owner, player.DisplayName .. " declined the request.")
            return
        end
        if invite.expires < os.clock() then
            notify(player, "That request expired.")
            notify(owner, "Your request expired.")
            return
        end
        beginControl(owner, player)
    elseif action == "Stop" then
        if controlledBy[player] then stopControl(player, "Control Sync released.") end
        if controlling[player] then stopControl(controlling[player], "Control Sync released.") end
    elseif action == "Ping" then
        -- A short-lived, server-sourced "I'm here" ping visible to everyone
        -- in the same chamber. Clients cannot send an arbitrary 3D position.
        local data = playerStates[player]
        local alive, _, root = isAlive(player)
        if not (data and alive) then return end
        local now = os.clock()
        if now - (lastPing[player] or -100) < PING_COOLDOWN then return end
        lastPing[player] = now
        local room = stages[data.stage].room
        local focus = room:FindFirstChild("CameraFocus")
        if not focus or (root.Position - focus.Position).Magnitude > 160 then return end
        for observer, observerData in pairs(playerStates) do
            if observer.Parent == Players and observerData.stage == data.stage then
                controlRemote:FireClient(observer, "Ping", {
                    senderId = player.UserId,
                    senderName = player.DisplayName,
                    position = root.Position + Vector3.new(0, 5, 0),
                })
            end
        end
    elseif action == "Drive" then
        -- Explicit invitation and server-owned movement are required. No position
        -- or velocity sent by the client is trusted.
        local owner = controlling[player]
        local session = owner and sessions[owner]
        if not session or session.driver ~= player then return end
        if typeof(arg1) ~= "number" or typeof(arg2) ~= "number" or typeof(arg3) ~= "boolean" then return end
        if arg1 ~= arg1 or arg2 ~= arg2 or math.abs(arg1) > 1.01 or math.abs(arg2) > 1.01 then return end
        local now = os.clock()
        if now - (session.lastPacket or -100) < 0.045 then return end
        session.lastPacket = now
        session.lastInput = now
        session.x = math.clamp(arg1, -1, 1)
        session.z = math.clamp(arg2, -1, 1)
        session.jumping = arg3
    end
end)

RunService.Heartbeat:Connect(function()
    local now = os.clock()
    for owner, session in pairs(sessions) do
        local driver = session.driver
        local ownerData = playerStates[owner]
        local driverData = playerStates[driver]
        local alive, humanoid, root = isAlive(owner)
        if not alive or not ownerData or not driverData or ownerData.stage ~= driverData.stage
            or now >= session.expires or driver.Parent ~= Players or owner.Parent ~= Players then
            stopControl(owner, "Control Sync ended or timed out.")
        else
            local x, z = 0, 0
            if now - session.lastInput <= 0.25 then
                x, z = session.x, session.z
            end
            local theta = Camera.angle(levelsById[ownerData.stage], ownerData.view)
            local forward = Vector3.new(-math.cos(theta), 0, -math.sin(theta))
            local right = forward:Cross(Vector3.yAxis)
            local direction = forward * z + right * x
            if direction.Magnitude > 1 then direction = direction.Unit end
            humanoid:Move(direction, false)
            if now - session.lastInput <= 0.25 and session.jumping then
                humanoid.Jump = true
            end
            -- Keep direct movement server-authoritative during the grant.
            if now - (session.lastOwnership or -100) > 2 then
                session.lastOwnership = now
                pcall(function() root:SetNetworkOwner(nil) end)
            end
        end
    end
end)

-- Normal rotation changes only the sender. During accepted Control Sync,
-- the driver's rotation changes exactly the owner + driver viewpoints.
actionRemote.OnServerEvent:Connect(function(player, action, direction)
    local requester = playerStates[player]
    if action == "Sync" then
        if requester and os.clock() - (requester.lastSync or -100) >= 0.3 then
            requester.lastSync = os.clock()
            sendState(player, true)
        end
        return
    end
    if action == "SelectLevel" then
        if not requester or os.clock() - (requester.lastSelect or -100) < 0.5 then return end
        requester.lastSelect = os.clock()
        local id = direction
        if type(id) ~= "number" or id ~= id or not levelsById[id] then
            notify(player, "That level is unavailable.")
            return
        end
        local furthest = Progress.resolve(requester.progress, levels)
        if id ~= furthest and not requester.progress.completed[id] then
            notify(player, "Complete the preceding levels to unlock this chamber.")
            return
        end
        local alive, _, root = isAlive(player)
        if not alive or (root.Anchored and not controlling[player]) then
            notify(player, "Wait until your character is ready before changing levels.")
            return
        end
        enterLevel(player, id, true)
        return
    end
    if action == "PuzzleInteract" then
        if direction ~= nil or controlledBy[player] then return end
        local chosen = controlling[player] or player
        local data = playerStates[chosen]
        local stage = data and stages[data.stage]
        local puzzle = stage and stage.puzzle
        local alive, _, root = isAlive(chosen)
        local now = os.clock()
        if not alive or not puzzle or not puzzle.dial or data.finished or data.dialTurned
            or now - (data.lastDial or -100) < 0.35 then return end
        data.lastDial = now
        if not PuzzleRules.near(puzzle.dial, root.Position, Vector3.new(7, 5, 7)) then return end
        data.dialTurned = true
        discoverPuzzle(chosen, root)
        sendPuzzleState(chosen)
        return
    end
    if action ~= "Rotate" or (direction ~= -1 and direction ~= 1) or controlledBy[player] then return end
    local chosen = controlling[player] or player
    local data = playerStates[chosen]
    if not data then return end
    local now = os.clock()
    if now - (data.lastRotate or 0) < 0.18 then return end
    local alive, _, root = isAlive(chosen)
    local stage = stages[data.stage]
    local focus = stage and stage.room:FindFirstChild("CameraFocus")
    if not alive or not focus or (root.Position - focus.Position).Magnitude > 160 then return end
    data.lastRotate = now
    local nextView = (data.view + direction) % 4
    setPlayerView(chosen, nextView, true)
    discoverPuzzle(chosen, root)
    if chosen ~= player then
        -- Player is the authorized driver. No other player is notified.
        setPlayerView(player, nextView, true)
    end
    sendPuzzleState(chosen)
end)

local function onPlayerAdded(player)
    local progress, canSave = loadProgress(player)
    if player.Parent ~= Players or playerStates[player] then return end
    local stage = Progress.resolve(progress, levels)
    progress.highest = math.max(progress.highest, stage)
    local room = loadRoom(stage)
    room.players += 1
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local stageStat = Instance.new("IntValue")
    stageStat.Name = "Stage"
    stageStat.Value = stage
    stageStat.Parent = stats
    playerStates[player] = {
        stage = stage, view = 0, progress = progress, canSave = canSave, lastRotate = 0,
        seamCrossed = false, lastTransfer = -100, finished = false,
    }
    player.CharacterAdded:Connect(function(character)
        clearConnections(player)
        local state = playerStates[player]
        if state then
            state.seamCrossed = false
            state.lastTransfer = -100
            state.finished = false
            if levelsById[state.stage].puzzle then state.view = 0 end
            resetPuzzle(state)
        end
        local humanoid = character:WaitForChild("Humanoid", 10)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        if not (humanoid and root) then return end
        setCharacterGroup(player)
        character.DescendantAdded:Connect(function(descendant)
            if descendant:IsA("BasePart") then
                local current = playerStates[player]
                if current then
                    descendant.CollisionGroup = characterGroup(current)
                end
            end
        end)
        task.defer(teleportToStart, player)
        humanoid.Died:Connect(function()
            clearConnections(player)
            task.delay(1.8, function()
                if player.Parent == Players then player:LoadCharacter() end
            end)
        end)
    end)
    player:LoadCharacter()
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
    clearConnections(player)
    local data = playerStates[player]
    playerStates[player] = nil
    if data then releaseRoom(data.stage) end
    lastInvitation[player] = nil
    lastPing[player] = nil
    if data then saveProgress(player, data) end
end)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, player) end

game:BindToClose(function()
    local remaining = 0
    for player, data in pairs(playerStates) do
        remaining += 1
        task.spawn(function()
            saveProgress(player, data)
            remaining -= 1
        end)
    end
    local deadline = os.clock() + 25
    while (remaining > 0 or activeSaves > 0) and os.clock() < deadline do task.wait() end
end)
