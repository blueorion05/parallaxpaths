-- PARALLAX PATHS v1.1 Phase 1
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
require(ReplicatedStorage:WaitForChild("ParallaxLightingStandard")).start()

local TutorialGate=require(ReplicatedStorage:WaitForChild("ParallaxTutorialGate"))
local registry = require(ReplicatedStorage:WaitForChild("ParallaxLevelRegistry"))
local Camera = require(ReplicatedStorage:WaitForChild("ParallaxCameraProfile"))
local Progress = require(script.Parent:WaitForChild("ParallaxProgression"))
local PuzzleRules = require(script.Parent:WaitForChild("ParallaxPuzzleRules"))
local MovementGuard = require(script.Parent:WaitForChild("ParallaxMovementGuard"))
local GravityController = require(script.Parent:WaitForChild("ParallaxGravityController"))
local GravityAnimation = require(script.Parent:WaitForChild("ParallaxGravityAnimation"))
local GravityShift = require(ReplicatedStorage:WaitForChild("ParallaxGravityShift"))
local Continuous = require(script.Parent.Continuous.Runtime)
local ContinuousCamera = require(ReplicatedStorage.Continuous.Camera)
local DuoCourse=require(ReplicatedStorage.ParallaxDuoCourse)
local DuoRun=require(script.Parent.ParallaxDuoRun)
local DuoCapture=require(script.Parent.ParallaxDuoCapture)
local Development = require(ReplicatedStorage.Continuous.Development)
local Waiting = require(ReplicatedStorage:WaitForChild("ParallaxCompletionWaiting"))
local InputTrace = require(ReplicatedStorage:WaitForChild("ParallaxInputTrace"))
local LiveOperations = require(script.Parent:WaitForChild("ParallaxLiveOperations"))
local WelcomeBadge = require(script.Parent:WaitForChild("ParallaxWelcomeBadge"))
local welcomeBadge = WelcomeBadge.new(require(script.Parent.ParallaxProductRegistry).welcomeBadgeId)
local RewardRules = require(script.Parent:WaitForChild("ParallaxRewardRules"))
local Score = require(script.Parent:WaitForChild("ParallaxPerformanceScore"))
local StudioProgress = require(script.Parent:WaitForChild("ParallaxStudioProgress"))
local ObjectService = require(script.Parent:WaitForChild("ParallaxObjectService"))
local Hazards = require(script.Parent:WaitForChild("ParallaxHazardService"))
local progressStore
local templates = ServerStorage:FindFirstChild("ParallaxStages")
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")
local controlRemote = remoteFolder:FindFirstChild("ControlSync")
if not controlRemote then
    controlRemote = Instance.new("RemoteEvent")
    controlRemote.Name = "ControlSync"
    controlRemote.Parent = remoteFolder
end
local operationsRemote = Instance.new("RemoteEvent")
operationsRemote.Name = "Operations"
operationsRemote.Parent = remoteFolder
local operations
local sphereRemote=Instance.new("RemoteEvent")
sphereRemote.Name,sphereRemote.Parent="SphereState",remoteFolder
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
    assert(level.mechanic == "Bridge" or level.mechanic == "Walk" or level.mechanic == "Seam"
        or level.mechanic == "Puzzle" or level.mechanic == "Gravity",
        "Unknown mechanic for level " .. level.id)
    assert(not registeredTemplates[level.template], "Duplicate template " .. level.template)
    registeredTemplates[level.template] = true
    previousId = level.id
    if level.available then
        local template = templates and templates:FindFirstChild(level.template)
        local required = {"StartPad", "CameraFocus", "GoalPad", "FallZone"}
        if level.mechanic == "Seam" then
            table.insert(required, "SeamStart")
            table.insert(required, "SeamEnd")
            table.insert(required, "SeamTrigger")
        end
        local gravity = if Continuous.physicalLevel(level) then nil else level.gravity
        if gravity then
            assert(GravityShift.degrees(gravity, gravity.default) and GravityShift.degrees(gravity, gravity.recovery),
                "Invalid spawn or recovery frame")
            if gravity.route then
                assert(GravityShift.axisAllowed(gravity, gravity.plane) and #gravity.route > 0,
                    "Missing gravity route or initial axis")
                for _, checkpoint in gravity.route do
                    assert(GravityShift.isCardinal(checkpoint.up), "Invalid gravity route normal")
                    table.insert(required, checkpoint.zone)
                    table.insert(required, checkpoint.surface)
                end
                assert(GravityShift.isCardinal(gravity.goalUp), "Invalid gravity goal normal")
                for _, fold in gravity.folds or {} do
                    assert(GravityShift.isCardinal(fold[1]) and GravityShift.isCardinal(fold[2])
                        and fold[1]:Dot(fold[2]) == 0, "Invalid gravity fold")
                end
            else
                assert(GravityShift.degrees(gravity, gravity.goal) and GravityShift.degrees(gravity, gravity.traverse),
                    "Invalid orientation for the chamber's gravity plane")
                table.insert(required, "Traverse")
                table.insert(required, gravity.traverseSurface)
            end
            table.insert(required, gravity.goalSurface)
            if gravity.bridgeLanding then table.insert(required, gravity.bridgeLanding) end
            assert(gravity.cooldown == nil or (type(gravity.cooldown) == "number"
                and gravity.cooldown >= 0.2 and gravity.cooldown < math.huge), "Invalid shift cooldown")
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
            if not problem and level.opticalBridges then
                local ok, issue = pcall(PuzzleRules.bridgeViews, template, level)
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
local emptyContent = #levels == 0
levelsById[0] = if emptyContent then Development.profile else Waiting.profile
levelsById[-1]=DuoCourse.profile(1)
Players.CharacterAutoLoads = false

local nextLevel = {}
for index, level in ipairs(levels) do
    nextLevel[level.id] = levelIds[index + 1]
end
local isStudio = RunService:IsStudio()
local studioExplore = isStudio and ServerStorage:GetAttribute("ParallaxStudioProfile") == "Explore"
local studioFixture = isStudio and (ServerStorage:GetAttribute("ParallaxTestStage")
    or (studioExplore and levelIds[#levelIds]))
local useMemoryStore = isStudio -- Never access live player records in Studio, including the main place.
local studioPersistence=StudioProgress.open(levels)
local studioRecords
if useMemoryStore then
    -- Unpublished local play and seeded fixtures exercise the same transactions in memory.
    local records = {}
    studioRecords=records
    progressStore = {
        GetAsync = function(_, key)
            if not records[key] then
                local progress = Progress.read(nil)
                if levelsById[studioFixture] then
                    progress.highest = studioFixture
                    for _, id in levelIds do
                        if id >= studioFixture then break end
                        progress.completed[id] = true
                        if studioExplore and id<=3 then progress.tutorials[id]=true end
                    end
                end
                records[key] = Progress.merge(nil, progress, levels)
                if studioFixture then
                    local credits = ServerStorage:GetAttribute("ParallaxTestSkips")
                    local claims = ServerStorage:GetAttribute("ParallaxTestClaims")
                    local trial = ServerStorage:GetAttribute("ParallaxTestTrialSeconds")
                    local gleams = ServerStorage:GetAttribute("ParallaxTestGleams")
                    records[key].rewards = { skips = credits, claims = claims,
                        gleams = type(gleams) == "number" and math.clamp(math.floor(gleams),0,100000) or nil,
                        trials = { Speed = type(trial) == "number" and os.time() + math.clamp(math.floor(trial), 0, 900) or 0 },
                    }
                end
            end
            return records[key]
        end,
        UpdateAsync = function(store, key, callback)
            local nextRecord = callback(store:GetAsync(key))
            if nextRecord then records[key] = nextRecord end
            return nextRecord
        end,
    }
else
    progressStore = DataStoreService:GetDataStore("ParallaxPaths_Progress_v1")
end
local SEAM_TOLERANCE_DEGREES = 0.8
local INVITE_LIFETIME = 20
local MAX_CONTROL_SECONDS = 90
local INVITE_COOLDOWN = 8
local JUMP_BUFFER_SECONDS = 0.12
local MIN_JUMP_INTERVAL = 0.20
local PING_COOLDOWN = 4

-- Players share the physical room so friends remain visible, but each has an
-- independent view and collides only with bridges required by that view.
-- A Control Sync explicitly links exactly one owner with their consenting driver.
local stages = {} -- Occupied rooms only, shared by all players on the same level.
local usedSlots = {}
local playerStates = {} -- player -> {stage, view, ...}
local pending = {} -- avatar owner -> { driver = Player, expires = time, token = request ID }
local inviteSequence = 0
local controlledBy = {} -- avatar owner -> driver
local controlling = {} -- driver -> avatar owner
local sessions = {} -- avatar owner -> session data
local duo
local competition
local cameraRemote=Instance.new("UnreliableRemoteEvent")
cameraRemote.Name,cameraRemote.Parent="SyncCamera",remoteFolder
local cameraRelay=require(script.Parent.ParallaxSyncCameraServer).new(cameraRemote,controlRemote,playerStates,controlling,controlledBy)
cameraRemote.OnServerEvent:Connect(function(p,packet)
    if duo and duo.members[p] then duo:receiveCamera(p,packet,os.clock());return end
    cameraRelay:receive(p,packet,os.clock())
end)
local objects=ObjectService.new(function(player)
    local data=playerStates[player]
    return data,data and stages[data.stage],data and not data.joinStaging and not data.finished and not data.skipPending
        and not (duo and duo:busy(player)) and not data.duoCapture
        and not data.isDriver and not controlledBy[player] and not controlling[player] and not cameraRelay.watching[player]
        and not (data.continuous and data.continuous.hold)
end,remoteFolder)
local seating=require(script.Parent:WaitForChild("ParallaxSocialSeating")).new(function(player)
    local data=playerStates[player]
    return data,data and stages[data.stage],data and not data.joinStaging and not data.skipPending
        and not (duo and duo:busy(player))
        and not data.isDriver and not controlledBy[player] and not controlling[player] and not cameraRelay.watching[player]
end)
local nextGravityTicket = 0
local joinGate=require(script.Parent:WaitForChild("ParallaxJoinGate")).new(remoteFolder)

local function renewGravityTicket(data)
    if not data.gravityFrame then return end
    nextGravityTicket += 1
    data.gravityTicket = nextGravityTicket
end
local lastInvitation = {} -- owner -> last invitation request timestamp
local lastPing = {} -- player -> last teammate ping timestamp
-- Legacy view groups coexist with one reusable group for active illusion routes.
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
    -- Preserve world and matching-bridge collisions while characters pass through one another.
    PhysicsService:CollisionGroupSetCollidable(characterGroup, "Default", true)
    for otherView = 0, 3 do
        PhysicsService:CollisionGroupSetCollidable(characterGroup, CHARACTER_GROUPS[otherView + 1], false)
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
    PhysicsService:CollisionGroupSetCollidable(characterGroup, SOLVED_CHARACTER_GROUP, false)
end
PhysicsService:CollisionGroupSetCollidable(SOLVED_CHARACTER_GROUP, SOLVED_CHARACTER_GROUP, false)
PhysicsService:CollisionGroupSetCollidable(PUZZLE_ROUTE_GROUP, "Default", false)
PhysicsService:CollisionGroupSetCollidable(PUZZLE_ROUTE_GROUP, PUZZLE_ROUTE_GROUP, false)
PhysicsService:CollisionGroupSetCollidable(PUZZLE_ROUTE_GROUP, SOLVED_CHARACTER_GROUP, true)
do
    local legacy={SOLVED_CHARACTER_GROUP,PUZZLE_ROUTE_GROUP}
    for _,name in CHARACTER_GROUPS do table.insert(legacy,name) end
    for _,name in BRIDGE_GROUPS do table.insert(legacy,name) end
    Continuous.groups(legacy)
end

local function characterGroup(data)
    if data.continuous then return "ParallaxContinuous"..(data.isDriver and 0 or data.continuous.mask) end
    return not data.isDriver and data.routeActive and SOLVED_CHARACTER_GROUP or CHARACTER_GROUPS[data.view + 1]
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
    if studioPersistence then
        local ok,progress,active=pcall(studioPersistence.load,studioPersistence,player)
        player:SetAttribute("ParallaxStudioProfileMode","Manual")
        player:SetAttribute("ParallaxStudioProgressStatus",ok and "Loaded" or "Load failed; persistence disabled for this player")
        if ok then return progress,true,nil,active end
        warn("[PARALLAX STUDIO] Development load failed; using ephemeral progress:",progress)
        -- Fail closed: no production fallback and no write over the unread profile.
        return Progress.read(nil),true
    end
    if isStudio then player:SetAttribute("ParallaxStudioProfileMode","Ephemeral") end
    local ok, result = pcall(function()
        return progressStore:GetAsync("user_" .. player.UserId)
    end)
    if not ok then
        warn("[PARALLAX] Progress load failed:", player.UserId, result)
        return Progress.read(nil), false
    end
    return Progress.read(result), true, result
end

local activeSaves = 0
local pendingProgress = {}
local function saveProgress(player, data)
    data = data or playerStates[player]
    if not data or not data.canSave then return end
    local snapshot = { highest = data.progress.highest, completed = table.clone(data.progress.completed),
        skipped = table.clone(data.progress.skipped), tutorials = table.clone(data.progress.tutorials) }
    local pending = table.clone(data.gleamPending or {})
    activeSaves += 1
    local ok, result
    for attempt = 1, 2 do
        ok, result = pcall(function()
            return progressStore:UpdateAsync("user_" .. player.UserId, function(old)
                local record = Progress.merge(old, snapshot, levels)
                if next(pending) then
                    local wallet = RewardRules.read(record.rewards)
                    if RewardRules.applyClears(wallet, pending) > 0 then
                        wallet.revision += 1
                        record.rewards = wallet
                    end
                end
                return record
            end)
        end)
        if ok then break end
        if attempt == 1 then task.wait(1) end
    end
    activeSaves -= 1
    if not ok then
        warn("[PARALLAX] Progress save failed:", player.UserId, result)
    elseif playerStates[player] == data then
        operations:refresh(data, result)
        operations:send(player)
    end
    return ok
end

local function flushProgress(data)
    local entry = pendingProgress[data]
    if not entry or entry.saving then return end
    entry.saving = true
    local revision = entry.revision
    local saved = saveProgress(entry.player, data)
    entry.saving = false
    if saved and entry.revision == revision then pendingProgress[data] = nil end
end

task.spawn(function()
    while true do
        task.wait(10)
        for data in pendingProgress do task.spawn(flushProgress, data) end
    end
end)

local function accessibleLevel(data, id)
    return id ~= nil and (id ~= 4 or data.progress.completed[3] == true)
        and (id == Progress.resolve(data.progress, levels)
        or data.progress.completed[id] or data.progress.skipped[id])
end

local function leaveStudioTarget(player,data)
    if not isStudio or not data.studioTarget then return false end
    data.progress=data.studioNormalProgress
    data.studioTarget,data.studioResumeStage,data.studioNormalProgress=nil,nil,nil
    local record=Progress.merge(nil,data.progress,levels)
    record.rewards=data.wallet
    studioRecords["user_"..player.UserId]=record
    player:SetAttribute("ParallaxStudioTarget",nil)
    return true
end

local function seamAngle(room, view, level, data, root)
    if level.mechanic ~= "Seam" then return nil end
    if data and data.continuous and root then
        return Continuous.seamError(data,stages[data.stage],root)
    end
    local focus = room:FindFirstChild("CameraFocus")
    local a = room:FindFirstChild("SeamStart")
    local b = room:FindFirstChild("SeamEnd")
    if not (focus and a and b) then return nil end
    -- The gameplay camera pans from this origin until the seam is crossed.
    local cameraPos = Camera.endpoint(level, focus.Position, view).Position
    local da = a.Position - cameraPos
    local db = b.Position - cameraPos
    if da.Magnitude < 0.01 or db.Magnitude < 0.01 then return nil end
    return math.deg(math.acos(math.clamp(da.Unit:Dot(db.Unit), -1, 1)))
end

local function configureBridges(room, level)
    local bridges = {}
    if Continuous.enabled(level) then return bridges end
    if level.opticalBridges then
        for part, view in PuzzleRules.bridgeViews(room, level) do
            part:SetAttribute("RequiredView", view)
            part.CanTouch = false
            if part.CanCollide then
                bridges[part] = true
                part.CollisionGroup = BRIDGE_GROUPS[view + 1]
                part.CanQuery = true
            end
        end
        return bridges
    end
    for _, part in ipairs(room:GetDescendants()) do
        if part:IsA("BasePart") then
            local requiredView = part:GetAttribute("RequiredView")
            if typeof(requiredView) == "number" then
                bridges[part] = true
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
    return bridges
end

local function sendState(player, includeProgress, entered, completion)
    local data = playerStates[player]
    if not data then return end
    local duoSubject=duo and duo:subject(player)
    local visibleData=duoSubject and playerStates[duoSubject] or data
    local stage = stages[visibleData.stage]
    if not stage then return end
    local room = stage.room
    local focus = room:FindFirstChild("CameraFocus")
    if not focus then return end
    local seamA = room:FindFirstChild("SeamStart")
    local seamB = room:FindFirstChild("SeamEnd")
    local visiblePuzzle = duoSubject and visibleData or playerStates[controlling[player]] or data
    local subject=duoSubject or controlling[player] or player
    local subjectRoot=subject.Character and subject.Character:FindFirstChild("HumanoidRootPart")
    local angle = seamAngle(room, visiblePuzzle.view, stage.level,visiblePuzzle,subjectRoot)
    local progression
    if includeProgress then
        local furthest, allCompleted = Progress.resolve(data.progress, levels)
        local completed, skipped = {}, {}
        for _, id in ipairs(levelIds) do
            if data.progress.completed[id] then table.insert(completed, id) end
            if data.progress.skipped[id] then table.insert(skipped, id) end
        end
        progression = { levels = levelIds, completed = completed, skipped = skipped, furthest = furthest,
            allCompleted = allCompleted, saveAvailable = data.canSave, tutorials = table.clone(data.progress.tutorials) }
    end
    data.stateRevision = (data.stateRevision or 0) + 1
    stateRemote:FireClient(player, {
        revision = data.stateRevision,
        stage = visibleData.stage,
        progression = progression,
        entered = entered,
        completion = completion,
        view = data.view,
        continuous = Continuous.snapshot(visiblePuzzle),
        subjectId = subject.UserId,
        focus = visiblePuzzle.duoFocus or focus.Position,
        courseSection = visiblePuzzle.duoSection,
        completed = data.finished == true,
        routeActive = visiblePuzzle.routeActive == true,
        dialTurned = visiblePuzzle.dialTurned == true,
        gravity = visiblePuzzle.gravityOrientation,
        gravityFrame = visiblePuzzle.gravityFrame,
        gravityTicket = stage.gravity and stage.gravity.navigator and visiblePuzzle.gravityTicket or nil,
        gravityCanShift = visiblePuzzle.gravityController and visiblePuzzle.gravityController:canShift() or false,
        seamStart = seamA and seamA.Position or nil,
        seamEnd = seamB and seamB.Position or nil,
        seamError = angle,
        seamLinked = angle ~= nil and angle <= SEAM_TOLERANCE_DEGREES,
        seamCrossed = visiblePuzzle.seamCrossed == true,
        cameraReset = visiblePuzzle.cameraReset,
        shared = duoSubject~=nil or controlledBy[player] ~= nil or controlling[player] ~= nil,
    })
    if includeProgress and operations then operations:send(player) end
end

local function updatePuzzleRoute(data, root)
    local stage = stages[data.stage]
    local puzzle = stage and stage.puzzle
    if not puzzle or not root or data.isDriver then return false end
    if data.continuous then return Continuous.step(data,stage,root,os.clock()) end
    local wasActive = data.routeActive == true
    -- The observation zone gates discovery. Subsequent camera changes must still
    -- pass the current alignment check, even from the bridge or far landing.
    local canObserve = data.routeObserved or (not data.finished
        and PuzzleRules.near(puzzle.observation, root.Position, Vector3.new(2, 3, 2)))
    local level = levelsById[data.stage]
    local camera = Camera.endpoint(level, stage.room.CameraFocus.Position, data.view)
    local dialAligned = data.dialTurned == true and not data.dialMoving
    data.routeActive = canObserve == true and PuzzleRules.matches(puzzle, level, camera, dialAligned)
    if data.routeActive then data.routeObserved = true end
    return wasActive ~= data.routeActive
end

local function setPlayerView(player, view, deferState)
    local data = playerStates[player]
    if not data then return end
    if data.view ~= view % 4 then data.gravitySupport = nil end
    data.view = view % 4
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    updatePuzzleRoute(data, root)
    setCharacterGroup(player)
    if not deferState then sendState(player) end
end

local function removeGravity(data, keepAnimation)
    Continuous.destroy(data)
    if data.gravityAnimation and not keepAnimation then
        data.gravityAnimation:destroy()
        data.gravityAnimation = nil
    end
    if data.gravityController then
        data.gravityController.root:SetAttribute("ParallaxCameraGravity", nil)
        data.gravityController.root:SetAttribute("ParallaxCameraFrame", nil)
        data.gravityController:destroy()
        data.gravityController = nil
    end
    data.gravityOrientation, data.gravitySupport, data.gravityInput = nil, nil, nil
    data.gravityFrame, data.gravityTicket = nil, nil
    data.jumpUntil, data.lastJumpRequest = nil, nil
    data.gravityTraversed, data.gravityShiftAt = nil, nil
    data.gravityRouteStep = nil
    data.traceShift = nil
    data.traceDirection, data.traceMotion = nil, nil
    data.gravityBridgeCrossed = nil
end

local function teleportToStart(player, entered)
    local data = playerStates[player]
    if not data then return end
    data.commerceAttempt = (data.commerceAttempt or 0) + 1
    data.skipIntent = nil
    data.deniedGoalFeedback = nil
    local stage = stages[data.stage]
    local spawn = data.duoSpawn or (stage and stage.room:FindFirstChild("StartPad"))
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (spawn and root) then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health <= 0 then return end
    local hadGravity = data.gravityController ~= nil and data.gravityController.root == root
    removeGravity(data, hadGravity and stage.gravity ~= nil and not Continuous.physicalLevel(stage.level))
    local session = sessions[player]
    if session then
        session.x, session.z, session.lastInput = 0, 0, 0
        session.traceMove = nil
    end
    if humanoid and operations then operations:movement(player, data, humanoid) end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    local horizontalSeparation = ((player.UserId % 5) - 2) * 0.9
    root.CFrame = spawn.CFrame + Vector3.new(horizontalSeparation, 5, 0)
    if stage.gravity and humanoid and not Continuous.physicalLevel(stage.level) then
        local orientation = entered and stage.gravity.default or stage.gravity.recovery
        data.gravityController = GravityController.new(char, humanoid, root)
        data.gravityAnimation = data.gravityAnimation or GravityAnimation.new(char)
        data.gravityOrientation = orientation
        data.gravityFrame = GravityShift.id(orientation)
        renewGravityTicket(data)
        root:SetAttribute("ParallaxCameraGravity", orientation)
        root:SetAttribute("ParallaxCameraFrame", data.gravityFrame)
        data.gravityController:setUp(GravityShift.up(data.gravityFrame))
        if not root.Anchored then root:SetNetworkOwner(nil) end
    elseif hadGravity and not root.Anchored then
        root:SetNetworkOwnershipAuto()
    end
    Continuous.reset(data,root,stage.level)
    if data.continuous and data.continuous.physics then
        data.gravityAnimation=GravityAnimation.new(char)
    end
    setCharacterGroup(player)
    MovementGuard.reset(data, root)
    if not joinGate:hold(player,root) then
        Score.begin(data, os.clock(), char)
        player:SetAttribute("ParallaxAttemptStartedAt",data.stage>0 and workspace:GetServerTimeNow() or nil)
    end
    if data.equippedCoil then Score.assist(data,"Coil: "..data.equippedCoil) end
    if controlledBy[player] then Score.assist(data,"Guide") end
    if data.duoPrototype then Score.assist(data,"Duo prototype");player:SetAttribute("ParallaxAttemptStartedAt",nil) end
    data.cameraReset = (data.cameraReset or 0) + 1
    sendState(player, true, entered)
end

local function isAlive(player)
    local char = player.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return humanoid ~= nil and root ~= nil and humanoid.Health > 0, humanoid, root
end

local function sendPuzzleState(player)
    sendState(player)
    local ds=duo and duo.members[player]
    if ds and ds.pathfinder==player then sendState(ds.pilot) end
    local driver = controlledBy[player]
    if driver then sendState(driver) end
end
local function sendSphereState(player)
    local data=playerStates[player]
    if not data or not data.continuous or data.isDriver then return end
    local now=os.clock()
    if now<(data.continuous.nextAck or 0) then return end
    data.continuous.nextAck=now+0.04
    local snapshot=Continuous.snapshot(data)
    snapshot.subjectId=player.UserId
    if levelsById[data.stage].mechanic=="Seam" then
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        snapshot.seamError=root and seamAngle(stages[data.stage].room,data.view,levelsById[data.stage],data,root)
    end
    sphereRemote:FireClient(player,snapshot)
    local ds=duo and duo.members[player]
    if ds and ds.pathfinder==player then sphereRemote:FireClient(ds.pilot,snapshot) end
    if controlledBy[player] then sphereRemote:FireClient(controlledBy[player],snapshot) end
    data.continuous.rejected=nil
end

local function resetPuzzle(data)
    data.routeActive, data.routeObserved, data.dialTurned, data.lastDial = nil, nil, nil, nil
    data.dialMoving = nil
    data.routeCrossed, data.crossedBridges = nil, nil
    data.opticalCrossing = nil
end

local function verifyMovement(player, data, stage, root)
    local duoSession=duo and duo.members[player]
    if duoSession and player==duoSession.pathfinder and duoSession.phase=="Recovering"then return false end
    if data.continuous and data.continuous.hold then
        return (root.Position-data.continuous.hold.position).Magnitude<=6
    end
    local ok, reason = MovementGuard.check(data, stage, root, characterGroup(data))
    if reason and data.duoPrototype then
        if reason=="Outside chamber"or (reason=="Gravity velocity"and root.AssemblyLinearVelocity.Magnitude<math.huge)then
            duo:fail(player,reason)
        else duo:finish(player,"Duo ended after invalid movement. Your Solo data is safe.")end
        return false
    end
    if reason then
        InputTrace.mark("movement.correction", reason, player.UserId)
        local now = os.clock()
        if not (stage.gravity and reason == "Outside chamber") and now - (data.lastMovementAlert or -100) > 5 then
            data.lastMovementAlert = now
            data.movementStrikes = (data.movementStrikes or 0) + 1
            warn("[PARALLAX] Movement correction", player.UserId, data.stage, reason)
            operations:alert("Movement correction", data.stage, reason)
        end
        resetPuzzle(data)
        data.seamCrossed = false
        setCharacterGroup(player)
        teleportToStart(player)
        local driver = controlledBy[player]
        if driver then sendState(driver) end
    end
    return ok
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
    local ownerState = playerStates[owner]
    if ownerState then
        ownerState.jumpUntil,ownerState.gravityInput = nil,nil
        renewGravityTicket(ownerState)
        Continuous.reticket(ownerState)
        if ownerState.continuous then ownerState.continuous.serverOwned=nil end
    end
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
        local data = playerStates[owner]
        if data and data.gravityController then
            data.gravityInput = nil
        else
            pcall(function() root:SetNetworkOwnershipAuto() end)
        end
    end
    -- The owner keeps their new viewpoint; the helper returns to the POV
    -- they had before accepting the request.
    if playerStates[driver] then
        playerStates[driver].isDriver = false
        playerStates[driver].gravityInput = nil
        renewGravityTicket(playerStates[driver])
        Continuous.reticket(playerStates[driver])
        if session.driverRoot and session.driverRoot.Parent then
            MovementGuard.reset(playerStates[driver], session.driverRoot)
        end
        setPlayerView(driver, session.driverPreviousView, true)
    end
    owner:SetAttribute("ParallaxSyncBusy", nil)
    driver:SetAttribute("ParallaxSyncBusy", nil)
    if owner.Parent == Players then
        controlRemote:FireClient(owner, "Stopped", { message = message or "Guide ended." })
        sendState(owner)
    end
    if driver.Parent == Players then
        controlRemote:FireClient(driver, "Stopped", { message = message or "Guide ended." })
        sendState(driver)
    end
    cameraRelay.packets[driver]=nil
    cameraRelay:audience()
end

local function resolveInvite(owner, invite, ownerMessage, driverMessage)
    if pending[owner] ~= invite then return end
    pending[owner] = nil
    if owner.Parent == Players then
        controlRemote:FireClient(owner, "InviteResolved", { token = invite.token, message = ownerMessage })
    end
    if invite.driver.Parent == Players then
        controlRemote:FireClient(invite.driver, "InviteCancelled", { ownerId = owner.UserId,
            token = invite.token, message = driverMessage })
    end
end

local function clearConnections(player)
    if duo then duo:clear(player) end
    seating:clear(player)
    cameraRelay:clear(player)
    if controlledBy[player] then stopControl(player, "Sync ended: player changed or left.") end
    if controlling[player] then stopControl(controlling[player], "Sync ended: player changed or left.") end
    for owner, invite in pending do
        if owner == player or invite.driver == player then
            resolveInvite(owner, invite, "Guide request ended.", "Guide request ended.")
        end
    end
end

local loadRoom
local enterWaiting

local function releaseRoom(id)
    local stage = stages[id]
    if not stage then return end
    stage.players -= 1
    if stage.players == 0 then
        stages[id] = nil
        if stage.slot then usedSlots[stage.slot] = nil end
        stage.room:Destroy()
    end
end

local function enterLevel(player, id, resetView, restart)
    local data = playerStates[player]
    data.advance = nil
    data.tutorialMode=nil
    player:SetAttribute("ParallaxTutorialActive",false)
    local previous = data.stage
    if previous == id then
        if data.finished or restart then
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
    if previous and not data.finished and not data.progress.completed[previous] then
        if previous > 0 then operations:metric(player, "LevelAbandoned", previous) end
    end
    local stage = loadRoom(id)
    stage.players += 1
    data.stage = id
    data.levelStat.Value = id
    data.seamCrossed = false
    data.lastTransfer = -100
    data.finished = false
    resetPuzzle(data)
    if resetView then data.view = 0 end
    setCharacterGroup(player)
    teleportToStart(player, true)
    operations:metric(player, "LevelEntered", id)
    if previous then releaseRoom(previous) end
    if studioPersistence and not data.duoPrototype then studioPersistence:queue(player,data) end
end

local function completeLevel(player, id)
    if joinGate:blocked(player) then return end
    local data = playerStates[player]
    if not data or data.isDriver or cameraRelay.watching[player] or id == 0 or data.stage ~= id
        or data.finished or data.advance or data.skipPending or levelsById[id].placeholder then return end
    if data.continuous and data.continuous.hold then return end
    if levelsById[id].mechanic == "Seam" and not data.seamCrossed then return end
    local stage = stages[id]
    local alive, _, root = isAlive(player)
    if not alive or not verifyMovement(player, data, stage, root)
        or not PuzzleRules.near(stage.room.GoalPad, root.Position, Vector3.new(3, 7, 3)) then return end
    local function denied(key, message)
        data.deniedGoalFeedback = data.deniedGoalFeedback or {}
        if not data.deniedGoalFeedback[key] then
            data.deniedGoalFeedback[key] = true
            notify(player, message)
        end
    end
    if not MovementGuard.crossed(data, stage) then
        denied("Path", "Portal sealed: traverse the revealed path before finishing.")
        return
    end
    if not MovementGuard.goalSupported(data, stage, root) then
        denied("Landing", "Settle onto the portal landing to finish.")
        return
    end
    if stage.gravity then
        local gravity = stage.gravity
        local matchesGoal = gravity.goalUp and GravityShift.up(data.gravityFrame) == gravity.goalUp
            or not gravity.goalUp and data.gravityOrientation == gravity.goal
        if not matchesGoal or not data.gravityTraversed or data.gravitySupport ~= stage.room[gravity.goalSurface] then return end
    end
    if data.duoPrototype then
        duo:record("completed")
        duo:finish(player,"Duo prototype cleared! No Solo progress or rewards. Back to Nexus.")
        return
    end
    if isStudio and (data.studioTarget or data.adminTesting) then
        data.finished=true
        player:SetAttribute("ParallaxAttemptStartedAt",nil)
        clearConnections(player)
        sendState(player,true,nil,{id=id,development=true})
        notify(player,"Targeted test clear. No progression or rewards granted. Use /pp resume to return.")
        return
    end
    local firstClear = not data.progress.completed[id]
    -- Freeze server time/category before ending Guide or advancing the attempt.
    operations:movement(player,data,player.Character:FindFirstChildOfClass("Humanoid"))
    local run=Score.finish(data,os.clock(),player.Character)
    player:SetAttribute("ParallaxAttemptStartedAt",nil)
    local details
    if run then
        local view=Score.read(data.wallet.performance)
        local improved,earned=Score.apply(view,run)
        details={milliseconds=run.milliseconds,assisted=run.assisted,reason=run.reason,personalBest=improved,gleams=earned or 0}
        data.gleamPending=data.gleamPending or {}
        local key=tostring(id)..(run.assisted and ":assisted" or ":eligible")
        local previous=data.gleamPending[key]
        if not previous or run.milliseconds<previous.milliseconds then data.gleamPending[key]=run end
    end
    data.finished = true
    data.progress.completed[id] = true
    data.progress.skipped[id] = nil
    local furthest, allCompleted = Progress.resolve(data.progress, levels)
    data.progress.highest = math.max(data.progress.highest, furthest)
    if studioPersistence then studioPersistence:queue(player,data) end
    local successor = nextLevel[id]
    local advance = accessibleLevel(data, successor) and successor or nil
    local token = {}
    local waiting = successor == nil and id == levelIds[#levelIds]
    data.advance = (advance or waiting) and token or nil
    if (firstClear or run) and data.canSave then
        local entry = pendingProgress[data] or { player = player, revision = 0 }
        entry.revision += 1
        pendingProgress[data] = entry
    end
    clearConnections(player)
    sendState(player, true, nil, {
        id = id,
        performance = details,
        successor = advance,
        releaseComplete = successor == nil and allCompleted,
        caughtUp = successor == nil and not allCompleted,
    })
    operations:clear(player, data, not firstClear, id)
    if advance or waiting then
        task.delay(1.5, function()
            if playerStates[player] == data and data.advance == token and data.stage == id
                and (waiting or accessibleLevel(data, advance)) then
                if waiting then enterWaiting(player) else enterLevel(player, advance, true) end
            end
        end)
    end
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
    if not verifyMovement(player, data, stages[data.stage], root) then return end
    if data.continuous and data.continuous.hold then return end
    local angle = seamAngle(room, data.view, levelsById[data.stage],data,root)
    if not angle or angle > SEAM_TOLERANCE_DEGREES then return end
    data.lastTransfer = os.clock()
    data.seamCrossed = true
    local forward = Vector3.new(1, 0, -1).Unit
    local destination = destinationPart.Position + Vector3.new(0, 4.5, 0) + forward * 3
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    root.CFrame = CFrame.lookAt(destination, destination + forward)
    MovementGuard.reset(data, root)
    data.cameraReset = (data.cameraReset or 0) + 1
    sendPuzzleState(player)
end

-- Unnumbered session destination; excluded from unlocks, rewards and registry.
enterWaiting = function(player)
    local data = playerStates[player]
    if not data then return end
    clearConnections(player)
    local previous = data.stage
    if previous == 0 then teleportToStart(player, true); return end
    local stage = loadRoom(0)
    stage.players += 1
    data.stage, data.view, data.finished, data.advance = 0, 0, false, nil
    data.levelStat.Value = 0
    data.tutorialMode = nil
    player:SetAttribute("ParallaxTutorialActive", false)
    resetPuzzle(data)
    teleportToStart(player, true)
    releaseRoom(previous)
    if studioPersistence then studioPersistence:queue(player,data) end
end

-- The folder is reserved for transient rooms. Templates stay in ServerStorage.
for _, child in ipairs(rooms:GetChildren()) do child:Destroy() end

loadRoom = function(id)
    if stages[id] then return stages[id] end
    if id==-1 then
        local room,definitions=DuoCourse.create(rooms)
        local stage={room=room,level=levelsById[-1],players=0,development=true,bridgeParts={},supportQueries={},continuousRoutes={},definitions=definitions}
        for i,definition in definitions do
            definition.routes=Continuous.compile(room,definition.profile)
            for _,route in definition.routes do for part in route.parts do stage.bridgeParts[part]=true end end
        end
        stage.hazards=Hazards.compile(room);stages[-1]=stage;return stage
    end
    if id == 0 then
        local stage = { room = if emptyContent then Development.create(rooms) else Waiting.create(rooms), level = levelsById[0], players = 0,
            development = true, bridgeParts = {}, supportQueries = {}, continuousRoutes = {} }
        stages[0] = stage
        if not emptyContent then
            seating:prepare(stage);duo:prepare(stage.room)
            require(ReplicatedStorage.ParallaxDuoRecordsBoard).build(stage.room)
        end
        return stage
    end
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
    local bridgeParts = configureBridges(room, level)
    local puzzle = level.puzzle and PuzzleRules.compile(room, level.puzzle)
    if puzzle and not Continuous.enabled(level) then
        for _, part in puzzle.route:GetChildren() do
            part.CollisionGroup = PUZZLE_ROUTE_GROUP
            part.CanCollide, part.CanTouch, part.CanQuery = true, false, true
        end
    end
    local continuousRoutes
    if Continuous.enabled(level) then continuousRoutes,bridgeParts=Continuous.compile(room,level) end
    local stage = { room = room, slot = slot, players = 0, puzzle = puzzle,
        gravity = if Continuous.physicalLevel(level) then nil else level.gravity, level=level,
        continuousRoutes=continuousRoutes, hazards=Hazards.compile(room),
        bridgeParts = bridgeParts, supportQueries = {} }
    stages[id] = stage

    objects:prepare(stage)

    local function playerTouching(hit)
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        local data = player and playerStates[player]
        if stages[id] == stage and data and not data.joinStaging and data.stage == id and isAlive(player) then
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
            if root and verifyMovement(player, playerStates[player], stage, root)
                and updatePuzzleRoute(playerStates[player], root) then
                setCharacterGroup(player)
                sendPuzzleState(player)
            end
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
    if duo:busy(owner) or duo:busy(driver) then notify(driver,"Leave Duo before starting Guide.");return end
    if seating:busy(owner) or seating:busy(driver) then
        notify(driver,"Both players must stand before starting Guide.")
        return
    end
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
    if ownerData.advance or driverData.advance then
        notify(driver, "Wait for the level change before starting Guide.")
        return
    end
    cameraRelay:clear(owner)
    cameraRelay:clear(driver)
    local session = {
        driverPreviousView = driverData.view,
        driver = driver,
        expires = os.clock() + MAX_CONTROL_SECONDS,
        lastInput = os.clock(),
        x = 0, z = 0,
        driverHumanoid = driverHumanoid,
        driverRoot = driverRoot,
        wasAnchored = driverRoot.Anchored,
        walkSpeed = driverHumanoid.WalkSpeed,
        jumpPower = driverHumanoid.JumpPower,
        jumpHeight = driverHumanoid.JumpHeight,
    }
    sessions[owner] = session
    ownerData.jumpUntil,ownerData.gravityInput = nil,nil
    driverData.jumpUntil,driverData.gravityInput = nil,nil
    renewGravityTicket(ownerData)
    renewGravityTicket(driverData)
    Continuous.reticket(ownerData)
    Continuous.reticket(driverData)
    if ownerData.continuous then ownerData.continuous.serverOwned=true end
    Score.assist(ownerData,"Guide")
    Score.assist(driverData,"Guide")
    controlledBy[owner] = driver
    controlling[driver] = owner
    owner:SetAttribute("ParallaxSyncBusy", "Drive")
    driver:SetAttribute("ParallaxSyncBusy", "Drive")
    for requester, invite in pending do
        if requester == owner or requester == driver or invite.driver == owner or invite.driver == driver then
            resolveInvite(requester, invite, "Guide request ended.", "Guide request ended.")
        end
    end
    driverRoot.AssemblyLinearVelocity = Vector3.zero
    driverRoot.Anchored = true
    driverData.isDriver = true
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
    cameraRelay:audience()
    sendState(driver)
    operations:metric(owner, "ControlSyncAccepted", ownerData.stage)
end

controlRemote.OnServerEvent:Connect(function(player, action, arg1, arg2, arg3, ...)
    if joinGate:blocked(player) then return end
    if duo:busy(player) or (type(arg1)=="number" and Players:GetPlayerByUserId(arg1) and duo:busy(Players:GetPlayerByUserId(arg1))) then notify(player,"Leave Duo before using Guide or Watch.");return end
    local sender = playerStates[player]
    if not sender or type(action) ~= "string" or #action > 10 or select("#", ...) ~= 0 then return end
    if action ~= "Drive" then
        local now = os.clock()
        if action == "Stop" or action == "Ping" then
            if arg1 ~= nil or arg2 ~= nil or arg3 ~= nil then return end
        elseif action == "Request" or action == "Accept" or action == "Decline" or action == "Watch" or action == "Cancel" then
            local response = action == "Accept" or action == "Decline" or action == "Cancel"
            if type(arg1) ~= "number" or not (math.abs(arg1) < 2 ^ 52) or arg1 % 1 ~= 0 or arg3 ~= nil then return end
            if arg2 ~= nil and (not response or type(arg2) ~= "number" or arg2 < 1
                or arg2 >= 2 ^ 52 or arg2 % 1 ~= 0) then return end
            if action == "Cancel" and arg2 == nil then return end
        else
            return
        end
        if action == "Request" or action == "Watch" or action == "Ping" then
            if now < (sender.nextSocial or 0) then return end
            sender.nextSocial = now + 0.15
        end
    end
    local targetData=type(arg1)=="number" and playerStates[Players:GetPlayerByUserId(arg1)]
    if targetData and targetData.joinStaging then return end
    if action=="Watch" and (seating:busy(player) or (type(arg1)=="number" and seating:busy(Players:GetPlayerByUserId(arg1)))) then
        notify(player,"Both players must stand before starting Watch.")
        return
    end
    if action ~= "Stop" and action ~= "Decline" and action ~= "Cancel" and TutorialGate.socialBlocked(sender, targetData) then
        if action == "Accept" then
            local owner = Players:GetPlayerByUserId(arg1)
            local invite = owner and pending[owner]
            if invite and invite.driver == player and (arg2 == nil or invite.token == arg2) then
                resolveInvite(owner, invite, "Guide request ended: tutorial in progress.")
            end
        end
        notify(player,"Assistance is unavailable while a tutorial is active.")
        return
    end
    if action == "Watch" then
        local target=Players:GetPlayerByUserId(arg1)
        if target and cameraRelay:watch(player,target) then
            Continuous.reticket(sender)
            sender.gravityInput,sender.jumpUntil=nil,nil
            sendState(player)
        end
    elseif action == "Request" then
        if typeof(arg1) ~= "number" then return end
        local driver = Players:GetPlayerByUserId(arg1)
        if not driver or driver == player or operations.flagged[player.UserId] or operations.flagged[arg1] then return end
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
        if existing then resolveInvite(player, existing, "Guide request expired.", "Guide request expired.") end
        inviteSequence += 1
        local expiresAt = workspace:GetServerTimeNow() + INVITE_LIFETIME
        local invite = { driver = driver, expires = now + INVITE_LIFETIME, token = inviteSequence }
        pending[player] = invite
        controlRemote:FireClient(driver, "Invite", {
            ownerId = player.UserId, ownerName = player.DisplayName, seconds = INVITE_LIFETIME,
            token = invite.token, expiresAt = expiresAt,
        })
        controlRemote:FireClient(player, "InviteSent", { driverId = driver.UserId, driverName = driver.DisplayName,
            token = invite.token, expiresAt = expiresAt })
        task.delay(INVITE_LIFETIME, function()
            resolveInvite(player, invite, "Guide request expired.", "Guide request expired.")
        end)
    elseif action == "Cancel" then
        local invite = pending[player]
        if invite and invite.driver.UserId == arg1 and invite.token == arg2 then
            resolveInvite(player, invite, "Guide request cancelled.", "Guide request cancelled.")
        end
    elseif action == "Accept" or action == "Decline" then
        local owner = Players:GetPlayerByUserId(arg1)
        local invite = owner and pending[owner]
        if not invite or invite.driver ~= player or (arg2 ~= nil and invite.token ~= arg2) then return end
        if invite.expires <= os.clock() then
            resolveInvite(owner, invite, "Guide request expired.", "Guide request expired.")
        elseif action == "Decline" then
            resolveInvite(owner, invite, player.DisplayName .. " declined the request.", "Guide request declined.")
        elseif operations.flagged[player.UserId] or operations.flagged[arg1] then
            resolveInvite(owner, invite, "Guide is unavailable.", "Guide is unavailable.")
        else
            resolveInvite(owner, invite)
            beginControl(owner, player)
        end
    elseif action == "Stop" then
        clearConnections(player)
    elseif action == "Ping" then
        if operations.flagged[player.UserId] then return end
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
        if typeof(arg1) ~= "number" or typeof(arg2) ~= "number" or arg3 ~= nil then return end
        if arg1 ~= arg1 or arg2 ~= arg2 or math.abs(arg1) > 1.01 or math.abs(arg2) > 1.01 then return end
        local now = os.clock()
        if now - (session.lastPacket or -100) < 0.045 then
            InputTrace.mark("drive.rejected", "rate", player.UserId)
            return
        end
        session.lastPacket = now
        session.lastInput = now
        if arg1 ~= session.x or arg2 ~= session.z then
            session.traceMove = InputTrace.enabled
            InputTrace.mark("drive.accepted", nil, player.UserId)
        end
        session.x = math.clamp(arg1, -1, 1)
        session.z = math.clamp(arg2, -1, 1)
    end
end)

local nextMotionCheck = 0
RunService.PreSimulation:Connect(function(dt)
    local now = os.clock()
    for player, data in playerStates do
        seating:step(player)
        local controller = data.gravityController
        if not controller or controller.humanoid.Health <= 0 then continue end
        local root = controller.root
        if not root:IsDescendantOf(workspace) then continue end
        local hazardStage=stages[data.stage]
        if not data.joinStaging and hazardStage and hazardStage.hazards and #hazardStage.hazards>0 then
            if Hazards.step(data,hazardStage,controller) then continue end
        end
        if root.Anchored then
            data.gravityAnimation:update(now, Vector3.zero, controller.up, data.gravitySupport ~= nil, false)
            continue
        end
        if root:GetNetworkOwner() then root:SetNetworkOwner(nil) end
        local input = sessions[player] or data.gravityInput
        local physical=data.continuous and data.continuous.physics
        local direction = Vector3.zero
        if input and now - input.lastInput <= 0.25 then
            if physical then
                direction=ContinuousCamera.direction(data.continuous.protocol.frame,data.duoProfile or levelsById[data.stage],Vector2.new(input.x,input.z),controller.up)
            else
                local theta = Camera.angle(levelsById[data.stage], data.view)
                direction = GravityShift.direction(theta, data.gravityFrame, input.x, input.z)
            end
        end
        local jump = now <= (data.jumpUntil or -1)
        if objects:active(player) or data.duoQueued or data.duoFrozen then direction=Vector3.zero;jump=false;data.jumpUntil=nil end
        if data.jumpUntil and not jump then
            InputTrace.mark("jump.expired", nil, player.UserId)
            data.jumpUntil = nil
        end
        local couldShift = controller:canShift()
        local support, launched
        if physical then
            support,launched=Continuous.motion(data,dt,direction,jump,now,data.allowedSpeed or 16)
        else
            support,launched=controller:step(direction,jump,data.allowedSpeed or 16,data.allowedJump or 1)
        end
        if InputTrace.enabled then
            if direction ~= data.traceDirection then
                local probe = InputTrace.motion(root, data.traceDirection or Vector3.zero,
                    direction, data.allowedSpeed or 16)
                data.traceMotion = InputTrace.track(data.traceMotion, probe, "move.physics", player.UserId)
                data.traceDirection = direction
            end
            if input and input.traceMove then
                input.traceMove = nil
                InputTrace.mark("move.applied", nil, player.UserId)
            end
        end
        if data.traceShift then
            data.traceShift = nil
            InputTrace.mark("shift.applied", data.gravityOrientation or data.gravityFrame, player.UserId)
        end
        if launched then
            data.jumpUntil = nil
            InputTrace.mark("jump.applied", data.gravityOrientation, player.UserId)
        end
        data.gravitySupport = support
        data.gravityAnimation:update(now, root.AssemblyLinearVelocity, controller.up, support ~= nil, launched)
        if not couldShift and controller:canShift() then sendPuzzleState(player) end
    end
end)

RunService.PreSimulation:Connect(function()
    local now=os.clock()
    duo:step(now)
    cameraRelay:step(now)
    for owner, invite in pending do
        if operations.flagged[owner.UserId] or operations.flagged[invite.driver.UserId] then
            resolveInvite(owner, invite, "Guide is unavailable.", "Guide is unavailable.")
        end
    end
    for player,data in playerStates do
        if data.joinStaging then continue end
        local s=data.continuous
        local stage=stages[data.stage]
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not s or not stage or not root then continue end
        if Continuous.step(data,stage,root,now) then setCharacterGroup(player);sendPuzzleState(player) end
        if s.released then MovementGuard.reset(data,root);s.released=nil end
        if now-(s.lastState or -100)>0.1 then s.lastState=now;sendSphereState(player) end
    end
end)

if InputTrace.enabled then
    RunService.PostSimulation:Connect(function()
        for player, data in playerStates do
            if data.traceMotion then
                local root = data.gravityController and data.gravityController.root
                data.traceMotion = InputTrace.sample(data.traceMotion, root, "move.physics", nil, player.UserId)
            end
        end
    end)
end

RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if now >= nextMotionCheck then
        nextMotionCheck = now + 0.14
        for player, data in playerStates do
            if data.joinStaging then continue end
            local alive, humanoid, root = isAlive(player)
            if alive then
                operations:tick(player, data, humanoid)
                local stage = stages[data.stage]
                if data.stage == 0 and stage and stage.room:FindFirstChild("ContinueTrigger")
                    and not duo:busy(player) and not data.isDriver and not controlledBy[player] and not controlling[player]
                    and not cameraRelay.watching[player] and not data.skipPending
                    and data.continuous and not data.continuous.hold
                    and PuzzleRules.near(stage.room.ContinueTrigger,root.Position,Vector3.zero)
                    and os.clock()-(data.lastSelect or -100)>.5 and verifyMovement(player,data,stage,root) then
                    local target=Progress.resolve(data.progress,levels)
                    if target and accessibleLevel(data,target) then
                        data.lastSelect=os.clock()
                        leaveStudioTarget(player,data)
                        enterLevel(player,target,true)
                        continue
                    end
                end
                if data.continuous and not data.isDriver and stage then
                    if verifyMovement(player,data,stage,root) and not stage.development
                        and PuzzleRules.near(stage.room.GoalPad,root.Position,Vector3.new(3,7,3)) then completeLevel(player,data.stage) end
                elseif not data.isDriver and stage and verifyMovement(player, data, stage, root) and stage.gravity then
                    if not data.gravityTraversed and (not stage.gravity.bridgeLanding or data.gravityBridgeCrossed) then
                        local route = stage.gravity.route
                        if route then
                            local index = (data.gravityRouteStep or 0) + 1
                            local checkpoint = route[index]
                            if data.gravitySupport == stage.room[checkpoint.surface]
                                and GravityShift.up(data.gravityFrame) == checkpoint.up
                                and PuzzleRules.near(stage.room[checkpoint.zone], root.Position, Vector3.zero) then
                                data.gravityRouteStep = index
                                data.gravityTraversed = index == #route
                            end
                        elseif data.gravityOrientation == stage.gravity.traverse
                            and data.gravitySupport == stage.room[stage.gravity.traverseSurface]
                            and PuzzleRules.near(stage.room.Traverse, root.Position, Vector3.zero) then
                            data.gravityTraversed = true
                        end
                    end
                    if data.gravityTraversed
                        and PuzzleRules.near(stage.room.GoalPad, root.Position, Vector3.new(3, 7, 3)) then
                        completeLevel(player, data.stage)
                    end
                end
            end
        end
    end
    for owner, session in pairs(sessions) do
        local driver = session.driver
        local ownerData = playerStates[owner]
        local driverData = playerStates[driver]
        local alive, humanoid, root = isAlive(owner)
        if not alive or not ownerData or not driverData or ownerData.stage ~= driverData.stage
            or now >= session.expires or driver.Parent ~= Players or owner.Parent ~= Players then
            stopControl(owner, "Control Sync ended or timed out.")
        elseif not ownerData.gravityController then
            local x, z = 0, 0
            if now - session.lastInput <= 0.25 then
                x, z = session.x, session.z
            end
            local theta = Camera.angle(levelsById[ownerData.stage], ownerData.view)
            local forward = Vector3.new(-math.cos(theta), 0, -math.sin(theta))
            local right = forward:Cross(Vector3.yAxis)
            local direction = forward * z + right * x
            if ownerData.continuous then
                direction=ownerData.continuous.hold and Vector3.zero
                    or ContinuousCamera.direction(ownerData.continuous.protocol.frame,levelsById[ownerData.stage],Vector2.new(x,z),Vector3.yAxis)
            end
            if direction.Magnitude > 1 then direction = direction.Unit end
            humanoid:Move(direction, false)
            if session.traceMove then
                session.traceMove = nil
                InputTrace.mark("move.applied", nil, owner.UserId)
            end
            if now <= (ownerData.jumpUntil or -1)
                and humanoid.FloorMaterial ~= Enum.Material.Air then
                ownerData.jumpUntil = nil
                humanoid.Jump = true
                InputTrace.mark("jump.applied", "normal", owner.UserId)
            elseif ownerData.jumpUntil and now > ownerData.jumpUntil then
                ownerData.jumpUntil = nil
                InputTrace.mark("jump.expired", "normal", owner.UserId)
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
local function handleAction(player, action, direction, ...)
    local requester = playerStates[player]
    if not requester or type(action) ~= "string" or #action > 16 or select("#", ...) ~= 0 then return end
    if requester.joinStaging and action~="Sync" then return end
    if action=="TutorialMode" then
        if direction~=false and (type(direction)~="number" or direction~=requester.stage or direction<1 or direction>4) then return end
        local active=direction~=false
        if active and not requester.tutorialMode then
            clearConnections(player)
        end
        requester.tutorialMode=active and direction or nil
        player:SetAttribute("ParallaxTutorialActive",active)
        return
    end
    if TutorialGate.blocks(requester) and action~="Sphere" and action~="GravityMove" and action~="MoveJump"
        and action~="StopMotion" and action~="Sync" and action~="TutorialDone" then return end
    if cameraRelay.watching[player] and action ~= "Sync" then return end
    if action == "TutorialDone" then
        -- Presentation status only. No attempt, currency, reward or completion mutations.
        if direction ~= requester.stage or direction < 1 or direction > 4
            or controlling[player] or controlledBy[player] or requester.progress.tutorials[direction] then return end
        requester.progress.tutorials[direction] = true
        if requester.canSave then
            local entry = pendingProgress[requester] or { player = player, revision = 0 }
            entry.revision += 1
            pendingProgress[requester] = entry
            if studioPersistence then studioPersistence:queue(player,requester) end
        end
        sendState(player, true)
        return
    end
    if action=="Sphere" then
        if controlledBy[player] then return end
        local owner=controlling[player] or player
        if objects:active(owner) then return end
        local data=playerStates[owner]
        local stage=data and stages[data.stage]
        local alive,_,root=isAlive(owner)
        if not alive or not stage or not data.continuous or data.isDriver or root.Anchored then return end
        if not verifyMovement(owner,data,stage,root) then return end
        if type(direction)~="table" or direction.epoch~=data.continuous.protocol.epoch then return end
        local ok,reason=Continuous.message(data,root,direction,os.clock())
        if not ok then
            data.continuous.rejected=true
            if direction.action=="Begin" then Continuous.feedback(data,reason or "Unavailable") end
        end
        sendSphereState(owner)
        return
    end
    if action == "Sync" then
        if direction ~= nil then return end
        if requester and os.clock() - (requester.lastSync or -100) >= 0.3 then
            requester.lastSync = os.clock()
            sendState(player, true)
        end
        return
    end
    if action == "GravityMove" then
        if InputTrace.enabled then InputTrace.mark("move.received", nil, player.UserId) end
        if not requester.gravityController or controlledBy[player] or requester.isDriver
            or typeof(direction) ~= "Vector3" then return end
        local x, z = direction.X, direction.Z
        if x ~= x or z ~= z or math.abs(x) > 1.01 or math.abs(z) > 1.01
            or direction.Y ~= 0 then return end
        local now = os.clock()
        local input = requester.gravityInput
        if input and now - input.lastInput < 0.035 then
            InputTrace.mark("move.rejected", "rate", player.UserId)
            return
        end
        if not input then
            input = { x = 0, z = 0 }
            requester.gravityInput = input
        end
        if x ~= input.x or z ~= input.z then
            input.traceMove = InputTrace.enabled
            InputTrace.mark("move.accepted", nil, player.UserId)
        end
        input.x, input.z, input.lastInput = x, z, now
        return
    end
    if action == "StopMotion" then
        if direction ~= nil or controlledBy[player] then return end
        local owner = controlling[player] or player
        local data = playerStates[owner]
        local session = sessions[owner]
        if not data or (owner ~= player and (not session or session.driver ~= player)) then return end
        local input = session or data.gravityInput
        if input then input.x, input.z = 0, 0 end
        data.jumpUntil = nil
        return
    end
    if action == "MoveJump" then
        if direction ~= nil or controlledBy[player] then return end
        local owner = controlling[player] or player
        local data = playerStates[owner]
        local session = sessions[owner]
        if not data or data.skipPending or data.isDriver
            or (owner ~= player and (not session or session.driver ~= player))
            or (owner == player and not data.gravityController) then
            InputTrace.mark("jump.rejected", "context", owner.UserId)
            return
        end
        local alive, _, root = isAlive(owner)
        if not alive or root.Anchored then return end
        if seating:busy(owner) then seating:stand(owner,true);return end
        if data.continuous and data.continuous.hold then return end
        local now = os.clock()
        if now - (data.lastJumpRequest or -100) < MIN_JUMP_INTERVAL then
            InputTrace.mark("jump.rejected", "rate", owner.UserId)
            return
        end
        data.lastJumpRequest = now
        data.jumpUntil = now + JUMP_BUFFER_SECONDS
        InputTrace.mark("jump.accepted", nil, owner.UserId)
        return
    end
    if action == "GravityShift" then
        if controlledBy[player] then
            InputTrace.mark("shift.rejected", "input or role", player.UserId)
            return
        end
        local chosen = controlling[player] or player
        local data = playerStates[chosen]
        local stage = data and stages[data.stage]
        local alive, _, root = isAlive(chosen)
        if not alive or root.Anchored or not stage or not stage.gravity or not data.gravityController
            or data.gravityController.root ~= root or (data.continuous and data.continuous.physics)
            or data.finished or data.skipPending then
            InputTrace.mark("shift.rejected", "context", chosen.UserId)
            return
        end
        local config = stage.gravity
        local axis, quarter = config.plane, direction
        if config.navigator then
            if type(direction) ~= "table" or direction.ticket ~= data.gravityTicket
                or direction.frame ~= data.gravityFrame then
                InputTrace.mark("shift.rejected", "attempt or frame", chosen.UserId)
                return
            end
            axis, quarter = direction.axis, direction.quarter
        end
        local nextFrame, destination = GravityShift.nextFrame(config, data.gravityOrientation, data.gravityFrame, axis, quarter)
        if not nextFrame then
            InputTrace.mark("shift.rejected", "transition", chosen.UserId)
            return
        end
        local now = os.clock()
        if now - (data.gravityShiftAt or -100) < (stage.gravity.cooldown or 0.3) then
            InputTrace.mark("shift.rejected", "cooldown", chosen.UserId)
            return
        end
        data.gravityShiftAt = now
        if not verifyMovement(chosen, data, stage, root) then
            InputTrace.mark("shift.rejected", "movement", chosen.UserId)
            return
        end
        local nextPose = GravityShift.frame(nextFrame)
        local changingDown = nextPose.UpVector ~= GravityShift.up(data.gravityFrame)
        if not data.gravityController:shift(nextPose.UpVector, not changingDown and nextPose.LookVector or nil) then
            InputTrace.mark("shift.rejected", "air limit", chosen.UserId)
            notify(player, "Land before shifting again.")
            return
        end
        if changingDown then data.gravitySupport = nil end
        data.gravityOrientation, data.gravityFrame = destination, nextFrame
        renewGravityTicket(data)
        data.traceShift = InputTrace.enabled
        InputTrace.mark("shift.accepted", destination or nextFrame, chosen.UserId)
        root:SetAttribute("ParallaxCameraGravity", destination)
        root:SetAttribute("ParallaxCameraFrame", nextFrame)
        sendPuzzleState(chosen)
        return
    end
    if action == "ReturnToStart" then
        if direction ~= nil or requester.skipPending
            or os.clock() - (requester.lastSelect or -100) < 0.5 then return end
        local alive, _, root = isAlive(player)
        if not alive or (root.Anchored and not controlling[player]) then return end
        requester.lastSelect = os.clock()
        enterLevel(player, requester.stage, true, true)
        return
    end
    if action == "ReturnToLobby" then
        if direction ~= nil or requester.skipPending or controlledBy[player] or controlling[player]
            or cameraRelay.watching[player] or os.clock()-(requester.lastSelect or -100)<.5 then return end
        local alive, _, root = isAlive(player)
        if not alive or root.Anchored then return end
        requester.lastSelect=os.clock()
        leaveStudioTarget(player,requester)
        enterWaiting(player)
        return
    end
    if action == "SelectLevel" then
        if requester.skipPending or os.clock() - (requester.lastSelect or -100) < 0.5 then return end
        requester.lastSelect = os.clock()
        local id = direction
        if type(id) ~= "number" or id ~= id or id == 0 or not levelsById[id] then
            notify(player, "That level is unavailable.")
            return
        end
        if not accessibleLevel(requester, id) then
            notify(player, "Complete the preceding levels to unlock this chamber.")
            return
        end
        local alive, _, root = isAlive(player)
        if not alive or (root.Anchored and not controlling[player]) then
            notify(player, "Wait until your character is ready before changing levels.")
            return
        end
        local wasTarget=leaveStudioTarget(player,requester)
        enterLevel(player, id, true, wasTarget)
        return
    end
    if action == "PuzzleInteract" then
        if direction ~= nil or controlledBy[player] then return end
        local chosen = controlling[player] or player
        if chosen ~= player and (not sessions[chosen] or sessions[chosen].driver ~= player) then return end
        local data = playerStates[chosen]
        local stage = data and stages[data.stage]
        local puzzle = stage and stage.puzzle
        local alive, _, root = isAlive(chosen)
        local now = os.clock()
        if not alive or root.Anchored or not puzzle or not puzzle.dial or data.finished or data.skipPending
            or not puzzle.dial:IsDescendantOf(stage.room) or data.dialMoving
            or (root.Position - puzzle.dial.Position).Magnitude > puzzle.interactionDistance
            or now - (data.lastDial or -100) < puzzle.turnDuration then return end
        data.lastDial = now
        if not verifyMovement(chosen, data, stage, root) then return end
        data.dialTurned = not data.dialTurned
        data.dialMoving = true
        if not data.dialTurned then data.routeCrossed = nil end
        if updatePuzzleRoute(data, root) then setCharacterGroup(chosen) end
        sendPuzzleState(chosen)
        task.delay(puzzle.turnDuration, function()
            if playerStates[chosen] ~= data or stages[data.stage] ~= stage or data.lastDial ~= now then return end
            data.dialMoving = nil
            local currentAlive, _, currentRoot = isAlive(chosen)
            if currentAlive and currentRoot == root and updatePuzzleRoute(data, root) then
                setCharacterGroup(chosen)
                sendPuzzleState(chosen)
            end
        end)
        return
    end
    if action ~= "Rotate" or controlledBy[player] then return end
    local chosen = controlling[player] or player
    local data = playerStates[chosen]
    if not data then return end
    if data.continuous then return end
    local nextView
    if direction == -1 or direction == 1 then
        nextView = (data.view + direction) % 4
    elseif type(direction) == "table" and direction.from == data.view and direction.stage == data.stage
        and direction.revision == data.cameraReset
        and (direction.view == 0 or direction.view == 1 or direction.view == 2 or direction.view == 3) then
        nextView = direction.view
    end
    if nextView == nil or nextView == data.view then return end
    local now = os.clock()
    if now - (data.lastRotate or 0) < 0.18 then return end
    local alive, _, root = isAlive(chosen)
    local stage = stages[data.stage]
    local focus = stage and stage.room:FindFirstChild("CameraFocus")
    if not alive or not focus or (root.Position - focus.Position).Magnitude > 160 then return end
    if not verifyMovement(chosen, data, stage, root) then return end
    data.lastRotate = now
    setPlayerView(chosen, nextView, true)
    if chosen ~= player then
        -- Player is the authorized driver. No other player is notified.
        setPlayerView(player, nextView, true)
    end
    sendPuzzleState(chosen)
end

local duoRemote=Instance.new("RemoteEvent");duoRemote.Name="Duo";duoRemote.Parent=remoteFolder
local function duoSection(s)
    local d=playerStates[s.pathfinder];local stage=stages[-1]
    local index=math.min(10,s.run.checkpoint+1)
    d.duoSection=index;d.duoProfile=DuoCourse.profile(index);d.duoFocus=DuoCourse.focus(index)
    d.duoRoutes=stage.definitions[index].routes
    d.continuous.active={};d.continuous.mask=0;d.cameraReset=(d.cameraReset or 0)+1
    if s.focusPart then s.focusPart.Position=d.duoFocus end
    setCharacterGroup(s.pathfinder)
end
local function duoFocus(s)
    local root=s.pathfinder.Character.HumanoidRootPart
    if s.streamRoot~=root then
        if s.streamRoot and s.streamRoot.Parent then pcall(function()s.pilot:RemoveReplicationFocus(s.streamRoot)end) end
        s.streamRoot=root;s.pilot:AddReplicationFocus(root)
    end
    if not s.focusPart then
        local p=Instance.new("Part");p.Name="DuoStreamingFocus";p.Size=Vector3.one*.1;p.Anchored=true;p.Transparency=1;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Parent=workspace
        s.focusPart=p;s.pilot:AddReplicationFocus(p);s.pathfinder:AddReplicationFocus(p)
    end
    s.focusPart.Position=playerStates[s.pathfinder].duoFocus or DuoCourse.focus(1)
end
local function resetDuoRun(s)
    local d=playerStates[s.pathfinder];local stage=stages[-1]
    s.run=DuoRun.new(stage.room,stage.definitions);s.run.guid=s.id;s.recoverAt=nil;s.competition=nil
    d.duoSpawn=stage.room.StartPad;d.duoFrozen=true;d.finished=false
    teleportToStart(s.pathfinder,true);duoSection(s);duoFocus(s)
end
duo=require(script.Parent.ParallaxDuoService).new({
    state=function(p)return playerStates[p]end,send=sendState,dispatch=handleAction,
    eligible=function(p)
        local d=playerStates[p];local alive,_,root=isAlive(p)
        if not d or d.stage~=0 or not alive or root.Anchored or d.joinStaging or d.advance or d.tutorialMode
            or d.opsBusy or d.adminPanel or d.skipPending or d.skipIntent or d.isDriver or controlledBy[p] or controlling[p]
            or cameraRelay.watching[p] or seating:busy(p) or objects:active(p)
            or not d.continuous or (d.duoCapture and not duo.reservations[p]) or operations.flagged[p.UserId] then return false end
        return true
    end,
    canQueue=function(p,pod)return DuoCapture.canEnter(playerStates[p],pod)end,
    ready=function(p)local d=playerStates[p];return d and d.duoCapture and d.duoCapture:ready()end,
    queue=function(p,pod)
        local d=playerStates[p]
        for owner,invite in pending do if owner==p or invite.driver==p then resolveInvite(owner,invite,"Duo entry ended this Guide request.")end end
        d.duoQueued=true;d.gravityInput=nil;d.jumpUntil=nil
        Continuous.reticket(d)
        DuoCapture.new(d,pod,function()if playerStates[p]==d and d.stage==0 and isAlive(p)then teleportToStart(p,true)end end)
        MovementGuard.reset(d,p.Character.HumanoidRootPart);sendState(p)
    end,
    contain=function(p,pod)
        local d=playerStates[p];local root=p.Character.HumanoidRootPart;local capture=d.duoCapture
        d.gravityInput=nil;d.jumpUntil=nil
        return capture and not capture.destroyed and capture.phase~="Exiting" and (root.Position-pod.Position).Magnitude<13
    end,
    dequeue=function(p,starting)
        local d=playerStates[p];if not d then return end
        d.duoQueued=nil;d.gravityInput=nil;d.jumpUntil=nil
        if d.duoCapture then
            if starting or not isAlive(p) then d.duoCapture:destroy()else d.duoCapture:exit()end
        end
        sendState(p)
    end,
    start=function(s)
        local a,b=s.pilot,s.pathfinder;local pd,fd=playerStates[a],playerStates[b]
        pd.duoPrototype,fd.duoPrototype=true,true
        cameraRelay:clear(a);cameraRelay:clear(b)
        local previous=fd.stage;local stage=loadRoom(-1);stage.players+=1;fd.stage=-1;fd.levelStat.Value=0
        resetPuzzle(fd);resetDuoRun(s);if previous then releaseRoom(previous)end
        removeGravity(pd);pd.isDriver=true;pd.gravityInput=nil;pd.jumpUntil=nil
        local root=a.Character.HumanoidRootPart;s.root,s.wasAnchored=root,root.Anchored;s.parts={};s.effects={}
        for _,part in a.Character:GetDescendants()do
            if part:IsA("BasePart")then s.parts[part]={part.Transparency,part.CanCollide,part.CanTouch,part.CanQuery};part.Transparency=1;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
            elseif part:IsA("ParticleEmitter")or part:IsA("Trail")or part:IsA("Beam")or part:IsA("Light")or part:IsA("Sparkles")or part:IsA("Fire")or part:IsA("Smoke")then s.effects[part]=part.Enabled;part.Enabled=false end
        end
        root.AssemblyLinearVelocity=Vector3.zero;root.Anchored=true
        a:SetAttribute("ParallaxAttemptStartedAt",nil);b:SetAttribute("ParallaxAttemptStartedAt",nil)
    end,
    section=duoSection,replay=resetDuoRun,
    play=function(s)local d=playerStates[s.pathfinder];d.duoFrozen=s.phase=="Complete";d.gravityInput=nil;d.jumpUntil=nil;s.recoverAt=nil end,
    fail=function(s)
        local h=s.pathfinder.Character and s.pathfinder.Character:FindFirstChildOfClass("Humanoid")
        if h and h.Health>0 then h.Health=0 end
    end,
    complete=function(s)
        local d=playerStates[s.pathfinder];d.duoFrozen=true
        local pd=playerStates[s.pilot]
        local valid=s.phase=="Complete"and not s.ending and s.run.guid==s.id and s.run:verified()
            and duo.members[s.pilot]==s and duo.members[s.pathfinder]==s
            and s.pilot.Parent==Players and s.pathfinder.Parent==Players
            and s.characters[s.pilot]==s.pilot.Character and s.characters[s.pathfinder]==s.pathfinder.Character
            and pd and pd.isDriver and d.stage==-1 and d.continuous.protocol.epoch==s.epoch
            and not s.run.rankInvalid and (d.allowedSpeed or 16)<=16 and (d.allowedJump or 1)<=1
            and not d.equippedCoil and not operations.flagged[s.pilot.UserId]and not operations.flagged[s.pathfinder.UserId]
        local id=s.id
        competition:complete(s,valid,function()
            if s.id==id and duo.members[s.pilot]==s and not s.ending then duo:publish(s)end
        end)
    end,
    recover=function(s)
        local d=playerStates[s.pathfinder];local stage=stages[-1]
        s.run:resetSection();d.duoSpawn=stage.room:FindFirstChild("Recovery"..s.run.checkpoint)or stage.room.StartPad;d.duoFrozen=true
        teleportToStart(s.pathfinder,true);duoSection(s);duoFocus(s)
    end,
    validate=function(s,d,root)
        if (d.allowedSpeed or 16)>16 or (d.allowedJump or 1)>1 or d.equippedCoil then s.run.rankInvalid=true end
        return verifyMovement(s.pathfinder,d,stages[-1],root)
    end,
    pause=function(s)
        local d=playerStates[s.pathfinder];if d then d.gravityInput=nil;d.jumpUntil=nil;Continuous.release(d,os.clock());sendPuzzleState(s.pathfinder)end
    end,
    finish=function(s)
        if s.streamRoot and s.streamRoot.Parent then pcall(function()s.pilot:RemoveReplicationFocus(s.streamRoot)end)end
        if s.focusPart then for _,p in {s.pilot,s.pathfinder}do pcall(function()p:RemoveReplicationFocus(s.focusPart)end)end;s.focusPart:Destroy()end
        for _,p in {s.pilot,s.pathfinder}do local d=playerStates[p];if d then d.gravityInput=nil;d.jumpUntil=nil;Continuous.reticket(d)end end
        for part,props in s.parts or {}do if part.Parent then part.Transparency,part.CanCollide,part.CanTouch,part.CanQuery=table.unpack(props)end end
        for effect,enabled in s.effects or {}do if effect.Parent then effect.Enabled=enabled end end
        if s.root and s.root.Parent then s.root.Anchored=s.wasAnchored end
        for _,p in {s.pilot,s.pathfinder}do local d=playerStates[p];if d then
            d.isDriver=false;d.duoPrototype=nil;d.performanceAttempt=nil;d.duoSpawn=nil;d.duoFrozen=nil;d.duoProfile=nil;d.duoRoutes=nil;d.duoFocus=nil;d.duoSection=nil
            if p.Parent==Players then enterWaiting(p);sendState(p,true)end
        end end
    end,
},duoRemote,cameraRemote)
actionRemote.OnServerEvent:Connect(function(player,action,direction,...)
    if duo.members[player] then
        if action=="Sync" then handleAction(player,action,direction,...)
        elseif action=="ReturnToStart" or action=="ReturnToLobby" or action=="SelectLevel" then duo:finish(player,"Duo ended. Choose your Solo path from Nexus.") end
        return
    end
    if duo.reservations[player] and action~="Sync" and action~="StopMotion" then return end
    handleAction(player,action,direction,...)
end)

operations = LiveOperations.new({
    state = function(player) return playerStates[player] end,
    store = progressStore, levels = levels, successor = nextLevel, byId = levelsById,
    fixture = useMemoryStore,
    testOwner = studioFixture and ServerStorage:GetAttribute("ParallaxTestOwner"),
    saveDelta = function(delta) activeSaves += delta end,
    eligible = function(player)
        return not duo:busy(player) and not joinGate:blocked(player) and not cameraRelay.watching[player] and not controlling[player] and not controlledBy[player] and isAlive(player)
    end,
    canUseCoils = function(player)
        return not duo:busy(player) and not joinGate:blocked(player) and not cameraRelay.watching[player] and not controlling[player] and isAlive(player)
    end,
    enter = function(player, id) if not joinGate:blocked(player) then enterLevel(player, id, true) end end,
}, operationsRemote)
local recordsRemote=Instance.new("RemoteEvent");recordsRemote.Name="DuoRecords";recordsRemote.Parent=remoteFolder
competition=require(script.Parent.ParallaxDuoCompetitionService).new({state=function(p)return playerStates[p]end,
    send=function(p)if p.Parent==Players then operations:send(p)end end},recordsRemote)

local adminRemote=Instance.new("RemoteFunction");adminRemote.Name="AdminControl";adminRemote.Parent=remoteFolder
local admin=require(script.Parent.ParallaxAdminService).new({
    state=function(p)return playerStates[p]end,operations=operations,duo=duo,competition=competition,
    levels=levels,byId=levelsById,
    ephemeral=function()return isStudio and ServerStorage:GetAttribute("ParallaxStudioProfile")=="Ephemeral" and not studioPersistence end,
    send=function(p)sendState(p,true)end,
    pause=function(p)
        local d=playerStates[p]
        if d then d.gravityInput=nil;d.jumpUntil=nil;Continuous.release(d,os.clock())end
        local s=duo.members[p];if s then duo.context.pause(s)end
    end,
    markTest=function(p,d)
        assert(isStudio and not studioPersistence,"Ephemeral tests only")
        d.adminTesting=true;d.performanceAttempt=nil;d.gleamPending={}
        p:SetAttribute("ParallaxAdminTesting",true)
        local s=duo.members[p];if s and s.run then s.run.rankInvalid=true end
    end,
    testLevel=function(p,id)
        local binding=ServerStorage:FindFirstChild("ParallaxStudioCommand")
        if not binding then return false,"Studio navigation unavailable."end
        return binding:Invoke(p,"level",tostring(id))
    end,
},adminRemote)

-- Studio commands have no RemoteEvent and are never registered on live servers.
if isStudio then
    local commandBusy={}
    local function command(player,verb,argument)
        if not RunService:IsStudio() or typeof(player)~="Instance" or not player:IsA("Player")
            or player.Parent~=Players or type(verb)~="string" then return false,"Studio player required" end
        local data=playerStates[player]
        if not data or commandBusy[player] or data.opsBusy or data.skipPending or data.isDriver
            or controlledBy[player] or controlling[player] or cameraRelay.watching[player] then
            return false,"Finish the current operation or Guide/Watch session first"
        end
        commandBusy[player]=true
        local ok,message=pcall(function()
            if verb=="spheres" or verb=="sphere" then
                local mode=ServerStorage:GetAttribute("ParallaxStudioProfile")
                assert(mode=="Manual" or mode=="Ephemeral","Cosmetic testing requires Manual or Ephemeral Studio profile")
                if verb=="spheres" then
                    local value=tostring(argument):lower():match("^%s*(.-)%s*$")
                    assert(value=="on" or value=="off","Use /pp spheres on or off")
                    if value=="on" then
                        if not data.studioSpheres then data.studioSphere=data.wallet.equippedSphere end
                        data.studioSpheres=true
                    else data.studioSpheres=nil;data.studioSphere=nil end
                    operations:send(player)
                    return value=="on" and "Studio sphere testing enabled (session only)." or "Legitimate sphere ownership restored."
                end
                assert(operations:cosmeticTesting(data),"Enable /pp spheres on first")
                local query=tostring(argument):lower():gsub("%s+"," "):match("^%s*(.-)%s*$")
                local found
                for _,item in require(ReplicatedStorage.ParallaxSphereCatalogue).items do
                    if item.name:lower()==query or item.key:lower()==query then found=item.key;break end
                end
                assert(found,"Unknown sphere name")
                local equipped,message=operations:cosmeticEquip(data,found)
                assert(equipped,message);operations:send(player);return message
            elseif verb=="level" then
                local id=tonumber(argument)
                assert(id and id%1==0 and id>0 and levelsById[id],"Choose a registered level ID")
                if not data.studioTarget then
                    data.studioResumeStage=data.stage
                    data.studioNormalProgress=data.progress
                    data.progress={highest=data.progress.highest,completed=table.clone(data.progress.completed),
                        skipped=table.clone(data.progress.skipped),tutorials=table.clone(data.progress.tutorials)}
                end
                data.studioTarget=true
                player:SetAttribute("ParallaxStudioTarget",true)
                operations:cancelSkip(data)
                enterLevel(player,id,true,true)
                return "Targeted Level "..id.." loaded. Clears grant no progression or rewards. /pp resume returns."
            elseif verb=="resume" then
                local id=data.studioResumeStage or data.stage
                leaveStudioTarget(player,data)
                if id==0 then enterWaiting(player) else enterLevel(player,id,true,true) end
                return "Normal Studio progression resumed."
            elseif verb=="save" then
                assert(studioPersistence,"Ephemeral test: nothing is written to development storage")
                studioPersistence:flush(player,data)
                return "Development progress saved."
            elseif verb=="reset" then
                if studioPersistence then studioPersistence:reset(player) end
                pendingProgress[data]=nil
                data.progress=Progress.read(nil)
                data.gleamPending={}
                data.wallet=RewardRules.read(nil)
                data.studioTarget,data.studioResumeStage,data.studioNormalProgress=nil,nil,nil
                player:SetAttribute("ParallaxStudioTarget",nil)
                studioRecords["user_"..player.UserId]=Progress.merge(nil,data.progress,levels)
                operations:cancelSkip(data)
                enterLevel(player,levelIds[1] or 0,true,true)
                operations:send(player)
                return studioPersistence and "Development progress reset. Production records untouched."
                    or "Ephemeral progress reset. Development and production records untouched."
            elseif verb=="status" then
                return (studioPersistence and "Manual development persistence" or "Ephemeral memory")
                    .."; active "..data.stage..(data.studioTarget and "; targeted test (no rewards)" or "; normal progression")
                    .."; "..(player:GetAttribute("ParallaxStudioProgressStatus") or "memory only")
            end
            return "Studio commands: /pp spheres on|off, /pp sphere <name>, /pp level <id>, /pp resume, /pp save, /pp reset, /pp status"
        end)
        commandBusy[player]=nil
        notify(player,tostring(message))
        player:SetAttribute("ParallaxStudioCommandResult",tostring(message))
        return ok,message
    end
    local binding=Instance.new("BindableFunction")
    binding.Name,binding.Parent="ParallaxStudioCommand",ServerStorage
    binding.OnInvoke=command
    local chat=Instance.new("TextChatCommand")
    chat.Name,chat.PrimaryAlias="ParallaxStudioCommand","/pp"
    chat.Triggered:Connect(function(source,text)
        local player=source and Players:GetPlayerByUserId(source.UserId)
        local verb,argument=text:match("^%S+%s+(%S+)%s*(.-)%s*$")
        command(player,verb or "help",argument)
    end)
    chat.Parent=game:GetService("TextChatService")
end

local function onPlayerAdded(player)
    welcomeBadge:join(player)
    local progress, canSave, profile, studioActive = loadProgress(player)
    if player.Parent ~= Players or playerStates[player] then return end
    -- Normal connections arrive in the shared Nexus. Explicit ephemeral level
    -- fixtures retain their targeted start; saved unlocks and Manual data survive.
    local resolved = Progress.resolve(progress, levels) or levelIds[1] or 0
    local stage = (studioFixture and levelsById[studioFixture]) and resolved or 0
    if resolved ~= 0 then progress.highest = math.max(progress.highest, resolved) end
    local room = loadRoom(stage)
    room.players += 1
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    local levelStat = Instance.new("IntValue")
    levelStat.Name = "Level"
    levelStat.Value = stage
    levelStat.Parent = stats
    local gleamsStat=Instance.new("IntValue")
    gleamsStat.Name,gleamsStat.Parent="IQ",stats
    stats.Parent = player
    playerStates[player] = {
        stage = stage, levelStat = levelStat, view = 0, progress = progress, canSave = canSave, lastRotate = 0,
        seamCrossed = false, lastTransfer = -100, finished = false,
    }
    joinGate:attach(player,playerStates[player],function()
        teleportToStart(player,true)
    end)
    operations:join(player, playerStates[player], profile)
    task.spawn(function()competition:load(player)end)
    operations:metric(player, "LevelEntered", stage)
    player.CharacterAdded:Connect(function(character)
        local duoRecovery=duo:characterAdded(player,character)
        if not duoRecovery then clearConnections(player) end
        local state = playerStates[player]
        if state then
            state.levelStat.Value = state.stage==-1 and 0 or state.stage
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
        if duoRecovery then task.defer(function()duo:resume(player)end) else task.defer(teleportToStart, player) end
        local recovering = false
        local function onDeath()
            if recovering or player.Character ~= character then return end
            recovering = true
            player:SetAttribute("ParallaxAttemptStartedAt",nil)
            local duoRecovery=duo:recover(player)
            if not duoRecovery then clearConnections(player) end
            local data = playerStates[player]
            if data then data.performanceAttempt=nil;removeGravity(data) end
            task.delay(1.8, function()
                if player.Parent == Players and player.Character == character then
                    if duoRecovery then player:LoadCharacterAsync()else player:LoadCharacter()end
                end
            end)
        end
        humanoid.Died:Connect(onDeath)
        -- Disabling the Humanoid state machine also disables its automatic Dead transition.
        humanoid.HealthChanged:Connect(function(health)
            local data = playerStates[player]
            if health <= 0 and data and data.gravityController then onDeath() end
        end)
    end)
    player:LoadCharacter()
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
    clearConnections(player)
    local data = playerStates[player]
    if data then removeGravity(data) end
    if data and not data.finished and not data.progress.completed[data.stage] then
        operations:metric(player, "LevelAbandoned", data.stage)
    end
    playerStates[player] = nil
    if data then releaseRoom(data.stage) end
    lastInvitation[player] = nil
    lastPing[player] = nil
    if data then flushProgress(data) end
    if studioPersistence and data then
        local ok,issue=pcall(studioPersistence.flush,studioPersistence,player,data)
        if not ok then warn("[PARALLAX STUDIO] Departure save:",issue) end
    end
end)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, player) end

game:BindToClose(function()
    local deadline = os.clock() + 25
    local studioSaves=0
    if studioPersistence then
        for player,data in playerStates do
            studioSaves+=1
            task.spawn(function()
                local ok,issue=pcall(studioPersistence.flush,studioPersistence,player,data)
                if not ok then warn("[PARALLAX STUDIO] Shutdown save:",issue) end
                studioSaves-=1
            end)
        end
    end
    repeat
        for data in pendingProgress do task.spawn(flushProgress, data) end
        if not next(pendingProgress) and activeSaves == 0 and studioSaves==0 then break end
        task.wait(1)
    until os.clock() >= deadline
    if next(pendingProgress) then warn("[PARALLAX] Shutdown with unsaved progress writes remaining") end
    if studioSaves>0 then warn("[PARALLAX STUDIO] Development shutdown writes exceeded the deadline") end
end)
