-- PP-TUTORIAL-001. Private presentation and input guidance, never progression.
local Tutorial = {}
Tutorial.__index = Tutorial
local Message = require(script.Parent.ParallaxMessagePresentation)
local amber = Message.colors.cyan
local steps = {
    [1] = {
        { kind = "horizontal", title = "Rotate the view", text = "Drag the blue sphere sideways, then let go.",
            gamepad = "Press Y to focus the blue sphere. Move the right stick sideways, then let go.", cue = "↔" },
        { kind = "walk", title = "Find the alignment", text = "Line up the gold edges. Walk along the blue path.", cue = "↔" },
        { kind = "goal", title = "Follow the path", text = "Follow the arrows to the golden portal. Keep the paths lined up.", cue = "↔" },
    },
    [2] = {
        { kind = "walk", title = "Approach the wall", text = "Walk along the blue path toward the wall.", cue = "↕" },
        { kind = "vertical", title = "Change your gravity", text = "Drag the sphere upward, then let go. Make the wall your floor.",
            gamepad = "Press Y to focus the sphere. Move the right stick up, then let go. Turn the wall into your floor.", cue = "↑" },
        { kind = "explore", title = "Explore your new floor", text = "Rotate left or right to explore your new floor.", gamepad = "Move the right stick left or right, then let go.", cue = "<>" },
        { kind = "jump", title = "Take a leap", text = "Try a jump from your new floor using your usual jump control.", gamepad = "Press A to jump from your new floor.", cue = "↕" },
        { kind = "goal", title = "Reach the portal", text = "Walk up your new floor toward the golden portal.", cue = "↕" },
    },
    [3] = {
        { kind = "rim", title = "Roll the world", text = "Circle the outer edge clockwise, then let go.",
            gamepad = "Press Y to focus the sphere. Circle the right stick clockwise, then let go.", cue = ">" },
        { kind = "walk", title = "Follow the curve", text = "Keep rolling clockwise to the right wall. Then walk along the blue path.", cue = "↻" },
        { kind = "goal", title = "Reach the portal", text = "Follow the arrows to the golden portal. You can roll again if you need to.", cue = "↻" },
    },
    [4] = {
        { target = "levels", title = "Levels", text = "Choose an unlocked level or revisit a puzzle you have solved." },
        { target = "hint", title = "Hint", text = "Hint helps with puzzles in Levels 1-3. Level 4 hints are coming later." },
        { target = "inventory", title = "Equipment / Inventory", text = "Owned coils appear in your Roblox Backpack. Buying equipment is optional." },
        { target = "friends", title = "Friends / Sync", text = "Play on your own, or use Sync with a friend. Guide lets a friend control your character and sphere. Watch shows their view. Either person can stop." },
        { target = "gleams", title = "Gleams", text = "This is your Gleams balance. This island gives no puzzle rewards." },
        { target = "settings", title = "Settings", text = "Change sound, motion, camera speed and hints. Take your time." },
    },
}

function Tutorial.new(gui, topGui, ui, targets, context, done, cancelGesture)
    local self = setmetatable({ targets = targets, context = context, done = done,
        cancelGesture = cancelGesture, seen = {}, dismissed = {}, index = 1 }, Tutorial)
    self.effects = Message.motion()
    self.cardShift = Instance.new("Vector3Value")
    self.safeRoot=gui
    self.spot=Instance.new("ScreenGui")
    self.spot.Name,self.spot.ResetOnSpawn="ParallaxTutorialSpotlight",false
    self.spot.ScreenInsets=Enum.ScreenInsets.None
    self.spot.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    self.spot.ClipToDeviceSafeArea=false
    self.spot.DisplayOrder,self.spot.Parent=topGui.DisplayOrder+1,topGui.Parent
    self.root = ui.frame(self.spot, "Tutorial", UDim2.fromScale(1,1), UDim2.new(), nil, 1)
    self.root.ZIndex = 20
    self.dimParts={}
    self.card = Instance.new("CanvasGroup")
    self.card.Name, self.card.Size, self.card.Parent = "Instruction", UDim2.fromOffset(344,144), self.root
    self.card.BackgroundColor3, self.card.BorderSizePixel = Message.colors.navy, 0
    self.card.ZIndex=5
    self.card.AnchorPoint = Vector2.new(.5,0)
    self.card.BackgroundTransparency = .16
    self.cardShift:GetPropertyChangedSignal("Value"):Connect(function()
        if self.cardRest then
            self.card.Position = UDim2.fromOffset(self.cardRest.X+self.cardShift.Value.X,self.cardRest.Y+self.cardShift.Value.Y)
        end
    end)
    ui.rounded(self.card, 12, Message.colors.cyan)
    local border = self.card:FindFirstChildOfClass("UIStroke")
    if border then border.Transparency = .78 end
    self.title = ui.label(self.card, "Step", "", UDim2.new(1,-32,0,14), UDim2.fromOffset(16,12), 10, Message.colors.cyan, false)
    self.heading = ui.label(self.card, "Title", "", UDim2.new(1,-32,0,26), UDim2.fromOffset(16,31), 20, Message.colors.white, true)
    self.heading.TextScaled = true
    local headingLimit = Instance.new("UITextSizeConstraint")
    headingLimit.MinTextSize, headingLimit.MaxTextSize, headingLimit.Parent = 16, 20, self.heading
    self.copy = ui.label(self.card, "Instruction", "", UDim2.new(1,-32,0,50), UDim2.fromOffset(16,63), 14, Message.colors.muted)
    self.copy.TextStrokeTransparency = .65
    self.copy.TextStrokeColor3 = Color3.fromRGB(12,22,32)
    self.title.TextStrokeTransparency = .3
    self.copy.TextWrapped, self.copy.TextTruncate = true, Enum.TextTruncate.None
    self.copy.TextScaled = true
    self.copyLimit = Instance.new("UITextSizeConstraint")
    self.copyLimit.MinTextSize, self.copyLimit.MaxTextSize, self.copyLimit.Parent = 11, 14, self.copy
    self.progress = {}
    for i = 1, 6 do
        local bar = ui.frame(self.card, "Progress" .. i, UDim2.fromOffset(22,3), UDim2.fromOffset(16+(i-1)*28,132), Message.colors.cyan, .75)
        ui.rounded(bar, 2)
        self.progress[i] = bar
    end
    self.next = ui.button(self.card, "Next", "Next", UDim2.fromOffset(104,44), UDim2.new(1,-116,1,-52))
    self.next:SetAttribute("HUDControl", true)
    self.next.AutoButtonColor = false
    self.next.Activated:Connect(function()
        if self.active == 4 and not self.paused then self:advance() end
    end)
    -- Separate from the gameplay topbar, which correctly hides for real menus.
    self.actions = Instance.new("ScreenGui")
    self.actions.Name, self.actions.ResetOnSpawn = "ParallaxTutorialActions", false
    self.actions.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    self.actions.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    self.actions.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
    self.actions.DisplayOrder, self.actions.Parent = topGui.DisplayOrder + 2, topGui.Parent
    self.skip = ui.button(self.actions, "SkipTutorial", "Skip Tutorial", UDim2.fromOffset(140,44), UDim2.new(1,-12,0,96))
    self.skip.AnchorPoint, self.skip.ZIndex = Vector2.new(1,0), 30
    self.skip.TextSize, self.skip.TextColor3, self.skip.AutoButtonColor = 12, Message.colors.muted, false
    self.skip:SetAttribute("HUDControl", true)
    self.skip.Activated:Connect(function() self:finish(true) end)
    self.demo=ui.frame(self.root,"GestureDemo",UDim2.fromOffset(10,10),UDim2.new(),Color3.new(1,1,1),.1)
    self.demo.AnchorPoint,self.demo.ZIndex=Vector2.one/2,7
    ui.rounded(self.demo,100,Color3.new(1,1,1))
    self.outline = ui.frame(self.root, "Target", UDim2.new(), UDim2.new(), nil, 1)
    self.outline.ZIndex=6
    ui.rounded(self.outline, 12)
    self.stroke = Instance.new("UIStroke")
    self.stroke.Color, self.stroke.Thickness, self.stroke.Parent = amber, 2, self.outline
    self.cue = ui.label(self.outline, "Direction", "", UDim2.fromOffset(80,42), UDim2.new(.5,0,0,-44), 36, amber, true)
    self.cue.AnchorPoint, self.cue.TextXAlignment = Vector2.new(.5,0), Enum.TextXAlignment.Center
    self.root.Visible, self.skip.Visible = false, false
    self.root:SetAttribute("Gesture", nil)
    gui.Destroying:Once(function() self.effects:cancel(); self.cardShift:Destroy(); self:clearArrows(); self.actions:Destroy();self.spot:Destroy() end)
    return self
end

function Tutorial:cardVisibility(show, key, motion)
    if show and self.cardKey == key then return end
    self.cardKey = show and key or nil
    self.fadeSerial = (self.fadeSerial or 0) + 1
    local serial = self.fadeSerial
    self.effects:cancel()
    if show then
        self.cardBorn = os.clock()
        self.card.GroupTransparency = 1
        self.cardShift.Value = motion and Vector3.new(-12,0,0) or Vector3.zero
        self.root:SetAttribute("CardPhase", "Entrance")
        self.effects:to(self.card, .35, {GroupTransparency = 0})
        if motion then self.effects:to(self.cardShift, .35, {Value = Vector3.zero}) end
        task.delay(.35, function()
            if self.fadeSerial == serial and self.root.Parent then self.root:SetAttribute("CardPhase", "Display") end
        end)
    elseif self.root.Visible then
        self.root:SetAttribute("CardPhase", "Exit")
        self.effects:to(self.card, .3, {GroupTransparency = 1})
        if motion then self.effects:to(self.cardShift, .3, {Value = Vector3.new(-8,-5,0)}) end
        task.delay(.3, function()
            if self.fadeSerial == serial and self.root.Parent then
                self.root.Visible = false
                self.root:SetAttribute("CardPhase", "Hidden")
            end
        end)
    end
end

-- Passive rectangles leave real controls and instruction text uncovered.
function Tutorial:updateSpotlight(target,circle,enabled)
    local key=tostring(enabled)..tostring(circle)..tostring(target and target.AbsolutePosition)..tostring(target and target.AbsoluteSize)..tostring(self.root.AbsoluteSize)
    if self.dimKey==key then return end
    self.dimKey=key
    local count=0
    local origin=self.root.AbsolutePosition
    local size=self.root.AbsoluteSize
    local function emit(x,y,w,h)
        if w<=0 or h<=0 then return end
        count+=1
        local p=self.dimParts[count]
        if not p then
            p=Instance.new("Frame");p.Name="PassiveDim";p.BorderSizePixel=0
            p.BackgroundColor3=Message.colors.navy;p.BackgroundTransparency=.55
            p.Active=false;p.ZIndex=1;p.Parent=self.root;self.dimParts[count]=p
        end
        p.Position,p.Size,p.Visible=UDim2.fromOffset(x,y),UDim2.fromOffset(w,h),true
    end
    local function rect(x,y,w,h)
        -- Card and text render above this passive layer; only the live target
        -- needs a cutout. Avoid a bright rectangular halo around rounded cards.
        emit(x,y,w,h)
    end
    if enabled and target then
        local pos=target.AbsolutePosition-origin-Vector2.one*4
        local ts=target.AbsoluteSize+Vector2.one*8
        rect(0,0,size.X,pos.Y);rect(0,pos.Y+ts.Y,size.X,size.Y-pos.Y-ts.Y)
        if circle then
            local radius=ts.X/2
            for y=0,ts.Y-1,2 do
                local dy=y+1-ts.Y/2
                local half=math.sqrt(math.max(0,radius*radius-dy*dy))
                rect(0,pos.Y+y,pos.X+radius-half,math.min(2,ts.Y-y))
                rect(pos.X+radius+half,pos.Y+y,size.X-pos.X-radius-half,math.min(2,ts.Y-y))
            end
        else
            rect(0,pos.Y,pos.X,ts.Y);rect(pos.X+ts.X,pos.Y,size.X-pos.X-ts.X,ts.Y)
        end
    end
    for i=count+1,#self.dimParts do self.dimParts[i].Visible=false end
    self.root:SetAttribute("Spotlight",enabled and target~=nil)
end

function Tutorial:clearArrows()
    if self.arrows then self.arrows:Destroy(); self.arrows = nil end
end

function Tutorial:finish(remember)
    local id = self.active
    self.active, self.paused, self.character = nil, nil, nil
    self:cardVisibility(false, nil, self.lastMotion ~= false)
    self.skip.Visible, self.outline.Visible, self.demo.Visible = false, false, false
    for _, dim in self.dimParts do dim.Visible = false end
    self.root:SetAttribute("Gesture", nil)
    self.root:SetAttribute("Spotlight", false)
    self.dimKey=nil
    self:clearArrows()
    if self.onMode then self.onMode(self) end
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
    self.previewed=nil
    self.cancelGesture()
    if self.onMode then self.onMode(self) end
end

function Tutorial:advance()
    if not self.active then return end
    if self.index == #steps[self.active] then self:finish(true); return end
    self.index += 1
    self.distance, self.lastPosition, self.jumpUntil = 0, nil, nil
    self.gestureReleased = nil
    self.previewed=nil
    self:clearArrows()
    if self.onMode then self.onMode(self) end
end

function Tutorial:targetKey()
    return self.active and steps[self.active][self.index].target
end

function Tutorial:preview()
    self.previewed=true
    self.copy.Text="You found it! This is a safe preview. Choose Next to continue."
end

function Tutorial:gestureMode()
    if not self.active or self.paused or self.active == 4 then return nil end
    if self.active==2 and self.index>=3 then return "horizontal" end
    return ({ "horizontal", "vertical", "rim" })[self.active]
end

function Tutorial:gesture(kind, angle, directed)
    if not self.active or self.paused then return end
    local step = steps[self.active][self.index]
    if step.kind=="explore" and kind=="horizontal" and angle>=.035 then self:advance();return end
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
    if not room or not room:FindFirstChild("StartPad") or not self.active or self.active == 4 then return end
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "ParallaxTutorialArrows", workspace
    self.arrows = folder
    local function arrow(position, up, forward, route)
        -- Confirm a real authored collision surface beneath every chevron.
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances={room}
        local c=self.context()
        if c.root then params.CollisionGroup=c.root.CollisionGroup end
        local hit=workspace:Raycast(position+up*1.5,-up*3,params)
        if not hit or not hit.Instance.CanCollide then return end
        local cf = CFrame.lookAt(hit.Position+up*.32, hit.Position+up*.32+forward, up)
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
        if not room:FindFirstChild("NearFragment") then return end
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
        local wall = room:FindFirstChild("RisingWall")
        if not wall then return end
        for _, y in {6,12,18,24,30} do
            arrow(Vector3.new(wall.Position.X,y,wall.Position.Z-wall.Size.Z/2-.17), -Vector3.zAxis, Vector3.yAxis)
        end
    else
        local bottom=room:FindFirstChild("BottomSurface")
        if bottom then
            for x=-8,20,7 do arrow(Vector3.new(bottom.Position.X+x,bottom.Position.Y+bottom.Size.Y/2+.32,bottom.Position.Z),Vector3.yAxis,Vector3.xAxis) end
        end
        local wall = room:FindFirstChild("RightSurface")
        if not wall then return end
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
        self.cardKey = nil
    end
    self.skip.Visible = true
    -- Outside modals so dismissal remains available, even while the tour is paused.
    local compact = self.safeRoot.AbsoluteSize.Y < 300
    local topSkip = compact and self.targets.hint and self.targets.hint:FindFirstAncestor("ShortcutOverflow") ~= nil
    self.actions.ScreenInsets = topSkip and Enum.ScreenInsets.TopbarSafeInsets or Enum.ScreenInsets.CoreUISafeInsets
    self.skip.Size, self.skip.TextSize = UDim2.fromOffset(topSkip and 88 or 140,44), topSkip and 11 or 12
    self.skip.AnchorPoint = Vector2.new(1,topSkip and .5 or 0)
    if topSkip then
        self.skip.Position = UDim2.new(1,-6,1,-22)
    else
        local right = self.actions.AbsoluteSize.X - (c.width > 850 and 230 or 12)
        local sphere = self.targets.sphere
        local top = self.actions.AbsolutePosition.Y + 60
        if sphere and top+44>sphere.AbsolutePosition.Y and top<sphere.AbsolutePosition.Y+sphere.AbsoluteSize.Y then
            right = math.min(right,sphere.AbsolutePosition.X-self.actions.AbsolutePosition.X-8)
        end
        self.skip.Position = UDim2.fromOffset(right,60)
    end
    self.root.Visible = not paused
    if paused then
        if self.arrows then self:clearArrows() end
        return
    end
    if self.character ~= c.character or self.epoch ~= c.epoch then
        self.character, self.epoch, self.index, self.distance, self.lastPosition = c.character, c.epoch, 1, 0, nil
        self.gestureReleased, self.jumpUntil = nil, nil
        self.cardKey = nil
    end
    local step = steps[self.active][self.index]
    local menu = self.active == 4
    self.root:SetAttribute("Stage", self.active)
    self.root:SetAttribute("Step", self.index)
    self.root:SetAttribute("Gesture", self:gestureMode())
    local height = menu and (compact and 100 or 176) or (compact and 100 or 144)
    self.card.Size = UDim2.fromOffset(math.min(344, math.max(180,c.width-168)), height)
    local safeOffset=self.safeRoot.AbsolutePosition-self.root.AbsolutePosition
    self.cardRest = safeOffset + Vector2.new(12,compact and 60 or 48)
    self.lastMotion = c.motion
    self:cardVisibility(true, self.active .. ":" .. self.index, c.motion ~= false)
    if c.motion == false then self.effects:cancel(true); self.cardShift.Value = Vector3.zero end
    self.card.Position = UDim2.fromOffset(self.cardRest.X+self.cardShift.Value.X,self.cardRest.Y+self.cardShift.Value.Y)
    self.card.AnchorPoint = Vector2.zero
    self.title.Text = string.format("TUTORIAL · %d OF %d", self.index, #steps[self.active])
    self.heading.Text = step.title
    self.title.Position = UDim2.fromOffset(16,compact and 8 or 12)
    self.heading.Position, self.heading.Size = UDim2.fromOffset(16, compact and 23 or 31), UDim2.new(1,menu and compact and -104 or -32,0,compact and 22 or 26)
    self.copy.Position = UDim2.fromOffset(16,compact and (menu and 54 or 47) or 63)
    self.copy.Size = UDim2.new(1,-32,0,compact and (menu and 30 or 36) or 50)
    self.copyLimit.MinTextSize = compact and 10 or 11
    self.copyLimit.MaxTextSize = compact and 12 or 14
    self.copy.Text = self.previewed and "You found it! This is a safe preview. Choose Next to continue." or (c.gamepad and step.gamepad or step.text)
    for i, bar in self.progress do
        bar.Visible = i <= #steps[self.active]
        bar.Position = UDim2.fromOffset(16+(i-1)*(compact and 21 or 28),height-12)
        bar.Size = UDim2.fromOffset(compact and 16 or 22,3)
        bar.BackgroundTransparency = i == self.index and .05 or i < self.index and .4 or .82
    end
    self.next.Visible = menu
    self.next.Size = UDim2.fromOffset(compact and 68 or 104,44)
    self.next.Position = compact and UDim2.new(1,-80,0,8) or UDim2.new(1,-116,1,-52)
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
    local pulse = c.motion == false and .3 or (.3 + .16*(1+math.sin(os.clock()*3))/2)
    local lesson=not menu and (step.kind=="horizontal" or step.kind=="vertical" or step.kind=="rim" or step.kind=="explore")
    self:updateSpotlight(target,not menu,menu or lesson)
    self.outline.Visible=self.outline.Visible and (menu or lesson)
    local corner=self.outline:FindFirstChildOfClass("UICorner")
    if corner then corner.CornerRadius=not menu and UDim.new(1,0) or UDim.new(0,10) end
    self.stroke.Color=Message.colors.cyan
    self.stroke.Transparency = pulse
    self.demo.Visible=lesson and (c.motion==false or os.clock()-(self.cardBorn or 0)>.35)
    if lesson and target then
        local t=c.motion==false and .65 or (os.clock()%2)/2
        local point=Vector2.new(.25+.5*t,.5)
        if self.active==2 and step.kind~="explore" then point=Vector2.new(.5,.75-.5*t)
        elseif self.active==3 then local a=-math.pi/2+t*math.pi*2;point=Vector2.new(.5+.4*math.cos(a),.5+.4*math.sin(a)) end
        local pos=target.AbsolutePosition-self.root.AbsolutePosition+point*target.AbsoluteSize
        self.demo.Position=UDim2.fromOffset(pos.X,pos.Y)
    end
    self.cue.Visible = false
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
        local arrowKey=tostring(c.room)..":"..self.index..":"..tostring(c.epoch)..":"..string.format("%.2f,%.2f,%.2f",c.up.X,c.up.Y,c.up.Z)..":"..tostring(c.routeActive)
        if not self.arrows or not self.arrows.Parent or self.arrowKey~=arrowKey or os.clock()>(self.arrowRefresh or 0) then
            self:makeArrows(c.room)
            self.arrowKey=arrowKey
            self.arrowRefresh=os.clock()+2
        end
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
