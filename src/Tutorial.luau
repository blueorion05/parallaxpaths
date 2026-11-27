-- PP-TUTORIAL-001. Private presentation and input guidance, never progression.
local Tutorial = {}
Tutorial.__index = Tutorial
local amber = Color3.fromRGB(255, 207, 123)
local steps = {
    [1] = {
        { kind = "horizontal", text = "Drag the middle of the blue sphere sideways, then let go.",
            gamepad = "Press Y to focus the blue sphere. Move the right stick sideways, then let go.", cue = "↔" },
        { kind = "walk", text = "Line up the gold edges. Walk along the blue path.", cue = "↔" },
        { kind = "goal", text = "Follow the arrows to the golden portal. Keep the paths lined up.", cue = "↔" },
    },
    [2] = {
        { kind = "walk", text = "Walk along the blue path toward the wall.", cue = "↕" },
        { kind = "vertical", text = "Drag the sphere upward, then let go. Make the wall your floor.",
            gamepad = "Press Y to focus the sphere. Move the right stick up, then let go. Turn the wall into your floor.", cue = "↑" },
        { kind = "jump", text = "The wall can be your floor! Try a jump: Space, the jump button, or gamepad A.", cue = "↕" },
        { kind = "goal", text = "Walk up your new floor toward the golden portal.", cue = "↕" },
    },
    [3] = {
        { kind = "rim", text = "Circle the outer edge clockwise, then let go.",
            gamepad = "Press Y to focus the sphere. Move the right stick right to roll clockwise, then let go.", cue = ">" },
        { kind = "walk", text = "Keep rolling clockwise to the right wall. Then walk along the blue path.", cue = "↻" },
        { kind = "goal", text = "Follow the arrows to the golden portal. You can roll again if you need to.", cue = "↻" },
    },
    [4] = {
        { target = "levels", title = "Levels", text = "Choose an unlocked level or revisit a puzzle you have solved." },
        { target = "hint", title = "Hint", text = "Hint helps with puzzles in Levels 1?3. Level 4 hints are coming later." },
        { target = "inventory", title = "Equipment / Inventory", text = "Owned coils appear in your Roblox Backpack. Buying equipment is optional." },
        { target = "friends", title = "Friends / Sync", text = "Play on your own, or agree to Sync with a friend. Either person can stop." },
        { target = "gleams", title = "Gleams", text = "This is your Gleams balance. This island gives no puzzle rewards." },
        { target = "settings", title = "Settings", text = "Change sound, motion, camera speed and hints. Take your time." },
    },
}

function Tutorial.new(gui, topGui, ui, targets, context, done, cancelGesture)
    local self = setmetatable({ targets = targets, context = context, done = done,
        cancelGesture = cancelGesture, seen = {}, dismissed = {}, index = 1 }, Tutorial)
    self.root = ui.frame(gui, "Tutorial", UDim2.fromScale(1,1), UDim2.new(), nil, 1)
    self.root.ZIndex = 20
    self.card = ui.frame(self.root, "Instruction", UDim2.fromOffset(410,128), UDim2.new(.5,0,0,66))
    self.card.AnchorPoint = Vector2.new(.5,0)
    self.card.BackgroundTransparency = .88
    ui.rounded(self.card, 10)
    self.title = ui.label(self.card, "Step", "", UDim2.new(1,-24,0,20), UDim2.fromOffset(12,3), 12, amber, true)
    self.copy = ui.label(self.card, "Instruction", "", UDim2.new(1,-24,0,44), UDim2.fromOffset(12,24), 16)
    self.copy.TextStrokeTransparency = .25
    self.copy.TextStrokeColor3 = Color3.fromRGB(12,22,32)
    self.title.TextStrokeTransparency = .3
    self.copy.TextWrapped, self.copy.TextTruncate = true, Enum.TextTruncate.None
    self.next = ui.button(self.card, "Next", "Next", UDim2.fromOffset(104,44), UDim2.new(1,-116,1,-52))
    self.next.Activated:Connect(function()
        if self.active == 4 and not self.paused then self:advance() end
    end)
    -- Separate from the gameplay topbar, which correctly hides for real menus.
    self.actions = Instance.new("ScreenGui")
    self.actions.Name, self.actions.ResetOnSpawn = "ParallaxTutorialActions", false
    self.actions.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
    self.actions.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
    self.actions.DisplayOrder, self.actions.Parent = topGui.DisplayOrder + 2, topGui.Parent
    self.skip = ui.button(self.actions, "SkipTutorial", "Skip Tutorial", UDim2.fromOffset(140,44), UDim2.new(1,-12,0,96))
    self.skip.AnchorPoint, self.skip.ZIndex = Vector2.new(1,0), 30
    self.skip.Activated:Connect(function() self:finish(true) end)
    self.outline = ui.frame(self.root, "Target", UDim2.new(), UDim2.new(), nil, 1)
    ui.rounded(self.outline, 12)
    self.stroke = Instance.new("UIStroke")
    self.stroke.Color, self.stroke.Thickness, self.stroke.Parent = amber, 3, self.outline
    self.cue = ui.label(self.outline, "Direction", "", UDim2.fromOffset(80,42), UDim2.new(.5,0,0,-44), 36, amber, true)
    self.cue.AnchorPoint, self.cue.TextXAlignment = Vector2.new(.5,0), Enum.TextXAlignment.Center
    self.root.Visible, self.skip.Visible = false, false
    self.root:SetAttribute("Gesture", nil)
    gui.Destroying:Once(function() self:clearArrows(); self.actions:Destroy() end)
    return self
end

function Tutorial:clearArrows()
    if self.arrows then self.arrows:Destroy(); self.arrows = nil end
end

function Tutorial:finish(remember)
    local id = self.active
    self.active, self.paused, self.character = nil, nil, nil
    self.root.Visible, self.skip.Visible = false, false
    self.root:SetAttribute("Gesture", nil)
    self:clearArrows()
    if id then
        self.dismissed[id] = true
        -- Release a held sphere through the existing Cancel path, immediately.
        self.cancelGesture()
        if remember then self.done(id) end
    end
end

function Tutorial:arrive(id, completed, statuses)
    if self.active and self.active ~= id then self:finish(false) end
    if self.seen[id] then return end
    self.seen[id] = true
    if steps[id] and not self.dismissed[id] and not completed[id]
        and not statuses[id] and not statuses[tostring(id)] then self:start(id, false) end
end

function Tutorial:start(id, manual)
    if not steps[id] then return end
    self:finish(false)
    self.active, self.index, self.distance, self.character = id, 1, 0, nil
    self.manual = manual == true
    self.focusNext = true
    self.jumpUntil, self.lastPosition = nil, nil
    self.gestureReleased = nil
    self.cancelGesture()
end

function Tutorial:advance()
    if not self.active then return end
    if self.index == #steps[self.active] then self:finish(true); return end
    self.index += 1
    self.distance, self.lastPosition, self.jumpUntil = 0, nil, nil
    self.gestureReleased = nil
end

function Tutorial:gestureMode()
    if not self.active or self.paused or self.active == 4 then return nil end
    return ({ "horizontal", "vertical", "rim" })[self.active]
end

function Tutorial:gesture(kind, angle, directed)
    if not self.active or self.paused then return end
    local step = steps[self.active][self.index]
    if (kind == "horizontal" or (directed or 0) >= .16) and step.kind == kind and angle >= (kind == "horizontal" and .035 or .16) then
        if kind == "horizontal" then self:advance() else self.gestureReleased = kind end
    end
end

function Tutorial:jump()
    if self.active == 2 and not self.paused and steps[2][self.index].kind == "jump" then
        self.jumpUntil = os.clock() + 1
    end
end

function Tutorial:makeArrows(room)
    self:clearArrows()
    self.arrowRoom = room
    if not room or not self.active or self.active == 4 then return end
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "ParallaxTutorialArrows", workspace
    self.arrows = folder
    local function arrow(position, up, forward, route)
        local cf = CFrame.lookAt(position, position + forward, up)
        for _, sign in {-1,1} do
            local p = Instance.new("Part")
            p.Name, p.Size = "GuideArrow", Vector3.new(.42,.06,2.1)
            p.CFrame = cf * CFrame.new(sign * .55,0,.55) * CFrame.Angles(0,sign * .65,0)
            p.Color, p.Material, p.Transparency = Color3.fromRGB(120,255,240), Enum.Material.Neon, .08
            p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true,false,false,false,false
            p:SetAttribute("PrivateRoute", route)
            local edge=p:Clone()
            edge.Name="ArrowOutline"
            edge.Size+=Vector3.new(.3,0,.16)
            edge.CFrame-=up*.04
            edge.Color,edge.Material=Color3.fromRGB(15,35,52),Enum.Material.SmoothPlastic
            edge.Parent=folder
            p.Parent = folder
        end
    end
    local start = room.StartPad.Position
    if self.active == 1 then
        local basis = room.NearFragment.CFrame * CFrame.new(0,1,11.5)
        for _, z in {-20,-15,-10,10,15,20,24} do
            arrow(basis * Vector3.new(0,.17,z), basis.UpVector, basis.ZVector)
        end
        -- Actual private deck, only visible while its optical condition is valid.
        local route = room:FindFirstChild("AlignmentRoute")
        if route then
            for _, p in route:GetChildren() do
                if p:IsA("BasePart") and p.CanCollide then
                    arrow(p.Position + p.CFrame.UpVector*(p.Size.Y/2+.16), p.CFrame.UpVector, basis.ZVector, true)
                end
            end
        end
    elseif self.active == 2 then
        for _, z in {-20,-14,-8} do arrow(Vector3.new(start.X,.17,z), Vector3.yAxis, Vector3.zAxis) end
        local wall = room.RisingWall
        for _, y in {6,12,18,24,30} do
            arrow(Vector3.new(wall.Position.X,y,wall.Position.Z-wall.Size.Z/2-.17), -Vector3.zAxis, Vector3.yAxis)
        end
    else
        local wall = room.RightSurface
        for _, y in {7,13,19,25,30} do
            arrow(Vector3.new(wall.Position.X-wall.Size.X/2-.17,y,wall.Position.Z), -Vector3.xAxis, Vector3.yAxis)
        end
    end
end

function Tutorial:tick()
    if not self.active then return end
    local c = self.context()
    if c.stage ~= self.active or (c.finished and not self.manual) then self:finish(false); return end
    local root, human = c.root, c.humanoid
    local paused = not root or not human or human.Health <= 0 or c.blocked
    if paused ~= self.paused then
        self.paused, self.lastPosition, self.jumpUntil = paused, nil, nil
        self.cancelGesture()
    end
    self.skip.Visible = true
    -- Outside modals so dismissal remains available, even while the tour is paused.
    self.skip.Position = UDim2.new(1, c.width > 850 and -230 or -12, 0, 96)
    self.root.Visible = not paused
    if paused then
        if self.arrows then self:clearArrows() end
        return
    end
    if self.character ~= c.character or self.epoch ~= c.epoch then
        self.character, self.epoch, self.index, self.distance, self.lastPosition = c.character, c.epoch, 1, 0, nil
        self.gestureReleased, self.jumpUntil = nil, nil
    end
    local step = steps[self.active][self.index]
    local menu = self.active == 4
    self.root:SetAttribute("Stage", self.active)
    self.root:SetAttribute("Step", self.index)
    self.root:SetAttribute("Gesture", self:gestureMode())
    self.card.Size = UDim2.fromOffset(math.min(360, math.max(200,c.width-140)), menu and 126 or 74)
    self.card.Position = UDim2.new(0,12,0,48)
    self.card.AnchorPoint = Vector2.zero
    self.title.Text = (menu and (step.title .. "  ·  ") or "Let's try it  ·  ") .. self.index .. " / " .. #steps[self.active]
    self.copy.Text = c.gamepad and step.gamepad or step.text
    self.next.Visible = menu
    self.next.Text = self.index == #steps[self.active] and "Finish" or "Next"
    if menu and c.gamepad and (self.focusNext or not self.wasGamepad) then
        game:GetService("GuiService").SelectedObject = self.next
    end
    self.focusNext, self.wasGamepad = false, c.gamepad
    local target = menu and self.targets[step.target] or self.targets.sphere
    self.outline.Visible = target ~= nil and target.Visible and target.AbsoluteSize.X > 0
    if target then
        self.outline.Position = UDim2.fromOffset(target.AbsolutePosition.X-self.root.AbsolutePosition.X-5,
            target.AbsolutePosition.Y-self.root.AbsolutePosition.Y-5)
        self.outline.Size = UDim2.fromOffset(target.AbsoluteSize.X+10,target.AbsoluteSize.Y+10)
    end
    local pulse = c.motion == false and .2 or (.2 + .25*(1+math.sin(os.clock()*4))/2)
    self.stroke.Transparency = pulse
    self.cue.Visible = not menu
    if not menu and self.active == 3 then
        local angle = c.motion == false and -.6 or os.clock()*1.8
        self.cue.Text, self.cue.AnchorPoint = ">", Vector2.new(.5,.5)
        self.cue.Size = UDim2.fromOffset(20,24)
        self.cue.Position = UDim2.fromScale(.5+.43*math.cos(angle), .5+.43*math.sin(angle))
        self.cue.Rotation = math.deg(angle)+90
    else
        self.cue.Text, self.cue.AnchorPoint, self.cue.Rotation = menu and "↑" or step.cue, Vector2.new(.5,0), 0
        self.cue.Size = UDim2.fromOffset(80,42)
        self.cue.Position = menu and UDim2.new(.5,0,1,3) or UDim2.new(.5,0,0,-44)
    end
    if not menu then
        if not self.arrows or self.arrowRoom ~= c.room then self:makeArrows(c.room) end
        if self.arrows then
            for _, p in self.arrows:GetChildren() do
                p.Transparency = p:GetAttribute("PrivateRoute") and not c.routeActive and 1 or (.08 + (c.motion == false and 0 or .1*(1+math.sin(os.clock()*3))/2))
            end
        end
        if self.lastPosition and c.moving and not c.holding then
            local delta = root.Position - self.lastPosition
            delta -= c.up * delta:Dot(c.up)
            if delta.Magnitude < 2 and root.AssemblyLinearVelocity.Magnitude > 1 then self.distance += delta.Magnitude end
        end
        self.lastPosition = root.Position
        if self.gestureReleased == step.kind and c.room and not c.holding
            and (step.kind == "rim" or c.up:Dot(c.room.GoalPad.CFrame.UpVector) > .92) then self:advance()
        elseif step.kind == "walk" and self.distance >= (self.active == 2 and 12 or 3) then self:advance()
        elseif step.kind == "jump" and self.jumpUntil and os.clock() <= self.jumpUntil
            and not c.holding and root.AssemblyLinearVelocity:Dot(c.up) > 8 then self:advance()
        elseif step.kind == "goal" and c.room and not c.holding then
            local delta = c.room.GoalPad.Position - root.Position
            if delta.Magnitude < 12 then self:advance() end
        end
    end
end
return Tutorial
