local Tween = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Interface = require(script.Parent.ParallaxInterface)
local Renderer = require(script.Parent.Continuous.Renderer)
local Skins = require(script.Parent.Continuous.Skins)
local Assets=require(script.Parent.ParallaxUIAssets)
local Theme=require(script.Parent.ParallaxTheme)

local Kit = {}
Kit.colors = Theme.colors

local C = Kit.colors
local center = UDim2.fromScale(0.5, 0.5)

function Kit.round(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or Theme.radii.card)
    corner.Parent = object
    if object.BackgroundTransparency < .5 then
        local outline=Theme.outline(object,1)
        outline.Color=C.outline:Lerp(C.surface,.4)
        outline.Enabled=not object:IsA("GuiButton")
        object:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
            outline.Enabled=not object:IsA("GuiButton") and object.BackgroundTransparency<.9
        end)
    end
end

function Kit.surface(parent, name, size, position, color, class)
    local object = Instance.new(class or "Frame")
    object.Name, object.Size, object.Position = name, size, position or UDim2.new()
    object.BackgroundColor3, object.BorderSizePixel = color or C.surface, 0
    object.Parent = parent
    if class=="ScrollingFrame"then Theme.focus(object)end
    return object
end

function Kit.wash(object, top, bottom)
    object.BackgroundColor3=Color3.new(1,1,1)
    Theme.wash(object,top,bottom)
end

function Kit.text(parent, name, value, size, position, points, color, bold)
    local label = Kit.surface(parent, name, size, position, nil, "TextLabel")
    label.BackgroundTransparency = 1
    label.Text, label.TextSize, label.TextColor3 = value, points or 14, color or C.text
    Theme.typography(label, points or Theme.sizes.body, bold)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped, label.TextTruncate = true, Enum.TextTruncate.AtEnd
    return label
end

function Kit.action(parent, name, value, size, position, callback, style)
    local base = if callback then C[style or "surface"] else C.inset
    local button = Kit.surface(parent, name, size, position, base, "TextButton")
    button.Text, button.TextSize = value, 14
    button.TextColor3 = callback and ((style=="purple" or style=="blue" or style=="danger")and C.onPanel or C.text)or C.muted
    Theme.typography(button, Theme.sizes.action, true)
    button.TextWrapped = true
    button.AutoButtonColor = false
    button.Interactable, button.Selectable = callback ~= nil, callback ~= nil
    Kit.round(button, Theme.radii.small)
    Theme.buttonDepth(button)
    local outline = Theme.outline(button)
    if callback then
        button.Activated:Connect(callback)
        local function feedback()
            local focused = GuiService.SelectedObject == button
            local state = button.GuiState
            outline.Thickness = focused and Theme.borders.focus or Theme.borders.normal
            button.BackgroundColor3 = if state == Enum.GuiState.Press then base:Lerp(C.inset, Theme.states.pressMix)
                elseif focused or state == Enum.GuiState.Hover then base:Lerp(C.cream, Theme.states.hoverMix) else base
        end
        button.SelectionGained:Connect(feedback)
        button.SelectionLost:Connect(feedback)
        button:GetPropertyChangedSignal("GuiState"):Connect(feedback)
    end
    local scale=Instance.new("UIScale",button)
    local function compress()
        local player=Players.LocalPlayer
        local reduced=not player or player:GetAttribute("ParallaxJoinReduceMotion")~=false
        if reduced then scale.Scale=1;return end
        local target=1 -- stable hitbox; Theme animates only the front shell
        Tween:Create(scale,TweenInfo.new(Theme.motion.feedback),{Scale=target}):Play()
    end
    button:GetPropertyChangedSignal("GuiState"):Connect(compress)
    local player=Players.LocalPlayer
    if player then
        local preference=player:GetAttributeChangedSignal("ParallaxJoinReduceMotion"):Connect(compress)
        button.Destroying:Once(function()preference:Disconnect()end)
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
    card.AnchorPoint, card.ClipsDescendants = Vector2.one / 2, false
    Kit.round(card, Theme.radii.menu)
    card.BackgroundTransparency=1
    local oldBorder=card:FindFirstChildOfClass("UIStroke");if oldBorder then oldBorder.Enabled=false end
    local outer=Kit.surface(card,"MenuFrame",UDim2.new(1,0,1,-12),UDim2.fromOffset(0,12),C.base)
    Kit.round(outer,Theme.radii.menu)
    Theme.outline(outer,2)
    local motion = Kit.motion(card, reduced)
    -- Fade/translation only: settled text is rendered at native scale.
    local ribbon=Kit.surface(card,"TitleRibbon",UDim2.fromOffset(210,36),UDim2.fromOffset(10,0),C.purple)
    Kit.round(ribbon,Theme.radii.card)
    Theme.buttonDepth(ribbon)
    local title = Kit.text(ribbon, "Title", "", UDim2.new(1,-44,1,0), UDim2.fromOffset(40,0), 20, C.onPanel, true)
    title.FontFace=Theme.fonts.heading
    title.TextStrokeTransparency=1
    title.TextScaled=true
    local textLimit=Instance.new("UITextSizeConstraint",title);textLimit.MinTextSize,textLimit.MaxTextSize=12,20
    local closeButton = Kit.action(card, "Close", "", UDim2.fromOffset(44, 44), UDim2.new(1, -53, 0, 16), close,"danger")
    Interface.icon(closeButton,"Close",C.onPanel,18,UDim2.fromOffset(13,13))
    local divider = Kit.surface(card, "TitleRule", UDim2.new(1, -32, 0, 1), UDim2.fromOffset(16, 57), C.cyan)
    divider.BackgroundTransparency = 1
    local body = Kit.surface(card, "Body", UDim2.new(1, -24, 1, -76), UDim2.fromOffset(12, 64), nil, "CanvasGroup")
    body.BackgroundTransparency = 0
    body.BackgroundColor3=C.surface
    Kit.round(body,Theme.radii.card)
    local list = Kit.surface(body, "Content", UDim2.new(1,-12,1,-12), UDim2.fromOffset(6,6), nil, "ScrollingFrame")
    list.BackgroundTransparency, list.ScrollBarThickness, list.ScrollBarImageColor3 = 1, 4, C.cyan
    list.CanvasSize = UDim2.fromOffset(0, 0)
    list.ScrollingDirection, list.AutomaticCanvasSize = Enum.ScrollingDirection.Y, Enum.AutomaticSize.Y
    local layout = Instance.new("UIListLayout")
    layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, Theme.spacing.small), Enum.SortOrder.LayoutOrder, list
    local self = setmetatable({ overlay = overlay, card = card, list = list, layout = layout,
        title = title, ribbon=ribbon, closeButton = closeButton, motion = motion, bodyMotion = Kit.motion(body, reduced),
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
        math.max(0, math.min(safe.Y - 24 - reserved, self.layout.AbsoluteContentSize.Y + 88, 660)))
end

function Modal:heading(title, icon, width)
    self.width = width
    self.title.Text = title
    self.ribbon.Size=UDim2.fromOffset(math.min(self.width-76,math.max(140,game:GetService("TextService"):GetTextSize(title,20,Theme.fonts.headingEnum,Vector2.new(1000,40)).X+56)),36)
    if self.titleIcon then self.titleIcon:Destroy() end
    self.ribbon.BackgroundColor3=Theme.context(icon)
    self.titleIcon = Kit.art(self.ribbon, icon, 34, UDim2.fromOffset(2,0))
    self:resize()
end

function Modal:open()
    local middle = UDim2.new(0.5, 0, 0.5, -(self.reserved or 0) / 2)
    if not self.overlay.Visible then
        self.card.GroupTransparency = 1
        self.card.Position = self.motion.reduced() and middle or middle + UDim2.fromOffset(0, 12)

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
