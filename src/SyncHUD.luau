local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Kit = require(script.Parent.ParallaxMenuKit)
local C = Kit.colors
local HUD = {}
HUD.__index = HUD

function HUD.new(root, currency, presentation, remote, barriers)
    local layer = Kit.surface(root, "SyncNotifications", UDim2.fromScale(1, 1))
    layer.BackgroundTransparency, layer.Active, layer.ZIndex = 1, false, 29
    layer.ClipsDescendants = true
    local self = setmetatable({ layer = layer, currency = currency, presentation = presentation,
        remote = remote, queue = {}, barriers = barriers }, HUD)
    return self
end

function HUD:discard(ownerId, token)
    for index = #self.queue, 1, -1 do
        local item = self.queue[index]
        if item.ownerId == ownerId and (not token or item.token == token) then
            table.remove(self.queue, index)
        end
    end
end

function HUD:receive(event, payload)
    if self.suppressed then return end
    if event == "Invite" then
        self:discard(payload.ownerId)
        table.insert(self.queue, payload)
    elseif event == "InviteCancelled" then
        self:discard(payload.ownerId, payload.token)
    elseif event == "InviteSent" then
        self.outgoing = payload
    elseif event == "InviteResolved" then
        if self.outgoing and self.outgoing.token == payload.token then self.outgoing = nil end
    end
end

function HUD:first()
    local now = workspace:GetServerTimeNow()
    while self.queue[1] and self.queue[1].expiresAt <= now do table.remove(self.queue, 1) end
    return self.queue[1]
end

function HUD:respond(action, item)
    if item.expiresAt <= workspace:GetServerTimeNow() then return end
    self.remote:FireServer(action, item.ownerId, item.token)
    self:discard(item.ownerId, item.token)
    if self.onChanged then self.onChanged() end
end

function HUD:cancel()
    if not self.outgoing then return end
    self.remote:FireServer("Cancel", self.outgoing.driverId, self.outgoing.token)
end

local height, gutter = 56, 6
function HUD:setSuppressed(value)
    self.suppressed=value;self.queue={};self.outgoing=nil
    for _,key in {"incoming","exiting","pending"}do
        local item=self[key];if item and item.object then item.object:Destroy()end;self[key]=nil
    end
    if self.active then self.active:Destroy();self.active=nil;self.stopButton=nil end
    if self.pendingCard then self.pendingCard:Destroy();self.pendingCard=nil end
    self.pendingItem=nil
    self.sessionKey=nil
end

local function visible(object)
    while object and object:IsA("GuiObject") do
        if not object.Visible then return false end
        object = object.Parent
    end
    return not object or not object:IsA("ScreenGui") or object.Enabled
end

function HUD:position(preferred, minimum)
    local origin, area = self.layer.AbsolutePosition, self.layer.AbsoluteSize
    local chip = self.currency.AbsolutePosition + self.currency.AbsoluteSize - origin
    local anchor, top = math.min(chip.X, area.X - 4), math.max(gutter, chip.Y + gutter)
    local obstacles = {}
    local function reserve(object)
        if not object or not visible(object) or object.AbsoluteSize.X <= 0 or object.AbsoluteSize.Y <= 0 then return end
        local p = object.AbsolutePosition - origin
        table.insert(obstacles, { min = p, max = p + object.AbsoluteSize })
    end
    for _, object in self.barriers do reserve(object) end
    local touchGui = self.layer:FindFirstAncestorOfClass("PlayerGui"):FindFirstChild("TouchGui")
    local controls = touchGui and touchGui:FindFirstChild("TouchControlFrame")
    if controls then
        reserve(controls:FindFirstChild("JumpButton"))
        local stick = controls:FindFirstChild("DynamicThumbstickFrame")
        reserve(stick and stick:FindFirstChild("StartImage"))
        reserve(controls:FindFirstChild("ThumbstickFrame"))
    end
    reserve(self.currency)

    local function widthAt(right, y)
        if y < gutter or y + height > area.Y - gutter then return 0 end
        local left = math.max(gutter, right - preferred)
        for _, rect in obstacles do
            if y < rect.max.Y + 3 and y + height > rect.min.Y - 3 and right > rect.min.X - 3 then
                left = math.max(left, rect.max.X + 3)
            end
        end
        return math.floor(right - left)
    end

    local position, width
    local bestDistance = math.huge
    local function consider(right, y)
        if right > area.X - 4 then return end
        local distance = math.abs(right - anchor) + math.abs(y - top)
        if distance >= bestDistance then return end
        local candidate = widthAt(right, y)
        if candidate >= minimum then
            position, width, bestDistance = UDim2.fromOffset(right, y), candidate, distance
        end
    end
    consider(anchor, top)
    if not position then
        local function considerRow(y)
            consider(anchor, y)
            for _, rect in obstacles do consider(rect.min.X - 3, y) end
        end
        considerRow(top)
        for _, rect in obstacles do
            considerRow(rect.min.Y - height - 3)
            considerRow(rect.max.Y + 3)
        end
        considerRow(area.Y - height - gutter)
    end
    if not position then return nil end
    -- Shorten the slide where its swept bounds would cross a reserved control.
    local right, y = position.X.Offset, position.Y.Offset
    local travel = 0
    for step = 4, 32, 4 do
        if widthAt(right + step, y) < width then break end
        travel = step
    end
    return position, width, travel
end

local function compactCard(layer, id, name, status, actions, userId, icon, incoming)
    local card = Kit.surface(layer, id, UDim2.fromOffset(234, height), nil, C.surface,
        incoming and "CanvasGroup" or "Frame")
    card.AnchorPoint, card.Active = Vector2.new(1, 0), false
    Kit.round(card, 12)
    if userId then Kit.avatar(card, userId, 34, UDim2.fromOffset(8, 10))
    else Kit.art(card, icon, 29, UDim2.fromOffset(10, 13)) end
    local actionsWidth = 0
    for _, action in actions do actionsWidth += (action.width or 44) + 4 end
    local title = Kit.text(card, "DisplayName", name, UDim2.new(1, -54 - actionsWidth, 0, 20),
        UDim2.fromOffset(50, 8), 14, C.text, true)
    local subtitle = Kit.text(card, "Status", status, UDim2.new(1, -54 - actionsWidth, 0, 17),
        UDim2.fromOffset(50, 28), 11, C.cyan)
    title.TextWrapped, subtitle.TextWrapped = false, false
    local focused, hovered
    local function describe()
        local description = Input.PreferredInput == Enum.PreferredInput.Gamepad and focused
            or (Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and hovered)
        subtitle.Text = description or card:GetAttribute("Status")
    end
    card:SetAttribute("Status", status)
    card:GetAttributeChangedSignal("Status"):Connect(describe)
    local right = 5
    for index = #actions, 1, -1 do
        local action = actions[index]
        local width = action.width or 44
        right += width
        local control = Kit.action(card, action.id, action.text or "", UDim2.fromOffset(width, 44),
            UDim2.new(1, -right, 0, 5), action.callback, action.style)
        control:SetAttribute("Tooltip", action.description)
        control:SetAttribute("SelectionDescription", action.description)
        if action.icon then Kit.art(control, action.icon, 25, UDim2.fromOffset(9, 9)) end
        control.MouseEnter:Connect(function() hovered = action.hint or action.description; describe() end)
        control.MouseLeave:Connect(function() hovered = nil; describe() end)
        control.SelectionGained:Connect(function() focused = action.hint or action.description; describe() end)
        control.SelectionLost:Connect(function() focused = nil; describe() end)
        right += 4
    end
    return card
end

function HUD:hideIncoming()
    local card = self.incoming
    if not card then return end
    self.incoming, self.exiting = nil, card
    card.object.Interactable = false
    card.motion:play(0.20, 1, card.position + UDim2.fromOffset(card.travel, 0), nil, function()
        card.object:Destroy()
        if self.exiting == card then self.exiting = nil end
    end)
end

function HUD:showIncoming(item, position, width, travel)
    local card = compactCard(self.layer, "DriveRequest", item.ownerName, "Guide request", {
        { id = "Decline", icon = "Close", description = "Decline request", hint = "Decline", style = "syncDecline",
            callback = function() self:respond("Decline", item) end },
        { id = "Accept", icon = "Check", description = "Accept request", hint = "Accept", style = "syncAccept",
            callback = function() self:respond("Accept", item) end },
    }, item.ownerId, nil, true)
    card.Size, card.Position = UDim2.fromOffset(width, height), position
    local timeout = Kit.surface(card, "Timeout", UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 1, -2), C.cyan)
    local motion = Kit.motion(card, function() return self.presentation.reduceMotion end)
    card.GroupTransparency = 1
    if not self.presentation.reduceMotion then card.Position += UDim2.fromOffset(travel, 0) end
    self.incoming = { object = card, item = item, motion = motion, timeout = timeout, position = position, travel = travel }
    motion:play(0.28, 0, position)
    self.presentation:cue("Invite")
end

local statuses = { DuoPilot="Sphere Pilot", DuoPathfinder="Pathfinder", DuoWaiting="Walk-in role reserved", Driver = "You are guiding", Owner = "Guiding you", Watch = "Watching", Audience = "Watching you" }

function HUD:session(mode, name, expires, userId)
    if self.suppressed then mode=nil end
    local key = mode and (mode .. ":" .. tostring(userId) .. ":" .. name) or nil
    if key == self.sessionKey then return end
    self.sessionKey, self.sessionExpires = key, expires
    if self.active then self.active:Destroy(); self.active, self.stopButton = nil, nil end
    if not mode then return end
    local watch = mode == "Watch" or mode == "Audience"
    self.active = compactCard(self.layer, "ActiveSync", name, statuses[mode], {
        { id = "Stop", text = mode=="DuoWaiting" and "Exit Pod" or (mode=="DuoPilot" or mode=="DuoPathfinder") and "Leave" or mode == "Watch" and "Exit" or "STOP", width = mode=="DuoWaiting" and 84 or 62,
            description = mode=="DuoWaiting" and "Cancel reservation" or mode:sub(1,3)=="Duo" and "Leave Duo" or watch and "End Watch" or "Stop guiding", callback = self.onStop,
            style = mode == "Watch" and "primary" or "danger" },
    }, userId, watch and "Watch" or "Drive")
    self.activeMode = mode
    self.stopButton = self.active:FindFirstChild("Stop")
end

function HUD:update(blocked)
    if self.suppressed then return end
    local now = workspace:GetServerTimeNow()
    local item = self:first()
    local position, width, travel
    if item and not blocked and not self.active then position, width, travel = self:position(234, 204) end
    if self.incoming and (not position or item ~= self.incoming.item) then
        if not position and (blocked or item) then
            self.incoming.object:Destroy()
            self.incoming = nil
        else
            self:hideIncoming()
        end
    end
    if blocked and self.exiting then self.exiting.object:Destroy(); self.exiting = nil end
    if position then
        if not self.incoming and not self.exiting then self:showIncoming(item, position, width, travel) end
        local card = self.incoming
        if card then
            card.travel = travel
            card.object.Size = UDim2.fromOffset(width, height)
            if card.position ~= position then
                card.position = position
                card.motion:play(0.12, 0, position)
                card.object.Position = position
            end
            card.timeout.Size = UDim2.new(math.clamp((item.expiresAt - now) / item.seconds, 0, 1), 0, 0, 2)
        end
    end
    if self.outgoing and self.outgoing.expiresAt <= now then self.outgoing = nil end
    local pendingPos, pendingWidth
    if self.outgoing and not blocked and not self.incoming and not self.exiting and not self.active then
        pendingPos, pendingWidth = self:position(214, 162)
    end
    if self.pendingCard and (not pendingPos or self.pendingItem ~= self.outgoing) then
        self.pendingCard:Destroy()
        self.pendingCard = nil
    end
    if pendingPos then
        if not self.pendingCard then
            self.pendingCard = compactCard(self.layer, "PendingDrive", self.outgoing.driverName, "Request pending", {
                { id = "Cancel", icon = "Close", description = "Cancel request", style = "syncDecline",
                    callback = function() self:cancel() end },
            }, self.outgoing.driverId)
            self.pendingItem = self.outgoing
        end
        self.pendingCard.Size, self.pendingCard.Position = UDim2.fromOffset(pendingWidth, height), pendingPos
    end
    if self.active then
        local activePos, activeWidth = self:position(self.activeMode:sub(1,3)=="Duo" and 300 or 226, 176)
        self.active.Visible = activePos ~= nil and not GuiService.MenuIsOpen
        if self.active.Visible then
            self.active.Size, self.active.Position = UDim2.fromOffset(activeWidth, height), activePos
            local seconds = self.sessionExpires and math.max(0, math.ceil(self.sessionExpires - os.clock()))
            local status = statuses[self.activeMode]
            self.active:SetAttribute("Status", seconds and (status .. " · " .. seconds .. "s") or status)
        end
    end
end

return HUD
