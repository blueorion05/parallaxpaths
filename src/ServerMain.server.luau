-- PARALLAX PATHS | Server-side gameplay and progress (prototype v0.1)
-- Runs in ServerScriptService. All bridge collisions and stage progression live on the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")

Players.CharacterAutoLoads = false

local progressStore = DataStoreService:GetDataStore("ParallaxPaths_Progress_v1")
local templates = ServerStorage:WaitForChild("ParallaxStages")
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")
local rooms = workspace:WaitForChild("ParallaxRooms")

local MAX_STAGE = 3 -- Stage 3 is the completion plaza in this two-puzzle prototype.
local states = {}
local occupiedSlots = {}

local function acquireSlot()
    local index = 0
    while occupiedSlots[index] do
        index += 1
    end
    occupiedSlots[index] = true
    return index
end

local function loadProgress(player)
    local success, result = pcall(function()
        return progressStore:GetAsync("user_" .. player.UserId)
    end)
    if not success then
        warn("[PARALLAX] Could not load progress for", player.UserId, result)
        return 1, false -- Do not overwrite previous progress if the read failed.
    end
    local savedStage = type(result) == "table" and tonumber(result.stage) or 1
    return math.clamp(math.floor(savedStage or 1), 1, MAX_STAGE), true
end

local function saveProgress(player)
    local data = states[player]
    if not data or not data.canSave then
        return
    end
    local stageSnapshot = data.stage
    local success, err = pcall(function()
        progressStore:UpdateAsync("user_" .. player.UserId, function(old)
            local previousStage = type(old) == "table" and tonumber(old.stage) or 1
            return {
                stage = math.max(stageSnapshot, previousStage or 1),
                version = 1,
                lastPlayed = os.time(),
            }
        end)
    end)
    if not success then
        warn("[PARALLAX] Could not save progress for", player.UserId, err)
    end
end

local function sendState(player)
    local data = states[player]
    if not data or not data.room then
        return
    end
    local cameraFocus = data.room:FindFirstChild("CameraFocus")
    if not cameraFocus then
        return
    end
    stateRemote:FireClient(player, {
        stage = data.stage,
        view = data.view,
        focus = cameraFocus.Position,
        completed = data.stage == MAX_STAGE,
    })
end

local function updateBridges(room, view)
    for _, instance in ipairs(room:GetDescendants()) do
        if instance:IsA("BasePart") then
            local requiredView = instance:GetAttribute("RequiredView")
            if typeof(requiredView) == "number" then
                local enabled = requiredView == view
                instance.Transparency = enabled and 0 or 1
                instance.CanCollide = enabled
                instance.CanTouch = enabled
                instance.CanQuery = enabled
            end
        end
    end
end

local function teleportToStart(player)
    local data = states[player]
    if not data or not data.room then
        return
    end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local spawnPart = data.room:FindFirstChild("StartPad")
    if root and spawnPart then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = spawnPart.CFrame + Vector3.new(0, 6, 0)
    end
    sendState(player)
end

local createRoom -- defined below; used by the goal handler.

local function advanceStage(player, expectedRoom)
    local data = states[player]
    if not data or data.room ~= expectedRoom or data.completing or data.stage >= MAX_STAGE then
        return
    end
    data.completing = true
    data.stage += 1
    local leaderstats = player:FindFirstChild("leaderstats")
    local stageValue = leaderstats and leaderstats:FindFirstChild("Stage")
    if stageValue then
        stageValue.Value = data.stage
    end
    createRoom(player, data.stage)
    teleportToStart(player)
    task.spawn(saveProgress, player)
    data.completing = false
end

createRoom = function(player, stage)
    local data = states[player]
    if not data then
        return
    end
    if data.room then
        data.room:Destroy()
    end

    local template = templates:FindFirstChild("Stage" .. stage)
    assert(template, "Missing template Stage" .. stage)
    local room = template:Clone()
    room.Name = "Puzzle_" .. player.UserId

    -- Each player gets a separate physical puzzle chamber so bridges and physics
    -- can change safely without affecting other players' collision states.
    local offset = Vector3.new(data.slot * 400, 0, 0)
    for _, instance in ipairs(room:GetDescendants()) do
        if instance:IsA("BasePart") then
            instance.CFrame += offset
        end
    end
    room.Parent = rooms
    data.room = room
    data.view = 0
    data.lastRotate = 0
    updateBridges(room, 0)

    local goal = room:FindFirstChild("GoalPad")
    if goal and stage < MAX_STAGE then
        goal.Touched:Connect(function(hit)
            local character = hit.Parent
            local touchedPlayer = character and Players:GetPlayerFromCharacter(character)
            if touchedPlayer ~= player then
                return
            end
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                advanceStage(player, room)
            end
        end)
    end

    local killPlane = room:FindFirstChild("FallZone")
    if killPlane then
        killPlane.Touched:Connect(function(hit)
            local character = hit.Parent
            local touchedPlayer = character and Players:GetPlayerFromCharacter(character)
            if touchedPlayer ~= player then
                return
            end
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.Health = 0
            end
        end)
    end
end

local function onPlayerAdded(player)
    local loadedStage, canSave = loadProgress(player)
    local folder = Instance.new("Folder")
    folder.Name = "leaderstats"
    folder.Parent = player
    local stageValue = Instance.new("IntValue")
    stageValue.Name = "Stage"
    stageValue.Value = loadedStage
    stageValue.Parent = folder

    states[player] = {
        slot = acquireSlot(),
        stage = loadedStage,
        view = 0,
        canSave = canSave,
        completing = false,
        lastRotate = 0,
    }
    createRoom(player, loadedStage)

    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        if not humanoid or not root then
            return
        end
        task.defer(teleportToStart, player)
        humanoid.Died:Connect(function()
            task.delay(1.8, function()
                if player.Parent == Players then
                    player:LoadCharacter()
                end
            end)
        end)
    end)
    player:LoadCharacter()
end

local function onPlayerRemoving(player)
    saveProgress(player)
    local data = states[player]
    if data then
        if data.room then
            data.room:Destroy()
        end
        occupiedSlots[data.slot] = nil
        states[player] = nil
    end
end

-- The server accepts relative rotation steps, not client-selected bridge states.
actionRemote.OnServerEvent:Connect(function(player, action, direction)
    local data = states[player]
    if not data or not data.room then
        return
    end
    if action == "Sync" then
        sendState(player)
        return
    end
    if action ~= "Rotate" or (direction ~= -1 and direction ~= 1) then
        return
    end
    local now = os.clock()
    if now - data.lastRotate < 0.18 then
        return
    end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local focusPart = data.room:FindFirstChild("CameraFocus")
    if not root or not focusPart or (root.Position - focusPart.Position).Magnitude > 160 then
        return
    end
    data.lastRotate = now
    data.view = (data.view + direction) % 4
    updateBridges(data.room, data.view)
    sendState(player)
end)

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(onPlayerAdded, player)
end

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(saveProgress, player)
    end
    task.wait(2)
end)
