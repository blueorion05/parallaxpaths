local Orientation = require(script.Parent.ParallaxGravityOrientation)
local GravityShift = require(script.Parent.ParallaxGravityShift)

local Navigator = {}
Navigator.__index = Navigator

local stone = Color3.fromRGB(53, 47, 41)
local bronze = Color3.fromRGB(141, 100, 60)
local limestone = Color3.fromRGB(250, 235, 207)
local mint = Color3.fromRGB(161, 214, 195)
local copper = Color3.fromRGB(229, 165, 114)
local center = Vector2.new(49, 49)
local eye = Vector3.new(1.3, 1.1, 1.65).Unit
local across = Vector3.yAxis:Cross(eye).Unit
local vertical = eye:Cross(across)

local function project(vector, radius)
    return center + Vector2.new(vector:Dot(across), -vector:Dot(vertical)) * radius
end

local function lineBetween(line, from, to)
    local delta, midpoint = to - from, (from + to) / 2
    line.Position = UDim2.fromOffset(midpoint.X, midpoint.Y)
    line.Size = UDim2.fromOffset(delta.Magnitude, line.Size.Y.Offset)
    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

local function pointArrow(lines, vector, radius)
    local tip = project(vector, radius)
    local direction = (tip - center).Unit
    local side = Vector2.new(-direction.Y, direction.X)
    lineBetween(lines[1], center, tip)
    lineBetween(lines[2], tip, tip - direction * 6 + side * 3)
    lineBetween(lines[3], tip, tip - direction * 6 - side * 3)
end

local function outcome(config, frame, destination)
    if not destination then return "Unavailable" end
    if frame.down == destination.down then return "Heading " .. Orientation.axisLabel(destination.forward) end
    if config.axes then
        local down = "Down " .. Orientation.axisLabel(destination.down)
        if frame.forward ~= destination.forward then
            return down .. "  Face " .. Orientation.axisLabel(destination.forward)
        end
        return down
    end
    return Orientation.describe(destination.down)
end

function Navigator.new(parent, frame, button, label, rounded)
    local self = setmetatable({ axes = {}, marks = {}, markers = {}, previews = {}, compact = false }, Navigator)
    self.toggle = button(parent, "NavigatorToggle", "", UDim2.fromOffset(76, 44), UDim2.fromOffset(0, 48), stone)
    self.toggle.TextSize, self.toggle.TextWrapped = 12, true
    self.toggle.Visible = false
    self.quick = button(parent, "NextAxis", "", UDim2.fromOffset(44, 44), UDim2.fromOffset(-52, 48), stone)
    self.quick.TextSize, self.quick.Visible = 12, false
    local panel = frame(parent, "NavigatorPicker", UDim2.fromOffset(254, 126),
        UDim2.new(0, -8, 0.5, 0), stone, 0.05)
    panel.AnchorPoint, panel.Visible = Vector2.new(1, 0.5), false
    rounded(panel, 11, bronze)
    self.panel = panel

    local sphere = frame(panel, "OrientationSphere", UDim2.fromOffset(98, 98),
        UDim2.fromOffset(7, 14), stone)
    rounded(sphere, 49, copper)
    self.sphere = sphere
    local function stroke(color, thickness)
        local line = frame(sphere, "Vector", UDim2.fromOffset(0, thickness), UDim2.fromOffset(0, 0), color)
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        return line
    end
    local function arrow(color, thickness)
        return { stroke(color, thickness), stroke(color, thickness), stroke(color, thickness) }
    end
    for index, axis in Orientation.axisNames do
        local vector = Orientation.axes[axis]
        local mark = stroke(bronze, 1)
        lineBetween(mark, project(-vector, 38), project(vector, 38))
        self.marks[axis] = mark
        local tip = project(vector, 39)
        local marker = label(sphere, "Sphere" .. axis, axis, UDim2.fromOffset(18, 18),
            UDim2.fromOffset(tip.X - 9, tip.Y - 9), 11, limestone, true)
        marker.TextXAlignment, marker.ZIndex = Enum.TextXAlignment.Center, 2
        self.markers[axis] = marker
        self.axes[axis] = button(panel, "Axis" .. axis, axis, UDim2.fromOffset(44, 44),
            UDim2.fromOffset(110 + (index - 1) * 46, 8), stone)
        self.axes[axis].TextSize = 12
    end

    self.down, self.heading = arrow(limestone, 2.5), arrow(mint, 1.5)
    self.previews[1], self.previews[-1] = arrow(copper, 1.5), arrow(mint, 1)
    self.basis = label(panel, "Basis", "", UDim2.fromOffset(138, 18), UDim2.fromOffset(110, 55), 12, limestone, true)
    self.positive = label(panel, "Positive", "", UDim2.fromOffset(138, 18), UDim2.fromOffset(110, 75), 12, copper)
    self.negative = label(panel, "Negative", "", UDim2.fromOffset(138, 18), UDim2.fromOffset(110, 95), 12, mint)
    return self
end

function Navigator:layout(safeWidth)
    local compact = safeWidth < 800
    if self.compact == compact then return end
    self.compact = compact
    self.panel.Size = compact and UDim2.fromOffset(168, 208) or UDim2.fromOffset(254, 126)
    self.sphere.Position = compact and UDim2.fromOffset(35, 6) or UDim2.fromOffset(7, 14)
    for index, axis in Orientation.axisNames do
        local offset = (index - 1) * 46
        self.axes[axis].Position = compact and UDim2.fromOffset(16 + offset, 107) or UDim2.fromOffset(110 + offset, 8)
    end
    for index, caption in { self.basis, self.positive, self.negative } do
        caption.Size = compact and UDim2.fromOffset(150, 17) or UDim2.fromOffset(138, 18)
        caption.Position = compact and UDim2.fromOffset(9, 153 + (index - 1) * 17)
            or UDim2.fromOffset(110, 55 + (index - 1) * 20)
    end
end

function Navigator:nextAxis(config, name, id, axis)
    if not config.axes then return nil end
    local start = table.find(Orientation.axisNames, axis)
    for step = 1, #Orientation.axisNames - 1 do
        local option = Orientation.axisNames[(start - 1 + step) % #Orientation.axisNames + 1]
        if GravityShift.nextFrame(config, name, id, option, 1)
            or GravityShift.nextFrame(config, name, id, option, -1) then
            return option
        end
    end
    return nil
end

function Navigator:update(config, name, id, axis, blockedReason)
    local frame = Orientation.frames[id]
    self.toggle.Text = axis .. " axis\n" .. Orientation.axisLabel(frame.down) .. " down"
    if not self.panel.Visible then return end
    local key = axis .. id .. (blockedReason or "")
    if self.lastConfig == config and self.lastName == name and self.lastKey == key then return end
    self.lastConfig, self.lastName, self.lastKey = config, name, key
    local previous
    for _, option in Orientation.axisNames do
        local control = self.axes[option]
        local allowed = GravityShift.axisAllowed(config, option)
        control.Interactable, control.Selectable = allowed, allowed
        control.Text = allowed and option or option .. "\nLocked"
        control.BackgroundColor3 = option == axis and bronze or stone
        control.TextColor3 = allowed and limestone or Color3.fromRGB(203, 190, 173)
        local marker = self.markers[option]
        marker.TextColor3 = option == axis and copper or control.TextColor3
        self.marks[option].BackgroundColor3 = option == axis and copper or bronze
        control.NextSelectionLeft, control.NextSelectionRight = control, control
        if allowed and previous then
            previous.NextSelectionRight, control.NextSelectionLeft = control, previous
        end
        if allowed then previous = control end
    end
    pointArrow(self.down, frame.down, 40)
    pointArrow(self.heading, frame.forward, 31)
    self.basis.Text = "Down " .. Orientation.axisLabel(frame.down)
        .. "   Face " .. Orientation.axisLabel(frame.forward)
    for quarter, result in { [1] = self.positive, [-1] = self.negative } do
        local nextId = GravityShift.nextFrame(config, name, id, axis, quarter)
        local destination = Orientation.frames[nextId]
        local prefix = config.axes and (quarter == 1 and "R  " or "F  ")
            or (quarter == 1 and "R +90°  " or "F −90°  ")
        result.Text = prefix .. (blockedReason or outcome(config, frame, destination))
        for _, line in self.previews[quarter] do line.Visible = destination ~= nil end
        if destination then
            local vector = frame.down == destination.down and destination.forward or destination.down
            pointArrow(self.previews[quarter], vector, quarter == 1 and 39 or 27)
        end
    end
end

return Navigator
