local Orientation = require(script.Parent.NavigatorOrientation)
local Interface = require(script.Parent.NavigatorInterface)

local Hud = {}
Hud.__index = Hud

local ink = Color3.fromRGB(25, 40, 58)
local navy = Color3.fromRGB(37, 56, 76)
local white = Color3.fromRGB(249, 244, 230)
local muted = Color3.fromRGB(188, 201, 210)
local gold = Color3.fromRGB(250, 199, 125)
local mint = Color3.fromRGB(160, 223, 204)
local axisColors = {
    X = Color3.fromRGB(234, 146, 125),
    Y = Color3.fromRGB(236, 192, 113),
    Z = Color3.fromRGB(125, 198, 227),
}

local function rectangle(class, parent, name, size, position, color)
    local object = Instance.new(class)
    object.Name, object.Size, object.Position = name, size, position
    object.BorderSizePixel, object.BackgroundColor3 = 0, color or ink
    object.Parent = parent
    return object
end

local function edge(object, radius, color)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = object
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color, stroke.Transparency = color or Color3.fromRGB(123, 154, 171), 0.55
    stroke.Parent = object
    return stroke
end

local function label(parent, name, text, width, height, x, y, color, size)
    local object = rectangle("TextLabel", parent, name, UDim2.fromOffset(width, height), UDim2.fromOffset(x, y))
    object.BackgroundTransparency = 1
    object.Text, object.TextColor3 = text, color or white
    object.TextSize, object.Font = size or 13, Enum.Font.GothamMedium
    object.TextXAlignment, object.TextWrapped = Enum.TextXAlignment.Left, true
    return object
end

local function button(parent, name, text, width, height, x, y, activated)
    local object = rectangle("TextButton", parent, name, UDim2.fromOffset(width, height), UDim2.fromOffset(x, y), navy)
    object.Text, object.TextColor3 = text, white
    object.Font, object.TextSize, object.TextWrapped = Enum.Font.GothamBold, 13, true
    local stroke = edge(object, 8)
    object.Activated:Connect(activated)
    object.SelectionGained:Connect(function() stroke.Transparency = 0.06 end)
    object.SelectionLost:Connect(function() stroke.Transparency = 0.55 end)
    return object
end

local center = Vector2.new(51, 51)
local eye = Vector3.new(1.3, 1.1, 1.65).Unit
local across = Vector3.yAxis:Cross(eye).Unit
local vertical = eye:Cross(across)

local function project(axis, radius)
    return center + Vector2.new(axis:Dot(across), -axis:Dot(vertical)) * radius
end

local function stroke(parent, color, thickness)
    local line = rectangle("Frame", parent, "Stroke", UDim2.fromOffset(0, thickness), UDim2.fromOffset(0, 0), color)
    line.AnchorPoint, line.ZIndex = Vector2.new(0.5, 0.5), 2
    return line
end

local function lineBetween(line, from, to)
    local delta = to - from
    local point = (from + to) / 2
    line.Position = UDim2.fromOffset(point.X, point.Y)
    line.Size = UDim2.fromOffset(delta.Magnitude + 0.8, line.Size.Y.Offset)
    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

local function arrow(parent, color, thickness)
    return { stroke(parent, color, thickness), stroke(parent, color, thickness), stroke(parent, color, thickness) }
end

local function pointArrow(lines, vector, radius)
    local tip = project(vector, radius)
    local direction = (tip - center).Unit
    local side = Vector2.new(-direction.Y, direction.X)
    lineBetween(lines[1], center, tip)
    lineBetween(lines[2], tip, tip - direction * 6 + side * 3.2)
    lineBetween(lines[3], tip, tip - direction * 6 - side * 3.2)
end

local function choiceText(frame, destination)
    if frame.down == destination.down then return "Heading only" end
    return Orientation.describe(destination.down):gsub(" %(.+%)$", "")
end

function Hud.new(player, actions)
    local old = player.PlayerGui:FindFirstChild("GravityNavigator")
    if old then old:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.DisplayOrder, gui.ResetOnSpawn = "GravityNavigator", 10, false
    gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    gui.Parent = player.PlayerGui
    local safe = rectangle("Frame", gui, "SafeArea", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0))
    safe.BackgroundTransparency = 1
    local self = setmetatable({ gui = gui, axes = {}, marks = {}, actions = actions, open = false, crewOpen = false }, Hud)

    local nav = rectangle("Frame", safe, "Navigator", UDim2.fromOffset(259, 122), UDim2.new(1, -8, 0, 5))
    nav.AnchorPoint, nav.BackgroundTransparency = Vector2.new(1, 0), 0.04
    edge(nav, 13, gold)
    self.nav = nav
    self.toggle = button(nav, "Toggle", "Gravity Navigator  ·  Z", 174, 44, 7, 6, actions.toggle)
    self.reset = button(nav, "ResetAvatar", "Reset", 63, 44, 188, 6, actions.reset)
    self.down = label(nav, "Down", "", 241, 20, 10, 50, gold)
    self.ccw = button(nav, "Counterclockwise", "", 119, 44, 7, 72, function() actions.turn(1) end)
    self.cw = button(nav, "Clockwise", "", 119, 44, 132, 72, function() actions.turn(-1) end)
    Interface.icon(self.ccw, "TiltBack", mint, 16, UDim2.fromOffset(8, 6))
    Interface.icon(self.cw, "TiltForward", mint, 16, UDim2.fromOffset(8, 6))
    self.ccw.MouseEnter:Connect(function() actions.preview(1) end)
    self.cw.MouseEnter:Connect(function() actions.preview(-1) end)

    local expanded = rectangle("Frame", nav, "Expanded", UDim2.fromOffset(248, 109), UDim2.fromOffset(6, 122))
    expanded.BackgroundTransparency, expanded.Visible = 1, false
    self.expanded = expanded
    local sphere = rectangle("Frame", expanded, "OrientationSphere", UDim2.fromOffset(102, 102), UDim2.fromOffset(3, 1), navy)
    edge(sphere, 51, muted)
    for index, axis in Orientation.axisNames do
        local vector = Orientation.axes[axis]
        local line = stroke(sphere, axisColors[axis], 1.2)
        lineBetween(line, project(-vector, 44), project(vector, 44))
        self.marks[axis] = line
        local point = project(vector, 47)
        local marker = button(sphere, "Select" .. axis, axis, 24, 24, point.X - 12, point.Y - 12,
            function() actions.axis(axis) end)
        marker.Selectable, marker.ZIndex, marker.TextColor3 = false, 3, axisColors[axis]
        local option = button(expanded, "Axis" .. axis, axis, 44, 44, 108 + 46 * (index - 1), 20,
            function() actions.axis(axis) end)
        option.TextColor3 = axisColors[axis]
        self.axes[axis] = option
    end
    self.axes.X.NextSelectionRight, self.axes.Y.NextSelectionRight = self.axes.Y, self.axes.Z
    self.axes.Z.NextSelectionLeft, self.axes.Y.NextSelectionLeft = self.axes.Y, self.axes.X
    self.currentDown, self.currentUp = arrow(sphere, gold, 2.4), arrow(sphere, mint, 1.55)
    self.heading, self.preview = arrow(sphere, white, 1.45), arrow(sphere, Color3.fromRGB(238, 144, 113), 1.65)
    label(expanded, "AxesTitle", "World axes", 136, 17, 109, 0, muted, 12)
    self.basis = label(expanded, "Heading", "", 137, 34, 108, 67, white, 11)

    self.viewBar = rectangle("Frame", safe, "ViewBar", UDim2.fromOffset(133, 46), UDim2.fromOffset(7, 5))
    edge(self.viewBar, 9)
    for index, step in { -1, 1 } do
        local view = button(self.viewBar, index == 1 and "PrevView" or "NextView", "", 44, 44,
            (index - 1) * 88 + 1, 1, function() actions.view(step) end)
        local icon = Interface.icon(view, step < 0 and "Left" or "Right", mint, 18, UDim2.fromScale(0.5, 0.5))
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
    end
    self.view = label(self.viewBar, "View", "1/4", 43, 44, 45, 0, white, 12)
    self.view.TextXAlignment = Enum.TextXAlignment.Center
    self.motion = button(safe, "Motion", "Motion: on", 124, 44, 7, 55, actions.motion)
    self.crew = button(safe, "Crew", "Crew", 124, 44, 7, 103, actions.crew)
    self.crew.Visible = false
    self.crewPanel = rectangle("ScrollingFrame", safe, "CrewPanel", UDim2.fromOffset(194, 114), UDim2.fromOffset(7, 152))
    self.crewPanel.AutomaticCanvasSize, self.crewPanel.CanvasSize = Enum.AutomaticSize.Y, UDim2.fromOffset(0, 0)
    self.crewPanel.ScrollBarThickness, self.crewPanel.Visible = 4, false
    edge(self.crewPanel, 9)
    self.invite = rectangle("Frame", safe, "Invite", UDim2.fromOffset(194, 92), UDim2.fromOffset(7, 153))
    self.invite.Visible = false
    edge(self.invite, 9, gold)
    self.inviteLabel = label(self.invite, "Question", "", 178, 34, 8, 4, white, 12)
    button(self.invite, "Accept", "Accept", 85, 44, 7, 41, actions.accept)
    button(self.invite, "Decline", "Decline", 94, 44, 93, 41, actions.decline)
    self.stop = button(safe, "Stop", "Stop assistance", 134, 44, 7, 103, actions.stop)
    self.stop.Visible = false
    self.team = label(safe, "TeamMode", "", 195, 40, 7, 150, gold, 12)
    self.team.Visible = false
    self.safe = safe

    local function layout()
        local right = math.clamp(safe.AbsoluteSize.X - nav.Size.X.Offset - 146, 8, 255)
        nav.Position = UDim2.new(1, -right, 0, 5)
        local available = math.max(45, safe.AbsoluteSize.Y - 158)
        self.crewPanel.Size = UDim2.fromOffset(194, math.min(available, 132))
    end
    safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()
    return self
end

function Hud:update(id, axis, sign, view, allowed, role, reduced)
    local frame = Orientation.frames[id]
    self.toggle.Text = "Gravity Navigator  ·  " .. axis
    self.down.Text = "Down · " .. Orientation.describe(frame.down)
    self.view.Text = tostring(view + 1) .. "/4"
    self.motion.Text = reduced and "Motion: reduced" or "Motion: on"
    local block = role == "Owner" or role == "Watch"
    local left = Orientation.frames[Orientation.rotate(id, axis, 1)]
    local right = Orientation.frames[Orientation.rotate(id, axis, -1)]
    self.ccw.Text = "R  +90°\n" .. (allowed and choiceText(frame, left) or "Land to turn")
    self.cw.Text = "F  −90°\n" .. (allowed and choiceText(frame, right) or "Land to turn")
    self.ccw.Interactable, self.cw.Interactable = allowed and not block, allowed and not block
    self.ccw.Selectable, self.cw.Selectable = self.ccw.Interactable, self.cw.Interactable
    self.reset.Interactable = role ~= "Driver" and role ~= "Owner"
    self.reset.Selectable = self.reset.Interactable
    local nextFrame = sign == 1 and left or right
    self.basis.Text = "Up " .. Orientation.axisLabel(frame.up)
        .. "  ·  Heading " .. Orientation.axisLabel(frame.forward) .. "\nPreview · " .. choiceText(frame, nextFrame)
    for _, choice in Orientation.axisNames do
        self.axes[choice].BackgroundColor3 = choice == axis and Color3.fromRGB(84, 67, 50) or navy
        self.marks[choice].BackgroundTransparency = choice == axis and 0 or 0.42
    end
    if self.open then
        pointArrow(self.currentUp, frame.up, 28)
        pointArrow(self.currentDown, frame.down, 36)
        pointArrow(self.heading, frame.forward, 32)
        pointArrow(self.preview, frame.down == nextFrame.down and nextFrame.forward or nextFrame.down, 41)
    end
end

function Hud:setOpen(value)
    self.open, self.expanded.Visible = value, value
    self.nav.Size = UDim2.fromOffset(259, value and 234 or 122)
end

function Hud:social(peers, other, invited, role)
    self.stop.Visible = role ~= ""
    self.crew.Visible = #peers > 0 and role == ""
    self.stop.Text = role == "Watch" and "Exit Watch" or "Stop Drive"
    self.team.Text = role == "Watch" and "Watching " .. (other or "")
        or role == "Driver" and "Driving " .. (other or "") or (other or "") .. " is driving"
    self.team.Visible = role ~= ""
    self.invite.Visible = invited ~= nil and role == ""
    self.inviteLabel.Text = invited and invited .. " requested Drive" or ""
    self.crewPanel.Visible = self.crewOpen and self.crew.Visible and not self.invite.Visible
    if not self.crewPanel.Visible then return end
    for _, child in self.crewPanel:GetChildren() do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    for index, player in peers do
        local top = (index - 1) * 74
        label(self.crewPanel, "Peer", player.DisplayName, 174, 23, 9, top + 2)
        button(self.crewPanel, "Watch" .. player.UserId, "Watch", 86, 44, 7, top + 27,
            function() self.actions.watch(player.UserId) end)
        button(self.crewPanel, "Drive" .. player.UserId, "Drive", 86, 44, 98, top + 27,
            function() self.actions.request(player.UserId) end)
    end
end

return Hud
