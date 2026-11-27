-- PARALLAX PATHS v1.1 Phase 1
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local registry = require(ReplicatedStorage:WaitForChild("ParallaxLevelRegistry"))
local CameraProfile = require(ReplicatedStorage:WaitForChild("ParallaxCameraProfile"))
local GravityShift = require(ReplicatedStorage:WaitForChild("ParallaxGravityShift"))
local ContinuousCamera=require(ReplicatedStorage.Continuous.Camera)
local ContinuousCatalogue=require(ReplicatedStorage.Continuous.OpticalCatalogue)
local ContinuousVisibility=require(ReplicatedStorage.Continuous.Visibility).new()
local ContinuousHold=require(ReplicatedStorage.Continuous.HoldPresentation).new()
local InputTrace = require(ReplicatedStorage:WaitForChild("ParallaxInputTrace"))
local Presentation = require(ReplicatedStorage:WaitForChild("ParallaxPresentation"))
local OperationsUI = require(ReplicatedStorage:WaitForChild("ParallaxOperationsUI"))
local Interface = require(ReplicatedStorage:WaitForChild("ParallaxInterface"))
local levelsById = {}
for _, level in ipairs(registry) do levelsById[level.id] = level end
local emptyContent = #registry == 0
if emptyContent then levelsById[0] = require(ReplicatedStorage.Continuous.Development).profile end

local player = Players.LocalPlayer
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")
local controlRemote = remoteFolder:WaitForChild("ControlSync")
local operationsRemote = remoteFolder:WaitForChild("Operations")
local cameraRemote=remoteFolder:WaitForChild("SyncCamera")
local SyncCamera=require(ReplicatedStorage:WaitForChild("ParallaxSyncCamera"))
local sharedCamera=SyncCamera.new()
local cameraBroadcast=false
local cameraSequence=0
local watchedBy=""

local interactionGate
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
gui.IgnoreGuiInset = false
gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("ParallaxHUD")
if oldGui then oldGui:Destroy() end -- Prevent double HUD on live-sync restart.
gui.Parent = playerGui
local scrim = Interface.scrim(gui)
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
    b.AutoButtonColor, b.Selectable = true, true
    rounded(b, 10, P.mint)
    b.Parent = parent
    Interface.buttonFeedback(b, presentation)
    if text == "Close" or text == "Back" then
        b.Text = ""
        local icon = Interface.icon(b, text, P.white, 19, UDim2.fromScale(0.5, 0.5))
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
    end
    b.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(b) then return end
        presentation:cue("Button")
    end)
    return b
end

local function gradient(panel)
    local wash = Instance.new("UIGradient")
    wash.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(161, 183, 224))
    wash.Rotation = 90
    wash.Parent = panel
end

local safeRoot = frame(gui, "SafeArea", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
local hud = frame(safeRoot, "Gameplay", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
local dialogs = frame(safeRoot, "Dialogs", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
dialogs.ZIndex = 2
local ops = OperationsUI.new(dialogs, operationsRemote, { frame = frame, rounded = rounded,
    button = button, label = label, palette = P })

local topGui = Instance.new("ScreenGui")
topGui.Name = "ParallaxTopbar"
topGui.ResetOnSpawn = false
topGui.DisplayOrder = gui.DisplayOrder
topGui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
topGui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
topGui.Parent = playerGui
gui.Destroying:Once(function() topGui:Destroy() end)

local topArea = frame(topGui, "AvailableTopbar", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
local dock = frame(topArea, "Navigation", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)

local function shortcutGroup(name)
    local group = frame(dock, name, UDim2.fromOffset(0, 0), UDim2.fromOffset(0, 0), P.navy, 1)
    group.AnchorPoint = Vector2.new(0, 0.5)
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Parent = group
    return group, layout
end
local beforeLevel, beforeLayout = shortcutGroup("LeftShortcuts")
local afterLevel, afterLayout = shortcutGroup("RightShortcuts")

local shortcutTooltip = label(hud, "ShortcutTooltip", "", UDim2.fromOffset(94, 24), UDim2.fromOffset(0, 0), 11, P.white, true)
shortcutTooltip.BackgroundColor3, shortcutTooltip.BackgroundTransparency = P.navy, 0.08
shortcutTooltip.TextXAlignment, shortcutTooltip.Visible, shortcutTooltip.ZIndex = Enum.TextXAlignment.Center, false, 5
shortcutTooltip.TextTruncate = Enum.TextTruncate.None
rounded(shortcutTooltip, 7)
local shortcuts = {}
local function shortcut(group, name, caption, iconKind)
    local action = button(group, name, "", UDim2.fromOffset(40, 40), UDim2.fromOffset(0, 0))
    action.LayoutOrder = #shortcuts + 1
    action:SetAttribute("IconOnly", true)
    action:SetAttribute("Tooltip", caption)
    action.AutoButtonColor = false
    local icon = Interface.icon(action, iconKind, P.mint, 36, UDim2.fromScale(0.5, 0.5))
    icon.AnchorPoint = Vector2.one / 2
    table.insert(shortcuts, { button = action, icon = icon })
    local function showTooltip()
        if gui:GetAttribute("HoverTooltips") == false or UserInputService.PreferredInput == Enum.PreferredInput.Touch then return end
        local point = action.AbsolutePosition - safeRoot.AbsolutePosition
        local text = action:GetAttribute("Tooltip") or caption
        if not action.Interactable then text ..= " (unavailable)" end
        local width = math.min(math.max(94, #text * 7 + 16), safeRoot.AbsoluteSize.X)
        local x = math.clamp(point.X + action.AbsoluteSize.X / 2 - width / 2, 0, math.max(0, safeRoot.AbsoluteSize.X - width))
        shortcutTooltip.Text, shortcutTooltip.Size = text, UDim2.fromOffset(width, 24)
        shortcutTooltip.Position = UDim2.fromOffset(x, math.clamp(point.Y + action.AbsoluteSize.Y + 6, 0, math.max(0, safeRoot.AbsoluteSize.Y - 24)))
        shortcutTooltip.Visible = true
    end
    local function hideTooltip() shortcutTooltip.Visible = false end
    action.MouseEnter:Connect(showTooltip)
    action.MouseLeave:Connect(hideTooltip)
    action.SelectionGained:Connect(showTooltip)
    action.SelectionLost:Connect(hideTooltip)
    action.Activated:Connect(hideTooltip)
    hud:GetPropertyChangedSignal("Visible"):Connect(hideTooltip)
    return action
end
local rewardsButton = shortcut(beforeLevel, "DailyRewards", "Daily Rewards", "Gift")
local shopButton = shortcut(beforeLevel, "Shop", "Shop", "Shop")
local syncButton = shortcut(beforeLevel, "Sync", "Sync", "Friends")
local settingsButton = shortcut(afterLevel, "Settings", "Settings", "Settings")
local hintButton = shortcut(afterLevel, "Hint", "Hint", "Hint")
local skipButton = shortcut(afterLevel, "QuickSkip", "Skip", "Skip")
skipButton.Interactable = false
skipButton.Selectable = false

local currency = button(hud, "Gleams", "", UDim2.fromOffset(110, 36), UDim2.new(1, -8, 0, 6))
currency.AnchorPoint = Vector2.new(1, 0)
currency:SetAttribute("ShowLock", false)
currency:SetAttribute("HUDControl", true)
currency.AutoButtonColor = false
local currencyIcon = Interface.icon(currency, "Gem", P.peach, 32, UDim2.new(0, 3, 0.5, 0))
currencyIcon.AnchorPoint = Vector2.new(0, 0.5)
local currencyText = label(currency, "Balance", "Loading", UDim2.new(1, -47, 1, 0), UDim2.fromOffset(39, 0), 14, P.white, true)
currency.Interactable, currency.Selectable = false, false

local levelNav = frame(dock, "LevelNavigation", UDim2.fromOffset(144, 40), UDim2.fromScale(0.5, 0.5), P.navy, 1)
levelNav.AnchorPoint = Vector2.new(0.5, 0.5)
rounded(levelNav, 10)
local prevStage = button(levelNav, "PreviousLevel", "", UDim2.fromOffset(32, 40), UDim2.fromOffset(0, 0))
local levelsButton = button(levelNav, "CurrentLevel", "Level 1", UDim2.new(1, -64, 1, 0), UDim2.fromOffset(32, 0))
local nextStage = button(levelNav, "NextLevel", "", UDim2.fromOffset(32, 40), UDim2.new(1, -32, 0, 0))
levelsButton:SetAttribute("HUDControl", true)
levelsButton.AutoButtonColor = false
for index, arrow in { prevStage, nextStage } do
    arrow:SetAttribute("IconOnly", true)
    arrow.AutoButtonColor = false
    local icon = Interface.icon(arrow, index == 1 and "Left" or "Right", P.mint, 30, UDim2.fromScale(0.5, 0.5))
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
end

local overflow = Instance.new("ScrollingFrame")
overflow.Name = "ShortcutOverflow"
overflow.BackgroundTransparency = 1
overflow.BorderSizePixel = 0
overflow.ScrollingDirection = Enum.ScrollingDirection.X
overflow.ScrollBarThickness = 3
overflow.Visible = false
overflow.Parent = hud

local hintArea = frame(hud, "Hints", UDim2.fromOffset(218, 0), UDim2.fromOffset(8, 6), P.navy, 1)
hintArea.AutomaticSize = Enum.AutomaticSize.Y
local hintLayout = Instance.new("UIListLayout")
hintLayout.SortOrder, hintLayout.Padding, hintLayout.Parent = Enum.SortOrder.LayoutOrder, UDim.new(0, 6), hintArea

local rail = frame(hud, "PuzzleControls", UDim2.fromOffset(218, 0), UDim2.new(1, -8, 0, 64), P.navy, 1)
rail.AnchorPoint = Vector2.new(1, 0)
rail.AutomaticSize = Enum.AutomaticSize.Y
local railLayout = Instance.new("UIListLayout")
railLayout.SortOrder, railLayout.Padding = Enum.SortOrder.LayoutOrder, UDim.new(0, 6)
railLayout.HorizontalAlignment, railLayout.Parent = Enum.HorizontalAlignment.Right, rail

local rotation = frame(hud, "Rotation", UDim2.fromOffset(44, 120), UDim2.new(1, -14, 0.5, 0), P.navy, 1)
rotation.AnchorPoint = Vector2.new(1, 0.5)
local hintCard = frame(hintArea, "HintCard", UDim2.new(1, 0, 0, 0), UDim2.fromOffset(0, 0), P.navy, 0.09)
hintCard.LayoutOrder, hintCard.AutomaticSize, hintCard.Visible = 6, Enum.AutomaticSize.Y, false
rounded(hintCard, 10, P.mint)
local hint = label(hintCard, "Hint", "", UDim2.new(1, -20, 0, 0), UDim2.fromOffset(10, 0), 12, P.white)
hint.AutomaticSize, hint.TextWrapped, hint.TextTruncate = Enum.AutomaticSize.Y, true, Enum.TextTruncate.None
local hintPadding = Instance.new("UIPadding")
hintPadding.PaddingTop, hintPadding.PaddingBottom, hintPadding.Parent = UDim.new(0, 8), UDim.new(0, 8), hintCard

local pingButton = button(dialogs, "PingButton", "Ping", UDim2.fromOffset(58, 30), UDim2.fromOffset(0, 0))
pingButton.TextSize = 12
local seamPill = frame(rail, "SeamStatus", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 0), P.navy, 0.07)
rounded(seamPill, 10, P.peach)
seamPill.LayoutOrder, seamPill.Visible = 4, false
local seamLabel = label(seamPill, "Info", "TURN TO ALIGN", UDim2.new(1, -14, 1, 0), UDim2.fromOffset(7, 0), 12, P.peach, true)
seamLabel.TextXAlignment = Enum.TextXAlignment.Center

local gravity = { driveStick = Vector2.zero }

local controlBanner = frame(rail, "SyncBanner", UDim2.new(1, 0, 0, 48), UDim2.fromOffset(0, 0), P.navy, 0.06)
controlBanner.LayoutOrder = 2
rounded(controlBanner, 10, P.mint)
controlBanner.Visible = false
local bannerText = label(controlBanner, "Status", "SYNC ACTIVE", UDim2.new(1, -96, 1, 0), UDim2.fromOffset(9, 0), 12, P.white, true)
local stopButton = button(controlBanner, "Stop", "Stop Drive", UDim2.fromOffset(82, 44), UDim2.new(1, -86, 0, 2), Color3.fromRGB(130, 56, 73))

local shade = frame(dialogs, "LevelSelector", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0),
    Color3.fromRGB(10, 18, 34), 1)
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
local closeLevels = button(selector, "Close", "Close", UDim2.fromOffset(66, 44), UDim2.new(1, -80, 0, 7))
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

local settingsShade = frame(dialogs, "Settings", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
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
local closeSettings = button(settings, "Close", "Close", UDim2.fromOffset(66, 44), UDim2.new(1, -80, 0, 5))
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
    if interactionGate and interactionGate:intercept(row) then return end
        change()
        refresh()
    end)
    refresh()
    return refresh
end

local completionPanel = frame(dialogs, "Completion", UDim2.new(1, -24, 0, 152), UDim2.fromScale(0.5, 0.5))
completionPanel.AnchorPoint = Vector2.new(0.5, 0.5)
completionPanel.Visible, completionPanel.ZIndex = false, 19
local completionLimit = Instance.new("UISizeConstraint")
completionLimit.MaxSize = Vector2.new(400, 152)
completionLimit.Parent = completionPanel
rounded(completionPanel, 15, P.peach)
gradient(completionPanel)
local completionScale = Instance.new("UIScale")
completionScale.Parent = completionPanel
local completionTitle = label(completionPanel, "Title", "LEVEL COMPLETE", UDim2.new(1, -72, 0, 20),
    UDim2.fromOffset(12, 8), 12, P.peach, true)
local completionName = label(completionPanel, "Level", "", UDim2.new(1, -24, 0, 54), UDim2.fromOffset(12, 34), 15, P.white, true)
completionName.TextWrapped = true
completionName.TextTruncate = Enum.TextTruncate.None
local dismissCompletion = button(completionPanel, "Dismiss", "Close", UDim2.fromOffset(58, 44), UDim2.new(1, -68, 0, 3))
local replay = button(completionPanel, "Replay", "Replay", UDim2.fromOffset(104, 44), UDim2.fromOffset(12, 96))
local completionLevels = button(completionPanel, "Levels", "Levels", UDim2.fromOffset(104, 44),
    UDim2.new(1, -116, 0, 96), Color3.fromRGB(101, 69, 38))

local toast = frame(safeRoot, "Toast", UDim2.new(1, -16, 0, 40), UDim2.new(0.5, 0, 1, -8), P.navy, 0.04)
toast.AnchorPoint = Vector2.new(0.5, 1)
local toastLimit = Instance.new("UISizeConstraint")
toastLimit.MaxSize, toastLimit.Parent = Vector2.new(324, 40), toast
rounded(toast, 10, P.mint)
toast.Visible = false
toast.ZIndex = 25
local toastText = label(toast, "Message", "", UDim2.new(1, -16, 1, 0), UDim2.fromOffset(8, 0), 12, P.white)
toastText.TextXAlignment = Enum.TextXAlignment.Center
toastText.TextWrapped = true
toastText.TextTruncate = Enum.TextTruncate.None
local toastSerial = 0
local arrival = require(ReplicatedStorage:WaitForChild("ParallaxLevelArrival")).new(safeRoot,
    function() return presentation.reduceMotion end)
local completionBanner = require(ReplicatedStorage.ParallaxLevelArrival).new(safeRoot,
    function() return presentation.reduceMotion end, true)
local pendingArrival, lastCompletionKey
local arrivalStage
local requestedArrival
local chatWindow = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
local chatInput = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")

local function chatClearance()
    local area = safeRoot.AbsoluteSize
    local right, bottom = 0, 0
    for _, config in pairs({ chatWindow, chatInput }) do
        if config.Enabled then
            local edge = config.AbsolutePosition + config.AbsoluteSize - safeRoot.AbsolutePosition
            right, bottom = math.max(right, edge.X), math.max(bottom, edge.Y)
        end
    end
    -- Keep the same clearance when the native window is collapsed or still initializing.
    return math.min(area.X, math.max(area.X * 0.4 + 8, right) + 12),
        math.min(area.Y, math.max(area.Y * 0.3, bottom) + 12)
end

local function placeToast()
    local bottom = scrim.Enabled and 6 or 62
    toast.Position = UDim2.new(0.5, 0, 1, -bottom)
    local area = safeRoot.AbsoluteSize
    arrival:layout(area, UserInputService.PreferredInput == Enum.PreferredInput.Touch, rotation.AbsoluteSize.X)
    arrival:suppress(scrim.Enabled or GuiService.MenuIsOpen)
    completionBanner:layout(area, UserInputService.PreferredInput == Enum.PreferredInput.Touch, rotation.AbsoluteSize.X)
    completionBanner:suppress(scrim.Enabled or GuiService.MenuIsOpen)
    local gutter = toast.Visible and scrim.Enabled and area.Y >= 260 and 48 or 0
    dialogs.Position = UDim2.fromOffset(0, gutter)
    dialogs.Size = UDim2.new(1, 0, 1, -2 * gutter)
end
toast:GetPropertyChangedSignal("Visible"):Connect(placeToast)
local completionToastUntil = 0
local function announce(message, duration, accent)
    if interactionGate and interactionGate.key then return end
    if not duration and os.clock() < completionToastUntil then return end
    arrival:cancel()
    completionBanner:cancel()
    pendingArrival = nil
    toastSerial += 1
    local serial = toastSerial
    toastText.Text = tostring(message)
    toastText.TextColor3 = accent or P.white
    toast.UIStroke.Color = accent or P.mint
    toast.Visible = true
    presentation:animate(toast, 0, { BackgroundTransparency = 0.24 })
    presentation:animate(toast, 0.18, { BackgroundTransparency = 0.04 })
    task.delay(duration or 3.2, function()
        if toastSerial == serial then toast.Visible = false end
    end)
end
ops.onMessage = announce

-- Hidden roster. Its size and position adapt to small screens.
local friendsShade = frame(dialogs, "Sync", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
friendsShade.Active, friendsShade.ZIndex = true, 21
local roster = frame(friendsShade, "SyncPanel", UDim2.new(1, -24, 1, -24), UDim2.fromScale(0.5, 0.5), P.navy)
roster.AnchorPoint = Vector2.new(0.5, 0.5)
local rosterLimit = Instance.new("UISizeConstraint")
rosterLimit.MaxSize, rosterLimit.Parent = Vector2.new(420, 320), roster
pingButton.Parent = roster
pingButton.Position = UDim2.new(1, -142, 0, 7)
local closeFriends = button(roster, "Close", "Close", UDim2.fromOffset(64, 44), UDim2.new(1, -75, 0, 3))
local rosterStop = button(roster, "StopDrive", "Stop Drive", UDim2.fromOffset(82, 34), UDim2.new(1, -230, 0, 5))
rosterStop.Visible = false
rounded(roster, 13, P.mint)
friendsShade.Visible = false
label(roster, "RosterTitle", "Sync", UDim2.new(1, -152, 0, 33), UDim2.fromOffset(11, 6), 19, P.white, true)
local rosterInfo = label(roster, "RosterHint", "Optional help from players in your chamber", UDim2.new(1, -16, 0, 18), UDim2.fromOffset(11, 31), 11, P.muted)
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

local invite = frame(dialogs, "Invitation", UDim2.new(1, -24, 0, 160), UDim2.fromScale(0.5, 0.5), P.navy, 0)
invite.ZIndex, invite.AnchorPoint = 24, Vector2.new(0.5, 0.5)
local inviteLimit = Instance.new("UISizeConstraint")
inviteLimit.MaxSize, inviteLimit.Parent = Vector2.new(310, 160), invite
rounded(invite, 15, P.mint)
invite.Visible = false
label(invite, "Title", "DRIVE REQUEST", UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 11), 16, P.white, true)
local inviteText = label(invite, "Body", "", UDim2.new(1, -24, 0, 59), UDim2.fromOffset(12, 43), 13, P.muted)
inviteText.TextWrapped = true
inviteText.TextTruncate = Enum.TextTruncate.None
local decline = button(invite, "Decline", "Decline", UDim2.new(0.5, -16, 0, 44), UDim2.fromOffset(12, 106), Color3.fromRGB(111, 53, 73))
local accept = button(invite, "Accept", "Allow Drive", UDim2.new(0.5, -16, 0, 44), UDim2.new(0.5, 4, 0, 106), Color3.fromRGB(33, 115, 102))
local incomingOwnerId = nil
local refreshNavigation, refreshRoster

local function closeOtherModals(keep)
    if keep ~= invite and invite.Visible and incomingOwnerId then
        controlRemote:FireServer("Decline", incomingOwnerId)
        incomingOwnerId = nil
    end
    for _, panel in { shade, settingsShade, friendsShade, ops.overlay, invite, completionPanel } do
        if panel ~= keep then panel.Visible = false end
    end
end
ops.onOpening = function()
    closeOtherModals(ops.overlay)
    completionPanel.Visible = false
end

local currentStage, currentView = if emptyContent then 0 else registry[1].id, 0
completionBanner.onFinished = function()
    completionToastUntil = 0
    local level = pendingArrival
    pendingArrival = nil
    if level and level.id == currentStage and not (interactionGate and interactionGate.key) then arrival:show(level) end
end
local focus
local cameraRig = { obstacles = RaycastParams.new() }
cameraRig.obstacles.FilterType = Enum.RaycastFilterType.Include
cameraRig.obstacles.RespectCanCollide = true

function cameraRig.reset()
    gravity.moveProbe = nil
    cameraRig.aim, cameraRig.angle, cameraRig.roll = nil, nil, nil
    cameraRig.clearance, cameraRig.lift = nil, nil
    cameraRig.root, cameraRig.position, cameraRig.profile = nil, nil, nil
    if cameraRig.room then
        cameraRig.room = nil
        cameraRig.obstacles.FilterDescendantsInstances = {}
    end
end
local seamStart, seamEnd = nil, nil
local seamLinked, seamCrossed, puzzleFinished = false, false, false
local availableLevels, completedLevels, skippedLevels = {}, {}, {}
local furthestLevel, allCompleted, saveAvailable
local tutorial
local tutorialStatuses = {}
local showedHint = false
local hintTier = 0
local paidHintText
local routeActive, dialTurned = false, false
local hintSerial, lastStateRevision = 0, 0
local routeOutlines = {}
local allCompletedMessage = "You've completed all available levels! More puzzles coming soon."

-- Shared rooms are only the geometry. POV visuals and seam colors are PRIVATE.
-- Server collision groups independently enforce which bridges each player can use.
local roomsFolder = workspace:WaitForChild("ParallaxRooms")
local AMBER = Color3.fromRGB(255, 168, 105)
local CYAN = Color3.fromRGB(83, 245, 217)
local dialInteraction = {
    driveButton = button(rail, "PuzzleInteract", "", UDim2.fromOffset(146, 44), UDim2.fromOffset(0, 0)),
}
dialInteraction.driveButton.LayoutOrder, dialInteraction.driveButton.Visible = 3, false
Interface.icon(dialInteraction.driveButton, "Interact", P.mint, 17, UDim2.new(0, 8, 0.5, -8))
dialInteraction.caption = label(dialInteraction.driveButton, "Action", "", UDim2.new(1, -31, 1, 0),
    UDim2.fromOffset(28, 0), 12, P.white, true)
dialInteraction.caption.TextXAlignment = Enum.TextXAlignment.Center

local function highlightRoute(level, room)
    if not room then return end
    for _, name in level.puzzle.clues or {} do
        local feature = room:FindFirstChild(name, true)
        local outline = feature and presentation:glow(feature, P.mint, 0.65, false)
        if outline then table.insert(routeOutlines, outline) end
    end
end

local function updateRoomAppearance(room, reveal)
    if not room:IsA("Model") then return end
    local id = room:GetAttribute("ParallaxLevelId")
    local active = id == currentStage
    local level = levelsById[id]
    local config = level and level.puzzle
    if id and not active then
        for _,p in room:GetDescendants() do if p:IsA("BasePart") and p:GetAttribute("ContinuousRoute") then p.LocalTransparencyModifier=1 end end
    end
    if config then
        for _, groupName in { config.route, "PerspectiveRouteTrim" } do
            local geometry = room:FindFirstChild(groupName)
            if geometry then
                for _, part in geometry:GetChildren() do
                    if part:IsA("BasePart") and not part:GetAttribute("ContinuousRoute") then
                        presentation:bridge(part, active and routeActive)
                        part.Transparency = 0
                    end
                end
            end
        end
        local rotor = config.rotor and room:FindFirstChild(config.rotor)
        if rotor and rotor.PrimaryPart then
            presentation:turnRotor(rotor, active and dialTurned and config.turn or 0, config.turnDuration)
        end
        return
    end
    for _, part in room:GetDescendants() do
        if part:IsA("BasePart") then
            local requiredView = part:GetAttribute("RequiredView")
            if typeof(requiredView) == "number" then
                local visible = active and requiredView == currentView
                presentation:bridge(part, visible, reveal and not (level and level.opticalBridges))
                if visible and reveal and not (level and level.opticalBridges) then
                    presentation:glow(part, P.mint, 0.45)
                end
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

local function updateLocalPuzzleAppearance(previousStage, rotated)
    local active = roomsFolder:FindFirstChild("SharedStage" .. currentStage)
    if active then
        updateRoomAppearance(active, rotated)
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
local watchingId = nil -- server-authorized observation.
function cameraRig.clearWatch()
    watchingId = nil
    sharedCamera:clear()
    cameraRig.watchedCharacter, cameraRig.watcherCharacter = nil, nil
    cameraRig.reset()
end
local syncExpiresAt = 0
local controls = nil
local suppressMovement = false
local function getControls()
    if controls then return controls end
    local playerScripts = player:FindFirstChild("PlayerScripts")
    local module = playerScripts and playerScripts:FindFirstChild("PlayerModule")
    if module then
        local ok, result = pcall(function() return require(module):GetControls() end)
        if ok then controls = result end
    else
        -- Current Roblox player scripts expose a public enable flag and native
        -- input actions, rather than PlayerScripts.PlayerModule:GetControls().
        local ok, api = pcall(function() return require("@rbx/PlayerModule") end)
        local native = game:GetService("StarterPlayer"):FindFirstChild("PlayerModule")
        local contexts = player:FindFirstChild("InputContexts") or (native and native:FindFirstChild("InputContexts"))
        local character = contexts and contexts:FindFirstChild("CharacterContext")
        local move = character and character:FindFirstChild("MoveAction")
        local jump = character and character:FindFirstChild("JumpAction")
        if ok and api.ControlModule and move and jump then
            controls = {
                Enable = function() api.ControlModule.Enabled = true end,
                Disable = function() api.ControlModule.Enabled = false end,
                GetMoveVector = function()
                    local motion = move:GetState()
                    return Vector3.new(motion.X, 0, -motion.Y)
                end,
                GetJumpState = function() return jump:GetState() end,
            }
        end
    end
    return controls
end
local function setControlsEnabled(enabled)
    gravity.controlsAllowed = enabled
    enabled = enabled and not gravity.dragging
    suppressMovement = not enabled
    local c = getControls()
    if c then
        if enabled then c:Enable() else c:Disable() end
    end
end

function gravity.refresh()
    if gravity.legacySphere then gravity.legacySphere:refresh() end
    if gravity.continuousSphere then gravity.continuousSphere:refresh() end
end

local function updateHint()
    local level = levelsById[currentStage]
    local paid = currentStage >= 9
    local enabled = currentStage >= 1 and currentStage <= 3 or (currentStage ~= 0 and currentStage ~= 4 and presentation.hints and not puzzleFinished and not routeActive)
    hintButton.Interactable, hintButton.Selectable = enabled, enabled
    hintCard.Visible = enabled and showedHint and currentStage > 4
    local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
    local tutorial = touch and level.touchTutorial or level.tutorial
    local freeHint = level.hintSteps and level.hintSteps[hintTier] or tutorial or level.hint
    hint.Text = paidHintText or (seamCrossed and "Across the seam! Reach the golden goal." or freeHint)
    local cost = ops.state.stage == currentStage and ops.state.hintCost
    hintButton:SetAttribute("Tooltip", currentStage == 4 and "Hints coming later" or currentStage <= 3 and "Replay tutorial" or (paid and cost and ("Hint: " .. cost .. " tickets") or "Hint"))
end

local function displayHint()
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
local function showHint()
    if currentStage == 0 or currentStage == 4 then return end
    if tutorial and currentStage <= 3 and not watchingId and not role then
        tutorial:start(currentStage, true)
        return
    end
    if not presentation.hints then return end
    if currentStage >= 9 then
        ops:hint(currentStage, math.min(hintTier + 1, 3))
    else
        local steps = levelsById[currentStage].hintSteps
        if steps then hintTier = math.min(hintTier + 1, #steps) end
        displayHint()
    end
end
hintButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(hintButton) then return end
    showHint()
end)
ops.onHint = function(stage, payload)
    if stage ~= currentStage or not presentation.hints or puzzleFinished or routeActive then return end
    hintTier, paidHintText = payload.tier, payload.text
    local room = roomsFolder:FindFirstChild("SharedStage" .. stage)
    if room and payload.clues then
        for _, name in payload.clues do
            local part = room:FindFirstChild(name, true)
            if part then presentation:glow(part, P.mint, 4.5, true) end
        end
    end
    displayHint()
end

function dialInteraction.clear()
    if dialInteraction.prompt then dialInteraction.prompt:Destroy() end
    if dialInteraction.highlight then dialInteraction.highlight:Destroy() end
    dialInteraction.dial, dialInteraction.prompt, dialInteraction.highlight = nil, nil, nil
    dialInteraction.inRange = false
    dialInteraction.driveButton.Visible = false
end

function dialInteraction.request()
    dialInteraction.update()
    if dialInteraction.inRange then actionRemote:FireServer("PuzzleInteract") end
end

function dialInteraction.update()
    local config = levelsById[currentStage].puzzle
    local driving = role == "Driver"
    if not config or not config.dial or watchingId or role == "Owner" or (puzzleFinished and not driving)
        or scrim.Enabled or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox()
        or (chatInput and chatInput.IsFocused) then
        dialInteraction.clear()
        return
    end
    local room = roomsFolder:FindFirstChild("SharedStage" .. currentStage)
    local dial = room and room:FindFirstChild(config.dial, true)
    local subject = player
    if driving then subject = partnerId and Players:GetPlayerByUserId(partnerId) end
    local character = subject and subject.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not (dial and root and humanoid and humanoid.Health > 0) then
        dialInteraction.clear()
        return
    end

    if dialInteraction.dial ~= dial or dialInteraction.driving ~= driving then
        dialInteraction.clear()
        dialInteraction.dial, dialInteraction.driving = dial, driving
        local outline = Instance.new("Highlight")
        outline.Name = "DialInteractionHighlight"
        outline.Adornee, outline.DepthMode = dial, Enum.HighlightDepthMode.Occluded
        outline.FillColor, outline.OutlineColor = P.peach, P.mint
        outline.FillTransparency, outline.OutlineTransparency = 0.85, 0.24
        outline.Enabled, outline.Parent = false, dial
        dialInteraction.highlight = outline
        if not driving then
            local prompt = Instance.new("ProximityPrompt")
            prompt.Name, prompt.ObjectText = "RotateTower", "Bronze Dial"
            prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.G, Enum.KeyCode.ButtonX
            prompt.MaxActivationDistance, prompt.HoldDuration = config.interactionDistance, 0
            prompt.RequiresLineOfSight, prompt.ClickablePrompt = false, true
            prompt.Exclusivity, prompt.Style = Enum.ProximityPromptExclusivity.OnePerButton, Enum.ProximityPromptStyle.Default
            prompt.ActionText, prompt.UIOffset = "Rotate Tower", Vector2.new(0, -26)
            prompt.Enabled = false
            prompt.PromptShown:Connect(function() if outline.Parent then outline.Enabled = true end end)
            prompt.PromptHidden:Connect(function() if outline.Parent then outline.Enabled = false end end)
            prompt.Triggered:Connect(function(actor)
                if actor == player and dialInteraction.prompt == prompt then dialInteraction.request() end
            end)
            dialInteraction.prompt = prompt
            prompt.Parent = dial
        end
    end

    local near = (root.Position - dial.Position).Magnitude <= config.interactionDistance
    local actionText = dialTurned and "Reset Tower" or "Rotate Tower"
    dialInteraction.inRange = near
    local prompt = dialInteraction.prompt
    if prompt then
        prompt.ActionText = actionText
        prompt.Enabled = near
        if not near then dialInteraction.highlight.Enabled = false end
    else
        -- Native proximity uses the local avatar. Drive needs the assisted avatar's reach.
        local input = UserInputService.PreferredInput
        local suffix = input == Enum.PreferredInput.Gamepad and "  ·  X"
            or (input == Enum.PreferredInput.Touch and "" or "  ·  G")
        dialInteraction.caption.Text = actionText .. suffix
        dialInteraction.driveButton.Visible = near
        dialInteraction.highlight.Enabled = near
    end
end

local function updateControls()
    local modal = shade.Visible or settingsShade.Visible
        or friendsShade.Visible or ops.overlay.Visible or invite.Visible or completionPanel.Visible
    local wasModal = scrim.Enabled
    scrim.Enabled = modal
    hud.Visible = not modal and not GuiService.MenuIsOpen
    topGui.Enabled = hud.Visible
    if modal then shortcutTooltip.Visible = false end
    placeToast()
    if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and not GuiService.MenuIsOpen then
        local target = (shade.Visible and closeLevels)
            or (settingsShade.Visible and closeSettings) or (friendsShade.Visible and closeFriends)
            or (ops.overlay.Visible and ops.closeButton) or (invite.Visible and decline)
            or (completionPanel.Visible and completionLevels) or (wasModal and levelsButton)
        if target then GuiService.SelectedObject = target end
    end
    -- A consenting driver's own root is anchored by the server. Keep native
    -- touch controls available to collect intent for the controlled avatar.
    setControlsEnabled((role == nil or role == "Driver") and watchingId == nil and not modal)
    gravity.refresh()
    dialInteraction.update()
    controlBanner.Visible = role ~= nil or watchingId ~= nil or watchedBy ~= ""
    seamPill.Visible = levelsById[currentStage].mechanic == "Seam" and watchingId == nil
    stopButton.Text = (watchingId or watchedBy ~= "") and "STOP" or "Stop Drive"
    rosterStop.Visible, rosterStop.Text = controlBanner.Visible, stopButton.Text
    if role == "Driver" then
        bannerText.Text = "DRIVING " .. (Players:GetPlayerByUserId(partnerId) and Players:GetPlayerByUserId(partnerId).DisplayName or "FRIEND")
    elseif role == "Owner" then
        bannerText.Text = "FRIEND IS DRIVING"
    elseif watchingId then
        local target = Players:GetPlayerByUserId(watchingId)
        bannerText.Text = "WATCHING " .. (target and string.upper(target.DisplayName) or "PLAYER")
    elseif watchedBy ~= "" then
        bannerText.Text = "WATCHED BY " .. watchedBy
    end
    if refreshNavigation then refreshNavigation() end
end
ops.onModal = updateControls
local eventDecor
ops.onEffect = function(kind, visual)
    if interactionGate and interactionGate.key then return end
    if kind == "Confetti" then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        presentation:celebrate(root, P.peach)
        presentation:wash(P.peach, 0.92, 0.25)
        announce("Plaza confetti")
        return
    end
    if eventDecor then eventDecor:Destroy(); eventDecor = nil end
    if not visual then return end
    announce(visual == "Lanterns" and "Plaza lantern festival" or "Plaza celebration")
    local room = roomsFolder:FindFirstChild("SharedStage" .. currentStage)
    if not room or presentation.quality == 1 then return end
    if visual == "Celebrate" then
        presentation:celebrate(room:FindFirstChild("GoalPad"), P.peach)
        return
    end
    local focusPart = room:FindFirstChild("CameraFocus")
    if not focusPart then return end
    eventDecor = Instance.new("Folder")
    eventDecor.Name, eventDecor.Parent = "LocalPlazaLanterns", room
    for index = 1, 6 do
        local angle = index * math.pi / 3
        local lantern = Instance.new("Part")
        lantern.Shape, lantern.Size = Enum.PartType.Ball, Vector3.new(1.6, 1.6, 1.6)
        lantern.Color, lantern.Material = P.peach, Enum.Material.Neon
        lantern.Anchored, lantern.CanCollide, lantern.CanTouch, lantern.CanQuery = true, false, false, false
        lantern.Position = focusPart.Position + Vector3.new(math.cos(angle) * 19, 7 + index % 3, math.sin(angle) * 13)
        lantern.Parent = eventDecor
        presentation:animate(lantern, 1.2, { Position = lantern.Position + Vector3.new(0, 3, 0) })
    end
end

local page, pageSize = 1, 20
local lastSelection = -math.huge

local function requestLevel(id)
    if interactionGate and interactionGate.key then return end
    if id and os.clock() - lastSelection >= 0.55 then
        lastSelection = os.clock()
        requestedArrival = {id = id, character = player.Character, expires = os.clock() + 3}
        actionRemote:FireServer("SelectLevel", id)
    end
end

local completionId
local function hideCompletion()
    completionPanel.Visible = false
end
dismissCompletion.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(dismissCompletion) then return end
    hideCompletion()
    updateControls()
end)
replay.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(replay) then return end
        requestLevel(completionId)
    end)

local function revealPanel(panel, scale)
    panel.Visible = true
    presentation:animate(scale, 0, { Scale = presentation.reduceMotion and 1 or 0.97 })
    presentation:animate(scale, 0.18, { Scale = 1 })
end

local function setSettingsOpen(open)
    if open then
        closeOtherModals(settingsShade)
        hideCompletion()
        revealPanel(settingsShade, settingsScale)
    else
        settingsShade.Visible = false
    end
    updateControls()
end

settingsButton.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(settingsButton) then return end
        setSettingsOpen(true)
    end)
closeSettings.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(closeSettings) then return end
        setSettingsOpen(false)
    end)
local qualities = { "Low", "Medium", "High" }
local cameraChoices = { { 1, "Standard" }, { 0.7, "Slow" }, { 1.5, "Fast" } }
local cameraChoice = 1
option("Effects quality", 1, function() return qualities[presentation.quality] end, function()
    presentation.quality = presentation.quality % #qualities + 1
    presentation:applyQuality()
end)
option("Reduce motion", 2, function() return presentation.reduceMotion and "On" or "Off" end, function()
    presentation.reduceMotion = not presentation.reduceMotion
    arrival:applyMotionPreference()
    completionBanner:applyMotionPreference()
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
        if tutorial then tutorial:finish(false) end
    end
    updateHint()
end)
local refreshSocialPreference = option("Plaza effects", 6, function() return ops.state.optIn and "On" or "Off" end, function()
    operationsRemote:FireServer("OptIn", not ops.state.optIn)
end)
local creatorControls = button(options, "CreatorControls", "Creator controls",
    UDim2.new(1, -7, 0, 40), UDim2.fromOffset(0, 0))
creatorControls.LayoutOrder, creatorControls.Visible = 7, false
creatorControls.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(creatorControls) then return end
    ops:show("Admin")
    operationsRemote:FireServer("Admin", "Inspect")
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
    if emptyContent then
        levelSummary.Text = "No playable levels. Mechanics development is active."
    elseif not furthestLevel then
        levelSummary.Text = "Loading progress…"
    elseif allCompleted then
        levelSummary.Text = allCompletedMessage
    elseif not saveAvailable then
        levelSummary.Text = "Progress saving is unavailable this session."
    else
        levelSummary.Text = "Continue at Level " .. furthestLevel .. " or replay a solved or skipped level."
    end
    local first = (page - 1) * pageSize + 1
    for index = first, math.min(first + pageSize - 1, #availableLevels) do
        local id = availableLevels[index]
        local level = levelsById[id]
        local completed = completedLevels[id]
        local skipped = skippedLevels[id]
        local current = id == currentStage
        local unlocked = completed == true or skipped == true or id == furthestLevel
        if level.placeholder then unlocked = completedLevels[3] == true end
        local status = completed and "Solved · Replay" or (skipped and "Skipped · Replay" or (unlocked and "Unlocked" or "Locked"))
        if current then status = completed and "Current · Solved" or (skipped and "Current · Skipped" or "Current") end
        if level.placeholder then
            status = current and "Current · Welcome" or (unlocked and "Welcome · Visit" or "Locked")
        end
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

function cameraRig.watch(other)
    if role then
        announce("End Control Sync before watching a teammate.")
        return
    end
    controlRemote:FireServer("Watch",other.UserId)
end

refreshRoster = function()
    for _, obj in ipairs(scrolling:GetChildren()) do
        if obj:IsA("GuiObject") then obj:Destroy() end
    end
    local count = 0
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local stats = other:FindFirstChild("leaderstats")
            local levelStat = stats and stats:FindFirstChild("Level")
            if levelStat and levelStat.Value == currentStage then
                count += 1
                local entry = frame(scrolling, "Member" .. other.UserId,
                    UDim2.new(1, -4, 0, 68), UDim2.fromOffset(0, 0), P.navyLight, 0.08)
                rounded(entry, 8)
                entry.LayoutOrder = count
                label(entry, "Name", other.DisplayName, UDim2.new(1, -12, 0, 20), UDim2.fromOffset(8, 2), 12, P.white, true)
                local confetti = ops.state.social and (ops.state.pranks or 0) > 0
                    and other:GetAttribute("ParallaxSocialEffects") == true
                local share = confetti and 1 / 3 or 1 / 2
                local controlButton = button(entry, "Drive", "Request Drive",
                    UDim2.new(share, -9, 0, 36), UDim2.fromOffset(6, 25))
                local watchButton = button(entry, "Watch", "Watch",
                    UDim2.new(share, -9, 0, 36), UDim2.new(share, 4, 0, 25))
                if confetti then
                    local confettiButton = button(entry, "Confetti", "Confetti",
                        UDim2.new(share, -9, 0, 36), UDim2.new(share * 2, 4, 0, 25))
                    confettiButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(confettiButton) then return end
                        operationsRemote:FireServer("Prank", other.UserId)
                    end)
                end
                controlButton.TextSize = 11
                watchButton.TextSize = 11
                controlButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(controlButton) then return end
                    if role or watchingId then
                        announce("Exit your current mode before requesting control.")
                    else
                        controlRemote:FireServer("Request", other.UserId)
                        friendsShade.Visible = false
                        updateControls()
                    end
                end)
                watchButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(watchButton) then return end
                    cameraRig.watch(other)
                end)
            end
        end
    end
    if count == 0 then
        local noPlayers = label(scrolling, "Empty", "No one else in this chamber yet.",
            UDim2.new(1, -4, 0, 45), UDim2.fromOffset(0, 0), 12, P.muted)
        noPlayers.TextWrapped = true
    end
    rosterInfo.Text = "Optional help  /  " .. count .. (count == 1 and " player here" or " players here")
        .. (ops.state.social and (" · " .. (ops.state.pranks or 0) .. " confetti") or "")
end

local function setSelectorOpen(open)
    if shade.Visible == open then return end
    if open then
        hideCompletion()
        closeOtherModals(shade)
        revealPanel(shade, selectorScale)
        page = 1
        for index, id in ipairs(availableLevels) do
            if id == currentStage then
                page = math.ceil(index / pageSize)
                break
            end
        end
        refreshLevels(true)
    else
        shade.Visible = false
    end
    updateControls()
end

local function accessible(id)
    return id ~= nil and (id ~= 4 or completedLevels[3] == true)
        and (completedLevels[id] or skippedLevels[id] or id == furthestLevel)
end

local function neighbors()
    for index, id in availableLevels do
        if id == currentStage then return availableLevels[index - 1], availableLevels[index + 1] end
    end
    return nil, nil
end

local function offerSkip(nextId)
    return nextId and ops.state.stage == currentStage and ops.state.nextStage == nextId
        and ops.state.canSkip and not role
end

refreshNavigation = function()
    local previous, successor = neighbors()
    prevStage.Interactable = accessible(previous) == true
    prevStage.Selectable = prevStage.Interactable
    nextStage:SetAttribute("Locked", accessible(successor) ~= true)
    local showSkip = offerSkip(successor) and not accessible(successor)
    skipButton.Interactable = showSkip == true
    skipButton.Selectable = skipButton.Interactable
    levelsButton.Text = if currentStage == 0 then "Mechanics" else "Level " .. currentStage
end
prevStage.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(prevStage) then return end
    local previous = neighbors()
    if accessible(previous) then requestLevel(previous) end
end)
nextStage.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(nextStage) then return end
    local _, successor = neighbors()
    if accessible(successor) then requestLevel(successor)
    elseif offerSkip(successor) then ops:skip(currentStage)
    elseif not successor then announce("More levels coming soon.")
    else announce("Solve earlier levels to continue.") end
end)
skipButton.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(skipButton) then return end
        ops:skip(currentStage)
    end)
rewardsButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(rewardsButton) then return end
    ops:show("Rewards")
    operationsRemote:FireServer("Open")
end)
shopButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(shopButton) then return end
    ops.category = "Featured"
    ops:show("Shop")
    operationsRemote:FireServer("Open")
end)
currency.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(currency) then return end
    ops.category = "Cosmetics"
    ops:show("Shop")
    operationsRemote:FireServer("Open")
end)
local function formatGleams(amount)
    if amount < 1000 then return tostring(amount) end
    local units = { "K", "M", "B", "T" }
    for index, suffix in units do
        local scaled = amount / (1000 ^ index)
        if scaled < 999.95 or index == #units then
            return (string.format("%.1f", scaled):gsub("%.0$", "")) .. suffix
        end
    end
end

ops.onState = function(state)
    if state.save == false then
        currencyText.Text = "Unavailable"
        currency.Interactable, currency.Selectable = false, false
    elseif type(state.gleams) == "number" then
        currencyText.Text = formatGleams(state.gleams)
        currency.Interactable, currency.Selectable = true, true
    end
    updateHint()
    refreshNavigation()
    refreshSocialPreference()
    creatorControls.Visible = state.owner == true
    if friendsShade.Visible then refreshRoster() end
end

levelsButton.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(levelsButton) then return end
        setSelectorOpen(true)
    end)
completionLevels.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(completionLevels) then return end
        setSelectorOpen(true)
    end)
closeLevels.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(closeLevels) then return end
        setSelectorOpen(false)
    end)
continueLevel.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(continueLevel) then return end
        requestLevel(furthestLevel)
    end)
previousPage.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(previousPage) then return end
    page -= 1
    refreshLevels(true)
end)
nextPage.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(nextPage) then return end
    page += 1
    refreshLevels(true)
end)

syncButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(syncButton) then return end
    closeOtherModals(friendsShade)
    hideCompletion()
    friendsShade.Visible = true
    refreshRoster()
    operationsRemote:FireServer("Open")
    updateControls()
end)
closeFriends.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(closeFriends) then return end
    friendsShade.Visible = false
    updateControls()
end)
local function stopAssistance()
    friendsShade.Visible = false
    controlRemote:FireServer("Stop")
    updateControls()
end
stopButton.Activated:Connect(stopAssistance)
rosterStop.Activated:Connect(stopAssistance)
pingButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(pingButton) then return end
    controlRemote:FireServer("Ping")
end)
accept.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(accept) then return end
    if incomingOwnerId then controlRemote:FireServer("Accept", incomingOwnerId) end
    incomingOwnerId = nil
    invite.Visible = false
    updateControls()
end)
decline.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(decline) then return end
    if incomingOwnerId then controlRemote:FireServer("Decline", incomingOwnerId) end
    incomingOwnerId = nil
    invite.Visible = false
    updateControls()
end)

local LegacySphere=require(ReplicatedStorage:WaitForChild("ParallaxGravityNavigator"))
local function controlledSubjectId()
    return role == "Driver" and partnerId or player.UserId
end
local function sphereState(continuous)
    local usesContinuous=true
    local visible = usesContinuous==continuous and not watchingId and role ~= "Owner"
    local config = levelsById[currentStage].gravity
    local subject = role == "Driver" and partnerId and Players:GetPlayerByUserId(partnerId) or player
    local humanoid = subject and subject.Character and subject.Character:FindFirstChildOfClass("Humanoid")
    return {
        view = currentView, frame = gravity.orientation, name = gravity.orientationName, config = config,profile=levelsById[currentStage],
        sensitivity=presentation.cameraSpeed,
        tutorialGesture=tutorial and tutorial:gestureMode(),
        onGesture=function(kind,angle,directed) if tutorial then tutorial:gesture(kind,angle,directed) end end,
        visible = visible, enabled = visible and not (tutorial and tutorial.active==4) and humanoid ~= nil and humanoid.Health > 0
            and focus ~= nil and hud.Visible
            and gravity.continuous~=nil and not scrim.Enabled and not GuiService.MenuIsOpen
            and not UserInputService:GetFocusedTextBox() and not (chatInput and chatInput.IsFocused),
        ready = gravity.canShift and gravity.ticket ~= nil, ticket = gravity.ticket,
        context = table.concat({currentStage, continuous and tostring(gravity.continuous and gravity.continuous.epoch) or currentView, tostring(role), tostring(partnerId),
            tostring(gravity.ticket), tostring(gravity.orientation), tostring(cameraRig.resetRevision)}, "/"),
    }
end
local function legacySphereSend(result,state)
    if result.axis then
        InputTrace.mark("shift.capture", result.sign)
        if InputTrace.enabled then
            gravity.rollProbe = { pose = cameraRig.roll or CFrame.identity, expires = os.clock() + 0.65 }
        end
        actionRemote:FireServer("GravityShift", {axis = result.axis, quarter = result.sign,
            frame = state.frame, ticket = state.ticket})
        InputTrace.mark("shift.send", result.sign)
    else
        actionRemote:FireServer("Rotate", {view = result.view, from = state.view, stage = currentStage,
            revision = cameraRig.resetRevision})
    end
end
local function suspendSphere(dragging)
    gravity.dragging = dragging
    setControlsEnabled(gravity.controlsAllowed)
    if dragging then
        actionRemote:FireServer("StopMotion")
        gravity.sentMove, gravity.desiredMove, gravity.moveProbe = nil, nil, nil
    end
end
gravity.continuousSphere=require(ReplicatedStorage.Continuous.Navigator).new(rotation,label,
    function() return sphereState(true) end,function(message) actionRemote:FireServer("Sphere",message) end,suspendSphere,LegacySphere)
gravity.sphere=gravity.continuousSphere
tutorial=require(ReplicatedStorage:WaitForChild("ParallaxTutorial")).new(safeRoot,topGui,
    {frame=frame,label=label,button=button,rounded=rounded},
    {sphere=gravity.sphere.grip,levels=levelsButton,hint=hintButton,inventory=shopButton,
        friends=syncButton,gleams=currency,settings=settingsButton},
    function()
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local s=gravity.continuous
        return {stage=currentStage,character=character,root=root,epoch=s and s.epoch,
            humanoid=character and character:FindFirstChildOfClass("Humanoid"),
            up=s and s.up or Vector3.yAxis,holding=s and s.holding,
            room=roomsFolder:FindFirstChild("SharedStage"..currentStage),
            routeActive=s and s.active and s.active[1],finished=puzzleFinished,
            moving=gravity.desiredMove~=nil and gravity.desiredMove.Magnitude>.1,
            blocked=watchingId~=nil or role~=nil or scrim.Enabled or GuiService.MenuIsOpen
                or UserInputService:GetFocusedTextBox()~=nil or (chatInput and chatInput.IsFocused),
            width=safeRoot.AbsoluteSize.X,motion=not presentation.reduceMotion,
            gamepad=UserInputService.PreferredInput==Enum.PreferredInput.Gamepad}
    end,
    function(id)
        actionRemote:FireServer("TutorialDone",id)
        closeOtherModals(nil)
        updateControls()
    end,
    function() gravity.sphere:cancel() end)
interactionGate=require(ReplicatedStorage:WaitForChild("ParallaxTutorialGate")).new(
    {gui,topGui},actionRemote,function() return currentStage end,
    function()
        closeOtherModals(nil)
        arrival:cancel();completionBanner:cancel();pendingArrival=nil;toast.Visible=false
        if incomingOwnerId then controlRemote:FireServer("Decline",incomingOwnerId);incomingOwnerId=nil end
        if role or watchingId then controlRemote:FireServer("Stop") end
    end,updateControls)
tutorial.onMode=function(t) interactionGate:sync(t) end
gui.Destroying:Once(function() interactionGate:destroy() end)
gravity.refresh()
remoteFolder:WaitForChild("SphereState").OnClientEvent:Connect(function(snapshot)
    if type(snapshot)~="table" or snapshot.stage~=currentStage or snapshot.subjectId~=controlledSubjectId() then return end
    gravity.continuous=snapshot
    gravity.continuousSphere:sync(snapshot)
    if snapshot.seamError~=nil then seamLinked=snapshot.seamError<=0.8 end
end)

player.CharacterRemoving:Connect(function() gravity.sphere:reset();ContinuousHold:clear() end)

function gravity.sampleMotion(kind)
    if not InputTrace.enabled then return end
    local target = role == "Driver" and partnerId and Players:GetPlayerByUserId(partnerId) or player
    local root = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if root then
        gravity[kind] = { root = root, position = root.Position, expires = os.clock() + 0.65 }
    end
end

function gravity.requestJump()
    if watchingId or gravity.dragging or scrim.Enabled or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox()
        or (chatInput and chatInput.IsFocused) then return end
    local physical=gravity.continuous and gravity.continuous.physical
    if not physical and not role and not watchingId and not suppressMovement then
        local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.Jump=true end
        return
    end
    if role ~= "Driver" and (role or (not gravity.orientation and not physical) or suppressMovement) then return end
    InputTrace.mark("jump.capture")
    gravity.sampleMotion("jumpProbe")
    if tutorial then tutorial:jump() end
    actionRemote:FireServer("MoveJump")
    InputTrace.mark("jump.send")
end

UserInputService.JumpRequest:Connect(function()
    -- Legacy native touch jump. Modern touch jump is sampled from JumpAction
    -- below; keyboard/gamepad keep their existing discrete handlers.
    local c = getControls()
    if (not c or not c.GetJumpState) and UserInputService.PreferredInput == Enum.PreferredInput.Touch then
        gravity.requestJump()
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Thumbstick1 then
        gravity.driveStick = Vector2.new(input.Position.X, input.Position.Y)
        gravity.driveGamepad = input.UserInputType
    end
end)
UserInputService.GamepadDisconnected:Connect(function(gamepad)
    if gravity.driveGamepad == gamepad then gravity.driveStick = Vector2.zero end
end)

dialInteraction.driveButton.Activated:Connect(dialInteraction.request)
gui.Destroying:Once(dialInteraction.clear)
local function dismissModal()
    if not scrim.Enabled then return end
    closeOtherModals(nil)
    ops:close()
    updateControls()
end
GuiService.MenuOpened:Connect(function()
    arrival:suppress(true)
    completionBanner:suppress(true)
    gravity.sphere:cancel()
    dismissModal()
    hud.Visible = false
    topGui.Enabled = false
end)
GuiService.MenuClosed:Connect(function()
    arrival:suppress(scrim.Enabled)
    completionBanner:suppress(scrim.Enabled)
    hud.Visible = not scrim.Enabled
    topGui.Enabled = hud.Visible
end)
UserInputService.InputBegan:Connect(function(input, processed)
    if UserInputService:GetFocusedTextBox() or (chatInput and chatInput.IsFocused) then return end
    if gravity.sphere.pad then return end
    if input.KeyCode == Enum.KeyCode.Space
        or (input.KeyCode == Enum.KeyCode.ButtonA and not (processed and GuiService.SelectedObject)) then
        gravity.requestJump()
    elseif InputTrace.enabled and (table.find({ Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D },
        input.KeyCode)) then
        InputTrace.mark("key.capture", input.KeyCode.Name)
    end
    if scrim.Enabled and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
        dismissModal()
        return
    end
    if input.KeyCode == Enum.KeyCode.ButtonB and tutorial and tutorial.active then
        tutorial:finish(true)
        return
    end
    if processed or scrim.Enabled then return end
    if input.KeyCode == Enum.KeyCode.P then
        controlRemote:FireServer("Ping")
    elseif input.KeyCode == Enum.KeyCode.ButtonY then
        gravity.sphere:focus()
    elseif role == "Driver" and (input.KeyCode == Enum.KeyCode.G or input.KeyCode == Enum.KeyCode.ButtonX) then
        dialInteraction.request()
    end
end)

controlRemote.OnClientEvent:Connect(function(event, payload)
    if type(event) ~= "string" or typeof(payload) ~= "table" then return end
    if interactionGate and interactionGate.key and (event=="Invite" or event=="Notice" or event=="Ping") then
        if event=="Invite" then controlRemote:FireServer("Decline",payload.ownerId) end
        return
    end
    if event == "Notice" then
        announce(payload.message or "")
    elseif event == "Invite" then
        if role then
            controlRemote:FireServer("Decline", payload.ownerId)
            return
        end
        incomingOwnerId = payload.ownerId
        closeOtherModals(invite)
        hideCompletion()
        presentation:cue("Invite")
        inviteText.Text = (payload.ownerName or "A player") .. " wants you to temporarily control their character. You can stop at any time."
        invite.Visible = true
        updateControls()
        task.delay(payload.seconds or 20, function()
            if invite.Visible and incomingOwnerId == payload.ownerId then
                incomingOwnerId = nil
                invite.Visible = false
                updateControls()
            end
        end)
    elseif event == "InviteCancelled" then
        if incomingOwnerId==payload.ownerId then
            incomingOwnerId=nil
            invite.Visible=false
            updateControls()
        end
    elseif event == "CameraAudience" then
        cameraBroadcast=payload.enabled==true
    elseif event == "WatchAudience" then
        watchedBy=payload.names or ""
        updateControls()
    elseif event == "WatchStarted" then
        gravity.sphere:reset()
        ContinuousHold:clear()
        sharedCamera:clear()
        watchingId=payload.partnerId
        cameraRig.reset()
        friendsShade.Visible=false
        updateControls()
    elseif event == "WatchStopped" then
        cameraRig.clearWatch()
        ContinuousHold:clear()
        updateControls()
        announce(payload.message or "Watch ended.")
    elseif event == "Started" then
        ops:close()
        presentation:cue("Accept")
        setSettingsOpen(false)
        setSelectorOpen(false)
        cameraRig.clearWatch()
        syncExpiresAt = os.clock() + (tonumber(payload.seconds) or 90)
        invite.Visible = false
        incomingOwnerId = nil
        friendsShade.Visible = false
        gravity.sphere:reset()
        sharedCamera:clear()
        ContinuousHold:clear()
        role = payload.role
        partnerId = payload.partnerId
        actionRemote:FireServer("Sync")
        updateControls()
        announce("Drive active — Stop Drive to release.")
    elseif event == "Stopped" then
        gravity.sphere:reset()
        sharedCamera:clear()
        ContinuousHold:clear()
        role, partnerId = nil, nil
        actionRemote:FireServer("Sync")
        cameraRig.reset()
        syncExpiresAt = 0
        updateControls()
        announce(payload.message or "Drive ended.")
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
    if typeof(data) ~= "table" or typeof(data.focus) ~= "Vector3"
        or type(data.revision) ~= "number" or data.revision <= lastStateRevision then return end
    lastStateRevision = data.revision
    local previousStage = currentStage
    local changed = previousStage ~= data.stage
    local firstState = focus == nil
    local rotated = not firstState and not changed and currentView ~= data.view and not data.entered
    local appearanceChanged = firstState or changed or data.entered or currentView ~= data.view
        or routeActive ~= (data.routeActive == true) or dialTurned ~= (data.dialTurned == true)
        or seamLinked ~= (data.seamLinked == true)
    local wasAligned = seamLinked
    local discovered = data.routeActive == true and (changed or not routeActive)
    if routeActive and (changed or data.routeActive ~= true) then
        for _, outline in routeOutlines do outline:Destroy() end
        table.clear(routeOutlines)
        presentation:animate(presentation.overlay, 0, { BackgroundTransparency = 1 })
        local previousPuzzle = levelsById[previousStage].puzzle
        if previousPuzzle and toastText.Text == previousPuzzle.feedback then toast.Visible = false end
    end
    local dialChanged = not changed and not data.entered and (data.dialTurned == true) ~= dialTurned
    local newlyCompletedAll = false
    if data.progression then
        local progress = data.progression
        availableLevels = progress.levels
        tutorialStatuses = progress.tutorials or {}
        completedLevels = {}
        skippedLevels = {}
        for _, id in ipairs(progress.completed) do completedLevels[id] = true end
        for _, id in ipairs(progress.skipped or {}) do skippedLevels[id] = true end
        newlyCompletedAll = allCompleted == false and progress.allCompleted
        furthestLevel, allCompleted, saveAvailable = progress.furthest, progress.allCompleted, progress.saveAvailable
    end
    currentStage, currentView, focus = data.stage, data.view, data.focus
    if changed then gravity.sphere:reset();ContinuousVisibility:clear();ContinuousHold:clear() end
    gravity.sphere=gravity.continuousSphere
    if data.subjectId==controlledSubjectId() then
        gravity.continuous=data.continuous
        if data.continuous then gravity.continuousSphere:sync(data.continuous) end
    end
    local nextGravityFrame = GravityShift.frame(data.gravityFrame) and data.gravityFrame or GravityShift.id(data.gravity)
    if gravity.orientation and nextGravityFrame and gravity.orientation ~= nextGravityFrame and not changed then
        InputTrace.mark("shift.state", data.gravity or nextGravityFrame)
        presentation:wash(P.mint, 0.92, 0.25)
        presentation:cue("Rotate")
    end
    gravity.orientation, gravity.orientationName, gravity.ticket = nextGravityFrame, data.gravity, data.gravityTicket
    if changed or data.entered then
        gravity.sphere:reset()
    end
    gravity.canShift = data.gravityCanShift == true
    if changed or data.entered or data.cameraReset ~= cameraRig.resetRevision then
        cameraRig.resetRevision = data.cameraReset
        cameraRig.reset()
    end
    seamStart = typeof(data.seamStart) == "Vector3" and data.seamStart or nil
    seamEnd = typeof(data.seamEnd) == "Vector3" and data.seamEnd or nil
    seamLinked, seamCrossed, puzzleFinished = data.seamLinked == true, data.seamCrossed == true, data.completed == true
    routeActive, dialTurned = data.routeActive == true, data.dialTurned == true
    gravity.refresh()
    if appearanceChanged then
        if InputTrace.enabled then InputTrace.mark("room.stateUpdate") end
        updateLocalPuzzleAppearance(previousStage, rotated)
    end
    if rotated then
        presentation:wash(P.mint, 0.93, 0.22)
        presentation:cue("Rotate")
    end
    if seamLinked and not wasAligned then presentation:cue("Align") end
    if changed or data.entered then
        showedHint = false
        hintTier = 0
        paidHintText = nil
        presentation:clearHintOutlines()
        hintSerial += 1
        friendsShade.Visible = false
        if watchingId then
            cameraRig.clearWatch()
            updateControls()
        end
    end
    local level = levelsById[currentStage]
    if firstState or changed or data.entered then presentation:applyEnvironment(level.environment) end
    if currentStage > 4 and level.tutorial and presentation.hints and (firstState or changed or data.entered) and not puzzleFinished then
        displayHint()
    end
    if dialChanged then presentation:cue("Tower") end
    if discovered then
        presentation:clearHintOutlines()
        highlightRoute(level, roomsFolder:FindFirstChild("SharedStage" .. currentStage))
        presentation:wash(P.mint, 0.94, 0.22)
        presentation:cue("Align")
        announce(level.puzzle.feedback)
    elseif dialChanged then
        announce(dialTurned and "Tower turned. Line up the sight window." or "Tower returned to its resting position.")
    end
    seamPill.Visible = level.mechanic == "Seam" and watchingId == nil
    updateHint()
    if data.entered then
        presentation:clearCelebration()
        ops:close()
        hideCompletion()
        setSelectorOpen(false)
        if changed then presentation:wash(P.navy, 0.66, 0.25) end
        presentation:cue("Enter")
        if not completionBanner.active then completionToastUntil = 0 end
        local explicitEntry = requestedArrival and requestedArrival.id == currentStage
            and requestedArrival.character == player.Character and os.clock() <= requestedArrival.expires
        requestedArrival = nil
        if arrivalStage ~= currentStage or explicitEntry then
            arrivalStage = currentStage
            toastSerial += 1
            toast.Visible = false
            if completionBanner.active then pendingArrival = level else arrival:show(level) end
        end
    elseif data.progression and shade.Visible then
        refreshLevels(false)
    end
    if currentStage > 4 and (firstState or changed) and not level.optionalHint then showHint() end
    local completionKey = data.completion and (tostring(data.completion.id) .. ":" .. tostring(data.cameraReset))
    if data.completion and levelsById[data.completion.id] and completionKey ~= lastCompletionKey then
        lastCompletionKey = completionKey
        completionId = data.completion.id
        presentation:cue("Complete")
        local room = roomsFolder:FindFirstChild("SharedStage" .. completionId)
        presentation:celebrate(room and room:FindFirstChild("GoalPad"), P.peach, true)
        if data.completion.releaseComplete or data.completion.caughtUp then
            closeOtherModals(completionPanel)
            completionTitle.Text = data.completion.releaseComplete and "RELEASE COMPLETE" or "LATEST LEVEL COMPLETE"
            completionName.Text = data.completion.releaseComplete
                and "You've completed all available levels! More puzzles coming soon."
                or "You've reached the latest level. Revisit skipped puzzles from Levels."
            revealPanel(completionPanel, completionScale)
            updateControls()
        else
            completionToastUntil = os.clock() + 3.25
            arrival:cancel()
            toastSerial += 1
            toast.Visible = false
            pendingArrival = nil
            completionBanner:show(levelsById[completionId], data.completion)
        end
    elseif newlyCompletedAll then
        announce(allCompletedMessage)
    end
    if changed or firstState or data.entered then updateControls() else refreshNavigation() end
    if friendsShade.Visible then refreshRoster() end
    if (firstState or changed or data.entered) and presentation.hints then
        tutorial:arrive(currentStage,completedLevels,tutorialStatuses)
    end
end)

function cameraRig.avoidObstacles(pose, aim, room, root, config, dt, snap)
    if not room or not root or config.collision == false then
        cameraRig.clearance, cameraRig.lift = nil, nil
        return pose
    end
    if cameraRig.room ~= room then
        cameraRig.room = room
        cameraRig.obstacles.FilterDescendantsInstances = { room }
    end
    cameraRig.obstacles.CollisionGroup = root.CollisionGroup
    local up = cameraRig.roll.UpVector
    local target = root.Position + up * 0.6
    local arm = pose.Position - target
    local hit = workspace:Spherecast(target, 0.75, arm, cameraRig.obstacles)
    local lift = 0
    if hit then
        local raised = config.collisionLift or 18
        if raised > 0 and not workspace:Spherecast(target, 0.75, arm + up * raised, cameraRig.obstacles) then
            lift, hit = raised, nil
        end
    end
    local previousLift = cameraRig.lift or 0
    cameraRig.lift = snap and lift or previousLift + (lift - previousLift) * (1 - math.exp(-dt * 14))
    arm += up * cameraRig.lift
    local ratio = hit and math.clamp((hit.Distance - 0.3) / arm.Magnitude, 0.01, 1) or 1
    local previousRatio = cameraRig.clearance
    if previousRatio and ratio > previousRatio and not snap then
        ratio = previousRatio + (ratio - previousRatio) * (1 - math.exp(-dt * 12))
    end
    cameraRig.clearance = ratio
    local look = config.followOnClip and target:Lerp(aim, ratio) or aim
    return CFrame.lookAt(target + arm * ratio, look, up)
end

function cameraRig.paintRoutes(room,level,pose,snapshot,dt)
        if cameraRig.continuousRoom~=room then
            local ready,routes=pcall(ContinuousCatalogue.compile,room,level)
            if not ready then return end -- room descendants may still be replicating
            cameraRig.continuousRoutes=routes
            cameraRig.continuousRoom=room
        end
        local previews={}
        for index,puzzle in cameraRig.continuousRoutes do
            local score=ContinuousCatalogue.evaluate(puzzle,level,pose,snapshot.dialTurned,false,false)
            previews[index]=math.clamp(1-score/4,0,1)
        end
        for _,p in room:GetDescendants() do
            local index=p:IsA("BasePart") and p:GetAttribute("ContinuousRoute")
            if index then
                local active=snapshot.active and snapshot.active[index]==true
                local target=active and 0 or 1-0.55*(previews[index] or 0)
                if level.puzzle and not snapshot.routeActive then target=math.max(target,0.55) end
                p.LocalTransparencyModifier+=(target-p.LocalTransparencyModifier)*(1-math.exp(-dt*18))
            end
        end
end

cameraRemote.OnClientEvent:Connect(function(packet)
    local subjectId=watchingId or (role == "Owner" and player.UserId)
    local target=subjectId and Players:GetPlayerByUserId(subjectId)
    local root=target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if type(packet)~="table" or packet.subjectId~=subjectId or packet.stage~=currentStage
        or packet.character~=(target and target.Character) or not root or not SyncCamera.valid(packet,root) then return end
    if role == "Owner" and gravity.continuous and packet.epoch~=gravity.continuous.epoch then return end
    sharedCamera:push(packet,os.clock())
end)
local lastCameraPacket=0
RunService:BindToRenderStep("ParallaxCameraBroadcast",Enum.RenderPriority.Camera.Value+2,function()
    local now=os.clock()
    if not cameraBroadcast or watchingId or role=="Owner" or now-lastCameraPacket<0.05 then return end
    local subject=Players:GetPlayerByUserId(controlledSubjectId())
    local camera=workspace.CurrentCamera
    local snapshot=gravity.continuous
    if not subject or not subject.Character or not camera or not snapshot then return end
    lastCameraPacket=now;cameraSequence+=1
    cameraRemote:FireServer({subjectId=subject.UserId,character=subject.Character,stage=currentStage,
        epoch=snapshot.epoch,sequence=cameraSequence,pose=camera.CFrame,focus=camera.Focus,
        fov=camera.FieldOfView,frame=gravity.continuousSphere.frame})
end)

RunService:BindToRenderStep("ParallaxCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if tutorial then
        tutorial:tick();interactionGate:sync(tutorial)
        if interactionGate.key then arrival:cancel();completionBanner:cancel();toast.Visible=false end
    end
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
    if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end
    local level = levelsById[currentStage]
    local profile, view, orientation = level, currentView, gravity.orientation
    local subject = role == "Driver" and Players:GetPlayerByUserId(partnerId) or player
    if watchingId or role == "Owner" then
        local target=watchingId and Players:GetPlayerByUserId(watchingId) or player
        local sample=sharedCamera:sample(os.clock())
        if sample and target and sample.character==target.Character then
            camera.CFrame,camera.Focus,camera.FieldOfView=sample.pose,sample.focus,sample.fov
            ContinuousHold:update(target.Character,camera,sample.holding,-sample.frame.UpVector,dt)
            local room=roomsFolder:FindFirstChild("SharedStage"..currentStage)
            local targetRoot=target.Character and target.Character:FindFirstChild("HumanoidRootPart")
            if room and targetRoot then
                ContinuousVisibility:update(camera,targetRoot,room,dt)
                cameraRig.paintRoutes(room,level,sample.pose,sample,dt)
            end
        else ContinuousHold:clear() end
        return
    end
    local character = subject and subject.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local position = root and root.Position
    if gravity.continuous then
        if not root or not gravity.continuous then ContinuousVisibility:clear();ContinuousHold:clear();return end
        local snapshot=gravity.continuous
        local frame
        if watchingId then
            frame=root:GetAttribute("ParallaxContinuousFrame") or CFrame.identity
        else frame=gravity.continuousSphere:tick(dt) end
        local room=roomsFolder:FindFirstChild("SharedStage"..currentStage)
        if not room then return end
        local pose,aim=ContinuousCamera.pose(level,focus,position,frame,seamCrossed)
        if not (level.camera and level.camera.lockOrigin and not seamCrossed) then
            local query=cameraRig.obstacles
            query.FilterDescendantsInstances={room}
            query.CollisionGroup=root.CollisionGroup
            local arm=pose.Position-position
            local hit=workspace:Spherecast(position,0.65,arm,query)
            if hit then pose=CFrame.new(position+arm.Unit*math.max(1,hit.Distance-0.3))*pose.Rotation end
        end
        cameraRig.camera,cameraRig.root,cameraRig.aim=camera,root,aim
        local held=role ~= "Owner" and gravity.continuousSphere.start~=nil
        local proposedDown=snapshot.physical and -frame.UpVector or -Vector3.yAxis
        -- Optical previews and server validation must use the same rays during a
        -- hold. The upright avatar proxy still uses this unmodified camera.
        if not (level.camera and level.camera.lockOrigin) then
            pose=ContinuousHold:cameraPose(character,pose,held,proposedDown,dt)
        end
        camera.CFrame,camera.Focus=pose,CFrame.new(aim)
        camera.FieldOfView=level.fov
        ContinuousHold:update(character,camera,held,proposedDown,dt)
        if not snapshot.physical and not role and not watchingId and not getControls() and not suppressMovement then
            local function down(code) return UserInputService:IsKeyDown(code) end
            local move=Vector2.new((down(Enum.KeyCode.D) and 1 or 0)-(down(Enum.KeyCode.A) and 1 or 0),
                (down(Enum.KeyCode.W) and 1 or 0)-(down(Enum.KeyCode.S) and 1 or 0))
            if move.Magnitude==0 and gravity.driveStick.Magnitude>=0.15 then move=gravity.driveStick end
            local humanoid=character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid:Move(ContinuousCamera.direction(frame,level,move,Vector3.yAxis),false) end
        end
        ContinuousVisibility:update(camera,root,room,dt)
        cameraRig.paintRoutes(room,level,pose,{active=snapshot.active,routeActive=routeActive,dialTurned=dialTurned},dt)
        if level.mechanic=="Seam" then
            seamLabel.Text=seamCrossed and "SEAM CROSSED • FIND THE GOAL"
                or (seamLinked and "ALIGNED! STEP ON THE CYAN TILE" or "ROTATE TO ALIGN THE TRACKS")
            seamLabel.TextColor3=seamLinked and P.mint or P.peach
        end
        return
    end
    ContinuousVisibility:clear()
    ContinuousHold:clear()
    local config = profile.camera or {}
    local lockOrigin = config.lockOrigin and not seamCrossed
    if cameraRig.camera ~= camera or cameraRig.root ~= root or cameraRig.profile ~= profile
        or (position and cameraRig.position and (position - cameraRig.position).Magnitude > (config.snapDistance or 28)) then
        cameraRig.reset()
    end
    cameraRig.camera, cameraRig.root, cameraRig.profile, cameraRig.position = camera, root, profile, position
    local snap = presentation.reduceMotion or cameraRig.aim == nil
    if gravity.sphere.start then
        local humanoid = root and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then gravity.sphere:reset() end
    end
    local function alpha(speed)
        return snap and 1 or 1 - math.exp(-dt * speed)
    end
    local theta = CameraProfile.angle(profile, view)
    local previousAngle = cameraRig.angle or theta
    local difference = (theta - previousAngle + math.pi) % (math.pi * 2) - math.pi
    local settled = snap or math.abs(difference) < 0.006
    cameraRig.angle = settled and theta
        or previousAngle + difference * alpha((profile.orbitSpeed or 10) * presentation.cameraSpeed)
    local targetRoll = GravityShift.frame(orientation) or CFrame.identity
    cameraRig.roll = (cameraRig.roll or targetRoll):Lerp(targetRoll, alpha((config.rollSpeed or 11) * presentation.cameraSpeed))
    if InputTrace.enabled then
        local roll = gravity.rollProbe
        if roll and (cameraRig.roll.UpVector:Dot(roll.pose.UpVector) < 0.99985
            or cameraRig.roll.LookVector:Dot(roll.pose.LookVector) < 0.99985) then
            InputTrace.mark("shift.camera", orientation)
            gravity.rollProbe = nil
        elseif roll and os.clock() > roll.expires then
            gravity.rollProbe = nil
        end
        local probe = gravity.jumpProbe
        if probe and (probe.root.Position - probe.position).Magnitude >= 0.18 then
            InputTrace.mark("jump.visible")
            gravity.jumpProbe = nil
        elseif probe and (os.clock() > probe.expires or not probe.root.Parent) then
            gravity.jumpProbe = nil
        end
    end
    local target = CameraProfile.followTarget(profile, focus, position, cameraRig.roll, lockOrigin)
    local aim = (cameraRig.aim or target):Lerp(target, alpha(config.smoothing or 8))
    cameraRig.aim = aim
    if InputTrace.enabled and gravity.moveProbe then
        gravity.moveProbe = InputTrace.sample(gravity.moveProbe, root, "move.view", aim)
    end
    local pose = CameraProfile.followPose(profile, focus, aim, cameraRig.angle, cameraRig.roll, lockOrigin)
    local room = roomsFolder:FindFirstChild("SharedStage" .. currentStage)
    local base = lockOrigin and pose or cameraRig.avoidObstacles(pose, aim, room, root, config, dt, snap)
    if not watchingId and role ~= "Owner" then
        local function endpoint(candidateView, candidateFrame)
            local frame = GravityShift.frame(candidateFrame) or CFrame.identity
            local targetAim = CameraProfile.followTarget(profile, focus, position, frame, lockOrigin)
            return CameraProfile.followPose(profile, focus, targetAim, CameraProfile.angle(profile, candidateView),
                frame, lockOrigin)
        end
        camera.CFrame = gravity.sphere:cameraPose(base, aim, targetRoll.UpVector, endpoint, dt)
    else
        camera.CFrame = base
    end
    camera.Focus = CFrame.new(aim)
    local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
    camera.FieldOfView = CameraProfile.fov(profile, aspect)
    if not watchingId and level.mechanic == "Seam" and seamStart and seamEnd then
        local a, visibleA = camera:WorldToViewportPoint(seamStart)
        local b, visibleB = camera:WorldToViewportPoint(seamEnd)
        if visibleA and visibleB then
            local gap = (Vector2.new(a.X,a.Y) - Vector2.new(b.X,b.Y)).Magnitude
            if seamCrossed then
                seamLabel.Text, seamLabel.TextColor3 = "SEAM CROSSED • FIND THE GOAL", P.mint
            elseif seamLinked and settled then
                seamLabel.Text, seamLabel.TextColor3 = "ALIGNED! STEP ON THE CYAN TILE", P.mint
            else
                seamLabel.Text, seamLabel.TextColor3 = string.format("ROTATE TO ALIGN • %.0f PX", gap), P.peach
            end
        else
            seamLabel.Text, seamLabel.TextColor3 = "LOOK FOR THE GOLD MARKERS", P.peach
        end
    end
end)

script.Destroying:Once(function()
    RunService:UnbindFromRenderStep("ParallaxCamera")
    RunService:UnbindFromRenderStep("ParallaxCameraBroadcast")
end)

-- Drivers send input intent, never world positions; the server computes direction
-- from the authorized shared camera view and moves the target Humanoid.
local displayedSeconds = -1
local lastContextRefresh = 0
RunService.Heartbeat:Connect(function()
    local now = os.clock()
    local native = getControls()
    if native and native.GetJumpState then
        local jumping = native:GetJumpState()
        local pressed = jumping and not gravity.nativeJumpDown
        gravity.nativeJumpDown = jumping
        if pressed and UserInputService.PreferredInput == Enum.PreferredInput.Touch then
            gravity.requestJump()
        end
    end
    if now - lastContextRefresh >= 0.1 then
        lastContextRefresh = now
        gravity.refresh()
        dialInteraction.update()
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
    local physical=gravity.continuous and gravity.continuous.physical
    local mode = not watchingId and (role == "Driver" and "Drive" or (not role and (gravity.orientation or physical) and "GravityMove" or nil))
    if gravity.moveMode ~= mode then
        gravity.moveMode = mode
        gravity.sentMove, gravity.sentAt, gravity.desiredMove, gravity.stopRetry = nil, nil, nil, nil
        gravity.moveProbe = nil
    end
    if not mode then return end
    local x, forward = 0, 0
    local active = not gravity.dragging and not scrim.Enabled and not GuiService.MenuIsOpen
        and not UserInputService:GetFocusedTextBox() and not (chatInput and chatInput.IsFocused)
    if active and ((mode == "Drive" and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch)
        or (physical and not native)) then
        local function down(code)
            return UserInputService:IsKeyDown(code)
        end
        x = (down(Enum.KeyCode.D) and 1 or 0) - (down(Enum.KeyCode.A) and 1 or 0)
        forward = (down(Enum.KeyCode.W) and 1 or 0) - (down(Enum.KeyCode.S) and 1 or 0)
        if x == 0 and forward == 0 and gravity.driveStick.Magnitude >= 0.15
            and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
            x, forward = gravity.driveStick.X, gravity.driveStick.Y
        end
    elseif active and not suppressMovement then
        local c = getControls()
        if c then
            local motion = c:GetMoveVector()
            x, forward = motion.X, -motion.Z
        elseif workspace.CurrentCamera then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local look = workspace.CurrentCamera.CFrame.LookVector
            local planeForward = Vector3.new(look.X, 0, look.Z)
            if humanoid and planeForward.Magnitude > 0.01 then
                planeForward = planeForward.Unit
                x = humanoid.MoveDirection:Dot(planeForward:Cross(Vector3.yAxis))
                forward = humanoid.MoveDirection:Dot(planeForward)
            end
        end
    end
    local desired = Vector2.new(math.round(math.clamp(x, -1, 1) * 32),
        math.round(math.clamp(forward, -1, 1) * 32)) / 32
    if desired ~= gravity.desiredMove then
        gravity.desiredMove = desired
        if InputTrace.enabled then InputTrace.mark("move.capture", tostring(desired)) end
    end
    local changed = desired ~= gravity.sentMove
    local age = now - (gravity.sentAt or -100)
    local minimum = mode == "Drive" and 0.05 or 0.04
    if age < minimum or (not changed and (age < 0.10 or (desired == Vector2.zero and not gravity.stopRetry))) then return end
    if InputTrace.enabled and changed and cameraRig.root then
        local profile = levelsById[currentStage]
        local theta = CameraProfile.angle(profile, currentView)
        local orientation = gravity.orientation or "Ground"
        local prior = gravity.sentMove or Vector2.zero
        local probe = InputTrace.motion(cameraRig.root,
            GravityShift.direction(theta, orientation, prior.X, prior.Y),
            GravityShift.direction(theta, orientation, desired.X, desired.Y), 16, cameraRig.aim)
        gravity.moveProbe = InputTrace.track(gravity.moveProbe, probe, "move.view")
    end
    gravity.stopRetry = changed and desired == Vector2.zero and gravity.sentMove ~= nil
    gravity.sentMove, gravity.sentAt = desired, now
    if mode == "Drive" then
        controlRemote:FireServer("Drive", desired.X, desired.Y)
    else
        actionRemote:FireServer("GravityMove", Vector3.new(desired.X, 0, desired.Y))
    end
    if changed then InputTrace.mark("move.send", mode) end
end)

local function connectLevelWatcher(other)
    other:GetAttributeChangedSignal("ParallaxSocialEffects"):Connect(function()
        if friendsShade.Visible then refreshRoster() end
    end)
    task.spawn(function()
        local stats = other:WaitForChild("leaderstats", 12)
        local levelStat = stats and stats:WaitForChild("Level", 12)
        if levelStat then
            levelStat.Changed:Connect(function()
                if friendsShade.Visible then refreshRoster() end
            end)
        end
        if friendsShade.Visible then refreshRoster() end
    end)
end
Players.PlayerAdded:Connect(connectLevelWatcher)
Players.PlayerRemoving:Connect(function()
    if friendsShade.Visible then task.defer(refreshRoster) end
end)
for _, other in ipairs(Players:GetPlayers()) do connectLevelWatcher(other) end

local barPadding = 6
local function isChatOpen()
    local known, active = pcall(StarterGui.GetCore, StarterGui, "ChatActive")
    return (known and active == true) or (chatInput and chatInput.IsFocused)
        or (not known and chatWindow and chatWindow.AbsoluteSize.X > 0) or false
end
local chatOpen = isChatOpen()
local function updateSizes()
    shortcutTooltip.Visible = false
    local available = topArea.AbsoluteSize
    local safeWidth = safeRoot.AbsoluteSize.X
    if safeWidth <= 0 then return end
    local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
    local target = touch and 44 or 40
    local height = touch and 44 or math.clamp(available.Y - 8, 32, 40)
    local levelWidth = target * 2 + 72
    local balanceWidth = game:GetService("TextService"):GetTextSize(currencyText.Text,
        currencyText.TextSize, currencyText.Font, Vector2.new(1000, 100)).X
    local currencyWidth = math.max(72, math.ceil(balanceWidth) + 48)
    local gap = 6
    local usable = available.X - barPadding * 2
    local canUseBar = available.Y >= height and usable >= levelWidth
    local width = canUseBar and usable or safeWidth - barPadding * 2
    local labeledWidth = target
    local function rowWidth(itemWidth, spacing)
        return itemWidth * 6 + spacing * 4 + levelWidth + spacing * 2
    end
    local compact = rowWidth(labeledWidth, gap) > width
    if compact then gap = 4 end
    local itemWidth = compact and target or labeledWidth
    local below = rowWidth(itemWidth, gap) > width
    local currencyInRow = canUseBar and not below and rowWidth(itemWidth, gap) + currencyWidth + gap <= width
    local navigationWidth = width - (currencyInRow and currencyWidth + gap or 0)
    if below then itemWidth = labeledWidth end
    local groupWidth = itemWidth * 3 + gap * 2
    local groupHeight = below and (touch and 44 or 38) or height

    dock.Parent = canUseBar and topArea or hud
    dock.Size = UDim2.new(1, -barPadding * 2, 0, height)
    dock.AnchorPoint = Vector2.new(0.5, canUseBar and 0.5 or 0)
    -- Roblox's 44 px controls sit against the bottom of the available top bar.
    local centerFromBottom = math.clamp(22, height / 2, math.max(height / 2, available.Y - height / 2))
    dock.Position = UDim2.new(0.5, 0, canUseBar and 1 or 0, canUseBar and -centerFromBottom or barPadding)

    overflow.Visible = below
    overflow.CanvasSize = UDim2.fromOffset(groupWidth * 2 + gap, 0)
    overflow.Active = below

    beforeLevel.Parent = below and overflow or dock
    afterLevel.Parent = beforeLevel.Parent
    beforeLevel.Size = UDim2.fromOffset(groupWidth, groupHeight)
    afterLevel.Size = beforeLevel.Size
    beforeLayout.Padding, afterLayout.Padding = UDim.new(0, gap), UDim.new(0, gap)
    for _, entry in shortcuts do
        entry.button.Size = UDim2.fromOffset(itemWidth, groupHeight)
        local iconSize = math.min(itemWidth, groupHeight) - 4
        entry.icon.Size = UDim2.fromOffset(iconSize, iconSize)
        entry.icon.Position = UDim2.fromScale(0.5, 0.5)
    end

    local screenCenter = canUseBar and (GuiService.TopbarInset.Min.X + GuiService.TopbarInset.Max.X) / 2
        or safeWidth / 2
    if canUseBar then
        local camera = workspace.CurrentCamera
        if camera then screenCenter = camera.ViewportSize.X / 2 end
        screenCenter -= GuiService.TopbarInset.Min.X
    end
    local side = below and 0 or groupWidth + gap
    local minCenter = side + levelWidth / 2
    local maxCenter = navigationWidth - side - levelWidth / 2
    local center = math.clamp(screenCenter - barPadding, minCenter, math.max(minCenter, maxCenter))
    levelNav.Size = UDim2.fromOffset(levelWidth, height)
    levelNav.Position = UDim2.new(0, center, 0.5, 0)
    beforeLevel.Position = below and UDim2.fromOffset(0, groupHeight / 2)
        or UDim2.new(0, center - levelWidth / 2 - groupWidth - gap, 0.5, 0)
    afterLevel.Position = below and UDim2.fromOffset(groupWidth + gap, groupHeight / 2)
        or UDim2.new(0, center + levelWidth / 2 + gap, 0.5, 0)

    prevStage.Size, nextStage.Size = UDim2.new(0, target, 1, 0), UDim2.new(0, target, 1, 0)
    nextStage.Position = UDim2.new(1, -target, 0, 0)
    levelsButton.Position, levelsButton.Size = UDim2.fromOffset(target, 0), UDim2.new(1, -target * 2, 1, 0)
    local currencyHeight = currencyInRow and height or (touch and 44 or 40)
    currency.Size = UDim2.fromOffset(currencyWidth, currencyHeight)
    local short = safeRoot.AbsoluteSize.Y < 280
    local diameter = short and 64 or (touch and 84 or 94)
    rotation.Size = UDim2.fromOffset(diameter, diameter)
    local sphereHeight = if short then 0.36 elseif touch then 0.39 else 0.46
    rotation.Position = UDim2.new(1, -12, sphereHeight, 0)

    local contentTop = (canUseBar and 0 or height + barPadding) + (below and groupHeight + barPadding or 0) + barPadding
    local chatRight, chatBottom = chatClearance()
    chatOpen = isChatOpen()
    local overflowX = barPadding
    local overflowY = canUseBar and barPadding or height + barPadding * 2
    if chatOpen and not canUseBar then
        local fallbackY = math.max(barPadding, chatBottom)
        dock.Position = UDim2.new(0.5, 0, 0, fallbackY)
        overflowY = fallbackY + height + barPadding
        contentTop += fallbackY - barPadding
    elseif below and chatOpen then
        if safeWidth - chatRight >= groupWidth + gap then
            overflowX = chatRight
        else
            overflowY = math.max(overflowY, chatBottom)
        end
        contentTop = overflowY + groupHeight + barPadding
    end
    overflow.Position = UDim2.fromOffset(overflowX, overflowY)
    local currencyY = canUseBar and barPadding or overflowY
    local currencyRight = barPadding
    -- Keep the balance beside the native leaderboard when both fit on the same row.
    local playerListClearance = 250 + gap
    if not touch and StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
        and safeWidth >= playerListClearance + currencyWidth + 126 + barPadding * 2 then
        currencyRight += playerListClearance
    end
    currency.Parent = currencyInRow and dock or hud
    currency.AnchorPoint = Vector2.new(1, currencyInRow and 0.5 or 0)
    currency.Position = currencyInRow and UDim2.fromScale(1, 0.5) or UDim2.new(1, -currencyRight, 0, currencyY)
    currency:SetAttribute("Layout", currencyInRow and "PrimaryRow" or "SecondaryRight")
    local overflowRight = not currencyInRow and overflowY == currencyY and currencyWidth + gap + currencyRight - barPadding or 0
    overflow.Size = UDim2.new(1, -overflowX - barPadding - overflowRight, 0, groupHeight + 4)
    local hintX = chatOpen and chatRight or barPadding
    local hintY = contentTop
    local hintWidth = 218
    if chatOpen then
        hintWidth = math.min(hintWidth, safeWidth - hintX - 218 - gap)
        if hintWidth < 126 then
            hintX, hintY, hintWidth = barPadding, math.max(contentTop, chatBottom), 218
        end
    end
    if not currencyInRow and hintY == currencyY then
        hintWidth = math.min(hintWidth, math.max(0, safeWidth - currencyRight - currencyWidth - gap - hintX))
    end
    hintArea.Size = UDim2.fromOffset(math.min(hintWidth, safeWidth - barPadding * 2), 0)
    hintArea.Position = UDim2.fromOffset(hintX, hintY)
    rail.Position = UDim2.new(1, -diameter - 24, 0,
        math.max(contentTop, currencyInRow and 0 or currencyY + currencyHeight + gap))
    placeToast()
end
topArea:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSizes)
currencyText:GetPropertyChangedSignal("Text"):Connect(updateSizes)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(updateSizes)
task.spawn(function()
    while gui.Parent do
        task.wait(0.25)
        if gui.Parent and chatOpen ~= isChatOpen() then updateSizes() end
    end
end)
safeRoot:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSizes)
safeRoot:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateSizes)
for _, config in pairs({ chatWindow, chatInput }) do
    for _, property in { "AbsoluteSize", "AbsolutePosition", "Enabled" } do
        config:GetPropertyChangedSignal(property):Connect(updateSizes)
    end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
    updateSizes()
    updateHint()
end)
updateSizes()
player.CharacterAdded:Connect(function()
    actionRemote:FireServer("Sync")
    task.defer(updateControls)
end)
actionRemote:FireServer("Sync")
operationsRemote:FireServer("Open")
