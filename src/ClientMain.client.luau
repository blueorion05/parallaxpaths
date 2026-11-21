-- PARALLAX PATHS v0.7
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local registry = require(ReplicatedStorage:WaitForChild("ParallaxLevelRegistry"))
local CameraProfile = require(ReplicatedStorage:WaitForChild("ParallaxCameraProfile"))
local Presentation = require(ReplicatedStorage:WaitForChild("ParallaxPresentation"))
local levelsById = {}
for _, level in ipairs(registry) do levelsById[level.id] = level end

local player = Players.LocalPlayer
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")
local controlRemote = remoteFolder:WaitForChild("ControlSync")

local P = {
    navy = Color3.fromRGB(19, 32, 57),
    navyLight = Color3.fromRGB(31, 51, 80),
    mint = Color3.fromRGB(103, 247, 225),
    peach = Color3.fromRGB(255, 199, 141),
    white = Color3.fromRGB(243, 249, 255),
    muted = Color3.fromRGB(190, 208, 222),
    red = Color3.fromRGB(255, 141, 149),
}
local gui = Instance.new("ScreenGui")
gui.Name = "ParallaxHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false -- Roblox top bar/device safe area, not raw screen coordinates.
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("ParallaxHUD")
if oldGui then oldGui:Destroy() end -- Prevent double HUD on live-sync restart.
gui.Parent = playerGui
local presentation = Presentation.new(gui)
presentation:applyQuality()
presentation:bindRespawn()

local function rounded(parent, radius, stroke)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    if stroke then
        local border = Instance.new("UIStroke")
        border.Color = stroke
        border.Transparency = 0.65
        border.Thickness = 1
        border.Parent = parent
    end
end
local function frame(parent, name, size, position, color, alpha)
    local f = Instance.new("Frame")
    f.Name, f.Size, f.Position = name, size, position
    f.BackgroundColor3 = color or P.navy
    f.BackgroundTransparency = alpha or 0
    f.BorderSizePixel = 0
    f.Parent = parent
    return f
end
local function label(parent, name, text, size, pos, textSize, color, bold)
    local obj = Instance.new("TextLabel")
    obj.Name, obj.Text, obj.Size, obj.Position = name, text, size, pos
    obj.BackgroundTransparency = 1
    obj.TextColor3 = color or P.white
    obj.TextSize = textSize
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.TextYAlignment = Enum.TextYAlignment.Center
    obj.TextTruncate = Enum.TextTruncate.AtEnd
    obj.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    obj.Parent = parent
    return obj
end
local function button(parent, name, text, size, pos, color)
    local b = Instance.new("TextButton")
    b.Name, b.Text, b.Size, b.Position = name, text, size, pos
    b.BackgroundColor3 = color or P.navyLight
    b.BorderSizePixel = 0
    b.TextColor3 = P.white
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.AutoButtonColor = true
    rounded(b, 10, P.mint)
    b.Parent = parent
    local scale = Instance.new("UIScale")
    scale.Parent = b
    b.MouseEnter:Connect(function()
        if b.Interactable then presentation:animate(scale, 0.12, { Scale = 1.025 }) end
    end)
    b.MouseLeave:Connect(function() presentation:animate(scale, 0.12, { Scale = 1 }) end)
    b.Activated:Connect(function() presentation:cue("Button") end)
    return b
end

local function gradient(panel)
    local wash = Instance.new("UIGradient")
    wash.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(161, 183, 224))
    wash.Rotation = 90
    wash.Parent = panel
end

local header = frame(gui, "CompactHeader", UDim2.fromOffset(278, 82), UDim2.fromOffset(12, 10), P.navy, 0.09)
rounded(header, 12, P.mint)
gradient(header)
local chapterLabel = label(header, "Chapter", "", UDim2.new(1, -22, 0, 17), UDim2.fromOffset(12, 6), 11, P.muted, true)
local stageLabel = label(header, "Stage", "Level 1", UDim2.new(1, -22, 0, 22), UDim2.fromOffset(12, 23), 14, P.white, true)
local hint = label(header, "Hint", "", UDim2.new(1, -22, 0, 48), UDim2.fromOffset(12, 51), 12, P.muted)
hint.TextWrapped = true
hint.TextTruncate = Enum.TextTruncate.None
hint.TextYAlignment = Enum.TextYAlignment.Top

local viewCard = frame(gui, "ViewBadge", UDim2.fromOffset(98, 35), UDim2.new(1, -110, 0, 10), P.navy, 0.1)
rounded(viewCard, 11, P.mint)
local viewLabel = label(viewCard, "ViewValue", "VIEW 1 / 4", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 13, P.mint, true)
viewLabel.TextXAlignment = Enum.TextXAlignment.Center

local hintButton = button(header, "HintButton", "Show hint", UDim2.fromOffset(91, 30), UDim2.fromOffset(10, 46))
hintButton.TextSize = 12
hintButton.Visible = false
local levelsButton = button(gui, "LevelsButton", "Levels", UDim2.fromOffset(98, 34), UDim2.new(1, -110, 0, 53))
local friendsButton = button(gui, "FriendsButton", "Friends", UDim2.fromOffset(98, 34), UDim2.new(1, -110, 0, 132))
local pingButton = button(gui, "PingButton", "Ping", UDim2.fromOffset(58, 30), UDim2.new(1, -74, 0, 6))
pingButton.TextSize = 12
local settingsButton = button(gui, "SettingsButton", "Settings", UDim2.fromOffset(98, 34), UDim2.new(1, -110, 0, 92))
local seamPill = frame(gui, "SeamStatus", UDim2.fromOffset(250, 34), UDim2.new(0.5, -125, 1, -48), P.navy, 0.07)
rounded(seamPill, 10, P.peach)
seamPill.Visible = false
local seamLabel = label(seamPill, "Info", "TURN TO ALIGN", UDim2.new(1, -14, 1, 0), UDim2.fromOffset(7, 0), 12, P.peach, true)
seamLabel.TextXAlignment = Enum.TextXAlignment.Center

local left = button(gui, "RotateLeft", UserInputService.TouchEnabled and "<" or "Q  <", UDim2.fromOffset(56, 46),
    UDim2.new(1, -128, 1, -59))
local right = button(gui, "RotateRight", UserInputService.TouchEnabled and ">" or "E  >", UDim2.fromOffset(56, 46),
    UDim2.new(1, -65, 1, -59))

local controlBanner = frame(gui, "SyncBanner", UDim2.fromOffset(282, 43), UDim2.new(0, 12, 1, -57), P.navy, 0.06)
rounded(controlBanner, 10, P.mint)
controlBanner.Visible = false
local bannerText = label(controlBanner, "Status", "SYNC ACTIVE", UDim2.fromOffset(185, 40), UDim2.fromOffset(9, 1), 12, P.white, true)
local stopButton = button(controlBanner, "Stop", "STOP", UDim2.fromOffset(70, 30), UDim2.fromOffset(202, 6), Color3.fromRGB(130, 56, 73))

local shade = frame(gui, "LevelSelector", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0),
    Color3.fromRGB(10, 18, 34), 0.25)
shade.ZIndex, shade.Active, shade.Visible = 20, true, false
local selector = frame(shade, "Panel", UDim2.new(1, -24, 1, -24), UDim2.fromScale(0.5, 0.5), P.navy, 0)
selector.AnchorPoint = Vector2.new(0.5, 0.5)
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(500, 560)
sizeLimit.Parent = selector
rounded(selector, 15, P.mint)
gradient(selector)
local selectorScale = Instance.new("UIScale")
selectorScale.Parent = selector
label(selector, "Title", "Levels", UDim2.new(1, -108, 0, 36), UDim2.fromOffset(16, 10), 22, P.white, true)
local closeLevels = button(selector, "Close", "Close", UDim2.fromOffset(66, 32), UDim2.new(1, -80, 0, 12))
local levelSummary = label(selector, "Progress", "Loading progress…",
    UDim2.new(1, -32, 0, 35), UDim2.fromOffset(16, 47), 13, P.muted)
levelSummary.TextWrapped = true
levelSummary.TextTruncate = Enum.TextTruncate.None
local levelRows = Instance.new("ScrollingFrame")
levelRows.Name = "LevelRows"
levelRows.Size = UDim2.new(1, -32, 1, -151)
levelRows.Position = UDim2.fromOffset(16, 84)
levelRows.BackgroundTransparency = 1
levelRows.BorderSizePixel = 0
levelRows.ScrollBarThickness = 5
levelRows.CanvasSize = UDim2.fromOffset(0, 0)
levelRows.AutomaticCanvasSize = Enum.AutomaticSize.Y
levelRows.Parent = selector
local levelLayout = Instance.new("UIListLayout")
levelLayout.Padding = UDim.new(0, 6)
levelLayout.SortOrder = Enum.SortOrder.LayoutOrder
levelLayout.Parent = levelRows
local previousPage = button(selector, "Previous", "‹", UDim2.fromOffset(34, 34), UDim2.new(0, 16, 1, -48))
local nextPage = button(selector, "Next", "›", UDim2.fromOffset(34, 34), UDim2.new(0, 96, 1, -48))
local pageLabel = label(selector, "Page", "", UDim2.fromOffset(46, 34), UDim2.new(0, 50, 1, -48), 11, P.muted)
pageLabel.TextXAlignment = Enum.TextXAlignment.Center
local continueLevel = button(selector, "Continue", "Continue", UDim2.fromOffset(108, 34),
    UDim2.new(1, -124, 1, -48), Color3.fromRGB(33, 115, 102))

local settingsShade = frame(gui, "Settings", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 0.24)
settingsShade.Visible, settingsShade.Active, settingsShade.ZIndex = false, true, 22
local settings = frame(settingsShade, "Panel", UDim2.new(1, -24, 1, -20), UDim2.fromScale(0.5, 0.5))
settings.AnchorPoint = Vector2.new(0.5, 0.5)
local settingsLimit = Instance.new("UISizeConstraint")
settingsLimit.MaxSize = Vector2.new(410, 320)
settingsLimit.Parent = settings
rounded(settings, 15, P.mint)
gradient(settings)
local settingsScale = Instance.new("UIScale")
settingsScale.Parent = settings
label(settings, "Title", "Settings", UDim2.new(1, -107, 0, 42), UDim2.fromOffset(16, 4), 22, P.white, true)
local closeSettings = button(settings, "Close", "Close", UDim2.fromOffset(66, 32), UDim2.new(1, -80, 0, 10))
local options = Instance.new("ScrollingFrame")
options.Size = UDim2.new(1, -24, 1, -61)
options.Position = UDim2.fromOffset(12, 51)
options.BackgroundTransparency = 1
options.BorderSizePixel = 0
options.ScrollBarThickness = 4
options.CanvasSize = UDim2.fromOffset(0, 0)
options.AutomaticCanvasSize = Enum.AutomaticSize.Y
options.Parent = settings
local optionLayout = Instance.new("UIListLayout")
optionLayout.Padding = UDim.new(0, 6)
optionLayout.SortOrder = Enum.SortOrder.LayoutOrder
optionLayout.Parent = options
local function option(name, order, getValue, change)
    local row = button(options, name, "", UDim2.new(1, -7, 0, 40), UDim2.fromOffset(0, 0))
    row.LayoutOrder = order
    local function refresh() row.Text = name .. "  ·  " .. getValue() end
    row.Activated:Connect(function()
        change()
        refresh()
    end)
    refresh()
end

local completionPanel = frame(gui, "Completion", UDim2.new(1, -24, 0, 116), UDim2.new(0.5, 0, 0, 10))
completionPanel.AnchorPoint = Vector2.new(0.5, 0)
completionPanel.Visible, completionPanel.ZIndex = false, 19
local completionLimit = Instance.new("UISizeConstraint")
completionLimit.MaxSize = Vector2.new(380, 116)
completionLimit.Parent = completionPanel
rounded(completionPanel, 15, P.peach)
gradient(completionPanel)
local completionScale = Instance.new("UIScale")
completionScale.Parent = completionPanel
label(completionPanel, "Title", "LEVEL COMPLETE", UDim2.new(1, -72, 0, 20), UDim2.fromOffset(12, 8), 12, P.peach, true)
local completionName = label(completionPanel, "Level", "", UDim2.new(1, -24, 0, 26), UDim2.fromOffset(12, 28), 18, P.white, true)
local dismissCompletion = button(completionPanel, "Dismiss", "Close", UDim2.fromOffset(58, 30), UDim2.new(1, -68, 0, 8))
local replay = button(completionPanel, "Replay", "Replay", UDim2.fromOffset(104, 36), UDim2.fromOffset(12, 62))
local nextLevel = button(completionPanel, "NextLevel", "Next level", UDim2.fromOffset(104, 36),
    UDim2.new(1, -116, 0, 62), Color3.fromRGB(101, 69, 38))

local toast = frame(gui, "Toast", UDim2.fromOffset(298, 38), UDim2.new(0.5, -149, 0, 118), P.navy, 0.04)
rounded(toast, 10, P.mint)
toast.Visible = false
toast.ZIndex = 21
local toastText = label(toast, "Message", "", UDim2.new(1, -16, 1, 0), UDim2.fromOffset(8, 0), 12, P.white)
toastText.TextXAlignment = Enum.TextXAlignment.Center
toastText.TextWrapped = true
toastText.TextTruncate = Enum.TextTruncate.None
local toastSerial = 0
local function announce(message)
    toastSerial += 1
    local serial = toastSerial
    toastText.Text = tostring(message)
    toast.Visible = true
    presentation:animate(toast, 0, { BackgroundTransparency = 0.24 })
    presentation:animate(toast, 0.18, { BackgroundTransparency = 0.04 })
    task.delay(3.2, function()
        if toastSerial == serial then toast.Visible = false end
    end)
end

-- Hidden roster. Its size and position adapt to small screens.
local roster = frame(gui, "FriendsPanel", UDim2.fromOffset(265, 240), UDim2.new(1, -277, 0, 94), P.navy, 0.04)
pingButton.Parent = roster
rounded(roster, 13, P.mint)
roster.Visible = false
label(roster, "RosterTitle", "CHAMBER FRIENDS", UDim2.new(1, -82, 0, 25), UDim2.fromOffset(11, 6), 12, P.white, true)
local rosterInfo = label(roster, "RosterHint", "Players in your chamber", UDim2.new(1, -16, 0, 18), UDim2.fromOffset(11, 31), 11, P.muted)
local scrolling = Instance.new("ScrollingFrame")
scrolling.Name = "PlayerRows"
scrolling.Size = UDim2.new(1, -18, 1, -60)
scrolling.Position = UDim2.fromOffset(9, 53)
scrolling.BackgroundTransparency = 1
scrolling.BorderSizePixel = 0
scrolling.ScrollBarThickness = 3
scrolling.CanvasSize = UDim2.fromOffset(0, 0)
scrolling.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrolling.Parent = roster
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Vertical
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scrolling

local invite = frame(gui, "Invitation", UDim2.fromOffset(310, 160), UDim2.new(0.5, -155, 0.5, -80), P.navy, 0)
rounded(invite, 15, P.mint)
invite.Visible = false
label(invite, "Title", "CONTROL SYNC REQUEST", UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 11), 16, P.white, true)
local inviteText = label(invite, "Body", "", UDim2.new(1, -24, 0, 59), UDim2.fromOffset(12, 43), 13, P.muted)
inviteText.TextWrapped = true
inviteText.TextTruncate = Enum.TextTruncate.None
local decline = button(invite, "Decline", "DECLINE", UDim2.fromOffset(130, 36), UDim2.fromOffset(12, 110), Color3.fromRGB(111, 53, 73))
local accept = button(invite, "Accept", "ACCEPT", UDim2.fromOffset(130, 36), UDim2.new(1, -142, 0, 110), Color3.fromRGB(33, 115, 102))
local incomingOwnerId = nil

-- Four mobile-only driving buttons while controlling another player's avatar.
local touchDrive = frame(gui, "TouchDrive", UDim2.fromOffset(170, 126), UDim2.new(0, 12, 1, -193), P.navy, 0.18)
rounded(touchDrive, 12)
touchDrive.Visible = false
local touchKeys = { W = false, A = false, S = false, D = false, Space = false }
local function touchKey(text, name, position)
    local b = button(touchDrive, name, text, UDim2.fromOffset(49, 35), position)
    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            touchKeys[name] = true
        end
    end)
    b.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            touchKeys[name] = false
        end
    end)
end
touchKey("↑", "W", UDim2.fromOffset(57, 8))
touchKey("←", "A", UDim2.fromOffset(5, 46))
touchKey("↓", "S", UDim2.fromOffset(57, 46))
touchKey("→", "D", UDim2.fromOffset(109, 46))
touchKey("JUMP", "Space", UDim2.fromOffset(57, 85))

local currentStage, currentView = 1, 0
local focus, cameraCFrame = nil, nil
local orbitAngle
local seamStart, seamEnd = nil, nil
local seamLinked, seamCrossed, puzzleFinished = false, false, false
local availableLevels, completedLevels = {}, {}
local furthestLevel, allCompleted, saveAvailable
local showedHint = false
local hintTier = 0
local puzzleSolved, dialTurned = false, false
local hintSerial = 0
local allCompletedMessage = "You've completed all available levels! More puzzles coming soon."

-- Shared rooms are only the geometry. POV visuals and seam colors are PRIVATE.
-- Server collision groups independently enforce which bridges each player can use.
local roomsFolder = workspace:WaitForChild("ParallaxRooms")
local AMBER = Color3.fromRGB(255, 168, 105)
local CYAN = Color3.fromRGB(83, 245, 217)
local dialButton = button(gui, "PuzzleInteract", UserInputService.TouchEnabled and "Turn dial" or "Turn dial  ·  F",
    UDim2.fromOffset(124, 40), UDim2.new(0.5, -62, 1, -84))
dialButton.Visible = false

local function highlightClues(level, room, duration, hintClue)
    if not room then return end
    for _, name in level.puzzle.clues do
        local feature = room:FindFirstChild(name, true)
        if feature then presentation:glow(feature, P.mint, duration, hintClue) end
    end
end

local function updateRoomAppearance(room, reveal, discovered)
    if not room:IsA("Model") then return end
    local id = room:GetAttribute("ParallaxLevelId")
    local active = id == currentStage
    local level = levelsById[id]
    local config = level and level.puzzle
    if config then
        local route = room:FindFirstChild(config.route)
        if route then
            for _, part in route:GetChildren() do
                if part:IsA("BasePart") then
                    presentation:bridge(part, active and puzzleSolved, discovered)
                    part.Transparency = 0
                end
            end
        end
        local rotor = config.rotor and room:FindFirstChild(config.rotor)
        if rotor and rotor.PrimaryPart then
            presentation:turnRotor(rotor, active and dialTurned and config.turn or 0)
        end
        return
    end
    for _, part in room:GetDescendants() do
        if part:IsA("BasePart") then
            local requiredView = part:GetAttribute("RequiredView")
            if typeof(requiredView) == "number" then
                local visible = active and requiredView == currentView
                presentation:bridge(part, visible, reveal)
                if visible and reveal then presentation:glow(part, P.mint, 0.45) end
            end
        end
    end
    if active then
        local color = seamLinked and CYAN or AMBER
        for _, name in ipairs({"SeamStart", "SeamEnd"}) do
            local marker = room:FindFirstChild(name)
            if marker and marker:IsA("BasePart") then marker.Color = color end
        end
    end
end

local function updateLocalPuzzleAppearance(previousStage, rotated, discovered)
    local active = roomsFolder:FindFirstChild("SharedStage" .. currentStage)
    if active then
        updateRoomAppearance(active, rotated, discovered)
        if rotated and not levelsById[currentStage].puzzle then
            for _, part in active:GetDescendants() do
                if part:IsA("BasePart") and part:GetAttribute("RequiredView") == currentView then
                    presentation:cue("Bridge")
                    break
                end
            end
        end
    end
    if previousStage ~= currentStage then
        local previous = roomsFolder:FindFirstChild("SharedStage" .. previousStage)
        if previous then updateRoomAppearance(previous) end
    end
end

local function observeRoom(room)
    if not room:IsA("Model") then return end
    local queued = false
    local function queueUpdate()
        if queued then return end
        queued = true
        task.defer(function()
            queued = false
            if room.Parent == roomsFolder then updateRoomAppearance(room) end
        end)
    end
    room.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("BasePart") then queueUpdate() end
    end)
    queueUpdate()
end

roomsFolder.ChildAdded:Connect(observeRoom)
for _, room in ipairs(roomsFolder:GetChildren()) do observeRoom(room) end

local role, partnerId = nil, nil -- role is "Owner" (being driven) or "Driver".
local watchingId = nil -- client-only camera spectate of a chamber teammate.
local syncExpiresAt = 0
local controls = nil
local suppressMovement = false
local function getControls()
    if controls then return controls end
    local playerScripts = player:FindFirstChild("PlayerScripts")
    local module = playerScripts and playerScripts:FindFirstChild("PlayerModule")
    if not module then return nil end
    local ok, result = pcall(function() return require(module):GetControls() end)
    if ok then controls = result end
    return controls
end
local function setControlsEnabled(enabled)
    suppressMovement = not enabled
    local c = getControls()
    if c then
        if enabled then c:Enable() else c:Disable() end
    end
end

local function updateHint()
    local level = levelsById[currentStage]
    local enabled = presentation.hints and not puzzleFinished and not puzzleSolved
    hintButton.Visible = enabled and (not showedHint or level.hints ~= nil)
    hint.Visible = enabled and showedHint
    hint.Text = level.hints and level.hints[math.max(hintTier, 1)]
        or (seamCrossed and "Across the seam! Reach the golden goal." or level.hint)
    hintButton.Text = showedHint and (hintTier >= 3 and "Show clue" or "Next hint")
        or (hintTier > 0 and "More hints" or "Show hint")
    hintButton.Position = UDim2.fromOffset(10, hint.Visible and 103 or 46)
    local height = hint.Visible and (hintButton.Visible and 140 or 104) or (hintButton.Visible and 82 or 51)
    header.Size = UDim2.fromOffset(header.Size.X.Offset, height)
end

local function showHint()
    if not presentation.hints then return end
    local level = levelsById[currentStage]
    if level.hints then
        hintTier = math.min(hintTier + 1, #level.hints)
        if hintTier == #level.hints then
            highlightClues(level, roomsFolder:FindFirstChild("SharedStage" .. currentStage), 4.5, true)
        end
    end
    showedHint = true
    hintSerial += 1
    local serial = hintSerial
    updateHint()
    presentation:animate(hint, 0, { TextTransparency = 0.35 })
    presentation:animate(hint, 0.18, { TextTransparency = 0 })
    task.delay(7, function()
        if serial == hintSerial then
            showedHint = false
            updateHint()
        end
    end)
end
hintButton.Activated:Connect(showHint)

local function updateControls()
    setControlsEnabled(role == nil and watchingId == nil and not shade.Visible and not settingsShade.Visible)
    controlBanner.Visible = role ~= nil or watchingId ~= nil
    touchDrive.Visible = role == "Driver" and UserInputService.TouchEnabled
    seamPill.Visible = levelsById[currentStage].mechanic == "Seam" and watchingId == nil
    stopButton.Text = watchingId and "EXIT" or "STOP"
    if role == "Driver" then
        bannerText.Text = "DRIVING " .. (Players:GetPlayerByUserId(partnerId) and Players:GetPlayerByUserId(partnerId).DisplayName or "FRIEND")
    elseif role == "Owner" then
        bannerText.Text = "FRIEND IS DRIVING"
    elseif watchingId then
        local target = Players:GetPlayerByUserId(watchingId)
        bannerText.Text = "WATCHING " .. (target and string.upper(target.DisplayName) or "PLAYER")
    end
    for k in pairs(touchKeys) do touchKeys[k] = false end
end

local page, pageSize = 1, 20
local lastSelection = -math.huge

local function requestLevel(id)
    if id and os.clock() - lastSelection >= 0.55 then
        lastSelection = os.clock()
        actionRemote:FireServer("SelectLevel", id)
    end
end

local completionId, completionNext, completionSerial
completionSerial = 0
local function hideCompletion()
    completionSerial += 1
    completionPanel.Visible = false
end
dismissCompletion.Activated:Connect(hideCompletion)
replay.Activated:Connect(function() requestLevel(completionId) end)
nextLevel.Activated:Connect(function() requestLevel(completionNext) end)

local function revealPanel(panel, scale)
    panel.Visible = true
    presentation:animate(scale, 0, { Scale = presentation.reduceMotion and 1 or 0.97 })
    presentation:animate(scale, 0.18, { Scale = 1 })
end

local function closePanel(panel, scale)
    if not panel.Visible then return end
    local tween = presentation:animate(scale, 0.1, { Scale = 0.97 })
    if tween then
        tween.Completed:Once(function(state)
            if state == Enum.PlaybackState.Completed then
                panel.Visible = false
                updateControls()
            end
        end)
    else
        panel.Visible = false
    end
end

local function setSettingsOpen(open)
    if open then
        roster.Visible = false
        hideCompletion()
        revealPanel(settingsShade, settingsScale)
    else
        closePanel(settingsShade, settingsScale)
    end
    updateControls()
end

settingsButton.Activated:Connect(function() setSettingsOpen(true) end)
closeSettings.Activated:Connect(function() setSettingsOpen(false) end)
local qualities = { "Low", "Medium", "High" }
local cameraChoices = { { 1, "Standard" }, { 0.7, "Slow" }, { 1.5, "Fast" } }
local cameraChoice = 1
option("Effects quality", 1, function() return qualities[presentation.quality] end, function()
    presentation.quality = presentation.quality % #qualities + 1
    presentation:applyQuality()
end)
option("Reduce motion", 2, function() return presentation.reduceMotion and "On" or "Off" end, function()
    presentation.reduceMotion = not presentation.reduceMotion
    presentation:applyQuality()
end)
local volumePercent = 60
option("Sound effects", 3, function() return volumePercent .. "%" end, function()
    volumePercent = (volumePercent + 20) % 120
    presentation.volume = volumePercent / 100
    presentation.soundGroup.Volume = presentation.volume
end)
option("Camera speed", 4, function() return cameraChoices[cameraChoice][2] end, function()
    cameraChoice = cameraChoice % #cameraChoices + 1
    presentation.cameraSpeed = cameraChoices[cameraChoice][1]
end)
option("Tutorial hints", 5, function() return presentation.hints and "On" or "Off" end, function()
    presentation.hints = not presentation.hints
    if not presentation.hints then
        showedHint = false
        presentation:clearHintOutlines()
    end
    updateHint()
end)

local function refreshLevels(resetScroll)
    for _, child in ipairs(levelRows:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    local pages = math.max(1, math.ceil(#availableLevels / pageSize))
    page = math.clamp(page, 1, pages)
    pageLabel.Text = page .. "/" .. pages
    previousPage.Visible = page > 1
    nextPage.Visible = page < pages
    continueLevel.Visible = furthestLevel ~= nil
    if not furthestLevel then
        levelSummary.Text = "Loading progress…"
    elseif allCompleted then
        levelSummary.Text = allCompletedMessage
    elseif not saveAvailable then
        levelSummary.Text = "Progress saving is unavailable this session."
    else
        levelSummary.Text = "Continue at Level " .. furthestLevel .. " or replay a completed level."
    end
    local first = (page - 1) * pageSize + 1
    for index = first, math.min(first + pageSize - 1, #availableLevels) do
        local id = availableLevels[index]
        local level = levelsById[id]
        local completed = completedLevels[id]
        local current = id == currentStage
        local unlocked = completed == true or id == furthestLevel
        local status = completed and "Completed · Replay" or (unlocked and "Unlocked" or "Locked")
        if current then status = completed and "Current · Completed" or "Current" end
        local row = button(levelRows, "Level" .. id, "", UDim2.new(1, -9, 0, 51), UDim2.fromOffset(0, 0),
            current and Color3.fromRGB(33, 79, 85) or P.navyLight)
        row.LayoutOrder = index
        row.AutoButtonColor, row.Interactable = unlocked, unlocked
        label(row, "Name", id .. "  " .. level.name, UDim2.new(1, -20, 0, 22),
            UDim2.fromOffset(10, 3), 14, unlocked and P.white or P.muted, true)
        label(row, "Status", status .. "  ·  " .. level.chapter, UDim2.new(1, -20, 0, 18),
            UDim2.fromOffset(10, 26), 12, unlocked and P.mint or P.muted)
        if unlocked then row.Activated:Connect(function() requestLevel(id) end) end
    end
    if resetScroll then levelRows.CanvasPosition = Vector2.zero end
end

local function refreshRoster()
    for _, obj in ipairs(scrolling:GetChildren()) do
        if obj:IsA("GuiObject") then obj:Destroy() end
    end
    local count = 0
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local stats = other:FindFirstChild("leaderstats")
            local stageStat = stats and stats:FindFirstChild("Stage")
            local sameStage = stageStat and stageStat.Value == currentStage
            if sameStage then
                count += 1
                local entry = frame(scrolling, "Member" .. other.UserId,
                    UDim2.new(1, -4, 0, 53), UDim2.fromOffset(0, 0), P.navyLight, 0.08)
                rounded(entry, 8)
                entry.LayoutOrder = count
                label(entry, "Name", other.DisplayName, UDim2.new(1, -12, 0, 20), UDim2.fromOffset(8, 2), 12, P.white, true)
                local controlButton = button(entry, "Drive", "LET DRIVE",
                    UDim2.new(0.60, -10, 0, 25), UDim2.fromOffset(6, 24))
                local watchButton = button(entry, "Watch", "WATCH",
                    UDim2.new(0.40, -4, 0, 25), UDim2.new(0.60, 0, 0, 24))
                controlButton.TextSize = 11
                watchButton.TextSize = 11
                controlButton.Activated:Connect(function()
                    if role or watchingId then
                        announce("Exit your current mode before requesting control.")
                    else
                        controlRemote:FireServer("Request", other.UserId)
                        roster.Visible = false
                    end
                end)
                watchButton.Activated:Connect(function()
                    if role then
                        announce("End Control Sync before watching a teammate.")
                    else
                        watchingId = other.UserId
                        cameraCFrame = nil
                        roster.Visible = false
                        updateControls()
                        announce("Watching " .. other.DisplayName .. ". Press EXIT to return.")
                    end
                end)
            end
        end
    end
    if count == 0 then
        local noPlayers = label(scrolling, "Empty", "No one else in this chamber yet.",
            UDim2.new(1, -4, 0, 45), UDim2.fromOffset(0, 0), 12, P.muted)
        noPlayers.TextWrapped = true
    end
    rosterInfo.Text = count .. " other player(s) in your chamber"
end

local function setSelectorOpen(open)
    if shade.Visible == open then return end
    if open then
        hideCompletion()
        revealPanel(shade, selectorScale)
        roster.Visible = false
        page = 1
        for index, id in ipairs(availableLevels) do
            if id == currentStage then
                page = math.ceil(index / pageSize)
                break
            end
        end
        refreshLevels(true)
    else
        closePanel(shade, selectorScale)
    end
    updateControls()
end

levelsButton.Activated:Connect(function() setSelectorOpen(true) end)
closeLevels.Activated:Connect(function() setSelectorOpen(false) end)
continueLevel.Activated:Connect(function() requestLevel(furthestLevel) end)
previousPage.Activated:Connect(function()
    page -= 1
    refreshLevels(true)
end)
nextPage.Activated:Connect(function()
    page += 1
    refreshLevels(true)
end)

friendsButton.Activated:Connect(function()
    roster.Visible = not roster.Visible
    if roster.Visible then refreshRoster() end
end)
stopButton.Activated:Connect(function()
    if watchingId then
        watchingId = nil
        cameraCFrame = nil
        updateControls()
        announce("Returned to your own character.")
    else
        controlRemote:FireServer("Stop")
    end
end)
pingButton.Activated:Connect(function()
    controlRemote:FireServer("Ping")
end)
accept.Activated:Connect(function()
    if incomingOwnerId then controlRemote:FireServer("Accept", incomingOwnerId) end
    incomingOwnerId = nil
    invite.Visible = false
end)
decline.Activated:Connect(function()
    if incomingOwnerId then controlRemote:FireServer("Decline", incomingOwnerId) end
    incomingOwnerId = nil
    invite.Visible = false
end)

local function rotate(direction)
    if shade.Visible or settingsShade.Visible then return end
    if watchingId then
        announce("Press EXIT to leave watch mode before rotating.")
        return
    end
    if role == "Owner" then
        announce("Your friend is steering. Press STOP to regain control.")
        return
    end
    actionRemote:FireServer("Rotate", direction)
end

local function interactPuzzle()
    if dialButton.Visible then actionRemote:FireServer("PuzzleInteract") end
end

dialButton.Activated:Connect(interactPuzzle)
left.Activated:Connect(function() rotate(-1) end)
right.Activated:Connect(function() rotate(1) end)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed or shade.Visible or settingsShade.Visible then return end
    if input.KeyCode == Enum.KeyCode.Q then
        rotate(-1)
    elseif input.KeyCode == Enum.KeyCode.E then
        rotate(1)
    elseif input.KeyCode == Enum.KeyCode.P then
        controlRemote:FireServer("Ping")
    elseif input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonX then
        interactPuzzle()
    end
end)

controlRemote.OnClientEvent:Connect(function(event, payload)
    if type(event) ~= "string" or typeof(payload) ~= "table" then return end
    if event == "Notice" then
        announce(payload.message or "")
    elseif event == "Invite" then
        if role then
            controlRemote:FireServer("Decline", payload.ownerId)
            return
        end
        incomingOwnerId = payload.ownerId
        presentation:cue("Invite")
        inviteText.Text = (payload.ownerName or "A player") .. " wants you to temporarily control their character. You can stop at any time."
        invite.Visible = true
        task.delay(payload.seconds or 20, function()
            if invite.Visible and incomingOwnerId == payload.ownerId then
                incomingOwnerId = nil
                invite.Visible = false
            end
        end)
    elseif event == "Started" then
        presentation:cue("Accept")
        setSettingsOpen(false)
        setSelectorOpen(false)
        if watchingId then watchingId = nil; cameraCFrame = nil end
        syncExpiresAt = os.clock() + (tonumber(payload.seconds) or 90)
        invite.Visible = false
        incomingOwnerId = nil
        roster.Visible = false
        role = payload.role
        partnerId = payload.partnerId
        updateControls()
        announce("Control Sync active — STOP to release.")
    elseif event == "Stopped" then
        role, partnerId = nil, nil
        syncExpiresAt = 0
        updateControls()
        announce(payload.message or "Control Sync ended.")
    elseif event == "Ping" then
        if typeof(payload.position) ~= "Vector3" or type(payload.senderName) ~= "string" then return end
        local marker = Instance.new("Part")
        marker.Name = "TeammatePing"
        marker.Size = Vector3.new(0.2, 0.2, 0.2)
        marker.Position = payload.position
        marker.Anchored = true
        marker.CanCollide = false
        marker.CanTouch = false
        marker.CanQuery = false
        marker.Transparency = 1
        marker.Parent = workspace
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "PingLabel"
        billboard.Adornee = marker
        billboard.AlwaysOnTop = true
        billboard.Size = UDim2.fromOffset(150, 43)
        billboard.MaxDistance = 150
        billboard.Parent = marker
        local pill = frame(billboard, "Pill", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 0.12)
        rounded(pill, 12, P.mint)
        local sender = label(pill, "Sender", "● " .. string.sub(payload.senderName, 1, 22) .. " PINGED HERE",
            UDim2.new(1, -12, 1, 0), UDim2.fromOffset(6, 0), 12, P.mint, true)
        sender.TextXAlignment = Enum.TextXAlignment.Center
        task.delay(2.8, function() if marker.Parent then marker:Destroy() end end)
    end
end)

stateRemote.OnClientEvent:Connect(function(data)
    if typeof(data) ~= "table" or typeof(data.focus) ~= "Vector3" then return end
    local previousStage = currentStage
    local changed = previousStage ~= data.stage
    local firstState = focus == nil
    local rotated = not firstState and not changed and currentView ~= data.view and not data.entered
    local wasAligned = seamLinked
    local discovered = data.puzzleSolved == true and (changed or not puzzleSolved)
    local turned = data.dialTurned == true and (changed or not dialTurned)
    local newlyCompletedAll = false
    if data.progression then
        local progress = data.progression
        availableLevels = progress.levels
        completedLevels = {}
        for _, id in ipairs(progress.completed) do completedLevels[id] = true end
        newlyCompletedAll = allCompleted == false and progress.allCompleted
        furthestLevel, allCompleted, saveAvailable = progress.furthest, progress.allCompleted, progress.saveAvailable
    end
    currentStage, currentView, focus = data.stage, data.view, data.focus
    seamStart = typeof(data.seamStart) == "Vector3" and data.seamStart or nil
    seamEnd = typeof(data.seamEnd) == "Vector3" and data.seamEnd or nil
    seamLinked, seamCrossed, puzzleFinished = data.seamLinked == true, data.seamCrossed == true, data.completed == true
    puzzleSolved, dialTurned = data.puzzleSolved == true, data.dialTurned == true
    updateLocalPuzzleAppearance(previousStage, rotated, discovered)
    if rotated then
        presentation:wash(P.mint, 0.93, 0.22)
        presentation:cue("Rotate")
    end
    if seamLinked and not wasAligned then presentation:cue("Align") end
    if changed or data.entered then
        showedHint = false
        hintTier = 0
        presentation:clearHintOutlines()
        hintSerial += 1
        cameraCFrame = nil
        orbitAngle = nil
        roster.Visible = false
        if watchingId then
            watchingId = nil
            updateControls()
        end
    end
    local level = levelsById[currentStage]
    if discovered then
        presentation:clearHintOutlines()
        highlightClues(level, roomsFolder:FindFirstChild("SharedStage" .. currentStage), 0.65, false)
        presentation:wash(P.mint, 0.94, 0.22)
        presentation:cue("Align")
        announce(level.puzzle.feedback)
    elseif turned then
        announce("Dial turned. Look through the observatory.")
    end
    chapterLabel.Text = string.upper(level.chapter)
    stageLabel.Text = currentStage .. "  ·  " .. level.name
    viewLabel.Text = "VIEW " .. (currentView + 1) .. " / 4"
    seamPill.Visible = level.mechanic == "Seam" and watchingId == nil
    updateHint()
    if data.entered then
        hideCompletion()
        setSelectorOpen(false)
        if changed then presentation:wash(P.navy, 0.66, 0.25) end
        presentation:cue("Enter")
    elseif data.progression and shade.Visible then
        refreshLevels(false)
    end
    if (firstState or changed) and not level.optionalHint then showHint() end
    if data.completion and levelsById[data.completion.id] then
        completionId, completionNext = data.completion.id, data.completion.successor
        completionName.Text = levelsById[completionId].name
        nextLevel.Visible = completionNext ~= nil
        presentation:cue("Complete")
        local room = roomsFolder:FindFirstChild("SharedStage" .. completionId)
        presentation:celebrate(room and room:FindFirstChild("GoalPad"), P.peach)
        hideCompletion()
        revealPanel(completionPanel, completionScale)
        local serial = completionSerial
        task.delay(12, function()
            if serial == completionSerial then hideCompletion() end
        end)
    end
    if newlyCompletedAll then announce(allCompletedMessage) end
    if roster.Visible then refreshRoster() end
end)

-- Match camera-position geometry in v0.2 Stage4 to preserve the illusion.
-- Spectate is a local-only alternate camera, not remote control.
-- Use a narrower FOV instead of moving Stage4's camera off its alignment ray.
RunService:BindToRenderStep("ParallaxCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if suppressMovement and not controls and role ~= "Owner" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:Move(Vector3.zero)
            humanoid.Jump = false
        end
    end
    if not focus then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    camera.CameraType = Enum.CameraType.Scriptable
    if watchingId then
        local target = Players:GetPlayerByUserId(watchingId)
        local stats = target and target:FindFirstChild("leaderstats")
        local targetStage = stats and stats:FindFirstChild("Stage")
        local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if not target or not targetStage or targetStage.Value ~= currentStage or not targetRoot then
            watchingId = nil
            cameraCFrame = nil
            updateControls()
            announce("Spectate ended: teammate left the chamber or respawned.")
        else
            local lookAt = targetRoot.Position + Vector3.new(0, 2, 0)
            local desiredWatch = CFrame.lookAt(lookAt + Vector3.new(16, 12, 16), lookAt)
            local alphaWatch = presentation.reduceMotion and 1 or 1 - math.exp(-dt * 6)
            cameraCFrame = cameraCFrame and cameraCFrame:Lerp(desiredWatch, alphaWatch) or desiredWatch
            camera.CFrame = cameraCFrame
            camera.Focus = CFrame.new(lookAt)
            camera.FieldOfView += (50 - camera.FieldOfView) * alphaWatch
            return
        end
    end
    local level = levelsById[currentStage]
    local theta = CameraProfile.angle(level, currentView)
    if orbitAngle and not presentation.reduceMotion then
        local difference = (theta - orbitAngle + math.pi) % (math.pi * 2) - math.pi
        if math.abs(difference) > 0.001 then
            theta = orbitAngle + difference * (1 - math.exp(-dt * (level.orbitSpeed or 10) * presentation.cameraSpeed))
        end
    end
    orbitAngle = theta
    cameraCFrame = CameraProfile.atAngle(level, focus, theta)
    camera.CFrame = cameraCFrame
    camera.Focus = CFrame.new(focus)
    local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
    camera.FieldOfView = CameraProfile.fov(level, aspect)
    if level.mechanic == "Seam" and seamStart and seamEnd then
        local a, visibleA = camera:WorldToViewportPoint(seamStart)
        local b, visibleB = camera:WorldToViewportPoint(seamEnd)
        if visibleA and visibleB then
            local gap = (Vector2.new(a.X,a.Y) - Vector2.new(b.X,b.Y)).Magnitude
            if seamCrossed then
                seamLabel.Text, seamLabel.TextColor3 = "SEAM CROSSED • FIND THE GOAL", P.mint
            elseif seamLinked and gap < 14 then
                seamLabel.Text, seamLabel.TextColor3 = "ALIGNED! STEP ON THE CYAN TILE", P.mint
            else
                seamLabel.Text, seamLabel.TextColor3 = string.format("ROTATE TO ALIGN • %.0f PX", gap), P.peach
            end
        else
            seamLabel.Text, seamLabel.TextColor3 = "LOOK FOR THE GOLD MARKERS", P.peach
        end
    end
end)

-- Drivers send input intent, never world positions; the server computes direction
-- from the authorized shared camera view and moves the target Humanoid.
local accumulator = 0
local displayedSeconds = -1
local lastDialPrompt = 0
RunService.Heartbeat:Connect(function(dt)
    local now = os.clock()
    if now - lastDialPrompt >= 0.1 then
        lastDialPrompt = now
        local config = levelsById[currentStage].puzzle
        local show = false
        if config and config.dial and not dialTurned and not puzzleFinished and not watchingId
            and role ~= "Owner" and not shade.Visible and not settingsShade.Visible then
            local room = roomsFolder:FindFirstChild("SharedStage" .. currentStage)
            local dial = room and room:FindFirstChild(config.dial, true)
            local subject = role == "Driver" and partnerId and Players:GetPlayerByUserId(partnerId) or player
            local root = subject.Character and subject.Character:FindFirstChild("HumanoidRootPart")
            show = dial ~= nil and root ~= nil and (dial.Position - root.Position).Magnitude <= 8
        end
        dialButton.Visible = show
    end
    if role then
        local remaining = math.max(0, math.ceil(syncExpiresAt - os.clock()))
        if remaining ~= displayedSeconds then
            displayedSeconds = remaining
            if role == "Driver" then
                bannerText.Text = "DRIVING • " .. remaining .. "S LEFT"
            elseif role == "Owner" then
                bannerText.Text = "FRIEND DRIVING • " .. remaining .. "S"
            end
        end
    else
        displayedSeconds = -1
    end
    if role ~= "Driver" then return end
    accumulator += dt
    if accumulator < 0.075 then return end
    accumulator = 0
    local function down(key, code)
        return not shade.Visible and not settingsShade.Visible and (touchKeys[key]
            or (UserInputService:GetFocusedTextBox() == nil and UserInputService:IsKeyDown(code)))
    end
    local x = (down("D",Enum.KeyCode.D) and 1 or 0) - (down("A",Enum.KeyCode.A) and 1 or 0)
    local z = (down("W",Enum.KeyCode.W) and 1 or 0) - (down("S",Enum.KeyCode.S) and 1 or 0)
    local jump = down("Space", Enum.KeyCode.Space)
    controlRemote:FireServer("Drive", x, z, jump)
end)

local function connectStageWatcher(other)
    task.spawn(function()
        local stats = other:WaitForChild("leaderstats", 12)
        local stageStat = stats and stats:WaitForChild("Stage", 12)
        if stageStat then
            stageStat.Changed:Connect(function()
                if roster.Visible then refreshRoster() end
            end)
        end
        if roster.Visible then refreshRoster() end
    end)
end
Players.PlayerAdded:Connect(connectStageWatcher)
Players.PlayerRemoving:Connect(function()
    if roster.Visible then task.defer(refreshRoster) end
end)
for _, other in ipairs(Players:GetPlayers()) do connectStageWatcher(other) end

local function updateSizes()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local screen = camera.ViewportSize
    local width = math.min(278, math.max(190, screen.X - 150))
    header.Size = UDim2.fromOffset(width, header.Size.Y.Offset)
    roster.Size = UDim2.fromOffset(math.min(265, screen.X-24), math.min(240, math.max(100, screen.Y-210)))
    roster.Position = UDim2.new(1, -math.min(265, screen.X-24)-12, 0, 173)
    local rotationY = UserInputService.TouchEnabled and -137 or -59
    left.Position = UDim2.new(1, -128, 1, rotationY)
    right.Position = UDim2.new(1, -65, 1, rotationY)
    if screen.X < 550 then
        header.Size = UDim2.fromOffset(math.min(222,screen.X-126), header.Size.Y.Offset)
        hint.TextSize = 11
        controlBanner.Size = UDim2.fromOffset(248, 43)
        bannerText.Size = UDim2.fromOffset(153, 40)
        stopButton.Position = UDim2.fromOffset(168, 6)
    else
        hint.TextSize = 12
        controlBanner.Size = UDim2.fromOffset(282, 43)
        bannerText.Size = UDim2.fromOffset(185, 40)
        stopButton.Position = UDim2.fromOffset(202, 6)
    end
end
updateSizes()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateSizes)
end
player.CharacterAdded:Connect(function()
    actionRemote:FireServer("Sync")
    task.defer(updateControls)
end)
actionRemote:FireServer("Sync")
