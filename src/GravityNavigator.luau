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

-- Normalized by the existing control radius; independent of cosmetics.
Sphere.pointerRegions=table.freeze({mouseInner=.52,touchInner=.50,mouseOuter=1.22,touchOuter=1.38})
function Sphere.classify(point,touch)
    local r=point.Magnitude
    if r>(touch and Sphere.pointerRegions.touchOuter or Sphere.pointerRegions.mouseOuter)+1e-6 then return nil end
    return r+1e-6>=(touch and Sphere.pointerRegions.touchInner or Sphere.pointerRegions.mouseInner) and "Rim"or "Center"
end

function Sphere.new(parent, label, getState, send, suspend)
    local self = setmetatable({getState = getState, send = send, suspend = suspend, links = {}}, Sphere)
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
    self.caption = label(grip, "GripHint", "", UDim2.fromOffset(148,32), UDim2.new(1,0,1,0), 11, Color3.new(1,0.94,0.84), true)
    self.caption.AnchorPoint, self.caption.TextXAlignment = Vector2.new(1,0), Enum.TextXAlignment.Right
    self.caption.TextWrapped, self.caption.TextStrokeTransparency = true, 0.25
    local function connect(signal, fn) table.insert(self.links, signal:Connect(fn)) end
    local function capture(input, outside)
        local mouse=input.UserInputType==Enum.UserInputType.MouseButton1
        local touch=input.UserInputType==Enum.UserInputType.Touch
        if not mouse and not touch then return end
        local state=self.getState()
        if not state.enabled or state.visible==false or not grip.Visible then return end
        local radius=grip.AbsoluteSize.X/2
        if radius<=0 then return end
        local offset=vector(input)-grip.AbsolutePosition-Vector2.one*radius
        local point=offset/radius
        if self.pointer or (outside and point.Magnitude<=1) or not Sphere.classify(point,touch) then return end
        self.captureTouch=touch
        if self:begin(point)then
            self.pointer,self.center,self.radius=input,grip.AbsolutePosition+Vector2.one*radius,radius
        end
    end
    connect(grip.InputBegan,function(input)capture(input,false)end)
    -- Only the outward tolerance uses global input. Processed/native UI wins.
    connect(Input.InputBegan,function(input,processed)
        if not processed and not Input:GetFocusedTextBox()then capture(input,true)end
    end)
    connect(Input.InputChanged, function(input)
        if self.pointer and (input == self.pointer or (self.pointer.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            self:drag((vector(input) - self.center) / self.radius)
        end
    end)
    connect(Input.InputEnded, function(input)
        if input ~= self.pointer then return end
        local commit = input.UserInputState ~= Enum.UserInputState.Cancel
        if commit and input.UserInputType == Enum.UserInputType.Touch then
            self:drag((vector(input) - self.center) / self.radius)
        end
        self:finish(commit)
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

function Sphere:paint(pose, up)
    self.camera.CFrame = pose.Rotation * CFrame.new(0, 0, 5.6)
    local point = self.camera.CFrame:PointToObjectSpace(-up)
    local scale = 0.5 / (math.tan(math.rad(12)) * -point.Z)
    self.marker.Position = UDim2.fromScale(0.5 + point.X * scale, 0.5 - point.Y * scale)
    self.marker.TextTransparency = point.Z < -5.6 and 0.45 or 0
end

function Sphere:refresh()
    local state = self.getState()
    if self.start and (not state.enabled or self.start.context ~= state.context) then self:cancel() end
    if self.pad and not state.enabled then self:cancel() end
    self.grip.Visible = state.visible
    self.caption.Text = if self.start then "Rotating"
        elseif self.pending then "Settling"
        elseif self.pad then "Right stick to spin / B to exit"
        elseif Input.PreferredInput == Enum.PreferredInput.Gamepad then "Y to focus sphere"
        else ""
    self.caption.Visible = self.caption.Text ~= ""
end

function Sphere:begin(point)
    local state = self.getState()
    if self.start or not state.enabled or self.pending or not self.displayed then return false end
    self.start, self.previous, self.turn = state, point, CFrame.identity
    self.dragBase, self.dragPivot = self.displayed, self.pivot
    self.blend = nil
    self.suspend(true)
    self:refresh()
    return true
end

function Sphere:drag(point)
    if not self.start then return end
    self.turn = (Gesture.step(self.previous, point) * self.turn):Orthonormalize()
    self.previous = point
end

function Sphere:finish(commit)
    local start = self.start
    if not start then return end
    local current = self.getState()
    local preview = Gesture.orbit(self.dragBase, self.dragPivot, self.turn)
    self.start, self.pointer, self.stick = nil, nil, nil
    self.suspend(false)
    self.blend = {from = preview, elapsed = 0}
    if commit and current.enabled and current.context == start.context then
        local result = Gesture.resolve(current, preview, self.endpoint)
        if result then
            self.pending = {context = current.context, untilTime = os.clock() + 0.55}
            self.send(result, current)
        end
    end
    self:refresh()
end

function Sphere:cameraPose(base, pivot, up, endpoint, dt)
    self.pivot, self.endpoint = pivot, endpoint
    if self.stick and self.start then
        local delta = self.stick * (2.8 * math.min(dt, 0.05))
        self.turn = (Gesture.step(Vector2.zero, delta) * self.turn):Orthonormalize()
    end
    local pose = base
    if self.start then
        pose = Gesture.orbit(self.dragBase, self.dragPivot, self.turn)
    elseif self.blend then
        local pending = self.pending
        if pending and pending.context == self.getState().context and os.clock() < pending.untilTime then
            pose = self.blend.from
        else
            self.pending = nil
            self.blend.elapsed += dt
            local t = math.min(self.blend.elapsed / 0.24, 1)
            pose = self.blend.from:Lerp(base, t * t * (3 - 2 * t))
            if t == 1 then self.blend = nil end
        end
    end
    self.displayed = pose
    if self.grip.Visible then self:paint(pose, up) end
    return pose
end

function Sphere:cancel()
    self.pending = nil
    if self.pad then
        self.pad = false
        Actions:UnbindAction(self.focusAction or "ParallaxSphereFocus")
        if Gui.SelectedObject == self.grip then Gui.SelectedObject = nil end
    end
    self:finish(false)
end

function Sphere:reset()
    self:cancel()
    self.blend, self.displayed = nil, nil
end

function Sphere:focus()
    if self.pad or self.start or not self.getState().enabled then return end
    self.pad = true
    Gui.SelectedObject = self.grip
    Actions:BindActionAtPriority(self.focusAction or "ParallaxSphereFocus", function(_, phase, input)
        if input.KeyCode == Enum.KeyCode.Thumbstick2 then
            local stick = Vector2.new(input.Position.X, -input.Position.Y)
            if phase == Enum.UserInputState.Cancel then self:finish(false)
            elseif phase == Enum.UserInputState.End or stick.Magnitude < 0.18 then
                if self.stick then self:finish(true) end
            elseif not self.pointer and (self.start or self:begin(Vector2.zero)) then self.stick = stick end
        elseif phase == Enum.UserInputState.Begin then
            if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.ButtonY then self:cancel() end
        end
        return Enum.ContextActionResult.Sink
    end, false, self.focusPriority or 5000, Enum.KeyCode.Thumbstick2, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonY)
    self:refresh()
end

return Sphere
