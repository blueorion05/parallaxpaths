local Tween = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Interface = require(script.Parent.ParallaxInterface)
local Renderer = require(script.Parent.Continuous.Renderer)
local Skins = require(script.Parent.Continuous.Skins)
local Assets=require(script.Parent.ParallaxUIAssets)

local Kit = {}
Kit.colors = table.freeze({
    base = Color3.fromRGB(15, 29, 55),
    surface = Color3.fromRGB(26, 48, 79),
    inset = Color3.fromRGB(12, 26, 50),
    text = Color3.fromRGB(242, 250, 255),
    muted = Color3.fromRGB(176, 199, 221),
    cyan = Color3.fromRGB(125, 236, 250),
    primary = Color3.fromRGB(16, 107, 125),
    gold = Color3.fromRGB(255, 220, 146),
    reward = Color3.fromRGB(109, 76, 42),
    danger = Color3.fromRGB(133, 53, 77),
    syncDecline = Color3.fromRGB(83, 44, 63),
    syncAccept = Color3.fromRGB(27, 83, 72),
})

local C = Kit.colors
local center = UDim2.fromScale(0.5, 0.5)

function Kit.round(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 12)
    corner.Parent = object
end

function Kit.surface(parent, name, size, position, color, class)
    local object = Instance.new(class or "Frame")
    object.Name, object.Size, object.Position = name, size, position or UDim2.new()
    object.BackgroundColor3, object.BorderSizePixel = color or C.surface, 0
    object.Parent = parent
    return object
end

function Kit.wash(object, top, bottom)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new(top, bottom)
    gradient.Rotation, gradient.Parent = 90, object
end

function Kit.text(parent, name, value, size, position, points, color, bold)
    local label = Kit.surface(parent, name, size, position, nil, "TextLabel")
    label.BackgroundTransparency = 1
    label.Text, label.TextSize, label.TextColor3 = value, points or 14, color or C.text
    label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped, label.TextTruncate = true, Enum.TextTruncate.AtEnd
    return label
end

function Kit.action(parent, name, value, size, position, callback, style)
    local base = if callback then C[style or "surface"] else C.inset
    local button = Kit.surface(parent, name, size, position, base, "TextButton")
    button.Text, button.TextSize = value, 14
    button.TextColor3 = callback and C.text or C.muted
    button.Font, button.TextWrapped = Enum.Font.GothamBold, true
    button.AutoButtonColor = false
    button.Interactable, button.Selectable = callback ~= nil, callback ~= nil
    Kit.round(button, 10)
    local outline = Instance.new("UIStroke")
    outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outline.Color, outline.Transparency, outline.Thickness, outline.Parent = C.cyan, 1, 2, button
    if callback then
        button.Activated:Connect(callback)
        local function feedback()
            local focused = GuiService.SelectedObject == button
            local state = button.GuiState
            outline.Transparency = focused and 0.15 or 1
            button.BackgroundColor3 = if state == Enum.GuiState.Press then base:Lerp(C.inset, 0.25)
                elseif focused or state == Enum.GuiState.Hover then base:Lerp(C.cyan, 0.15) else base
        end
        button.SelectionGained:Connect(feedback)
        button.SelectionLost:Connect(feedback)
        button:GetPropertyChangedSignal("GuiState"):Connect(feedback)
    end
    return button
end

function Kit.art(parent, kind, size, position)
    local slot=Assets.slot(kind)
    if ((kind == "Aurora" or kind=="AuroraSphere") and (not slot or slot.image=="")) or Skins.definitions[kind] then
        local slot = Kit.surface(parent, "AuroraPreview", UDim2.fromOffset(size, size), position)
        slot.BackgroundTransparency = 1
        local render = Renderer.new(slot, Skins.definitions[kind] and kind or Skins.auroraId)
        render.model:PivotTo(CFrame.Angles(0.12, 0.1, 0.12))
        render.rim.Visible = false
        return slot
    end
    local reward = kind == "Ticket" or kind == "Credit" or kind == "VIP" or kind == "Chest" or kind == "Completion"
    return Interface.icon(parent, kind, reward and C.gold or C.cyan, size, position)
end

local headshots = {}
function Kit.avatar(parent, userId, size, position)
    local object = Kit.surface(parent, "Avatar", UDim2.fromOffset(size, size), position, C.inset, "ImageLabel")
    Kit.round(object, size / 2)
    local fallback=Kit.text(object,"Placeholder","?",UDim2.fromScale(1,1),nil,math.floor(size*.45),C.muted,true)
    fallback.TextXAlignment=Enum.TextXAlignment.Center
    local function refreshFallback() fallback.Visible=not object.IsLoaded end
    object:GetPropertyChangedSignal("IsLoaded"):Connect(refreshFallback)
    refreshFallback()
    if userId > 0 then
        object.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId)
        task.spawn(function()
            for _ = 1, 3 do
                if not object.Parent then return end
                if headshots[userId] then object.Image = headshots[userId]; return end
                local ok, image, ready = pcall(Players.GetUserThumbnailAsync, Players, userId,
                    Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                if ok and ready then
                    headshots[userId] = image
                    if object.Parent then object.Image = image end
                    return
                end
                task.wait(1)
            end
        end)
    end
    return object
end

local Motion = {}
Motion.__index = Motion

function Kit.motion(group, reduced)
    return setmetatable({ group = group, reduced = reduced }, Motion)
end

function Motion:play(duration, transparency, position, scale, onDone)
    if self.tween then
        self.token = nil
        self.tween:Cancel()
        if self.scaleTween then self.scaleTween:Cancel() end
    end
    local token = {}
    self.token = token
    local group = self.group
    local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local goal = { GroupTransparency = transparency }
    if self.reduced() then
        if position then group.Position = position end
        if self.scale then self.scale.Scale = 1 end
    elseif position then
        goal.Position = position
    end
    self.tween = Tween:Create(group, info, goal)
    if scale and self.scale and not self.reduced() then
        self.scaleTween = Tween:Create(self.scale, info, { Scale = scale })
        self.scaleTween:Play()
    end
    self.tween.Completed:Once(function(status)
        if self.token == token and status == Enum.PlaybackState.Completed and onDone then onDone() end
    end)
    self.tween:Play()
end

local Modal = {}
Modal.__index = Modal

function Kit.modal(parent, reduced, close)
    local overlay = Kit.surface(parent, "OperationsPanel", UDim2.fromScale(1, 1))
    overlay.BackgroundTransparency, overlay.Visible, overlay.Active, overlay.ZIndex = 1, false, true, 23
    local card = Kit.surface(overlay, "Card", UDim2.fromOffset(0, 0), center, C.base, "CanvasGroup")
    card.AnchorPoint, card.ClipsDescendants = Vector2.one / 2, true
    Kit.round(card, 18)
    local tint = Kit.surface(card, "Backdrop", UDim2.fromScale(1, 1), nil, Color3.new(1, 1, 1))
    Kit.wash(tint, Color3.fromRGB(25, 46, 80), C.base)
    local motion = Kit.motion(card, reduced)
    motion.scale = Instance.new("UIScale", card)
    local title = Kit.text(card, "Title", "", UDim2.new(1, -112, 0, 44), UDim2.fromOffset(60, 9), 23, C.text, true)
    local closeButton = Kit.action(card, "Close", "", UDim2.fromOffset(44, 44), UDim2.new(1, -53, 0, 8), close)
    Kit.art(closeButton, "Close", 20, UDim2.fromOffset(12, 12))
    local divider = Kit.surface(card, "TitleRule", UDim2.new(1, -32, 0, 1), UDim2.fromOffset(16, 57), C.cyan)
    divider.BackgroundTransparency = 0.78
    local body = Kit.surface(card, "Body", UDim2.new(1, -24, 1, -74), UDim2.fromOffset(12, 64), nil, "CanvasGroup")
    body.BackgroundTransparency = 1
    local list = Kit.surface(body, "Content", UDim2.fromScale(1, 1), nil, nil, "ScrollingFrame")
    list.BackgroundTransparency, list.ScrollBarThickness, list.ScrollBarImageColor3 = 1, 4, C.cyan
    list.CanvasSize = UDim2.fromOffset(0, 0)
    list.ScrollingDirection, list.AutomaticCanvasSize = Enum.ScrollingDirection.Y, Enum.AutomaticSize.Y
    local layout = Instance.new("UIListLayout")
    layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, 8), Enum.SortOrder.LayoutOrder, list
    local self = setmetatable({ overlay = overlay, card = card, list = list, layout = layout,
        title = title, closeButton = closeButton, motion = motion, bodyMotion = Kit.motion(body, reduced),
        width = 520 }, Modal)
    local function resize() self:resize() end
    overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)
    return self
end

function Modal:resize()
    local safe = self.overlay.AbsoluteSize
    local reserved = self.reserved or 0
    self.card.Size = UDim2.fromOffset(math.max(0, math.min(self.width, safe.X - 24)),
        math.max(0, math.min(safe.Y - 24 - reserved, self.layout.AbsoluteContentSize.Y + 74, 660)))
end

function Modal:heading(title, icon, width)
    self.width = width
    self.title.Text = title
    if self.titleIcon then self.titleIcon:Destroy() end
    self.titleIcon = Kit.art(self.card, icon, 39, UDim2.fromOffset(14, 10))
    self:resize()
end

function Modal:open()
    local middle = UDim2.new(0.5, 0, 0.5, -(self.reserved or 0) / 2)
    if not self.overlay.Visible then
        self.card.GroupTransparency = 1
        self.card.Position = self.motion.reduced() and middle or middle + UDim2.fromOffset(0, 12)
        self.motion.scale.Scale = self.motion.reduced() and 1 or 0.94
    end
    self.overlay.Visible, self.card.Interactable = true, true
    self.motion:play(0.32, 0, middle, 1)
end

function Modal:close(immediate, done)
    self.card.Interactable = false
    if immediate then
        self.motion:play(0, 1, nil, 1)
        self.overlay.Visible = false
        if done then done() end
        return
    end
    self.motion:play(0.22, 1, UDim2.new(0.5, 0, 0.5, 6 - (self.reserved or 0) / 2), 0.97, function()
        self.overlay.Visible = false
        done()
    end)
end

function Modal:fadeContent(change)
    self.bodyMotion:play(0.07, 1, nil, nil, function()
        change()
        self.bodyMotion:play(0.08, 0)
    end)
end

function Modal:showContent()
    self.bodyMotion:play(0, 0)
end

return Kit
