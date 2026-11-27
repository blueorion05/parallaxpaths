local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Kit = require(script.Parent.ParallaxMenuKit)
local C = Kit.colors
local HUD = {}
HUD.__index = HUD

function HUD.new(root, currency, presentation, remote, barriers)
    local layer = Kit.surface(root, "SyncNotifications", UDim2.fromScale(1, 1))
    layer.BackgroundTransparency, layer.Active, layer.ZIndex = 1, false, 29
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

local function overlaps(a, b, y, height, object, origin)
    if not object.Visible then return false end
    local p, size = object.AbsolutePosition - origin, object.AbsoluteSize
    return a < p.X + size.X and b > p.X and y < p.Y + size.Y and y + height > p.Y
end

function HUD:position(width, height)
    local origin, available = self.layer.AbsolutePosition, self.layer.AbsoluteSize
    if available.X < width + 16 then return nil end
    local chip = self.currency.AbsolutePosition - origin
    local right = math.clamp(chip.X + self.currency.AbsoluteSize.X, width + 8, available.X - 4)
    local y = math.max(6, chip.Y + self.currency.AbsoluteSize.Y + 6)
    return UDim2.fromOffset(right, y)
end

function HUD:hideIncoming()
    local card = self.incoming
    if not card then return end
    self.incoming = nil
    card.object.Interactable = false
    card.motion:play(0.20, 1, card.object.Position + UDim2.fromOffset(22, 0), nil, function()
        card.object:Destroy()
        if self.exiting == card then self.exiting = nil end
    end)
    self.exiting = card
end

function HUD:showIncoming(item, position)
    local card = Kit.surface(self.layer, "DriveRequest", UDim2.fromOffset(268, 112), position, C.base, "CanvasGroup")
    card.AnchorPoint, card.Active = Vector2.new(1, 0), false
    Kit.round(card)
    Kit.avatar(card, item.ownerId, 37, UDim2.fromOffset(9, 9))
    Kit.text(card, "Type", "GUIDE REQUEST", UDim2.new(1, -91, 0, 16), UDim2.fromOffset(54, 6), 10, C.cyan, true)
    Kit.text(card, "Requester", item.ownerName, UDim2.new(1, -91, 0, 21), UDim2.fromOffset(54, 22), 14, C.text, true)
    Kit.art(card, "Drive", 26, UDim2.new(1, -32, 0, 8))
    Kit.text(card, "Explanation", "They’re asking you to guide their character.",
        UDim2.new(1, -18, 0, 20), UDim2.fromOffset(9, 46), 11, C.muted)
    for index, action in { "Decline", "Accept" } do
        Kit.action(card, action, index == 1 and "Decline" or "Start guiding", UDim2.new(0.5, -13, 0, 42),
            UDim2.new((index - 1) / 2, index == 1 and 8 or 5, 0, 65),
            function() self:respond(action, item) end, index == 1 and "surface" or "primary")
    end
    local timeout = Kit.surface(card, "Timeout", UDim2.new(1, 0, 0, 3), UDim2.new(0, 0, 1, -3), C.cyan)
    local motion = Kit.motion(card, function() return self.presentation.reduceMotion end)
    card.GroupTransparency = 1
    if not self.presentation.reduceMotion then card.Position += UDim2.fromOffset(32, 0) end
    self.incoming = { object = card, item = item, motion = motion, timeout = timeout, position = position }
    motion:play(0.28, 0, position)
    self.presentation:cue("Invite")
end

function HUD:session(mode, name, expires)
    local key = mode and (mode .. ":" .. name) or nil
    if key == self.sessionKey then return end
    self.sessionKey, self.sessionExpires = key, expires
    if self.active then self.active:Destroy(); self.active = nil end
    if not mode then return end
    local card = Kit.surface(self.layer, "ActiveSync", UDim2.fromOffset(275, 50), nil, C.base)
    card.AnchorPoint = Vector2.new(1, 0)
    Kit.round(card, 11)
    Kit.art(card, (mode == "Watch" or mode == "Audience") and "Watch" or "Drive", 27, UDim2.fromOffset(7, 10))
    local title = mode == "Driver" and ("Guiding " .. name) or mode == "Owner" and (name .. " is guiding you")
        or mode == "Watch" and ("Watching " .. name) or ("Watched by " .. name)
    Kit.text(card, "Session", title, UDim2.new(1, -126, 0, 27), UDim2.fromOffset(38, 3), 13, C.text, true)
    local time = Kit.text(card, "Time", "", UDim2.new(1, -127, 0, 15), UDim2.fromOffset(38, 28), 11, C.cyan)
    self.stopButton = Kit.action(card, "Stop", mode == "Watch" and "Exit" or "STOP",
        UDim2.fromOffset(75, 44), UDim2.new(1, -79, 0, 3), self.onStop, mode == "Watch" and "primary" or "danger")
    Kit.art(self.stopButton, mode == "Watch" and "Exit" or "Stop", 12, UDim2.fromOffset(5, 16))
    self.active, self.time = card, time
end

function HUD:update(blocked, modal)
    local now = workspace:GetServerTimeNow()
    local item = self:first()
    local incomingPosition = not blocked and not self.active and item and self:position(268, 112)
    if self.incoming and (not incomingPosition or item ~= self.incoming.item) then
        if blocked then
            self.incoming.object:Destroy()
            self.incoming = nil
        else
            self:hideIncoming()
        end
    end
    if blocked and self.exiting then self.exiting.object:Destroy(); self.exiting = nil end
    if incomingPosition then
        if not self.incoming and not self.exiting then self:showIncoming(item, incomingPosition) end
        local card = self.incoming
        if card then
            if card.position ~= incomingPosition then
                card.position = incomingPosition
                card.motion:play(0.12, 0, incomingPosition)
            end
            card.timeout.Size = UDim2.new(math.clamp((item.expiresAt - now) / item.seconds, 0, 1), 0, 0, 3)
        end
    end
    if self.outgoing and self.outgoing.expiresAt <= now then self.outgoing = nil end
    local pendingPos = self.outgoing and not blocked and not self.incoming and not self.exiting and not self.active
        and self:position(248, 47)
    if self.pendingCard and (not pendingPos or self.pendingItem ~= self.outgoing) then
        self.pendingCard:Destroy()
        self.pendingCard = nil
    end
    if pendingPos then
        if not self.pendingCard then
            local card = Kit.surface(self.layer, "PendingDrive", UDim2.fromOffset(248, 47), pendingPos, C.base)
            card.AnchorPoint = Vector2.new(1, 0)
            Kit.round(card)
            Kit.art(card, "PendingRequest", 26, UDim2.fromOffset(6, 10))
            Kit.text(card, "Status", "Waiting for " .. self.outgoing.driverName,
                UDim2.new(1, -112, 1, 0), UDim2.fromOffset(34, 0), 13, C.text, true)
            Kit.action(card, "Cancel", "Cancel", UDim2.fromOffset(68, 44), UDim2.new(1, -72, 0, 2),
                function() self:cancel() end)
            self.pendingCard, self.pendingItem = card, self.outgoing
        end
        self.pendingCard.Position = pendingPos
    end
    if self.active then
        local visible = not GuiService.MenuIsOpen
        self.active.Visible = visible
        if visible then
            self.active.Position = self:position(275, 50) or UDim2.new(1, -8, 0, 8)
            local control = self.sessionExpires and math.max(0, math.ceil(self.sessionExpires - os.clock()))
            local preferred = Input.PreferredInput
            local shortcut = preferred == Enum.PreferredInput.Gamepad and "R3 to exit" or
                (preferred == Enum.PreferredInput.KeyboardAndMouse and "K to exit" or "")
            self.time.Text = if control then (control .. "s" .. (shortcut ~= "" and "  ·  " .. shortcut or ""))
                else shortcut
        end
    end
    -- Keep compact-screen interactions apart without moving Sync away from Gleams.
    local sphere=self.barriers[1]
    if sphere and self.sphereRest then
        local card=self.active or (self.incoming and self.incoming.object) or self.pendingCard
        local target=self.sphereRest
        if card and card.Visible then
            local p=card.AbsolutePosition-self.layer.AbsolutePosition
            local parent=sphere.Parent
            local rest=self.sphereRest
            local sp=parent.AbsolutePosition-self.layer.AbsolutePosition+
                Vector2.new(parent.AbsoluteSize.X*rest.X.Scale+rest.X.Offset,parent.AbsoluteSize.Y*rest.Y.Scale+rest.Y.Offset)
                -sphere.AnchorPoint*sphere.AbsoluteSize
            if sp.X+sphere.AbsoluteSize.X>p.X-8 and sp.X<p.X+card.AbsoluteSize.X
                and sp.Y+sphere.AbsoluteSize.Y>p.Y-8 and sp.Y<p.Y+card.AbsoluteSize.Y+8 then
                local right=p.X-10
                target=UDim2.new(0,right, self.sphereRest.Y.Scale,self.sphereRest.Y.Offset)
            end
        end
        sphere.Position=target
    end

end

return HUD
