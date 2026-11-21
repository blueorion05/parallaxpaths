-- PARALLAX PATHS v0.4.1 | Independent POV with consent-only Control Sync cameras.
-- Replace the v0.2 ServerMain.server.luau through Rojo. Do not run the v0.1 installer again.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")

Players.CharacterAutoLoads = false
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
local MAX_STAGE = 4
local CAMERA_RADIUS = 82
local CAMERA_HEIGHT = 68
local SEAM_TOLERANCE_DEGREES = 0.8
local INVITE_LIFETIME = 20
local MAX_CONTROL_SECONDS = 90
local INVITE_COOLDOWN = 8
local PING_COOLDOWN = 4

-- Players share the physical room so friends remain visible, but each has an
-- independent view and collides only with bridges required by that view.
-- A Control Sync explicitly links exactly one owner with their consenting driver.
local stages = {} -- stages[number] = { room = Model }
local playerStates = {} -- player -> {stage, view, ...}
local pending = {} -- avatar owner -> { driver = Player, expires = time }
local controlledBy = {} -- avatar owner -> driver
local controlling = {} -- driver -> avatar owner
local sessions = {} -- avatar owner -> session data
local lastInvitation = {} -- owner -> last invitation request timestamp
local lastPing = {} -- player -> last teammate ping timestamp
-- Four character groups and four bridge groups keep Roblox's server physics
-- authoritative even when two people stand on different invisible bridges.
-- Only nine groups are needed including Default (Roblox has a finite group cap).
local CHARACTER_GROUPS = {}
local BRIDGE_GROUPS = {}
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
end

local function setCharacterGroup(player)
    local data = playerStates[player]
    local character = player.Character
    if not data or not character then return end
    local group = CHARACTER_GROUPS[data.view + 1]
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") then descendant.CollisionGroup = group end
    end
end

local function loadProgress(player)
    local ok, result = pcall(function()
        return progressStore:GetAsync("user_" .. player.UserId)
    end)
    if not ok then
        warn("[PARALLAX] Progress load failed:", player.UserId, result)
        return 1, false
    end
    local saved = type(result) == "table" and tonumber(result.stage) or 1
    return math.clamp(math.floor(saved or 1), 1, MAX_STAGE), true
end

local function saveProgress(player)
    local data = playerStates[player]
    if not data or not data.canSave then return end
    local snapshot = data.stage
    local ok, err = pcall(function()
        progressStore:UpdateAsync("user_" .. player.UserId, function(old)
            local previous = type(old) == "table" and tonumber(old.stage) or 1
            return { stage = math.max(snapshot, previous or 1), version = 1, lastPlayed = os.time() }
        end)
    end)
    if not ok then warn("[PARALLAX] Progress save failed:", player.UserId, err) end
end

local function seamAngle(room, view)
    local focus = room:FindFirstChild("CameraFocus")
    local a = room:FindFirstChild("SeamStart")
    local b = room:FindFirstChild("SeamEnd")
    if not (focus and a and b) then return nil end
    local theta = math.rad(45 + view * 90)
    -- Stage4 geometry was built for this exact camera origin; keep it fixed.
    local cameraPos = focus.Position + Vector3.new(
        math.cos(theta) * CAMERA_RADIUS, CAMERA_HEIGHT, math.sin(theta) * CAMERA_RADIUS
    )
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

local function sendState(player)
    local data = playerStates[player]
    if not data then return end
    local stage = stages[data.stage]
    if not stage then return end
    local room = stage.room
    local focus = room:FindFirstChild("CameraFocus")
    if not focus then return end
    local seamA = room:FindFirstChild("SeamStart")
    local seamB = room:FindFirstChild("SeamEnd")
    local angle = seamAngle(room, data.view)
    stateRemote:FireClient(player, {
        stage = data.stage,
        view = data.view,
        focus = focus.Position,
        completed = data.finished == true,
        seamStart = seamA and seamA.Position or nil,
        seamEnd = seamB and seamB.Position or nil,
        seamError = angle,
        seamLinked = angle ~= nil and angle <= SEAM_TOLERANCE_DEGREES,
        seamCrossed = data.seamCrossed == true,
        shared = controlledBy[player] ~= nil or controlling[player] ~= nil,
    })
end

local function setPlayerView(player, view)
    local data = playerStates[player]
    if not data then return end
    data.view = view % 4
    setCharacterGroup(player)
    sendState(player)
end

local function teleportToStart(player)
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
    sendState(player)
end

local function isAlive(player)
    local char = player.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return humanoid ~= nil and root ~= nil and humanoid.Health > 0, humanoid, root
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

local function advanceStage(player)
    local data = playerStates[player]
    if not data or data.completing or data.stage >= MAX_STAGE then return end
    data.completing = true
    clearConnections(player)
    data.stage += 1
    data.seamCrossed = false
    data.finished = false
    local stats = player:FindFirstChild("leaderstats")
    local stageStat = stats and stats:FindFirstChild("Stage")
    if stageStat then stageStat.Value = data.stage end
    teleportToStart(player)
    task.spawn(saveProgress, player)
    data.completing = false
end

local function traverseSeam(player, room, hit)
    local data = playerStates[player]
    if not data or data.stage ~= 4 or not player.Character
        or not hit:IsDescendantOf(player.Character) then return end
    local alive, _, root = isAlive(player)
    local entry = room:FindFirstChild("SeamStart")
    local destinationPart = room:FindFirstChild("SeamEnd")
    local currentStage = stages[4]
    if not (alive and entry and destinationPart and currentStage) then return end
    if os.clock() - (data.lastTransfer or -100) < 2 then return end
    if (root.Position - entry.Position).Magnitude > 11 then return end
    local angle = seamAngle(room, data.view)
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

local function buildSharedRooms()
    -- The previous server created per-player rooms named Puzzle_<userId>.
    -- Remove those runtime clones; stage templates in ServerStorage are untouched.
    for _, child in ipairs(rooms:GetChildren()) do child:Destroy() end
    for i = 1, MAX_STAGE do
        local template = templates:FindFirstChild("Stage" .. i)
        assert(template and template:IsA("Model"), "Missing ServerStorage/ParallaxStages/Stage" .. i)
        local room = template:Clone()
        room.Name = "SharedStage" .. i
        local offset = Vector3.new((i - 1) * 360, 0, 0)
        for _, part in ipairs(room:GetDescendants()) do
            if part:IsA("BasePart") then part.CFrame += offset end
        end
        room.Parent = rooms
        stages[i] = { room = room }
        configureBridges(room)
        local goal = room:FindFirstChild("GoalPad")
        if goal then
            goal.Touched:Connect(function(hit)
                local character = hit:FindFirstAncestorOfClass("Model")
                local player = character and Players:GetPlayerFromCharacter(character)
                local data = player and playerStates[player]
                if not data or data.stage ~= i then return end
                local alive = isAlive(player)
                if not alive then return end
                if i < MAX_STAGE then
                    advanceStage(player)
                elseif data.seamCrossed and not data.finished then
                    data.finished = true
                    clearConnections(player)
                    sendState(player)
                end
            end)
        end
        local trigger = room:FindFirstChild("SeamTrigger")
        if i == 4 and trigger then
            trigger.Touched:Connect(function(hit)
                local character = hit:FindFirstAncestorOfClass("Model")
                local player = character and Players:GetPlayerFromCharacter(character)
                if player then traverseSeam(player, room, hit) end
            end)
        end
        local fall = room:FindFirstChild("FallZone")
        if fall then
            fall.Touched:Connect(function(hit)
                local character = hit:FindFirstAncestorOfClass("Model")
                local player = character and Players:GetPlayerFromCharacter(character)
                local data = player and playerStates[player]
                if data and data.stage == i then
                    local alive, humanoid = isAlive(player)
                    if alive then humanoid.Health = 0 end
                end
            end)
        end
    end
end
buildSharedRooms()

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
            local theta = math.rad(45 + ownerData.view * 90)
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
    if action == "Sync" then
        sendState(player)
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
    setPlayerView(chosen, nextView)
    if chosen ~= player then
        -- Player is the authorized driver. No other player is notified.
        setPlayerView(player, nextView)
    end
end)

local function onPlayerAdded(player)
    local stage, canSave = loadProgress(player)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local stageStat = Instance.new("IntValue")
    stageStat.Name = "Stage"
    stageStat.Value = stage
    stageStat.Parent = stats
    playerStates[player] = {
        stage = stage, view = 0, canSave = canSave, lastRotate = 0,
        seamCrossed = false, lastTransfer = -100, finished = false,
    }
    player.CharacterAdded:Connect(function(character)
        clearConnections(player)
        local state = playerStates[player]
        if state and state.stage == 4 then
            state.seamCrossed = false
            state.finished = false
        end
        local humanoid = character:WaitForChild("Humanoid", 10)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        if not (humanoid and root) then return end
        setCharacterGroup(player)
        character.DescendantAdded:Connect(function(descendant)
            if descendant:IsA("BasePart") then
                local current = playerStates[player]
                if current then
                    descendant.CollisionGroup = CHARACTER_GROUPS[current.view + 1]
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
    saveProgress(player)
    playerStates[player] = nil
    lastInvitation[player] = nil
    lastPing[player] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, player) end

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do task.spawn(saveProgress, player) end
    task.wait(2)
end)
