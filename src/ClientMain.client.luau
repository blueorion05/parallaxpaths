-- PARALLAX PATHS v1.1 Phase 1
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage:WaitForChild("ParallaxLightingStandard")).start()
local registry = require(ReplicatedStorage:WaitForChild("ParallaxLevelRegistry"))
local CameraProfile = require(ReplicatedStorage:WaitForChild("ParallaxCameraProfile"))
local GravityShift = require(ReplicatedStorage:WaitForChild("ParallaxGravityShift"))
local ContinuousCamera=require(ReplicatedStorage.Continuous.Camera)
local DuoCourse=require(ReplicatedStorage.ParallaxDuoCourse)
local DuoPods=require(ReplicatedStorage.ParallaxDuoPods)
local CameraView=require(ReplicatedStorage.Continuous.CameraView).new()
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
levelsById[0] = if emptyContent then require(ReplicatedStorage.Continuous.Development).profile
    else require(ReplicatedStorage:WaitForChild("ParallaxCompletionWaiting")).profile

levelsById[-1]=DuoCourse.profile(1)
local player = Players.LocalPlayer
if RunService:IsStudio() then
    local g=Instance.new("ScreenGui");g.Name="StudioCosmeticIndicator";g.ResetOnSpawn=false;g.DisplayOrder=90
    local label=Instance.new("TextLabel");label.Name="Indicator";label.Size=UDim2.fromOffset(190,22)
    label.AnchorPoint=Vector2.new(1,1);label.Position=UDim2.new(1,-12,1,-12)
    label.BackgroundColor3=Color3.fromRGB(29,24,52);label.BackgroundTransparency=.15
    label.TextColor3=Color3.fromRGB(225,207,255);label.TextSize=12
    label.Text="STUDIO - SPHERE TESTING";label.Active=false;label.Parent=g
    local function update()label.Visible=player:GetAttribute("ParallaxStudioSpheres")==true end
    player:GetAttributeChangedSignal("ParallaxStudioSpheres"):Connect(update);update()
    g.Parent=player:WaitForChild("PlayerGui")
end
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local duo={remote=remoteFolder:WaitForChild("Duo"),sequence=0}
function duo:packet(action,value)
    local s=self.session;if not s then return end
    self.sequence+=1
    return {id=s.id,epoch=s.epoch,subjectId=s.subjectId,character=s.character,sequence=self.sequence,action=action,value=value}
end
local actionRemote = {FireServer=function(_,action,value)
    if duo.session and action~="Sync" then
        if table.find({"ReturnToStart","ReturnToLobby","SelectLevel"},action) then duo.remote:FireServer("Leave",duo:packet());return end
        duo.remote:FireServer("Input",duo:packet(action,value))
    else remoteFolder.Action:FireServer(action,value) end
end}
local stateRemote = remoteFolder:WaitForChild("State")
local controlRemote = remoteFolder:WaitForChild("ControlSync")
local operationsRemote = remoteFolder:WaitForChild("Operations")
local cameraRemote=remoteFolder:WaitForChild("SyncCamera")
local SyncCamera=require(ReplicatedStorage:WaitForChild("ParallaxSyncCamera"))
local sharedCamera=SyncCamera.new()
local cameraBroadcast=false
local cameraSequence=0
local watchedBy=""

local Theme=require(ReplicatedStorage.ParallaxTheme)
local interactionGate
local P = {navy=Theme.colors.surface,navyLight=Theme.colors.inset,mint=Theme.colors.cyan,
    peach=Theme.colors.gold,white=Theme.colors.text,muted=Theme.colors.muted,red=Theme.colors.danger}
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
local backpackVisibility=require(ReplicatedStorage.ParallaxModalBackpack).new(StarterGui)
gui.Destroying:Once(function()backpackVisibility:destroy()end)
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
        border.Color = Theme.colors.outline
        border.Transparency = 0
        border.Thickness = 2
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
    Theme.typography(obj,textSize,bold)
    obj.Parent = parent
    return obj
end
local function button(parent, name, text, size, pos, color)
    local b = Instance.new("TextButton")
    b.Name, b.Text, b.Size, b.Position = name, text, size, pos
    b.BackgroundColor3 = color or P.navyLight
    b.BorderSizePixel = 0
    b.TextColor3 = P.white
    Theme.typography(b,Theme.sizes.action,true)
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
    end)
    return b
end

local function gradient(panel)
    panel.BackgroundColor3=Theme.colors.surface
end

local safeRoot = frame(gui, "SafeArea", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
local hud = frame(safeRoot, "Gameplay", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
duo.visual=require(ReplicatedStorage.ParallaxDuoPresentation).new(presentation,workspace:WaitForChild("ParallaxRooms"))
gui.Destroying:Once(function()duo.visual:destroy()end)
local dialogs = frame(safeRoot, "Dialogs", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 1)
dialogs.ZIndex = 2
local ops = OperationsUI.new(dialogs, operationsRemote, presentation)

local topGui = Instance.new("ScreenGui")
topGui.Name = "ParallaxTopbar"
topGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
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
    action.BackgroundColor3=Theme.context(iconKind)
    local icon = Interface.icon(action, iconKind, P.mint, 28, UDim2.new(.5,0,0,16))
    icon.AnchorPoint = Vector2.one / 2
    local short=name=="SphereCollection" and "SPHERES" or name=="QuickSkip" and "SKIP" or string.upper(name)
    local captionLabel=label(action,"Caption",short,UDim2.new(1,-2,0,12),UDim2.new(0,1,1,-14),10,Theme.colors.onPanel,true)
    captionLabel.FontFace=Theme.fonts.heading
    captionLabel.TextScaled=true
    local capLimit=Instance.new("UITextSizeConstraint",captionLabel);capLimit.MinTextSize,capLimit.MaxTextSize=8,10
    captionLabel.TextXAlignment=Enum.TextXAlignment.Center
    captionLabel.TextStrokeColor3,captionLabel.TextStrokeTransparency=Theme.colors.outline,.7
    table.insert(shortcuts, { button = action, icon = icon })
    local function showTooltip()
        if true then return end -- labels and selection metadata already describe these controls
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
local rewardsButton = shortcut(beforeLevel, "SphereCollection", "Sphere Collection", "StarterSphere")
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
currency.BackgroundColor3=Theme.colors.pink
local currencyIcon = Interface.icon(currency, "Gem", P.peach, 32, UDim2.new(0, 3, 0.5, 0))
currencyIcon.AnchorPoint = Vector2.new(0, 0.5)
local currencyText = label(currency, "Score", "Loading", UDim2.new(1, -63, 1, 0), UDim2.fromOffset(39, 0), 14, P.white, true)
currencyText.FontFace=Theme.fonts.heading
local currencyPlus = label(currency, "ViewScore", "›", UDim2.fromOffset(17, 24), UDim2.new(1, -21, 0.5, -12), 16, P.mint, true)
currencyPlus.TextXAlignment = Enum.TextXAlignment.Center
currency.Interactable, currency.Selectable = false, false

local levelNav = frame(dock, "LevelNavigation", UDim2.fromOffset(144, 40), UDim2.fromScale(0.5, 0.5), P.navy, 1)
levelNav.AnchorPoint = Vector2.new(0.5, 0.5)
rounded(levelNav, 10)
local prevStage = button(levelNav, "PreviousLevel", "", UDim2.fromOffset(32, 40), UDim2.fromOffset(0, 0))
local levelsButton = button(levelNav, "CurrentLevel", "Level 1", UDim2.new(1, -64, 1, 0), UDim2.fromOffset(32, 0))
local nextStage = button(levelNav, "NextLevel", "", UDim2.fromOffset(32, 40), UDim2.new(1, -32, 0, 0))
prevStage.BackgroundColor3,nextStage.BackgroundColor3=Theme.colors.sky,Theme.colors.sky
levelsButton.BackgroundColor3=Theme.colors.sky
levelsButton.TextScaled=true
local levelTextLimit=Instance.new("UITextSizeConstraint")
levelTextLimit.MinTextSize,levelTextLimit.MaxTextSize,levelTextLimit.Parent=11,14,levelsButton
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


local seamPill = frame(rail, "SeamStatus", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 0), P.navy, 0.07)
rounded(seamPill, 10, P.peach)
seamPill.LayoutOrder, seamPill.Visible = 4, false
local seamLabel = label(seamPill, "Info", "TURN TO ALIGN", UDim2.new(1, -14, 1, 0), UDim2.fromOffset(7, 0), 12, P.peach, true)
seamLabel.TextXAlignment = Enum.TextXAlignment.Center

local gravity = { driveStick = Vector2.zero }



local shade = frame(dialogs, "LevelSelector", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0),
    Color3.fromRGB(10, 18, 34), 1)
shade.ZIndex, shade.Active, shade.Visible = 20, true, false
local selector = frame(shade, "Panel", UDim2.new(1, -24, 1, -24), UDim2.fromScale(0.5, 0.5), P.navy, 0)
selector.AnchorPoint = Vector2.new(0.5, 0.5)
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(500, 560)
sizeLimit.Parent = selector
rounded(selector, 15, P.mint)
selector.BackgroundColor3=Theme.colors.base
local selectorScale = Instance.new("UIScale")
selectorScale.Parent = selector
do
    local header=frame(selector,"TitleRibbon",UDim2.fromOffset(170,36),UDim2.fromOffset(10,-12),Theme.colors.blue)
    rounded(header,12,Theme.colors.outline)
    Theme.buttonDepth(header)
    Interface.icon(header,"Level",Theme.colors.onPanel,30,UDim2.fromOffset(7,7))
    local title=label(header,"Title","Levels",UDim2.new(1,-52,1,0),UDim2.fromOffset(44,0),23,Theme.colors.onPanel,true)
    title.TextStrokeColor3,title.TextStrokeTransparency=Theme.colors.outline,.15
end
local closeLevels = button(selector, "Close", "?", UDim2.fromOffset(66, 44), UDim2.new(1, -80, 0, 7),Theme.colors.danger)
local levelSummary = label(selector, "Progress", "Loading progress…",
    UDim2.new(1, -32, 0, 35), UDim2.fromOffset(16, 47), 13, P.muted)
levelSummary.TextColor3=Theme.colors.panelMuted
levelSummary.TextWrapped = true
levelSummary.TextTruncate = Enum.TextTruncate.None
local levelRows = Instance.new("ScrollingFrame")
levelRows.Name = "LevelRows"
levelRows.Size = UDim2.new(1, -32, 1, -151)
levelRows.Position = UDim2.fromOffset(16, 84)
levelRows.BackgroundTransparency = 0
levelRows.BackgroundColor3=Theme.colors.surface
rounded(levelRows,12)
levelRows.BorderSizePixel = 0
levelRows.ScrollBarThickness = 5
levelRows.CanvasSize = UDim2.fromOffset(0, 0)
levelRows.AutomaticCanvasSize = Enum.AutomaticSize.Y
levelRows.Parent = selector
Theme.focus(levelRows)
local levelLayout = Instance.new("UIListLayout")
levelLayout.Padding = UDim.new(0, 6)
levelLayout.SortOrder = Enum.SortOrder.LayoutOrder
levelLayout.Parent = levelRows
local previousPage = button(selector, "Previous", "‹", UDim2.fromOffset(34, 34), UDim2.new(0, 16, 1, -48))
local nextPage = button(selector, "Next", "›", UDim2.fromOffset(34, 34), UDim2.new(0, 96, 1, -48))
local pageLabel = label(selector, "Page", "", UDim2.fromOffset(46, 34), UDim2.new(0, 50, 1, -48), 11, P.muted)
pageLabel.TextColor3=Theme.colors.panelMuted
pageLabel.TextXAlignment = Enum.TextXAlignment.Center
local continueLevel = button(selector, "Continue", "Continue", UDim2.fromOffset(108, 34),
    UDim2.new(1, -124, 1, -48), Theme.colors.syncAccept)



local completionPanel = frame(dialogs, "Completion", UDim2.new(1, -24, 0, 152), UDim2.fromScale(0.5, 0.5))
completionPanel.AnchorPoint = Vector2.new(0.5, 0.5)
completionPanel.Visible, completionPanel.ZIndex = false, 19
local completionLimit = Instance.new("UISizeConstraint")
completionLimit.MaxSize = Vector2.new(400, 152)
completionLimit.Parent = completionPanel
rounded(completionPanel, 15, P.peach)
completionPanel.BackgroundColor3=Theme.colors.base
local completionScale = Instance.new("UIScale")
completionScale.Parent = completionPanel
local completionTitle = label(completionPanel, "Title", "LEVEL COMPLETE", UDim2.new(1, -72, 0, 20),
    UDim2.fromOffset(12, 8), 12, P.peach, true)
Interface.icon(completionPanel,"Completion",Theme.colors.reward,32,UDim2.fromOffset(8,2)).Name="CompletionTrophy"
completionTitle.Position,completionTitle.Size=UDim2.fromOffset(46,8),UDim2.new(1,-114,0,20)
Interface.icon(completionPanel,"IQ",Theme.colors.pink,24,UDim2.new(1,-36,0,55)).Name="CompletionIQ"
completionPanel.CompletionIQ.Visible=false
local completionName = label(completionPanel, "Level", "", UDim2.new(1, -24, 0, 54), UDim2.fromOffset(12, 34), 15, P.white, true)
completionTitle.TextColor3=Theme.colors.reward
completionName.TextColor3=Theme.colors.onPanel
completionName.TextWrapped = true
completionName.TextTruncate = Enum.TextTruncate.None
local dismissCompletion = button(completionPanel, "Dismiss", "Close", UDim2.fromOffset(58, 44), UDim2.new(1, -68, 0, 3))
local replay = button(completionPanel, "Replay", "Replay", UDim2.fromOffset(104, 44), UDim2.fromOffset(12, 96))
local completionLevels = button(completionPanel, "Levels", "Levels", UDim2.fromOffset(104, 44),
    UDim2.new(1, -116, 0, 96), Theme.colors.reward)

local notifications=require(ReplicatedStorage:WaitForChild("ParallaxContextNotifications")).new(safeRoot,
    function() return presentation.reduceMotion end)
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
    notifications:layout(safeRoot.AbsoluteSize,UserInputService.PreferredInput==Enum.PreferredInput.Touch)
    notifications:suppress(scrim.Enabled or GuiService.MenuIsOpen)
    local area = safeRoot.AbsoluteSize
    arrival:layout(area, UserInputService.PreferredInput == Enum.PreferredInput.Touch, rotation.AbsoluteSize.X)
    arrival:suppress(scrim.Enabled or GuiService.MenuIsOpen)
    completionBanner:layout(area, UserInputService.PreferredInput == Enum.PreferredInput.Touch, rotation.AbsoluteSize.X)
    completionBanner:suppress(scrim.Enabled or GuiService.MenuIsOpen)
    local gutter = 0
    dialogs.Position = UDim2.fromOffset(0, gutter)
    dialogs.Size = UDim2.new(1, 0, 1, scrim.Enabled and 0 or -math.min(136,area.Y*.30))
end
local completionToastUntil = 0
local function announce(message, duration, accent)
    local text=tostring(message)
    if text=="" then return end
    local lower=text:lower()
    local kind=(lower:find("failed") or lower:find("could not")) and "error"
        or (lower:find("unavailable") or lower:find("wait") or lower:find("cannot") or lower:find("expired")) and "warning"
        or (lower:find("gleams") or lower:find("claimed") or lower:find("reward")) and "rewards" or "information"
    if interactionGate and interactionGate.key and kind~="error" and kind~="warning" then return end
    if not duration and os.clock()<completionToastUntil and kind=="information" then return end
    local title,detail=text,""
    if #text>52 then
        title=kind=="error" and "Please try again" or kind=="warning" and "Please note" or "Update"
        detail=text
    end
    if kind=="error" or kind=="warning" then presentation:cue("Error") end
    notifications:push(title,detail,kind,text,math.max(duration or 2.8,#text>100 and 5 or 2.8))
end
ops.onMessage = announce

local MenuKit = require(ReplicatedStorage.ParallaxMenuKit)
local syncHUD = require(ReplicatedStorage.ParallaxSyncHUD).new(safeRoot, currency, presentation, controlRemote,
    { rotation, overflow, seamPill, hintArea, arrival.root, completionBanner.root,
        ops.modal.card, selector, completionPanel })
local refreshNavigation, refreshRoster

local function closeOtherModals(keep)
    if keep~="AdminControl"then player:SetAttribute("ParallaxAdminOpen",false)end
    if keep~="DuoRecords"then player:SetAttribute("ParallaxRecordsOpen",false)end
    for _, panel in { shade, completionPanel } do
        if panel ~= keep then panel.Visible = false end
    end
    if keep ~= ops.overlay then ops:close(true) end
end
ops.onOpening = function() closeOtherModals(ops.overlay) end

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
    CameraView:resetFraming()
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
    local paid = currentStage >= 4
    local enabled = currentStage >= 1 and currentStage <= 3 or (currentStage ~= 0 and presentation.hints and not puzzleFinished and not routeActive)
    hintButton.Interactable, hintButton.Selectable = enabled, enabled
    hintCard.Visible = false -- Paid guidance stays readable in the scrollable Hints panel.
    local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
    local tutorial = touch and level.touchTutorial or level.tutorial
    local freeHint = level.hintSteps and level.hintSteps[hintTier] or tutorial or level.hint
    hint.Text = paid and "" or freeHint
    hintButton:SetAttribute("Tooltip", currentStage <= 3 and "Replay tutorial" or (paid and "Hints: reread free / unlock new tier" or "Hint"))
end

local function displayHint()
    operationsRemote:FireServer("HintUsed",currentStage)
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
    if duo.session or duo.reserved then announce("Leave Duo before using hints.");return end
    if currentStage == 0 then return end
    if tutorial and currentStage <= 3 and not watchingId and not role then
        operationsRemote:FireServer("HintUsed",currentStage)
        presentation:cue("Hint")
        tutorial:start(currentStage, true)
        return
    end
    if not presentation.hints then return end
    if currentStage >= 4 then
        ops:show("Hints")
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
    presentation:cue("Hint")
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
    local recordsOpen=player:GetAttribute("ParallaxRecordsOpen")==true
    local adminOpen=player:GetAttribute("ParallaxAdminOpen")==true
    local modal = adminOpen or recordsOpen or shade.Visible or ops.overlay.Visible or completionPanel.Visible
    local wasModal = scrim.Enabled
    scrim.Enabled = modal
    backpackVisibility:setBlocked((modal and not adminOpen) or player:GetAttribute("ParallaxJoinFinished")~=true
        or player:GetAttribute("ParallaxBackpackSuppressed")==true
        or (backpackVisibility.previous~=nil and GuiService.MenuIsOpen))
    if modal and not wasModal and duo.session then duo.remote:FireServer("Input",duo:packet("Pause")) end
    hud.Visible = not modal and not GuiService.MenuIsOpen
    topGui.Enabled = not GuiService.MenuIsOpen
    dock.Visible = not modal
    if modal then shortcutTooltip.Visible = false end
    placeToast()
    if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and not GuiService.MenuIsOpen and not recordsOpen and not adminOpen then
        local activeModal = (shade.Visible and shade) or (ops.overlay.Visible and ops.overlay)
            or (completionPanel.Visible and completionPanel)
        local target = (shade.Visible and closeLevels) or (ops.overlay.Visible and ops.closeButton)
            or (completionPanel.Visible and completionLevels) or (wasModal and levelsButton)
        local selected = GuiService.SelectedObject
        if target and (not activeModal or not selected or not selected:IsDescendantOf(activeModal)) then
            GuiService.SelectedObject = target
        end
    end
    setControlsEnabled((role == nil or role == "Driver") and not duo.reserved and not (duo.session and (duo.session.role=="Pilot" or duo.session.phase~="Playing")) and watchingId == nil and not modal)
    gravity.refresh()
    dialInteraction.update()
    local otherId = duo.session and duo.session.partnerId or partnerId or watchingId
    local other = otherId and Players:GetPlayerByUserId(otherId)
    local mode = duo.reserved and "DuoWaiting" or role or (watchingId and "Watch") or (watchedBy ~= "" and "Audience") or nil
    syncHUD:session(mode, (other and other.DisplayName) or (duo.reserved and duo.reserved.message) or (mode == "Audience" and watchedBy) or "Player",
        role and syncExpiresAt or nil, otherId)
    ops.modal.reserved = mode and 52 or 0
    ops.modal:resize()
    selector.Size = UDim2.new(1, -24, 1, mode and -76 or -24)
    selector.Position = UDim2.new(0.5, 0, 0.5, mode and -26 or 0)
    syncHUD:update(modal or GuiService.MenuIsOpen or (tutorial and tutorial.active ~= nil and tutorial.active ~= false))
    seamPill.Visible = levelsById[currentStage].mechanic == "Seam" and watchingId == nil
    if refreshNavigation then refreshNavigation() end
    if duo.uiMode then duo.uiMode:set(duo.session~=nil or duo.reserved~=nil)end
end
player:GetAttributeChangedSignal("ParallaxJoinFinished"):Connect(updateControls)
player:GetAttributeChangedSignal("ParallaxBackpackSuppressed"):Connect(updateControls)
ops.onModal = updateControls
player:GetAttributeChangedSignal("ParallaxRecordsOpen"):Connect(function()
    if player:GetAttribute("ParallaxRecordsOpen")then closeOtherModals("DuoRecords")end
    updateControls()
end)
player:GetAttributeChangedSignal("ParallaxAdminOpen"):Connect(function()
    if player:GetAttribute("ParallaxAdminOpen")then
        closeOtherModals("AdminControl")
        gravity.sphere:cancel()
        actionRemote:FireServer("StopMotion")
    end
    updateControls()
end)

local eventDecor
ops.onEffect = function(kind, visual)
    if interactionGate and interactionGate.key then return end
    if kind == "Confetti" then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        presentation:celebrate(root, Theme.colors.reward)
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
        presentation:celebrate(room:FindFirstChild("GoalPad"), Theme.colors.reward)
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

settingsButton.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(settingsButton) then return end
    ops:show("Settings")
end)

ops.onPreferences = function(preferences)
    player:SetAttribute("ParallaxJoinReduceMotion", preferences.reduceMotion == true)
    player:SetAttribute("ParallaxSphereEffectsQuality",preferences.quality)
    player:SetAttribute("ParallaxJoinPreferencesReady", true)
    local updatedQuality = presentation.quality ~= preferences.quality
    local updatedMotion = presentation.reduceMotion ~= preferences.reduceMotion
    local updatedHints = presentation.hints ~= preferences.hints
    presentation.quality, presentation.reduceMotion = preferences.quality, preferences.reduceMotion
    presentation.volume, presentation.cameraSpeed = preferences.volume / 100, preferences.cameraSpeed
    player:SetAttribute("ParallaxSphereSensitivity",presentation.cameraSpeed)
    presentation.audio:applyPreferences(preferences)
    presentation.hints = preferences.hints
    if updatedMotion then
        arrival:applyMotionPreference()
        completionBanner:applyMotionPreference()
    end
    if updatedMotion or updatedQuality then presentation:applyQuality() end
    if updatedHints then
        if not presentation.hints then
            showedHint = false
            presentation:clearHintOutlines()
            if tutorial then tutorial:finish(false) end
        end
        updateHint()
    end
end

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
        if current then status = "Current · Return to Start" end
        if level.placeholder then
            status = current and "Current · Welcome" or (unlocked and "Welcome · Visit" or "Locked")
        end
        local score=ops.state.performance and ops.state.performance.levels[tostring(id)]
        local scoreText=score and string.format("%d / %d IQ · %d remaining",score.gleams,score.maximum,score.maximum-score.gleams) or "Performance record unavailable"
        if score and score.bestMs then scoreText..=string.format(" · PB %.2fs",score.bestMs/1000) end
        local row = button(levelRows, "Level" .. id, "", UDim2.new(1, -9, 0, 73), UDim2.fromOffset(0, 0),
            current and Theme.colors.primary or P.navyLight)
        row.LayoutOrder = index
        row.AutoButtonColor, row.Interactable = unlocked, unlocked
        label(row, "Name", id .. "  " .. level.name, UDim2.new(1, -20, 0, 22),
            UDim2.fromOffset(10, 3), 14, unlocked and P.white or P.muted, true)
        label(row, "Status", status .. "  ·  " .. level.chapter, UDim2.new(1, -20, 0, 18),
            UDim2.fromOffset(10, 26), 12, unlocked and P.mint or P.muted)
        label(row,"Performance",scoreText,UDim2.new(1,-20,0,18),UDim2.fromOffset(10,48),11,P.muted)
        if unlocked then row.Activated:Connect(function()
            if current and not level.placeholder then
                if interactionGate and interactionGate:intercept(row) then return end
                actionRemote:FireServer("ReturnToStart")
            else requestLevel(id) end
        end) end
    end
    if resetScroll then levelRows.CanvasPosition = Vector2.zero end
end

local function stopAssistance()
    if duo.session then duo.remote:FireServer("Leave",duo:packet());return end
    if duo.reserved then duo.remote:FireServer("Cancel");return end
    controlRemote:FireServer("Stop")
end
syncHUD.onStop = stopAssistance
refreshRoster = function()
    if ops.open and ops.page == "Sync" then ops:render(false) end
end
syncHUD.onChanged = refreshRoster

ops.onSync = function(panel)
    local C = MenuKit.colors
    panel:copy("WatchGuide", "Watch: See another player's perspective.", 34)
    panel:copy("DriveGuide", "Guide: Let another player help you move and rotate.", 36)
    local busy = role ~= nil or watchingId ~= nil
    if busy then panel:button("End", watchingId and "Exit Watch" or "STOP", stopAssistance, "danger") end
    local outgoing = syncHUD.outgoing
    if outgoing then
        panel:copy("Outgoing", "REQUEST PENDING · Waiting for " .. outgoing.driverName, 42, true)
        panel:button("CancelRequest", "Cancel request", function() syncHUD:cancel() end)
    end
    local incoming = syncHUD:first()
    if incoming and not role then
        panel:copy("Incoming", incoming.ownerName .. " is asking you to guide them.", 35, true)
        panel:button("Accept", "Start guiding", function() syncHUD:respond("Accept", incoming) end, "primary")
        panel:button("Decline", "Decline", function() syncHUD:respond("Decline", incoming) end)
    end
    panel:button("Ping", "Ping teammates", function() controlRemote:FireServer("Ping") end)
    local count = 0
    for _, other in Players:GetPlayers() do
        if other == player then continue end
        count += 1
        local stats = other:FindFirstChild("leaderstats")
        local level = stats and stats:FindFirstChild("Level")
        local same = level and level.Value == currentStage
        local humanoid = other.Character and other.Character:FindFirstChildOfClass("Humanoid")
        local activity = other:GetAttribute("ParallaxSyncBusy")
        local sameChamber = same and humanoid and humanoid.Health > 0 and not other:GetAttribute("ParallaxTutorialActive")
        local driveReady = sameChamber and activity ~= "Drive" and not other:GetAttribute("ParallaxSyncPaused")
        local watchReady = sameChamber and activity == nil
        local status = not level and "Loading" or not same and "Different chamber"
            or activity == "Watch" and "Watching" or activity == "Drive" and "Guiding"
            or (driveReady or watchReady) and "Available" or "Unavailable"
        local card = panel:row("Member" .. other.UserId, 112)
        MenuKit.avatar(card, other.UserId, 44, UDim2.fromOffset(10, 9))
        MenuKit.text(card, "Name", other.DisplayName, UDim2.new(1, -76, 0, 24), UDim2.fromOffset(64, 7), 16, C.text, true)
        MenuKit.text(card, "Availability", (level and ("Level " .. level.Value .. "  ·  ") or "") .. status,
            UDim2.new(1, -76, 0, 22), UDim2.fromOffset(64, 31), 13, (driveReady or watchReady) and C.cyan or C.muted)
        local confetti = same and ops.state.social and (ops.state.pranks or 0) > 0
            and other:GetAttribute("ParallaxSocialEffects") == true
        local width = confetti and 1 / 3 or 1 / 2
        local actions = {
            { "Watch", "Watch", watchReady and not role and watchingId ~= other.UserId
                and function() controlRemote:FireServer("Watch", other.UserId) end },
            { "Drive", "Request Guide", driveReady and not busy and not outgoing and function()
                controlRemote:FireServer("Request", other.UserId)
            end },
        }
        if confetti then
            table.insert(actions, { "Gift", "Confetti", function() operationsRemote:FireServer("Prank", other.UserId) end })
        end
        for index, action in actions do
            local control = MenuKit.action(card, action[1], "    " .. action[2], UDim2.new(width, -12, 0, 44),
                UDim2.new((index - 1) * width, 7, 0, 61), action[3] or nil, index == 2 and "primary" or "inset")
            control.TextSize = 12
            MenuKit.art(control, action[1], 18, UDim2.fromOffset(6, 11))
        end
    end
    if count == 0 then panel:copy("Empty", "You’re the only player in this server.", 44, true) end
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

-- Nexus controls reuse the existing selector and personal progression snapshot.
do
    local home=button(selector,"Nexus","Nexus - Social Lobby",UDim2.new(1,-32,0,34),UDim2.fromOffset(16,84))
    levelRows.Position=UDim2.fromOffset(16,124)
    levelRows.Size=UDim2.new(1,-32,1,-191)
    home.Activated:Connect(function()
        if interactionGate and interactionGate:intercept(home) then return end
        actionRemote:FireServer("ReturnToLobby")
        setSelectorOpen(false)
    end)
    local function updateSign()
        local room=roomsFolder:FindFirstChild("SharedStage0")
        local sign=room and room:FindFirstChild("Architecture") and room.Architecture:FindFirstChild("ContinueSign")
        local text=sign and sign:FindFirstChild("Lettering") and sign.Lettering:FindFirstChild("Text")
        local level=levelsById[furthestLevel]
        if text and level then
            local destination=sign.Lettering:FindFirstChild("Destination")
            if destination then text.Text="CONTINUE";destination.Text="LEVEL "..furthestLevel.."\n"..string.upper(level.name)
            else text.Text="CONTINUE\nLevel "..furthestLevel.." - "..level.name end
        end
    end
    stateRemote.OnClientEvent:Connect(function() task.defer(updateSign) end)
    local function bindLobby(room)
        if room.Name~="SharedStage0" then return end
        task.spawn(function()
            -- Remote state can arrive before the replicated sign descendants.
            local architecture=room:WaitForChild("Architecture",5)
            local sign=architecture and architecture:WaitForChild("ContinueSign",5)
            local lettering=sign and sign:WaitForChild("Lettering",5)
            if lettering and lettering:WaitForChild("Text",5) and room.Parent==roomsFolder then
                lettering:WaitForChild("Destination",5)
                updateSign()
            end
        end)
    end
    roomsFolder.ChildAdded:Connect(bindLobby)
    local existing=roomsFolder:FindFirstChild("SharedStage0");if existing then bindLobby(existing) end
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
    levelsButton.Text = if currentStage==-1 then "Twin Paths" elseif currentStage == 0 then levelsById[0].name else "Level " .. currentStage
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
    ops.category = "Gamepasses"
    ops:show("Shop")
    operationsRemote:FireServer("Open")
end)
currency.Activated:Connect(function()
    if interactionGate and interactionGate:intercept(currency) then return end
    ops:show("Gleams")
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

ops.onState = function(state, before)
    presentation.completionCosmetic = state.equippedCosmetics and state.equippedCosmetics.Completion
    if state.save == false then
        currencyText.Text = "Unavailable"
    elseif type(state.gleams) == "number" then
        currencyText.Text = "IQ " .. formatGleams(state.gleams)
        if before.gleams and state.gleams > before.gleams then
            presentation:cue("Gleams")
            currencyText.TextColor3 = P.peach
            presentation:animate(currencyText, 0.55, { TextColor3 = P.white })
            if not presentation.reduceMotion then
                local counter = Instance.new("NumberValue")
                counter.Value = before.gleams
                local connection = counter.Changed:Connect(function(value)
                    if ops.state == state then currencyText.Text = "IQ " .. formatGleams(math.round(value)) end
                end)
                local tween = game:GetService("TweenService"):Create(counter, TweenInfo.new(0.44), { Value = state.gleams })
                tween.Completed:Once(function() connection:Disconnect(); counter:Destroy() end)
                tween:Play()
            end
        end
    end
    if before.ownedSpheres then
        for key,owned in state.ownedSpheres or {} do
            if owned and not before.ownedSpheres[key] then presentation:cue("Collect");break end
        end
    end
    currency.Interactable, currency.Selectable = true, true
    if gravity.continuousSphere then gravity.continuousSphere:setSkin(state.equippedSphere, state.ownedSpheres, state.studioSpheres) end
    updateHint()
    refreshNavigation()
    refreshRoster()
    if shade.Visible then refreshLevels(false) end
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
    ops:show("Sync")
    operationsRemote:FireServer("Open")
end)

local LegacySphere=require(ReplicatedStorage:WaitForChild("ParallaxGravityNavigator"))
local function controlledSubjectId()
    return duo.session and duo.session.subjectId or (role == "Driver" and partnerId or player.UserId)
end
presentation.audio.subject = function()
    local subject=Players:GetPlayerByUserId(watchingId or controlledSubjectId())
    return subject and subject.Character and subject.Character:FindFirstChild("HumanoidRootPart")
end
local function sphereState(continuous)
    local usesContinuous=true
    local visible = usesContinuous==continuous and not duo.reserved and not (duo.session and duo.session.role=="Pathfinder") and not watchingId and role ~= "Owner"
        and not player:GetAttribute("ParallaxObjectControlActive")
    local config = levelsById[currentStage].gravity
    local subject = Players:GetPlayerByUserId(controlledSubjectId()) or player
    local humanoid = subject and subject.Character and subject.Character:FindFirstChildOfClass("Humanoid")
    return {
        view = currentView, frame = gravity.orientation, name = gravity.orientationName, config = config,profile=levelsById[currentStage],
        sensitivity=presentation.cameraSpeed,
        tutorialGesture=tutorial and tutorial:gestureMode(),
        onGesture=function(kind,angle,directed) if tutorial then tutorial:gesture(kind,angle,directed) end end,
        visible = visible, enabled = visible and not duo.reserved and (not duo.session or duo.session.phase=="Playing") and not (tutorial and tutorial.active==4) and humanoid ~= nil and humanoid.Health > 0
            and not (player.Character and player.Character:GetAttribute("ParallaxSeated"))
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
    if dragging then CameraView:cancelInput();CameraView:resetView() end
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
do
    local seatConnection
    local function bindSeat(character)
        if seatConnection then seatConnection:Disconnect() end
        if not character then return end
        seatConnection=character:GetAttributeChangedSignal("ParallaxSeated"):Connect(function()
            if character:GetAttribute("ParallaxSeated") then gravity.sphere:cancel() end
            gravity.sphere:refresh()
        end)
    end
    player.CharacterAdded:Connect(bindSeat);bindSeat(player.Character)
    gui.Destroying:Once(function()if seatConnection then seatConnection:Disconnect() end end)
end
player:GetAttributeChangedSignal("ParallaxObjectControlActive"):Connect(function()
    if player:GetAttribute("ParallaxObjectControlActive") then gravity.sphere:cancel() end
    gravity.sphere:refresh()
end)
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
            blocked=duo.session~=nil or watchingId~=nil or role~=nil or scrim.Enabled or GuiService.MenuIsOpen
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
        arrival:cancel();completionBanner:cancel();pendingArrival=nil;notifications:clear()
        if role or watchingId then controlRemote:FireServer("Stop") end
    end,updateControls)
tutorial.onMode=function(t) interactionGate:sync(t) end
gui.Destroying:Once(function() interactionGate:destroy() end)
CameraView:bind(hud,function()
    local selected=GuiService.SelectedObject
    local grip=gravity.continuousSphere.grip
    local gamepadBlocked=selected~=nil and selected~=grip and selected~=CameraView.resetButton
    return {level=levelsById[currentStage],gesture=gravity.continuousSphere.start~=nil,
        spherePad=gravity.continuousSphere.pad,grip=grip,gamepadBlocked=gamepadBlocked,
        context=tostring(currentStage).."/"..tostring(gravity.continuous and gravity.continuous.epoch)
            .."/"..tostring(duo.session and duo.session.id).."/"..tostring(role).."/"..tostring(watchingId),
        sensitivity=presentation.cameraSpeed,
        enabled=focus~=nil and not duo.reserved and not watchingId and role~="Owner" and not scrim.Enabled and not GuiService.MenuIsOpen
            and not player:GetAttribute("ParallaxObjectControlActive")
            and not (chatInput and chatInput.IsFocused)
            and (not duo.session or duo.session.phase=="Playing")}
end)
CameraView:anchorReset(levelNav,overflow)
gui.Destroying:Once(function() CameraView:destroy() end)
ContinuousHold:bind(script,gui)
gravity.refresh()
local sphereNoticeKey
local sphereNotices = {
    AirBudget = "Air hold used up. Land to recharge, or use Levels → Return to Start.",
    Cooldown = "Wait a moment, then grab the sphere again.",
    AlreadyHolding = "Release the sphere before grabbing again.",
    Unavailable = "Sphere unavailable. Wait for your character, then try again.",
    HoldLimit = "Hold time reached. Release, then grab again.",
    Watchdog = "Sphere released after an input interruption. Try grabbing again.",
    Displacement = "Sphere released because your character moved too far. Try again.",
}
remoteFolder:WaitForChild("SphereState").OnClientEvent:Connect(function(snapshot)
    if type(snapshot)~="table" or snapshot.stage~=currentStage or snapshot.subjectId~=controlledSubjectId() then return end
    gravity.continuous=snapshot
    gravity.continuousSphere:sync(snapshot)
    presentation.audio:sphere(snapshot)
    if snapshot.notice then
        local key = tostring(snapshot.epoch) .. "/" .. tostring(snapshot.notice.id)
        if key ~= sphereNoticeKey then
            sphereNoticeKey = key
            announce(sphereNotices[snapshot.notice.reason] or sphereNotices.Unavailable, 3)
        end
    end
    if snapshot.seamError~=nil then seamLinked=snapshot.seamError<=0.8 end
end)

player.CharacterRemoving:Connect(function() gravity.sphere:reset();ContinuousHold:clear() end)

function gravity.sampleMotion(kind)
    if not InputTrace.enabled then return end
    local target = Players:GetPlayerByUserId(controlledSubjectId()) or player
    local root = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if root then
        gravity[kind] = { root = root, position = root.Position, expires = os.clock() + 0.65 }
    end
end

function gravity.requestJump()
    if duo.reserved then return end
    if duo.session and (duo.session.phase~="Playing" or duo.session.role~="Pathfinder" or (gravity.continuous and gravity.continuous.holding)) then return end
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
local function dismissModal(immediate)
    if not scrim.Enabled then return end
    if player:GetAttribute("ParallaxAdminOpen")then
        player:SetAttribute("ParallaxAdminOpen",false)
    elseif ops.overlay.Visible then
        ops:close(immediate)
        if immediate then updateControls() end
    else
        closeOtherModals(nil)
        updateControls()
    end
end
GuiService.MenuOpened:Connect(function()
    arrival:suppress(true)
    completionBanner:suppress(true)
    gravity.sphere:cancel()
    dismissModal(true)
    hud.Visible = false
    topGui.Enabled = false
end)
GuiService.MenuClosed:Connect(function()
    updateControls()
    arrival:suppress(scrim.Enabled)
    completionBanner:suppress(scrim.Enabled)
    hud.Visible = not scrim.Enabled
    topGui.Enabled = not GuiService.MenuIsOpen
end)
UserInputService.InputBegan:Connect(function(input, processed)
    if duo.reserved and not processed and not GuiService.MenuIsOpen and input.KeyCode==Enum.KeyCode.ButtonB then duo.remote:FireServer("Cancel");return end
    if input.KeyCode == Enum.KeyCode.ButtonR3
        or (input.KeyCode == Enum.KeyCode.K and not UserInputService:GetFocusedTextBox() and not (chatInput and chatInput.IsFocused)) then
        if not GuiService.MenuIsOpen and (duo.session or syncHUD.active) then stopAssistance(); return end
    end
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

duo.uiMode=require(ReplicatedStorage.ParallaxDuoUIMode).new({roots={dock,overflow,currency,hintArea,seamPill,shortcutTooltip,completionPanel,arrival.root,completionBanner.root},
    settings=settingsButton,settingsRoot=topArea,social=syncHUD,onEnter=function()
        arrival:cancel();completionBanner:cancel();pendingArrival=nil;ops:close(true);setSelectorOpen(false)
        notifications:dropTransient({"completion:","path-aligned:"})
        gravity.sphere:reset();ContinuousHold:clear()
    end})
duo.ui=require(ReplicatedStorage.ParallaxDuoHUD).new(safeRoot,function()return not scrim.Enabled and (duo.session or duo.reserved)or nil end,
    function()if duo.session then duo.remote:FireServer("Leave",duo:packet())elseif duo.reserved then duo.remote:FireServer("Cancel")end end,
    function()if duo.session then duo.remote:FireServer("Replay",duo:packet())end end,topArea)
duo.effects=require(ReplicatedStorage.ParallaxDuoEffects).new(function()return duo.session end,presentation,roomsFolder)
gui.Destroying:Once(function()duo.effects:destroy();duo.ui:destroy();duo.uiMode:destroy()end)
duo.remote.OnClientEvent:Connect(function(event,payload)
    if type(payload)~="table" then return end
    if event=="Notice" then announce(payload.message or "");return end
    if event=="Reserved" then duo.reserved=payload
    elseif event=="Idle" then duo.reserved=nil
    elseif event=="Started" then
        if tutorial then tutorial:finish(false) end
        gravity.sphere:reset();sharedCamera:clear();ContinuousHold:clear();cameraRig.clearWatch()
        duo.session=payload;duo.reserved=nil;duo.sequence=0;duo.readySent=nil
        ops:close(true);setSelectorOpen(false)
        gravity.sentMove,gravity.desiredMove=nil,nil
        actionRemote:FireServer("Sync")
    elseif event=="Updated" then
        local previous=duo.session
        if previous and payload.id~=previous.id then return end
        if not previous or payload.epoch~=previous.epoch then
            gravity.sphere:reset();sharedCamera:clear();ContinuousHold:clear();cameraRig.reset();duo.sequence=0;duo.readySent=nil
        end
        duo.session=payload
    elseif event=="Ended" then
        if duo.session and payload.id~=duo.session.id then return end
        gravity.sphere:reset();sharedCamera:clear();ContinuousHold:clear();ContinuousVisibility:clear();CameraView:clearNearAvatar()
        duo.session=nil;duo.reserved=nil;gravity.sentMove,gravity.desiredMove=nil,nil
        cameraRig.reset();actionRemote:FireServer("Sync")
        announce(payload.message or "Back to Solo.")
    end
    updateControls()
end)
GuiService.MenuOpened:Connect(function()
    if duo.session then gravity.sphere:cancel();duo.remote:FireServer("Input",duo:packet("Pause")) end
end)
gui.Destroying:Once(function() if duo.session then duo.remote:FireServer("Leave",duo:packet()) elseif duo.reserved then duo.remote:FireServer("Cancel") end end)

controlRemote.OnClientEvent:Connect(function(event, payload)
    if type(event) ~= "string" or typeof(payload) ~= "table" then return end
    if interactionGate and interactionGate.key and (event == "Notice" or event == "Ping") then return end
    if event == "Notice" then
        announce(payload.message or "")
    elseif event == "Invite" or event == "InviteCancelled" or event == "InviteSent" or event == "InviteResolved" then
        if event=="InviteSent" then presentation:cue("Invite") end
        if event=="InviteCancelled" then presentation:cue("Disconnect") end
        syncHUD:receive(event, payload)
        if payload.message and not (interactionGate and interactionGate.key) then announce(payload.message) end
        refreshRoster()
    elseif event == "CameraAudience" then
        cameraBroadcast=payload.enabled==true
    elseif event == "WatchAudience" then
        watchedBy=payload.names or ""
        updateControls()
    elseif event == "WatchStarted" then
        presentation:cue("Accept")
        gravity.sphere:reset()
        ContinuousHold:clear()
        sharedCamera:clear()
        watchingId=payload.partnerId
        cameraRig.reset()
        if ops.page == "Sync" then ops:close(true) end
        updateControls()
    elseif event == "WatchStopped" then
        presentation:cue("Disconnect")
        cameraRig.clearWatch()
        ContinuousHold:clear()
        updateControls()
        announce(payload.message or "Watch ended.")
    elseif event == "Started" then
        ops:close(true)
        presentation:cue("Accept")
        setSelectorOpen(false)
        cameraRig.clearWatch()
        syncExpiresAt = os.clock() + (tonumber(payload.seconds) or 90)
        gravity.sphere:reset()
        sharedCamera:clear()
        ContinuousHold:clear()
        role = payload.role
        partnerId = payload.partnerId
        actionRemote:FireServer("Sync")
        updateControls()
    elseif event == "Stopped" then
        presentation:cue("Disconnect")
        gravity.sphere:reset()
        sharedCamera:clear()
        ContinuousHold:clear()
        role, partnerId = nil, nil
        actionRemote:FireServer("Sync")
        cameraRig.reset()
        syncExpiresAt = 0
        updateControls()
        announce(payload.message or "Guide ended.")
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
    if data.stage==-1 and data.courseSection and duo.section~=data.courseSection then
        duo.section=data.courseSection;levelsById[-1]=DuoCourse.profile(data.courseSection);cameraRig.continuousRoom=nil
    end
    local previousStage = currentStage
    local changed = previousStage ~= data.stage
    if changed then notifications:clear() end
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
        if previousPuzzle then notifications:clear(true) end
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
        if not data.completion and furthestLevel and progress.furthest and progress.furthest>furthestLevel then
            task.delay(.65,function() if gui.Parent then presentation:cue("Unlock") end end)
        end
        furthestLevel, allCompleted, saveAvailable = progress.furthest, progress.allCompleted, progress.saveAvailable
    end
    currentStage, currentView, focus = data.stage, data.view, data.focus
    presentation.audio:setContext(currentStage)
    if data.continuous then presentation.audio:sphere(data.continuous) end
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
    end
    if seamLinked and not wasAligned then presentation:cue("Align") end
    if changed or data.entered then
        showedHint = false
        hintTier = 0
        paidHintText = nil
        presentation:clearHintOutlines()
        hintSerial += 1
        if ops.open and ops.page == "Sync" then ops:close(true) end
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
    if discovered and not (duo.uiMode and duo.uiMode.active) then
        presentation:clearHintOutlines()
        highlightRoute(level, roomsFolder:FindFirstChild("SharedStage" .. currentStage))
        presentation:wash(P.mint, 0.94, 0.22)
        presentation:cue("Align")
        if not (tutorial and tutorial.active) then
            notifications:push("Path aligned","The path is ready to cross.","success","path-aligned:"..currentStage,2.8)
        end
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
        if not completionBanner.active then completionToastUntil = 0 end
        local explicitEntry = requestedArrival and requestedArrival.id == currentStage
            and requestedArrival.character == player.Character and os.clock() <= requestedArrival.expires
        requestedArrival = nil
        if arrivalStage ~= currentStage or explicitEntry then
            arrivalStage = currentStage
            notifications:clear()
            if completionBanner.active then pendingArrival = level else arrival:show(level) end
        end
    elseif data.progression and shade.Visible then
        refreshLevels(false)
    end
    -- Paid guidance is opened deliberately; future levels never auto-offer hints.
    local completionKey = data.completion and (tostring(data.completion.id) .. ":" .. tostring(data.cameraReset))
    if data.completion and duo.uiMode and duo.uiMode.active then lastCompletionKey=completionKey end
    if data.completion and levelsById[data.completion.id] and completionKey ~= lastCompletionKey then
        lastCompletionKey = completionKey
        completionId = data.completion.id
        local result=data.completion.performance
        local resultText
        if result then
            resultText=string.format("%.2fs · +%d IQ%s",result.milliseconds/1000,result.gleams,
                result.assisted and " · Assisted" or (result.personalBest and " · Personal best" or ""))
        end
        presentation.audio:completion(completionKey)
        presentation.audio:portal(completionKey)
        local room = roomsFolder:FindFirstChild("SharedStage" .. completionId)
        presentation:celebrate(room and room:FindFirstChild("GoalPad"), Theme.colors.reward, true)
        if data.completion.releaseComplete or data.completion.caughtUp then
            closeOtherModals(completionPanel)
            completionTitle.Text = data.completion.releaseComplete and "RELEASE COMPLETE" or "LATEST LEVEL COMPLETE"
            completionName.Text = data.completion.releaseComplete
                and "You've completed all available levels! More puzzles coming soon."
                or "You've reached the latest level. Revisit skipped puzzles from Levels."
            completionPanel.CompletionIQ.Visible=resultText~=nil
            if resultText then completionName.Text..="\n"..resultText end
            revealPanel(completionPanel, completionScale)
            updateControls()
        else
            completionToastUntil = os.clock() + 3.25
            arrival:cancel()
            notifications:clear()
            pendingArrival = nil
            data.completion.resultText=resultText
            notifications:push("Level complete",resultText or "Puzzle solved","rewards","completion:"..completionKey,4)
        end
    elseif newlyCompletedAll and not (duo.uiMode and duo.uiMode.active) then
        announce(allCompletedMessage)
    end
    if changed or firstState or data.entered then updateControls() else refreshNavigation() end
    refreshRoster()
    if (firstState or changed or data.entered) and presentation.hints and not duo.session then
        tutorial:arrive(currentStage,completedLevels,tutorialStatuses)
    end
    player:SetAttribute("ParallaxJoinStateReady", true)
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
    local up = config.up or cameraRig.roll.UpVector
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
        if cameraRig.continuousRoom~=room or cameraRig.continuousProfile~=level then
            local ready,routes=pcall(ContinuousCatalogue.compile,room,level)
            if not ready then return end -- room descendants may still be replicating
            cameraRig.continuousRoutes=routes
            cameraRig.continuousRoom=room;cameraRig.continuousProfile=level
        end
        local previews={}
        for index,puzzle in cameraRig.continuousRoutes do
            local score=ContinuousCatalogue.evaluate(puzzle,level,pose,snapshot.dialTurned,false,false)
            previews[index]=math.clamp(1-score/4,0,1)
        end
        local parts
        if room:GetAttribute("DuoArchitecture")then
            -- Streaming may add route fragments later. Scan on membership changes,
            -- rather than walking the decorative aqueduct every rendered frame.
            if cameraRig.routePartsRoom~=room then
                if cameraRig.routeAdded then cameraRig.routeAdded:Disconnect();cameraRig.routeRemoved:Disconnect()end
                cameraRig.routePartsRoom=room;cameraRig.routePartsDirty=true
                cameraRig.routeAdded=room.DescendantAdded:Connect(function()cameraRig.routePartsDirty=true end)
                cameraRig.routeRemoved=room.DescendantRemoving:Connect(function()cameraRig.routePartsDirty=true end)
            end
            if cameraRig.routePartsDirty then
                cameraRig.routeParts={}
                for _,p in room:GetDescendants()do
                    if p:IsA("BasePart")and p:GetAttribute("ContinuousRoute")then table.insert(cameraRig.routeParts,p)end
                end
                cameraRig.routePartsDirty=false
            end
            parts=cameraRig.routeParts
        else parts=room:GetDescendants()end
        for _,p in parts do
            local index=p:IsA("BasePart") and p:GetAttribute("ContinuousRoute")
            if index then
                local relevant=not duo.session or p:GetAttribute("DuoSection")==duo.section
                local active=relevant and snapshot.active and snapshot.active[index]==true
                local target=if not relevant then 1 elseif active then 0
                    elseif snapshot.presentationOptical==false then 1 else 1-0.55*(previews[index] or 0)
                if level.puzzle and not snapshot.routeActive then target=math.max(target,0.55) end
                if snapshot.presentationOptical==false and not active then p.LocalTransparencyModifier=1
                else p.LocalTransparencyModifier+=(target-p.LocalTransparencyModifier)*(1-math.exp(-dt*18)) end
            end
        end
end

cameraRemote.OnClientEvent:Connect(function(packet)
    local subjectId=(duo.session and duo.session.role=="Pathfinder" and duo.session.subjectId) or watchingId or (role == "Owner" and player.UserId)
    local target=subjectId and Players:GetPlayerByUserId(subjectId)
    local root=target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if type(packet)~="table" or (duo.session and (packet.id~=duo.session.id or packet.epoch~=duo.session.epoch)) or packet.subjectId~=subjectId or packet.stage~=currentStage
        or packet.character~=(target and target.Character) or not root or not SyncCamera.valid(packet,root) then return end
    if role == "Owner" and gravity.continuous and packet.epoch~=gravity.continuous.epoch then return end
    sharedCamera:push(packet,os.clock())
end)
local lastCameraPacket=0
local function clearCameraPresentation()
    CameraView:clearNearAvatar()
    CameraView:hideControls()
    ContinuousHold:clear()
    ContinuousVisibility:clear()
    if CameraView.outline then CameraView.outline.Enabled=false;CameraView.outline.Adornee=nil end
    if CameraView.marker then CameraView.marker.Visible=false end
end
RunService:BindToRenderStep("ParallaxCameraBroadcast",Enum.RenderPriority.Camera.Value+2,function()
    local now=os.clock()
    if (not cameraBroadcast and not (duo.session and duo.session.role=="Pilot")) or (duo.session and duo.session.role=="Pathfinder") or watchingId or role=="Owner" or now-lastCameraPacket<0.05 then return end
    local subject=Players:GetPlayerByUserId(controlledSubjectId())
    local camera=workspace.CurrentCamera
    local snapshot=gravity.continuous
    if not subject or not subject.Character or not camera or not snapshot then return end
    lastCameraPacket=now;cameraSequence+=1
    cameraRemote:FireServer({id=duo.session and duo.session.id,subjectId=subject.UserId,character=subject.Character,stage=currentStage,
        epoch=snapshot.epoch,sequence=cameraSequence,pose=camera.CFrame,focus=camera.Focus,
        fov=camera.FieldOfView,frame=snapshot.frame})
end)

RunService:BindToRenderStep("ParallaxCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local skinSubject=(duo.session and (duo.session.role=="Pilot" and player or Players:GetPlayerByUserId(duo.session.partnerId))) or Players:GetPlayerByUserId(watchingId or controlledSubjectId())
    local skin=skinSubject and skinSubject:GetAttribute("ParallaxSphereSkin") or ops.state.equippedSphere
    gravity.continuousSphere:setSkin(skin,skinSubject~=player and {[skin or ""]=true} or ops.state.ownedSpheres, ops.state.studioSpheres)
    -- End the previous frame's near-camera fade before hold captures/restores
    -- appearance. Otherwise either system can save the other's temporary hide.
    CameraView:clearNearAvatar()
    if tutorial then
        tutorial:tick();interactionGate:sync(tutorial)
        if interactionGate.key then arrival:cancel();completionBanner:cancel() end
    end
    if suppressMovement and not controls and role ~= "Owner" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:Move(Vector3.zero)
            humanoid.Jump = false
        end
    end
    if not focus then clearCameraPresentation();return end
    local camera = workspace.CurrentCamera
    if not camera then clearCameraPresentation();return end
    if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end
    local level = levelsById[currentStage]
    local profile, view, orientation = level, currentView, gravity.orientation
    local subject = Players:GetPlayerByUserId(controlledSubjectId()) or player
    local pod=duo.reserved and duo.reserved.pod
    local podRoot=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local podRoom=roomsFolder:FindFirstChild("SharedStage0")
    if currentStage==0 and not duo.session and pod and pod.Parent and podRoot and podRoom
        and (podRoot.Position-pod.Position).Magnitude<20 then
        CameraView:hideControls()
        local target,aim,fov=DuoPods.camera(pod)
        cameraRig.pod=pod;cameraRig.podRelease=nil
        local pose=presentation.reduceMotion and target or camera.CFrame:Lerp(target,1-math.exp(-dt*9))
        pose=cameraRig.avoidObstacles(pose,aim,podRoom,podRoot,{collision=true,collisionLift=0,up=pod.CFrame.UpVector},dt,presentation.reduceMotion)
        camera.CFrame,camera.Focus=pose,CFrame.new(aim)
        camera.FieldOfView=presentation.reduceMotion and fov or camera.FieldOfView+(fov-camera.FieldOfView)*(1-math.exp(-dt*9))
        ContinuousHold:clear();ContinuousVisibility:update(camera,podRoot,podRoom,dt,player.Character)
        CameraView:avatarClearance(camera,player.Character,player.Character)
        return
    elseif cameraRig.pod then
        local previousPod=cameraRig.pod
        cameraRig.pod=nil;cameraRig.reset()
        cameraRig.podRelease=currentStage==0 and not duo.session and podRoot and (podRoot.Position-previousPod.Position).Magnitude<24
            and {pose=camera.CFrame,aim=camera.Focus.Position,fov=camera.FieldOfView,at=os.clock()}or nil
    end
    if (duo.session and duo.session.role=="Pathfinder") or watchingId or role == "Owner" then
        local target=watchingId and Players:GetPlayerByUserId(watchingId) or player
        local sample=sharedCamera:sample(os.clock())
        local pathfinder=duo.session and duo.session.role=="Pathfinder"
        local live=sample and target and sample.character==target.Character
        if (live or (pathfinder and gravity.continuous)) and target and target.Character then
            local frame=live and sample.frame or gravity.continuous.frame
            local holding
            if live then holding=sample.holding else holding=gravity.continuous.holding end
            presentation.audio:rotation("Gravity",frame,true,target.Character,dt)
            ContinuousHold:prepare(target.Character,camera,holding)
            local room=roomsFolder:FindFirstChild("SharedStage"..currentStage)
            local targetRoot=target.Character:FindFirstChild("HumanoidRootPart")
            local canonical
            if pathfinder and room and targetRoot then
                canonical=ContinuousCamera.pose(level,focus,targetRoot.Position,frame,seamCrossed)
                local pose,aim,fov=CameraView:pose(level,canonical,targetRoot.Position,targetRoot,room,frame,dt,
                    live and sample.active or gravity.continuous.active,duo.section,presentation.reduceMotion)
                if not CameraView.last.optical then pose=ContinuousHold:cameraPose(target.Character,pose,holding,-frame.UpVector,dt) end
                camera.CFrame,camera.Focus,camera.FieldOfView=pose,CFrame.new(aim),fov
            elseif live then
                CameraView:hideControls()
                camera.CFrame,camera.Focus,camera.FieldOfView=sample.pose,sample.focus,sample.fov
            else clearCameraPresentation();return end
            ContinuousHold:update(target.Character,camera,holding,-frame.UpVector,dt)
            local visual=ContinuousHold:displayed(target.Character)
            if room and targetRoot then
                ContinuousVisibility:update(camera,targetRoot,room,dt,visual)
                CameraView:avatarClearance(camera,target.Character,visual)
                CameraView:mark(camera,targetRoot,ContinuousVisibility.obscured,visual)
                canonical=canonical or ContinuousCamera.pose(level,focus,targetRoot.Position,frame,seamCrossed)
                local preview=live and table.clone(sample) or table.clone(gravity.continuous)
                if pathfinder then preview.presentationOptical=CameraView.last.presentationOptical
                else preview.presentationOptical=(sample.pose.Position-canonical.Position).Magnitude<.05 end
                cameraRig.paintRoutes(room,level,canonical,preview,dt)
            else clearCameraPresentation() end
        else clearCameraPresentation() end
        return
    end
    local character = subject and subject.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local position = root and root.Position
    if gravity.continuous then
        if not root or not gravity.continuous then clearCameraPresentation();return end
        local snapshot=gravity.continuous
        local frame
        if watchingId then
            frame=root:GetAttribute("ParallaxContinuousFrame") or CFrame.identity
        else frame=gravity.continuousSphere:tick(dt) end
        -- tick can cancel a disabled/interrupted gesture. Capture only its final
        -- state, before applying this frame's camera pose.
        local held=role ~= "Owner" and gravity.continuousSphere.start~=nil
        ContinuousHold:prepare(character,camera,held)
        local room=roomsFolder:FindFirstChild("SharedStage"..currentStage)
        if not room then clearCameraPresentation();return end
        local pose,aim=ContinuousCamera.pose(level,focus,position,frame,seamCrossed)
        local opticalPose=pose
        local viewFov
        pose,aim,viewFov=CameraView:pose(level,pose,aim,root,room,frame,dt,snapshot.active,duo.section,presentation.reduceMotion)
        cameraRig.camera,cameraRig.root,cameraRig.aim=camera,root,aim
        local proposedDown=snapshot.physical and -frame.UpVector or -Vector3.yAxis
        -- Route previews use the canonical optical rays, independently of zoom.
        -- Hold cosmetics use the final displayed camera; gameplay is untouched.
        if not CameraView.last.optical then
            pose=ContinuousHold:cameraPose(character,pose,held,proposedDown,dt)
        end
        local release=cameraRig.podRelease
        if release then
            local alpha=presentation.reduceMotion and 1 or math.clamp((os.clock()-release.at)/.5,0,1)
            local blend=alpha*alpha*(3-2*alpha)
            pose=release.pose:Lerp(pose,blend);aim=release.aim:Lerp(aim,blend);viewFov=release.fov+(viewFov-release.fov)*blend
            pose=cameraRig.avoidObstacles(pose,aim,room,root,{collision=true,collisionLift=0,up=frame.UpVector},dt,presentation.reduceMotion)
            if alpha==1 then cameraRig.podRelease=nil end
        end
        camera.CFrame,camera.Focus=pose,CFrame.new(aim)
        camera.FieldOfView=viewFov
        player:SetAttribute("ParallaxJoinCameraReady", true)
        ContinuousHold:update(character,camera,held,proposedDown,dt)
        if not snapshot.physical and not role and not watchingId and not getControls() and not suppressMovement then
            local function down(code) return UserInputService:IsKeyDown(code) end
            local move=Vector2.new((down(Enum.KeyCode.D) and 1 or 0)-(down(Enum.KeyCode.A) and 1 or 0),
                (down(Enum.KeyCode.W) and 1 or 0)-(down(Enum.KeyCode.S) and 1 or 0))
            if move.Magnitude==0 and gravity.driveStick.Magnitude>=0.15 then move=gravity.driveStick end
            local humanoid=character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid:Move(ContinuousCamera.direction(frame,level,move,Vector3.yAxis),false) end
        end
        local visual=ContinuousHold:displayed(character)
        ContinuousVisibility:update(camera,root,room,dt,visual)
        CameraView:avatarClearance(camera,character,visual)
        CameraView:mark(camera,root,ContinuousVisibility.obscured,visual)
        if RunService:IsStudio() then
            camera:SetAttribute("ParallaxCameraZone",CameraView.zone and CameraView.zone.name or "OpticalExterior")
            camera:SetAttribute("ParallaxZoomMode",CameraView.last.optical and "OpticalLens" or "Dolly")
            camera:SetAttribute("ParallaxZoomTarget",CameraView.last.target)
            camera:SetAttribute("ParallaxZoomValue",CameraView.last.value)
            camera:SetAttribute("ParallaxZoomRequestedDistance",CameraView.last.requestedDistance)
            camera:SetAttribute("ParallaxZoomReferenceDepth",CameraView.last.referenceDepth)
            camera:SetAttribute("ParallaxZoomActualDistance",(camera.CFrame.Position-root.Position).Magnitude)
            camera:SetAttribute("ParallaxOpticalOrigin",opticalPose.Position)
        end
        cameraRig.paintRoutes(room,level,opticalPose,{presentationOptical=CameraView.last.presentationOptical,
            active=snapshot.active,routeActive=routeActive,dialTurned=dialTurned},dt)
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
    player:SetAttribute("ParallaxJoinCameraReady", true)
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
    if cameraRig.routeAdded then cameraRig.routeAdded:Disconnect();cameraRig.routeRemoved:Disconnect()end
    clearCameraPresentation()
    ContinuousHold:destroy()
    RunService:UnbindFromRenderStep("ParallaxCamera")
    RunService:UnbindFromRenderStep("ParallaxCameraBroadcast")
end)

-- Drivers send input intent, never world positions; the server computes direction
-- from the authorized shared camera view and moves the target Humanoid.
local lastContextRefresh = 0
RunService.Heartbeat:Connect(function()
    local now = os.clock()
    local session=duo.session
    if session and (session.phase=="Loading" or session.phase=="Recovering") then
        local key=session.id.."/"..tostring(session.epoch)
        local room=roomsFolder:FindFirstChild("SharedStage-1")
        local subject=Players:GetPlayerByUserId(session.subjectId)
        if currentStage==-1 and room and room:FindFirstChild(string.format("Gallery%02d",math.min(10,(session.checkpoint or 0)+1)))
            and subject and subject.Character==session.character and subject.Character:FindFirstChild("HumanoidRootPart")
            and (duo.readySent~=key or now-(duo.readySentAt or 0)>1)and duo.readyPending~=key then
            duo.readyPending=key
            task.spawn(function()
                pcall(function()player:RequestStreamAroundAsync(focus,5)end)
                local live=duo.session
                if live and live.id==session.id and live.epoch==session.epoch and live.character==session.character then
                    duo.readySent=key;duo.readySentAt=os.clock();duo.remote:FireServer("Ready",duo:packet())
                end
                if duo.readyPending==key then duo.readyPending=nil end
            end)
        end
    end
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
    syncHUD:update(scrim.Enabled or GuiService.MenuIsOpen or (tutorial and tutorial.active and true))
    local physical=gravity.continuous and gravity.continuous.physical
    local mode = not duo.reserved and not (duo.session and (duo.session.role=="Pilot" or duo.session.phase~="Playing")) and not watchingId and (role == "Driver" and "Drive" or (not role and (gravity.orientation or physical) and "GravityMove" or nil))
    if gravity.moveMode ~= mode then
        gravity.moveMode = mode
        gravity.sentMove, gravity.sentAt, gravity.desiredMove, gravity.stopRetry = nil, nil, nil, nil
        gravity.moveProbe = nil
    end
    if not mode then return end
    local x, forward = 0, 0
    local active = not (duo.session and gravity.continuous and gravity.continuous.holding) and not gravity.dragging and not scrim.Enabled and not GuiService.MenuIsOpen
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
    if physical and workspace.CurrentCamera then
        local subject=Players:GetPlayerByUserId(controlledSubjectId()) or player
        local root=subject and subject.Character and subject.Character:FindFirstChild("HumanoidRootPart")
        local snapshot=gravity.continuous
        if root and snapshot then
            local up=root:GetAttribute("ParallaxContinuousUp") or snapshot.up or Vector3.yAxis
            local screenForward,screenRight=ContinuousCamera.screenBasis(workspace.CurrentCamera.CFrame,up,gravity.lastScreenForward)
            gravity.lastScreenForward=screenForward
            local world=screenRight*desired.X+screenForward*desired.Y
            world/=math.max(1,world.Magnitude)
            local canonicalForward=ContinuousCamera.direction(snapshot.frame,levelsById[currentStage],Vector2.yAxis,up)
            local canonicalRight=canonicalForward:Cross(up)
            -- Existing bounded intent protocol and server motor remain unchanged.
            desired=Vector2.new(world:Dot(canonicalRight),world:Dot(canonicalForward))
        end
    end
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
    for _, attribute in { "ParallaxSocialEffects", "ParallaxTutorialActive", "ParallaxSyncBusy", "ParallaxSyncPaused" } do
        other:GetAttributeChangedSignal(attribute):Connect(refreshRoster)
    end
    other.CharacterAdded:Connect(refreshRoster)
    other.CharacterRemoving:Connect(function() task.defer(refreshRoster) end)
    task.spawn(function()
        local stats = other:WaitForChild("leaderstats", 12)
        local levelStat = stats and stats:WaitForChild("Level", 12)
        if levelStat then
            levelStat.Changed:Connect(function()
                refreshRoster()
            end)
        end
        refreshRoster()
    end)
end
Players.PlayerAdded:Connect(connectLevelWatcher)
Players.PlayerRemoving:Connect(function()
    task.defer(refreshRoster)
end)
for _, other in ipairs(Players:GetPlayers()) do connectLevelWatcher(other) end

local barPadding = 6
local toolbarTarget = 44
local function isChatOpen()
    local known, active = pcall(StarterGui.GetCore, StarterGui, "ChatActive")
    return (known and active == true) or (chatInput and chatInput.IsFocused)
        or (not known and chatWindow and chatWindow.AbsoluteSize.X > 0) or false
end
local chatOpen = isChatOpen()
local function updateSphereLayout()
    local short = safeRoot.AbsoluteSize.Y < 280
    local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
    local diameter = short and 64 or (touch and 84 or 94)
    local sphereHeight = if short then 0.36 elseif touch then 0.39 else 0.46
    local rest = UDim2.new(1, -12, sphereHeight, 0)
    rotation.Size = UDim2.fromOffset(diameter, diameter)
    rotation.Position = rest
end

local function updateSizes()
    shortcutTooltip.Visible = false
    local safeWidth = safeRoot.AbsoluteSize.X
    if safeWidth <= 0 then return end
    -- During device/input changes the ScreenGui bounds can disagree with the live
    -- native inset. Only use the area covered by both rectangles.
    local inset = GuiService.TopbarInset
    local origin = GuiService:GetGuiInset()
    local areaMin = topArea.AbsolutePosition
    local areaMax = areaMin + topArea.AbsoluteSize
    local insetMin, insetMax = inset.Min - origin, inset.Max - origin
    local barMin = Vector2.new(math.max(areaMin.X, insetMin.X), math.max(areaMin.Y, insetMin.Y))
    local barMax = Vector2.new(math.min(areaMax.X, insetMax.X), math.min(areaMax.Y, insetMax.Y))
    local available = barMax - barMin
    local target = toolbarTarget
    local measuredLevel=game:GetService("TextService"):GetTextSize(levelsButton.Text,14,Theme.fonts.bodyEnum,Vector2.new(1000,100)).X
    local levelWidth = target * 2 + math.clamp(math.ceil(measuredLevel*1.12)+20,72,164)
    local balanceWidth = game:GetService("TextService"):GetTextSize(currencyText.Text,
        currencyText.TextSize, Theme.fonts.bodyEnum, Vector2.new(1000, 100)).X * 1.12
    local currencyWidth = math.max(84, math.ceil(balanceWidth) + 64)
    local usable = available.X - barPadding * 2
    local canUseBar = available.Y >= target and usable >= levelWidth
    local width = canUseBar and usable or safeWidth - barPadding * 2
    local navWidth = #shortcuts * target + levelWidth
    local navGaps = #shortcuts -- Two gaps per shortcut group and one on each side of levels.
    local allGaps = navGaps + 1
    local function fitGap(fixedWidth, count)
        return math.clamp(math.floor((width - fixedWidth) / count), 3, barPadding)
    end
    -- Fit the entire row first, including the measured balance and its gap.
    local gap = fitGap(navWidth + currencyWidth, allGaps)
    local currencyInRow = navWidth + currencyWidth + allGaps * gap <= width
    if not currencyInRow then gap = fitGap(navWidth, navGaps) end
    local below = navWidth + navGaps * gap > width
    local navigationWidth = width - (currencyInRow and currencyWidth + gap or 0)
    local groupWidth = target * 3 + gap * 2

    local chatRight, chatBottom = chatClearance()
    chatOpen = isChatOpen()
    local fallbackY = chatOpen and math.max(barPadding, chatBottom) or barPadding
    dock.Parent = canUseBar and topArea or hud
    dock.Size = UDim2.fromOffset(width, target)
    -- Align with the native controls at the bottom of the usable topbar.
    local offset = barMin - areaMin
    dock.Position = if canUseBar then UDim2.fromOffset(offset.X + barPadding, offset.Y + available.Y - target)
        else UDim2.fromOffset(barPadding, fallbackY)

    overflow.Visible = below
    overflow.CanvasSize = UDim2.fromOffset(groupWidth * 2 + gap, 0)
    overflow.Active = below

    beforeLevel.Parent = below and overflow or dock
    afterLevel.Parent = beforeLevel.Parent
    beforeLevel.Size = UDim2.fromOffset(groupWidth, target)
    afterLevel.Size = beforeLevel.Size
    beforeLayout.Padding, afterLayout.Padding = UDim.new(0, gap), UDim.new(0, gap)
    for _, entry in shortcuts do
        entry.button.Size = UDim2.fromOffset(target, target)
        entry.icon.Size = UDim2.fromOffset(target - 14, target - 14)
        entry.icon.Position = UDim2.new(.5,0,0,16)
    end

    local screenCenter = width / 2
    if canUseBar then
        local camera = workspace.CurrentCamera
        if camera then screenCenter = camera.ViewportSize.X / 2 - barMin.X - barPadding end
    end
    local side = below and 0 or groupWidth + gap
    local minCenter = side + levelWidth / 2
    local maxCenter = navigationWidth - side - levelWidth / 2
    local center = math.clamp(screenCenter, minCenter, math.max(minCenter, maxCenter))
    levelNav.Size = UDim2.fromOffset(levelWidth, target)
    levelNav.Position = UDim2.new(0, center, 0.5, 0)
    beforeLevel.Position = below and UDim2.fromOffset(0, target / 2)
        or UDim2.new(0, center - levelWidth / 2 - groupWidth - gap, 0.5, 0)
    afterLevel.Position = below and UDim2.fromOffset(groupWidth + gap, target / 2)
        or UDim2.new(0, center + levelWidth / 2 + gap, 0.5, 0)

    prevStage.Size, nextStage.Size = UDim2.new(0, target, 1, 0), UDim2.new(0, target, 1, 0)
    nextStage.Position = UDim2.new(1, -target, 0, 0)
    levelsButton.Position, levelsButton.Size = UDim2.fromOffset(target, 0), UDim2.new(1, -target * 2, 1, 0)
    currency.Size = UDim2.fromOffset(currencyWidth, target)

    local overflowX = barPadding
    local currencyY = canUseBar and barPadding or fallbackY + target + barPadding
    local overflowY = currencyY
    if canUseBar and below and chatOpen then
        if safeWidth - chatRight >= groupWidth + gap then
            overflowX = chatRight
        else
            overflowY = math.max(overflowY, chatBottom)
        end
    end
    local currencyRight = barPadding
    -- Keep the balance beside the native leaderboard when both fit on the same row.
    local playerListClearance = 250 + gap
    if not currencyInRow and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch
        and StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
        and safeWidth >= playerListClearance + currencyWidth + 126 + barPadding * 2 then
        currencyRight += playerListClearance
    end
    currency.Parent = currencyInRow and dock or hud
    currency.AnchorPoint = Vector2.new(1, currencyInRow and 0.5 or 0)
    currency.Position = currencyInRow and UDim2.fromScale(1, 0.5) or UDim2.new(1, -currencyRight, 0, currencyY)
    currency:SetAttribute("Layout", currencyInRow and "PrimaryRow" or "SecondaryRight")
    local overflowRight = below and overflowY == currencyY and currencyWidth + gap + currencyRight - barPadding or 0
    if below and safeWidth - overflowX - barPadding - overflowRight < target then
        overflowX, overflowY, overflowRight = barPadding, math.max(overflowY, currencyY + target + barPadding), 0
    end
    overflow.Position = UDim2.fromOffset(overflowX, overflowY)
    overflow.Size = UDim2.new(1, -overflowX - barPadding - overflowRight, 0, target + 4)
    local contentTop = if below then overflowY + target + barPadding
        elseif canUseBar then barPadding else fallbackY + target + barPadding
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
    rail.Position = UDim2.new(1, -rotation.Size.X.Offset - 24, 0,
        math.max(contentTop, currencyInRow and 0 or currencyY + target + gap))
    placeToast()
end
topArea:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSizes)
topArea:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateSizes)
currencyText:GetPropertyChangedSignal("Text"):Connect(updateSizes)
levelsButton:GetPropertyChangedSignal("Text"):Connect(updateSizes)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(updateSizes)
task.spawn(function()
    while gui.Parent do
        task.wait(0.25)
        if gui.Parent and chatOpen ~= isChatOpen() then updateSizes() end
    end
end)
safeRoot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    updateSphereLayout()
    updateSizes()
end)
safeRoot:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateSizes)
for _, config in pairs({ chatWindow, chatInput }) do
    for _, property in { "AbsoluteSize", "AbsolutePosition", "Enabled" } do
        config:GetPropertyChangedSignal(property):Connect(updateSizes)
    end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
    updateSphereLayout()
    updateSizes()
    updateHint()
end)
updateSphereLayout()
updateSizes()
player.CharacterAdded:Connect(function()
    actionRemote:FireServer("Sync")
    task.defer(updateControls)
end)
actionRemote:FireServer("Sync")
operationsRemote:FireServer("Open")

do
    require(ReplicatedStorage.ParallaxAdminPanel).new(player,remoteFolder:WaitForChild("AdminControl"))
end

local attemptTimer=require(ReplicatedStorage.ParallaxHUDDock).new(safeRoot,player,function()
    return {reserved={CameraView.resetGroup,dock,overflow,currency,hintCard,rail,rotation,chatOpen and chatWindow,chatOpen and chatInput,tutorial and tutorial.card,tutorial and tutorial.skip},
        notices=notifications,announcement=arrival,panel=scrim.Enabled,bar=topArea,hidden=GuiService.MenuIsOpen or watchingId~=nil or role=="Driver",top=math.clamp(topArea.AbsolutePosition.Y+topArea.AbsoluteSize.Y-safeRoot.AbsolutePosition.Y+6,6,54),
        blocked=scrim.Enabled or GuiService.MenuIsOpen or watchingId~=nil or role=="Driver",tutorial=tutorial and tutorial.active}
end)
