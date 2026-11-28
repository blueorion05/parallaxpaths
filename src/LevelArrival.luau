-- Passive presentation only. Metadata and entry authorization remain with the client/server.
local Message = require(script.Parent.ParallaxMessagePresentation)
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

function Arrival.new(parent, reducedMotion, completion)
    local self = setmetatable({reducedMotion = reducedMotion, serial = 0,
        effects = Message.motion(), completion = completion == true}, Arrival)
    local root = Instance.new("CanvasGroup")
    root.Name, root.BackgroundTransparency = completion and "LevelCompletion" or "LevelArrival", 1
    root.AnchorPoint, root.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8)
    root.Size, root.Visible, root.GroupTransparency = UDim2.fromOffset(580, 156), false, 1
    root.Active, root.Selectable, root.ZIndex, root.Parent = false, false, 24, parent
    self.root = root
    local cyan = Message.colors.cyan
    self.motion = frame(root, "Motion", UDim2.new(1, 0, 0, 108), UDim2.fromOffset(0, 24), Color3.new(), 1)
    local band = frame(self.motion, "FadingBand", UDim2.fromScale(1, 1), UDim2.new(), Message.colors.navy, 0.12)
    local gradient = Instance.new("UIGradient")
    gradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.16, 0.55), NumberSequenceKeypoint.new(0.35, 0.08),
        NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.65, 0.08),
        NumberSequenceKeypoint.new(0.84, 0.55), NumberSequenceKeypoint.new(1, 1)})
    gradient.Parent = band
    self.number = text(self.motion, "LevelNumber", Enum.Font.GothamMedium, completion and Message.colors.gold or cyan)
    self.number.Size, self.number.Position, self.number.TextSize = UDim2.new(1, -24, 0, 14), UDim2.fromOffset(12, 8), 11
    self.title = text(self.motion, "LevelName", Enum.Font.GothamBold, Message.colors.white)
    self.title.Size, self.title.Position = UDim2.new(1, -32, 0, 56), UDim2.fromOffset(16, 27)
    self.title.TextScaled, self.title.TextWrapped = true, true
    self.titleLimit = Instance.new("UITextSizeConstraint")
    self.titleLimit.MinTextSize, self.titleLimit.MaxTextSize, self.titleLimit.Parent = 14, 30, self.title
    self.world = text(self.motion, "WorldName", Enum.Font.GothamMedium, Message.colors.muted)
    self.world.Size, self.world.Position = UDim2.new(1, -32, 0, 18), UDim2.fromOffset(16, 85)
    self.world.TextScaled = true
    local worldLimit = Instance.new("UITextSizeConstraint")
    worldLimit.MinTextSize, worldLimit.MaxTextSize, worldLimit.Parent = 9, 12, self.world
    local rewardRow = frame(self.motion, "RewardRow", UDim2.fromOffset(180, 22), UDim2.new(.5, 0, 0, 84), Color3.new(), 1)
    rewardRow.AnchorPoint, rewardRow.Visible = Vector2.new(.5, 0), false
    self.rewardRow = rewardRow
    local Interface = require(script.Parent.ParallaxInterface)
    self.rewardIcon = Interface.icon(rewardRow, "Gem", Message.colors.gold, 24, UDim2.fromOffset(0, -1))
    self.rewardValue = text(rewardRow, "Value", Enum.Font.GothamBold, Message.colors.gold)
    self.rewardValue.TextSize, self.rewardValue.TextXAlignment = 13, Enum.TextXAlignment.Left
    self.rewardValue.Position, self.rewardValue.Size = UDim2.fromOffset(30, 0), UDim2.new(1, -30, 1, 0)
    for _, sign in {-1, 1} do
        local line = frame(self.motion, "Accent", UDim2.fromOffset(25, 1), UDim2.new(0.5, sign == -1 and -94 or 69, 0, 15), cyan, 0.5)
        local fade = Instance.new("UIGradient")
        fade.Rotation = sign == -1 and 180 or 0
        fade.Transparency, fade.Parent = NumberSequence.new(0, 1), line
        local diamond = frame(self.motion, "Diamond", UDim2.fromOffset(4, 4), UDim2.new(0.5, sign * 59, 0, 15), completion and Message.colors.gold or cyan, 0.25)
        diamond.AnchorPoint, diamond.Rotation = Vector2.one / 2, 45
    end
    root.Destroying:Once(function() self:cancel() end)
    return self
end

function Arrival:_tween(node, duration, values, style)
    self.effects:to(node, duration, values, style)
end

function Arrival:cancel()
    self.serial += 1
    if self.thread then task.cancel(self.thread); self.thread = nil end
    self.effects:cancel()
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
        self.effects:cancel(true)
        self.motion.Position = UDim2.fromOffset(0, 24)
    end
end

function Arrival:show(level, details)
    self:cancel()
    local serial = self.serial
    self.number.Text = self.completion and "LEVEL COMPLETE" or string.format("LEVEL %02d", level.id)
    self.title.Text = level.name
    details = details or {}
    self.world.Text = self.completion and (details.message or (details.successor
        and string.format("Continue to Level %02d", details.successor) or "Puzzle solved")) or spaced(level.chapter or "")
    if self.completion and details.resultText then self.world.Text=details.resultText end
    local reward = self.completion and type(details.gleams) == "number" and details.gleams > 0 and details.gleams < math.huge
    self.rewardRow.Visible, self.world.Visible = reward == true, not reward
    if reward then
        self.rewardValue.Text = string.format("+%d Gleams", details.gleams)
        local width = game:GetService("TextService"):GetTextSize(self.rewardValue.Text, 13,
            self.rewardValue.Font, Vector2.new(500, 30)).X
        self.rewardRow.Size = UDim2.fromOffset(width + 30, 22)
    end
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
        task.wait(self.completion and 2.3 or 2.75)
        if self.serial ~= serial then return end
        self.root:SetAttribute("Phase", "Exit")
        local exit = self.completion and 0.4 or 0.45
        self:_tween(self.root, exit, {GroupTransparency = 1})
        if not self.reducedMotion() then self:_tween(self.motion, exit, {Position = UDim2.fromOffset(0, 16)}) end
        task.wait(exit)
        if self.serial == serial then
            self.active, self.root.Visible, self.thread = false, false, nil
            self.root:SetAttribute("Phase", "Hidden")
            if self.onFinished then self.onFinished() end
        end
    end)
end

return Arrival
