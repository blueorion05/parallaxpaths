local Input = game:GetService("UserInputService")
local Actions = game:GetService("ContextActionService")
local Gui = game:GetService("GuiService")
local Gesture = require(script.Parent.ParallaxSphereGesture)

local Sphere = {}
Sphere.__index = Sphere
local bronze = Color3.fromRGB(162, 113, 67)
local stone = Color3.fromRGB(208, 186, 149)
local ink = Color3.fromRGB(59, 47, 38)

local function part(parent, name, size, cf, color, shape)
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
    p.Shape = shape or Enum.PartType.Block
    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false
    p.Parent = parent
    return p
end

local function ring(parent, sample, color)
    local previous = sample(0)
    for i = 1, 24 do
        local nextPoint = sample(i * math.pi / 12)
        part(parent, "Inlay", Vector3.new(0.025, 0.025, (nextPoint - previous).Magnitude + 0.012),
            CFrame.lookAt((nextPoint + previous) / 2, nextPoint), color)
        previous = nextPoint
    end
end

local function vector(input)
    return Vector2.new(input.Position.X, input.Position.Y)
end

function Sphere.new(parent, label, getState, send)
    local self = setmetatable({getState = getState, send = send, links = {}}, Sphere)
    local grip = Instance.new("ImageButton")
    grip.Name, grip.Image, grip.Size = "WorldSphere", "", UDim2.fromScale(1, 1)
    grip.BackgroundColor3, grip.AutoButtonColor, grip.Parent = bronze, false, parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius, corner.Parent = UDim.new(0.5, 0), grip
    local patina = Instance.new("UIGradient")
    patina.Color = ColorSequence.new(Color3.fromRGB(255, 235, 203), Color3.fromRGB(104, 86, 70))
    patina.Rotation, patina.Parent = 65, grip
    self.grip = grip
    local viewport = Instance.new("ViewportFrame")
    viewport.Name, viewport.Size, viewport.BackgroundTransparency = "Globe", UDim2.fromScale(1, 1), 1
    viewport.Ambient, viewport.LightColor = Color3.fromRGB(108, 99, 91), Color3.fromRGB(255, 237, 205)
    viewport.LightDirection, viewport.Parent = Vector3.new(-1, -1, -1), grip
    local camera = Instance.new("Camera")
    camera.FieldOfView, camera.Parent = 24, viewport
    viewport.CurrentCamera, self.camera, self.viewport = camera, camera, viewport
    part(viewport, "Limestone", Vector3.one * 2, CFrame.identity, stone, Enum.PartType.Ball)
    for _, latitude in {-0.52, 0, 0.52} do
        ring(viewport, function(t)
            return Vector3.new(math.cos(t)*math.cos(latitude), math.sin(latitude), math.sin(t)*math.cos(latitude))*1.014
        end, latitude == 0 and bronze or ink)
    end
    for i = 0, 2 do
        local cf = CFrame.Angles(0, i * math.pi / 3, 0)
        ring(viewport, function(t) return cf * Vector3.new(math.cos(t), math.sin(t), 0)*1.014 end, ink)
    end
    part(viewport, "Heading", Vector3.one * 0.19, CFrame.new(0,0,-1.02), bronze, Enum.PartType.Ball)
    self.marker = label(grip, "Down", "▼", UDim2.fromOffset(16,16), UDim2.new(), 15, Color3.fromRGB(129,245,213), true)
    self.marker.AnchorPoint, self.marker.TextXAlignment = Vector2.one/2, Enum.TextXAlignment.Center
    self.marker.ZIndex, self.marker.TextStrokeTransparency = 3, 0.2
    self.guides = {}
    for i = 1, 6 do
        local arrow = label(grip, "RollGuide", "›", UDim2.fromOffset(14, 16), UDim2.new(), 16,
            Color3.fromRGB(190, 255, 224), true)
        arrow.AnchorPoint, arrow.TextXAlignment = Vector2.one/2, Enum.TextXAlignment.Center
        arrow.TextStrokeTransparency, arrow.Visible, arrow.ZIndex = 0.2, false, 4
        self.guides[i] = arrow
    end
    self.caption = label(grip, "GripHint", "", UDim2.fromOffset(148,32), UDim2.new(1,0,1,0), 11, Color3.new(1,0.94,0.84), true)
    self.caption.AnchorPoint, self.caption.TextXAlignment = Vector2.new(1,0), Enum.TextXAlignment.Right
    self.caption.TextWrapped, self.caption.TextStrokeTransparency = true, 0.25
    local function connect(signal, fn) table.insert(self.links, signal:Connect(fn)) end
    connect(grip.InputBegan, function(input)
        local mouse = input.UserInputType == Enum.UserInputType.MouseButton1
        if not mouse and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local radius = grip.AbsoluteSize.X / 2
        local offset = vector(input) - grip.AbsolutePosition - Vector2.one * radius
        if self.pointer or offset.Magnitude > radius then return end
        if self:begin(offset.Magnitude > radius * 0.76) then
            self.pointer, self.origin = input, vector(input)
            local token = self.start
            task.delay(0.7, function()
                if self.start == token and not self.moved and self.getState().enabled then self:home() end
            end)
        end
    end)
    connect(Input.InputChanged, function(input)
        if self.pointer and (input == self.pointer or (self.pointer.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            self:drag((vector(input) - self.origin) / (grip.AbsoluteSize.X / 2))
        end
    end)
    connect(Input.InputEnded, function(input)
        if input == self.pointer then self:finish(input.UserInputState ~= Enum.UserInputState.Cancel) end
    end)
    connect(Input.WindowFocusReleased, function() self:cancel() end)
    connect(Input.TextBoxFocused, function() self:cancel() end)
    connect(Input.GamepadDisconnected, function() self:cancel() end)
    connect(grip.SelectionLost, function() if self.pad then self:cancel() end end)
    connect(grip.Activated, function(input)
        if input and input.KeyCode == Enum.KeyCode.ButtonA then self:focus() end
    end)
    grip.Destroying:Once(function()
        self:cancel()
        for _,link in self.links do link:Disconnect() end
    end)
    return self
end

function Sphere:paint(pose)
    if self.pose == pose then return end
    self.pose = pose
    self.camera.CFrame = pose:Inverse() * Gesture.camera
    self.viewport.LightDirection = pose:VectorToObjectSpace(
        (-Gesture.camera.Position.Unit - Gesture.camera.UpVector + Gesture.camera.RightVector * 0.6).Unit)
    local p = Gesture.camera:PointToObjectSpace(pose * -Vector3.yAxis)
    local scale = 0.5 / (math.tan(math.rad(12)) * -p.Z)
    self.marker.Position = UDim2.fromScale(0.5 + p.X*scale, 0.5 - p.Y*scale)
    self.marker.TextTransparency = p.Z < -Gesture.camera.Position.Magnitude and 0.45 or 0
end

function Sphere:refresh()
    local s = self.getState()
    if self.start and (not s.enabled or self.start.context ~= s.context) then self:cancel() end
    if self.pad and not s.enabled then self:cancel() end
    self.grip.Visible = s.visible
    if self.start then return end
    if self.pending and self.pending.context ~= s.context then self.pending = nil end
    if self.pending and os.clock() >= self.pending.untilTime then
        self.pending = nil
        self:notice("Turn unavailable")
    end
    if self.pending then self.caption.Text = "Turning…" return end
    self:paint(Gesture.pose(s))
    if self.message and os.clock() < self.messageUntil then self.caption.Text = self.message return end
    self.caption.Text = if self.pad then "Stick to spin · LT for view\nX toward home · B done"
        elseif Input.PreferredInput == Enum.PreferredInput.Gamepad then "Y · focus sphere"
        elseif s.config then "Roll center · rim for view\nHold for home"
        else "View " .. (s.view + 1) .. "/4 · spin\nHold for home"
end

function Sphere:showGuides(state)
    for i, arrow in self.guides do
        arrow.Visible = false
        if not state then continue end
        local axis = ({"X", "Y", "Z"})[math.ceil(i / 2)]
        local dir = Gesture.tangent(state.view, axis) * (i % 2 == 0 and 1 or -1)
        local _, result = Gesture.drag(state, false, dir)
        if not result.reason then
            arrow.Rotation = math.deg(math.atan2(dir.Y, dir.X))
            arrow.Position = UDim2.fromScale(0.5 + dir.X*0.35, 0.5 + dir.Y*0.35)
            arrow.Visible = true
        end
    end
end

function Sphere:notice(message)
    self.message, self.messageUntil = message, os.clock() + 1.2
    self.caption.Text = message
end

function Sphere:begin(rim)
    local s = self.getState()
    if not s.enabled or self.pending then return false end
    self.start, self.viewGrip, self.moved = s, rim or not s.config, false
    self:showGuides(not self.viewGrip and s or nil)
    self.caption.Text = self.viewGrip and "Turn view" or "Roll gravity"
    return true
end

function Sphere:drag(delta)
    if not self.start then return end
    if delta.Magnitude > 0.12 then self.moved = true end
    local pose, result = Gesture.drag(self.start, self.viewGrip, delta)
    self.result = result
    self:paint(pose)
    self.caption.Text = result and Gesture.caption(result) or (self.viewGrip and "Turn view" or "Roll gravity")
end

function Sphere:home()
    local s = self.start
    self.result = Gesture.home(s)
    local r = self.result
    if r and not r.reason then
        self:paint(Gesture.pose({view = r.view or s.view, frame = r.destination or s.frame}))
        self.caption.Text = "Toward home · " .. Gesture.caption(r)
    else
        self.caption.Text = r and r.reason or "At home"
    end
end

function Sphere:finish(commit)
    local s, r, current = self.start, self.result, self.getState()
    self.start, self.result, self.pointer = nil, nil, nil
    self:showGuides(nil)
    if commit and s and r and current.enabled and current.context == s.context then
        if r.reason or (r.axis and not current.ready) then
            self:notice(r.reason or "Wait for support")
        else
            self:paint(Gesture.pose({view = r.view or s.view, frame = r.destination or s.frame}))
            self.pending = {context=s.context, untilTime=os.clock()+1.2}
            self.send(r, current)
        end
    end
    self:refresh()
end

function Sphere:cancel()
    self.start, self.pointer, self.result, self.pending = nil, nil, nil, nil
    self:showGuides(nil)
    if self.pad then
        self.pad, self.rim = false, false
        Actions:UnbindAction("ParallaxSphereFocus")
        if Gui.SelectedObject == self.grip then Gui.SelectedObject = nil end
    end
end

function Sphere:focus()
    if self.pad or not self.getState().enabled then return end
    self:cancel()
    self.pad = true
    Gui.SelectedObject = self.grip
    Actions:BindActionAtPriority("ParallaxSphereFocus", function(_, phase, input)
        local key = input.KeyCode
        if key == Enum.KeyCode.Thumbstick2 then
            local delta = Vector2.new(input.Position.X, -input.Position.Y)
            if phase == Enum.UserInputState.Cancel then self:finish(false)
            elseif phase == Enum.UserInputState.End or delta.Magnitude < 0.18 then
                if self.start then self:finish(true) end
            elseif delta.Magnitude >= 0.4 or not self.result then
                if self.start or self:begin(self.rim) then self:drag(delta) end
            end
        elseif key == Enum.KeyCode.ButtonL2 then
            self.rim = phase ~= Enum.UserInputState.End and phase ~= Enum.UserInputState.Cancel
        elseif phase == Enum.UserInputState.Begin then
            if key == Enum.KeyCode.ButtonB or key == Enum.KeyCode.ButtonY then self:cancel()
            elseif key == Enum.KeyCode.ButtonX and not self.start and self:begin(false) then self:home() self:finish(true) end
        end
        return Enum.ContextActionResult.Sink
    end, false, 5000, Enum.KeyCode.Thumbstick2, Enum.KeyCode.ButtonL2, Enum.KeyCode.ButtonB,
        Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY)
    self:refresh()
end

return Sphere
