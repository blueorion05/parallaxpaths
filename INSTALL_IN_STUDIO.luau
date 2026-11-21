-- PARALLAX PATHS prototype installer (run ONCE in Studio's Command Bar while NOT playtesting).
-- This creates two puzzle chambers, a finish area, multiplayer-safe server logic,
-- camera rotation, a responsive HUD, and saved stage progression.

local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Lighting = game:GetService("Lighting")

local function replace(parent, name, className)
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end
    local instance = Instance.new(className)
    instance.Name = name
    instance.Parent = parent
    return instance
end

local stages = replace(ServerStorage, "ParallaxStages", "Folder")
local activeRooms = replace(workspace, "ParallaxRooms", "Folder")
local remotes = replace(ReplicatedStorage, "ParallaxRemotes", "Folder")
replace(remotes, "Action", "RemoteEvent")
replace(remotes, "State", "RemoteEvent")

-- New Baseplate template cleanup. This will remove the default baseplate and spawn.
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate and baseplate:IsA("BasePart") then baseplate:Destroy() end
local defaultSpawn = workspace:FindFirstChild("SpawnLocation")
if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn:Destroy() end

local C = {
    stone = Color3.fromRGB(231, 224, 210),
    shadow = Color3.fromRGB(85, 103, 154),
    blue = Color3.fromRGB(86, 166, 220),
    cyan = Color3.fromRGB(104, 252, 235),
    gold = Color3.fromRGB(255, 190, 103),
    grass = Color3.fromRGB(112, 181, 163),
}

local function part(parent, name, size, position, color, material, collidable, alpha)
    local item = Instance.new("Part")
    item.Name = name
    item.Anchored = true
    item.Size = size
    item.Position = position
    item.Color = color or C.stone
    item.Material = material or Enum.Material.SmoothPlastic
    item.CanCollide = collidable ~= false
    item.CanTouch = true
    item.Transparency = alpha or 0
    item.TopSurface = Enum.SurfaceType.Smooth
    item.BottomSurface = Enum.SurfaceType.Smooth
    item.Parent = parent
    return item
end

local function sign(parent, text, center)
    local anchor = part(parent, "FloatingSign", Vector3.new(1, 1, 1), center, C.gold, Enum.Material.Neon, false, 1)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "TitleBillboard"
    billboard.Size = UDim2.fromOffset(500, 92)
    billboard.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 180
    billboard.Parent = anchor
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBlack
    label.TextScaled = true
    label.TextStrokeTransparency = 0.5
    label.Text = text
    label.TextColor3 = C.gold
    label.Parent = billboard
end

local function decorate(parent, x, z)
    -- Tall, minimalist columns frame the paths without obstructing the player.
    for _, side in ipairs({-1, 1}) do
        part(parent, "ArcColumn", Vector3.new(3, 15, 3), Vector3.new(x, 18, z + side * 14), C.shadow)
        part(parent, "ArcCapital", Vector3.new(5, 2, 5), Vector3.new(x, 26, z + side * 14), C.gold)
    end
end

local function buildBasics(stage, focusX)
    local model = Instance.new("Model")
    model.Name = "Stage" .. stage
    model.Parent = stages
    local focus = part(model, "CameraFocus", Vector3.new(1, 1, 1), Vector3.new(focusX, 12, 0), C.gold, Enum.Material.Neon, false, 1)
    focus.CanTouch = false
    focus.CanQuery = false
    local fall = part(model, "FallZone", Vector3.new(270, 4, 180), Vector3.new(0, -35, 0), C.blue, Enum.Material.SmoothPlastic, false, 1)
    fall.CanQuery = false
    return model
end

local function platform(model, name, centerX, width)
    local base = part(model, name, Vector3.new(width, 2, 20), Vector3.new(centerX, 10, 0), C.stone)
    part(model, name .. "Border", Vector3.new(width, .5, 2), Vector3.new(centerX, 11.25, -9), C.shadow)
    part(model, name .. "Border2", Vector3.new(width, .5, 2), Vector3.new(centerX, 11.25, 9), C.shadow)
    decorate(model, centerX, 0)
    return base
end

local function bridge(model, name, x, width, requiredView)
    local b = part(model, name, Vector3.new(width, 2, 9), Vector3.new(x, 10, 0), C.cyan, Enum.Material.Neon, false, 1)
    b:SetAttribute("RequiredView", requiredView)
    return b
end

local function spawnPad(model, x)
    part(model, "StartPad", Vector3.new(8, .5, 8), Vector3.new(x, 11.35, 0), C.grass, Enum.Material.Neon)
end

local function goalPad(model, x)
    part(model, "GoalPad", Vector3.new(8, .5, 8), Vector3.new(x, 11.35, 0), C.gold, Enum.Material.Neon)
    part(model, "GoalBeacon", Vector3.new(3, 11, 3), Vector3.new(x, 17.1, -14), C.gold, Enum.Material.Neon, false)
end

-- Stage 1: one camera rotation reveals the bridge.
do
    local m = buildBasics(1, 0)
    platform(m, "FirstIsland", -26, 26)
    platform(m, "LastIsland", 26, 26)
    bridge(m, "AlignmentBridge", 0, 26, 1)
    spawnPad(m, -29)
    goalPad(m, 29)
    sign(m, "01  •  SEE THE UNSEEN", Vector3.new(-25, 24, 0))
end

-- Stage 2: switch views between bridge crossings; don't rotate while in the gap.
do
    local m = buildBasics(2, 0)
    platform(m, "FirstIsland", -54, 24)
    platform(m, "MiddleIsland", 0, 24)
    platform(m, "LastIsland", 54, 24)
    bridge(m, "BridgeOne", -27, 30, 1)
    bridge(m, "BridgeTwo", 27, 30, 2)
    spawnPad(m, -56)
    goalPad(m, 56)
    sign(m, "02  •  TWO VIEWS, ONE PATH", Vector3.new(-53, 24, 0))
end

-- Stage 3: a small completion plaza; more puzzles can be added later.
do
    local m = buildBasics(3, 0)
    platform(m, "CelebrationIsland", 0, 64)
    spawnPad(m, -16)
    part(m, "GoldenMonument", Vector3.new(9, 22, 9), Vector3.new(20, 22, 0), C.gold, Enum.Material.Neon, false)
    sign(m, "DEMO COMPLETE • MORE SOON!", Vector3.new(0, 26, 0))
end

Lighting.ClockTime = 15
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(137, 165, 202)
Lighting.OutdoorAmbient = Color3.fromRGB(148, 171, 206)
Lighting.FogEnd = 850

local serverScript = replace(ServerScriptService, "ParallaxServer", "Script")
serverScript.Source = [====[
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
]====]

local clientScript = replace(StarterPlayer:WaitForChild("StarterPlayerScripts"), "ParallaxClient", "LocalScript")
clientScript.Source = [====[
-- PARALLAX PATHS | Client camera and HUD (prototype v0.1)
-- Runs in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")

local gui = Instance.new("ScreenGui")
gui.Name = "ParallaxHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10
gui.Parent = player:WaitForChild("PlayerGui")

local function textLabel(name, size, position, color, textSize)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.6
    label.TextSize = textSize
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = gui
    return label
end

local title = textLabel("GameTitle", UDim2.new(0, 360, 0, 46), UDim2.new(0, 24, 0, 20), Color3.fromRGB(255, 240, 196), 29)
title.Text = "PARALLAX PATHS"
local stageLabel = textLabel("Stage", UDim2.new(0, 500, 0, 34), UDim2.new(0, 26, 0, 68), Color3.fromRGB(225, 246, 255), 21)
local hint = textLabel("Hint", UDim2.new(0.84, 0, 0, 70), UDim2.new(0, 26, 0, 110), Color3.fromRGB(255, 255, 255), 17)
hint.TextWrapped = true
hint.TextYAlignment = Enum.TextYAlignment.Top
local viewLabel = textLabel("View", UDim2.new(0, 200, 0, 36), UDim2.new(1, -224, 0, 30), Color3.fromRGB(164, 247, 239), 24)
viewLabel.TextXAlignment = Enum.TextXAlignment.Right

local function rotateButton(name, labelText, xOffset)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.fromOffset(84, 72)
    button.AnchorPoint = Vector2.new(1, 1)
    button.Position = UDim2.new(1, xOffset, 1, -36)
    button.BackgroundColor3 = Color3.fromRGB(24, 47, 77)
    button.BackgroundTransparency = 0.12
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 20
    button.Text = labelText
    button.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 18)
    corner.Parent = button
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(123, 242, 231)
    stroke.Thickness = 2
    stroke.Parent = button
    return button
end

local left = rotateButton("RotateLeft", "Q / ↶", -128)
local right = rotateButton("RotateRight", "E / ↷", -30)

local focus = nil
local currentStage = 1
local currentView = 0
local cameraCFrame = nil

local hints = {
    [1] = "Turn your point of view until the missing bridge appears. Then reach the glowing goal.",
    [2] = "Two bridges, two views! Cross to the middle island before rotating again.",
    [3] = "Prototype complete! More impossible puzzles are coming.",
}

local function rotate(direction)
    actionRemote:FireServer("Rotate", direction)
end

left.Activated:Connect(function()
    rotate(-1)
end)
right.Activated:Connect(function()
    rotate(1)
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.Q then
        rotate(-1)
    elseif input.KeyCode == Enum.KeyCode.E then
        rotate(1)
    end
end)

stateRemote.OnClientEvent:Connect(function(data)
    if typeof(data) ~= "table" or typeof(data.focus) ~= "Vector3" then
        return
    end
    local stageChanged = currentStage ~= data.stage
    currentStage = data.stage
    currentView = data.view
    focus = data.focus
    if stageChanged then
        cameraCFrame = nil
    end
    stageLabel.Text = currentStage == 3 and "THE END — DEMO COMPLETE" or ("CHAMBER " .. currentStage .. " / 2")
    viewLabel.Text = "VIEW " .. (currentView + 1) .. " / 4"
    hint.Text = hints[currentStage] or "Explore the chamber."
end)

RunService:BindToRenderStep("ParallaxCamera", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
    if not focus then
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    camera.CameraType = Enum.CameraType.Scriptable
    local theta = math.rad(45 + currentView * 90)
    local distance = currentStage == 2 and 112 or 82
    local cameraPos = focus + Vector3.new(math.cos(theta) * distance, 68, math.sin(theta) * distance)
    local desired = CFrame.lookAt(cameraPos, focus)
    if not cameraCFrame then
        cameraCFrame = desired
    else
        cameraCFrame = cameraCFrame:Lerp(desired, math.clamp(deltaTime * 7, 0, 1))
    end
    camera.CFrame = cameraCFrame
    camera.Focus = CFrame.new(focus)
end)

player.CharacterAdded:Connect(function()
    actionRemote:FireServer("Sync")
end)

actionRemote:FireServer("Sync")
]====]

print("[PARALLAX] Installation complete! Click PLAY to test; use Q/E or the HUD arrows.")
print("[PARALLAX] Stage saving in Studio requires publishing and enabling Studio API Services.")
