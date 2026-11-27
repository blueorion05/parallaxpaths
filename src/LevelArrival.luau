-- Passive presentation only. Metadata and entry authorization remain with the client/server.
local TweenService = game:GetService("TweenService")
local Arrival = {}
Arrival.__index = Arrival

local function frame(parent, name, size, position, color, transparency)
    local node = Instance.new("Frame")
    node.Name, node.Size, node.Position = name, size, position
    node.BorderSizePixel, node.BackgroundColor3 = 0, color
    node.BackgroundTransparency, node.Parent = transparency or 0, parent
    return node
end

local function text(parent, name, font, color)
    local node = Instance.new("TextLabel")
    node.Name, node.BackgroundTransparency = name, 1
    node.Font, node.TextColor3 = font, color
    node.TextXAlignment, node.TextYAlignment = Enum.TextXAlignment.Center, Enum.TextYAlignment.Center
    node.TextStrokeColor3, node.TextStrokeTransparency = Color3.fromRGB(3, 12, 24), 0.45
    node.TextTruncate, node.Parent = Enum.TextTruncate.None, parent
    return node
end

local function spaced(value)
    local letters = {}
    for _, code in utf8.codes(string.upper(value)) do table.insert(letters, utf8.char(code)) end
    return table.concat(letters, utf8.char(0x2009))
end

function Arrival.new(parent, reducedMotion)
    local self = setmetatable({reducedMotion = reducedMotion, serial = 0, tweens = {}}, Arrival)
    local root = Instance.new("CanvasGroup")
    root.Name, root.BackgroundTransparency = "LevelArrival", 1
    root.AnchorPoint, root.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8)
    root.Size, root.Visible, root.GroupTransparency = UDim2.fromOffset(580, 156), false, 1
    root.Active, root.Selectable, root.ZIndex, root.Parent = false, false, 24, parent
    self.root = root
    local cyan = Color3.fromRGB(110, 226, 247)
    self.motion = frame(root, "Motion", UDim2.new(1, 0, 0, 108), UDim2.fromOffset(0, 24), Color3.new(), 1)
    local band = frame(self.motion, "FadingBand", UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(5, 14, 25), 0.12)
    local gradient = Instance.new("UIGradient")
    gradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.16, 0.55), NumberSequenceKeypoint.new(0.35, 0.08),
        NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.65, 0.08),
        NumberSequenceKeypoint.new(0.84, 0.55), NumberSequenceKeypoint.new(1, 1)})
    gradient.Parent = band
    self.number = text(self.motion, "LevelNumber", Enum.Font.GothamMedium, cyan)
    self.number.Size, self.number.Position, self.number.TextSize = UDim2.new(1, -24, 0, 14), UDim2.fromOffset(12, 8), 11
    self.title = text(self.motion, "LevelName", Enum.Font.GothamBold, Color3.fromRGB(247, 251, 255))
    self.title.Size, self.title.Position = UDim2.new(1, -32, 0, 56), UDim2.fromOffset(16, 27)
    self.title.TextScaled, self.title.TextWrapped = true, true
    self.titleLimit = Instance.new("UITextSizeConstraint")
    self.titleLimit.MinTextSize, self.titleLimit.MaxTextSize, self.titleLimit.Parent = 14, 30, self.title
    self.world = text(self.motion, "WorldName", Enum.Font.GothamMedium, Color3.fromRGB(207, 225, 235))
    self.world.Size, self.world.Position = UDim2.new(1, -32, 0, 18), UDim2.fromOffset(16, 85)
    self.world.TextScaled = true
    local worldLimit = Instance.new("UITextSizeConstraint")
    worldLimit.MinTextSize, worldLimit.MaxTextSize, worldLimit.Parent = 9, 12, self.world
    for _, sign in {-1, 1} do
        local line = frame(self.motion, "Accent", UDim2.fromOffset(25, 1), UDim2.new(0.5, sign == -1 and -94 or 69, 0, 15), cyan, 0.5)
        local fade = Instance.new("UIGradient")
        fade.Rotation = sign == -1 and 180 or 0
        fade.Transparency, fade.Parent = NumberSequence.new(0, 1), line
        local diamond = frame(self.motion, "Diamond", UDim2.fromOffset(4, 4), UDim2.new(0.5, sign * 59, 0, 15), cyan, 0.25)
        diamond.AnchorPoint, diamond.Rotation = Vector2.one / 2, 45
    end
    root.Destroying:Once(function() self:cancel() end)
    return self
end

function Arrival:_tween(node, duration, values, style)
    local tween = TweenService:Create(node, TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), values)
    self.tweens[tween] = true
    tween.Completed:Once(function() self.tweens[tween] = nil; tween:Destroy() end)
    tween:Play()
end

function Arrival:cancel()
    self.serial += 1
    if self.thread then task.cancel(self.thread); self.thread = nil end
    for tween in self.tweens do tween:Cancel() end
    self.active, self.root.Visible = false, false
    self.root:SetAttribute("Phase", "Hidden")
end

function Arrival:layout(area, touch, sphereDiameter)
    if area.X <= 0 or area.Y <= 0 then return end
    -- A central corridor leaves the native joystick/jump and mid-right sphere clear.
    local gutter = math.max((sphereDiameter or 94) + 24, touch and math.clamp(area.X * 0.2, 112, 176) or 24)
    local width = math.max(160, math.min(580, area.X - gutter * 2))
    self.root.Size = UDim2.fromOffset(width, 156)
    self.titleLimit.MaxTextSize = touch and 26 or 30
end

function Arrival:suppress(value)
    self.suppressed = value
    self.root.Visible = self.active == true and not value
end

function Arrival:applyMotionPreference()
    if self.reducedMotion() then
        -- Stop only translation; an in-flight opacity transition continues.
        for tween in self.tweens do
            if tween.Instance == self.motion then tween:Cancel() end
        end
        self.motion.Position = UDim2.fromOffset(0, 24)
    end
end

function Arrival:show(level)
    self:cancel()
    local serial = self.serial
    self.number.Text = string.format("LEVEL %02d", level.id)
    self.title.Text, self.world.Text = level.name, spaced(level.chapter or "")
    self.root:SetAttribute("LevelId", level.id)
    self.root:SetAttribute("Sequence", serial)
    self.root.GroupTransparency = 1
    self.motion.Position = UDim2.fromOffset(0, self.reducedMotion() and 24 or 44)
    self.active, self.root.Visible = true, not self.suppressed
    self.thread = task.spawn(function()
        self.root:SetAttribute("Phase", "Entrance")
        self:_tween(self.root, 0.4, {GroupTransparency = 0})
        if not self.reducedMotion() then self:_tween(self.motion, 0.4, {Position = UDim2.fromOffset(0, 26)}) end
        task.wait(0.4)
        if self.serial ~= serial then return end
        self.root:SetAttribute("Phase", "Settle")
        if not self.reducedMotion() then self:_tween(self.motion, 0.15, {Position = UDim2.fromOffset(0, 24)}, Enum.EasingStyle.Sine) end
        task.wait(0.15)
        if self.serial ~= serial then return end
        self.root:SetAttribute("Phase", "Display")
        task.wait(2.75)
        if self.serial ~= serial then return end
        self.root:SetAttribute("Phase", "Exit")
        self:_tween(self.root, 0.45, {GroupTransparency = 1})
        if not self.reducedMotion() then self:_tween(self.motion, 0.45, {Position = UDim2.fromOffset(0, 16)}) end
        task.wait(0.45)
        if self.serial == serial then
            self.active, self.root.Visible, self.thread = false, false, nil
            self.root:SetAttribute("Phase", "Hidden")
        end
    end)
end

return Arrival
