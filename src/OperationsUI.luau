local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local Interface = require(script.Parent.ParallaxInterface)
local categories = { "Featured", "Passes", "VIP", "Hints & Skips", "Cosmetics", "Social" }
local shopGroups = { Speed = "Passes", Jump = "Passes", Dual = "Passes", VIP = "VIP",
    Hints = "Hints & Skips", Skip = "Hints & Skips", Pranks = "Social" }

local Panel = {}
Panel.__index = Panel

function Panel.new(gui, remote, theme)
    local self = setmetatable({ remote = remote, theme = theme, state = {}, page = "Rewards",
        category = "Featured", prices = {} }, Panel)
    local frame, button, label, palette = theme.frame, theme.button, theme.label, theme.palette
    self.overlay = frame(gui, "OperationsPanel", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), palette.navy, 1)
    self.overlay.Visible, self.overlay.Active, self.overlay.ZIndex = false, true, 23
    local card = frame(self.overlay, "Card", UDim2.new(1, -22, 1, -20), UDim2.fromScale(0.5, 0.5))
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    theme.rounded(card, 14, palette.mint)
    local limit = Instance.new("UISizeConstraint")
    limit.MaxSize, limit.Parent = Vector2.new(440, 535), card
    self.limit = limit
    self.title = label(card, "Title", "Rewards", UDim2.new(1, -100, 0, 38), UDim2.fromOffset(15, 6), 21, palette.white, true)
    local close = button(card, "Close", "Close", UDim2.fromOffset(66, 44), UDim2.new(1, -78, 0, 5))
    self.closeButton = close
    local list = Instance.new("ScrollingFrame")
    list.Name, list.BackgroundTransparency, list.BorderSizePixel = "Content", 1, 0
    list.Size, list.Position = UDim2.new(1, -24, 1, -65), UDim2.fromOffset(12, 53)
    list.ScrollBarThickness = 4
    list.CanvasSize, list.AutomaticCanvasSize = UDim2.fromOffset(0, 0), Enum.AutomaticSize.Y
    list.Parent = card
    local layout = Instance.new("UIListLayout")
    layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, 6), Enum.SortOrder.LayoutOrder, list
    self.list = list
    close.Activated:Connect(function() self:close() end)
    remote.OnClientEvent:Connect(function(event, payload, message)
        if event == "State" then
            self.state = payload
            if self.overlay.Visible then self:render(false) end
            if self.onState then self.onState(payload) end
            if message and self.onMessage then self.onMessage(message) end
            if payload.hint and self.onHint then self.onHint(payload.stage, payload.hint) end
        elseif event == "Admin" and self.state.owner then
            self.admin = payload
            if self.overlay.Visible and self.page == "Admin" then self:render(false) end
        elseif self.onEffect and (event == "Confetti" or event == "Event") then
            self.onEffect(event, payload)
        end
    end)
    task.spawn(function()
        while gui.Parent do
            task.wait(15)
            if not gui.Parent then break end
            if self.overlay.Visible and self.page == "Rewards"
                and self.state.resetAt and self.state.resetAt <= os.time() then
                self.remote:FireServer("Open")
            end
        end
    end)
    return self
end

function Panel:show(page)
    if self.onOpening then self.onOpening() end
    self.page, self.overlay.Visible = page, true
    self:render(true)
    if self.onModal then self.onModal() end
end

function Panel:skip(stage)
    if self.state.stage ~= stage or not self.state.canSkip or not self.state.nextStage then return end
    self.skipStage = stage
    self:show("Skip")
end

function Panel:price(item)
    if not item.ready then return "Coming Soon" end
    local cached = self.prices[item.id]
    if cached == nil then
        self.prices[item.id] = false
        task.spawn(function()
            local ok, info = pcall(function()
                return Market:GetProductInfoAsync(item.id, item.pass and Enum.InfoType.GamePass or Enum.InfoType.Product)
            end)
            if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
                self.prices[item.id] = info.PriceInRobux .. " Robux"
            end
            if self.overlay.Parent and self.overlay.Visible and self.page == "Shop" then self:render(false) end
        end)
    end
    return cached or "Roblox checkout"
end

function Panel:close()
    self.overlay.Visible = false
    self.confirm = nil
    if self.onModal then self.onModal() end
end

function Panel:ask(title, message, callback, cancelPage)
    self.confirm = { title = title, message = message, callback = callback, back = cancelPage }
    self:show("Confirm")
end

function Panel:hint(stage, tier)
    local state = self.state
    if state.stage ~= stage or not state.hintCount or tier > state.hintCount then
        self.remote:FireServer("Open")
        return
    end
    if tier <= state.hintTier then
        self.remote:FireServer("Hint", stage, tier)
        return
    end
    if state.tickets < state.hintCost then
        self:show("Rewards")
        if self.onMessage then
            self.onMessage(string.format("This hint costs %d ticket(s). Balance: %d.", state.hintCost, state.tickets))
        end
        return
    end
    self:ask("Unlock hint " .. tier, string.format("Spend %d ticket? Balance: %d. Unlocked hints can be reread for free.",
        state.hintCost, state.tickets),
        function() self.remote:FireServer("Hint", stage, tier) end)
end

local descriptions = {
    Hints = "Unlock optional clues in Levels 9 and later.",
    Skip = "Advance one eligible level. A skip does not count as a solve.",
    Pranks = "Send brief confetti to opted-in players in the Plaza replay.",
    Speed = "Run faster in the Plaza replay after solving it.",
    Jump = "Jump higher in the Plaza replay after solving it.",
    Dual = "Combine Speed and Jump in the Plaza replay after solving it.",
    VIP = "Display the gold VIP Explorer nameplate.",
}

function Panel:render(resetScroll)
    local state, t = self.state, self.theme
    local position = self.list.CanvasPosition
    for _, node in self.list:GetChildren() do
        if node:IsA("GuiObject") then node:Destroy() end
    end
    local order = 0
    local function text(name, value, height, strong)
        order += 1
        local row = t.label(self.list, name, value, UDim2.new(1, -8, 0, height or 36),
            UDim2.fromOffset(0, 0), 13, strong and t.palette.peach or t.palette.muted, strong)
        row.TextWrapped, row.TextTruncate, row.LayoutOrder = true, Enum.TextTruncate.None, order
    end
    local function button(name, caption, callback)
        order += 1
        local row = t.button(self.list, name, caption, UDim2.new(1, -8, 0, 39), UDim2.fromOffset(0, 0))
        row.LayoutOrder, row.Interactable = order, callback ~= nil
        row.TextWrapped = true
        if callback then row.Activated:Connect(callback) else row.TextColor3 = t.palette.muted end
        if callback and name == "Claim" then row.BackgroundColor3 = Color3.fromRGB(117, 83, 44) end
    end
    local function call(action, first, second)
        return function() self.remote:FireServer(action, first, second) end
    end
    local page = self.page
    self.limit.MaxSize = Vector2.new(470, ({ Rewards = 390, Skip = 255, Confirm = 235, Hints = 260 })[page] or 530)
    self.title.Text = ({ Rewards = "Daily Rewards", Skip = "Skip Level" })[page] or page
    if page == "Confirm" and self.confirm then
        local confirm = self.confirm
        self.title.Text = confirm.title
        text("Confirmation", confirm.message, 62)
        button("Confirm", "Confirm", function()
            if confirm.back then self:show(confirm.back) else self:close() end
            self.confirm = nil
            confirm.callback()
        end)
        button("Cancel", "Cancel", function()
            self.confirm = nil
            if confirm.back then self:show(confirm.back) else self:close() end
        end)
    elseif page == "Rewards" then
        local reward = state.reward
        if reward then
            local description = string.format("Day %d of %d · %d tickets + %d Gleams",
                state.claimNumber, state.claimDays, reward.tickets, state.dailyGleams)
            if reward.trial then description ..= " + " .. reward.trial .. " trial" end
            if reward.pranks then description ..= " + 1 confetti" end
            if reward.title then description ..= " + Trailblazer title" end
            text("Daily", description, 39, true)
            order += 1
            local calendar = t.frame(self.list, "Schedule", UDim2.new(1, -8, 0, 52), UDim2.fromOffset(0, 0), t.palette.navyLight, 1)
            calendar.LayoutOrder = order
            for day, entry in state.schedule do
                local cell = t.frame(calendar, "Day" .. day, UDim2.new(1 / #state.schedule, -3, 1, 0),
                    UDim2.new((day - 1) / #state.schedule, 0, 0, 0), t.palette.navyLight)
                t.rounded(cell, 6, day == state.claimNumber and t.palette.peach or nil)
                local dayText = t.label(cell, "Reward", day .. "\n" .. entry.tickets .. " T" ..
                    (entry.trial and " +" or entry.pranks and " +" or ""), UDim2.fromScale(1, 1),
                    UDim2.fromOffset(0, 0), 11, day == state.claimNumber and t.palette.peach or t.palette.white, true)
                dayText.TextXAlignment = Enum.TextXAlignment.Center
            end
            text("ScheduleKey", "T = ticket · + = bonus  |  " .. state.streak ..
                (state.streak == 7 and "+ day streak" or "-day streak"), 24)
            button("Claim", state.claimable and "Claim daily reward" or "Daily reward claimed",
                state.claimable and state.save and call("Claim") or nil)
            text("DailyReset", "Resets " .. os.date("!%b %d, %H:%M UTC", state.resetAt), 31)
            text("Challenge", state.challengeDone and "Daily challenge complete" or
                ("Daily challenge · " .. state.challenge .. " · +1 ticket + " .. state.challengeGleams .. " Gleams"), 45)
        end
        if state.save == false then text("Save", "Saved rewards are unavailable this session.", 38) end
    elseif page == "Skip" then
        if self.skipStage ~= state.stage or not state.canSkip or not state.nextStage then
            text("Unavailable", "This skip offer is no longer available.", 46)
        else
            local stage = state.stage
            text("Destination", "Level " .. stage .. " → Level " .. state.nextStage, 28, true)
            text("Explanation", "Unlock the next level. This puzzle remains unsolved and can be replayed.", 49)
            text("Balance", "Skip credits: " .. state.skips, 28)
            local offer
            for _, item in state.catalogue do if item.key == "Skip" then offer = item break end end
            if state.skips > 0 then
                button("ConfirmSkip", "Confirm · spend 1 credit", function() self:close(); self.remote:FireServer("Skip", stage) end)
            elseif offer and offer.ready then
                button("BuyCredit", "Confirm · buy 1 credit", function()
                    self:close(); self.remote:FireServer("Purchase", "Skip", stage)
                end)
            else
                text("ComingSoon", "Credit purchases · Coming Soon", 28)
            end
        end
    elseif page == "Shop" then
        order += 1
        local tabs = t.frame(self.list, "Categories", UDim2.new(1, -8, 0, 78), UDim2.fromOffset(0, 0), t.palette.navy, 1)
        tabs.LayoutOrder = order
        for index, category in categories do
            local tab = t.button(tabs, category, category, UDim2.new(1 / 3, -4, 0, 36),
                UDim2.new((index - 1) % 3 / 3, 0, 0, math.floor((index - 1) / 3) * 40),
                category == self.category and Color3.fromRGB(29, 93, 103) or nil)
            tab.TextSize = 12
            tab.Activated:Connect(function() self.category = category; self:render(true) end)
        end
        local function productCard(key, name, detail, status, icon, action)
            order += 1
            local card = t.frame(self.list, key, UDim2.new(1, -8, 0, action and 113 or 82),
                UDim2.fromOffset(0, 0), t.palette.navyLight)
            card.LayoutOrder = order
            t.rounded(card, 10, t.palette.mint)
            Interface.icon(card, icon, t.palette.peach, 24, UDim2.fromOffset(11, 11))
            t.label(card, "Name", name, UDim2.new(1, -53, 0, 26), UDim2.fromOffset(45, 5), 15, t.palette.white, true)
            local copy = t.label(card, "Description", detail, UDim2.new(1, -55, 0, 30), UDim2.fromOffset(45, 29), 12, t.palette.muted)
            copy.TextWrapped, copy.TextTruncate = true, Enum.TextTruncate.None
            t.label(card, "Status", status, UDim2.new(1, -55, 0, 20), UDim2.fromOffset(45, 59), 12, t.palette.peach, true)
            if action then
                local buy = t.button(card, "Action", key == "Gleamkeeper" and "Unlock" or "Review purchase",
                    UDim2.fromOffset(139, 28), UDim2.new(1, -149, 1, -33))
                buy.Activated:Connect(action)
            end
        end
        if self.category == "Cosmetics" or self.category == "Featured" then
            productCard("StarterSphere", "Starter Blue Sphere", "Your original perspective sphere.",
                "Included", "StarterSphere", nil)
        end
        if (self.category == "Cosmetics" or self.category == "Featured") and state.gleamTitleCost then
            productCard("Gleamkeeper", "Gleamkeeper", "A gold nameplate for puzzle explorers.",
                state.gleamTitle and "Owned" or (state.gleamTitleCost .. " Gleams · Balance " .. state.gleams), "Gem",
                not state.gleamTitle and state.save and state.gleams >= state.gleamTitleCost and function()
                    self:ask("Unlock Gleamkeeper?", "Spend " .. state.gleamTitleCost .. " Gleams on this title.", call("BuyTitle"), "Shop")
                end or nil)
        end
        for _, item in state.catalogue or {} do
            if item.key == "Skip" and not state.nextStage then continue end
            if self.category ~= shopGroups[item.key] and (self.category ~= "Featured" or item.key ~= "VIP") then continue end
            local trial = state.trial and state.trial[item.key] or 0
            local status = item.owned and "Owned" or self:price(item)
            if not item.owned and trial > os.time() then status = "Trial in Backpack · " .. status end
            local icons = { Hints = "Hint", Skip = "Skip", VIP = "Gem", Pranks = "Gift" }
            productCard(item.key, item.name, descriptions[item.key], status, icons[item.key] or "Coil",
                item.ready and not item.owned and function()
                    if item.key == "Skip" then self:skip(state.stage); return end
                    self:ask("Review " .. item.name, "Open Roblox checkout to review the current price.",
                        function() self:close(); self.remote:FireServer("Purchase", item.key) end, "Shop")
                end or nil)
        end
    elseif page == "Admin" and state.owner then
        button("Refresh", "Refresh server status", call("Admin", "Inspect"))
        button("Stop", "End active event", call("Admin", "Stop"))
        for _, offer in { { "Announce", "Preset announcement" }, { "Lanterns", "Lantern festival" },
            { "Celebrate", "Plaza celebration" }, { "Bonus", "Grant daily Plaza bonus tickets" } } do
            button(offer[1], offer[2], function()
                self:ask("Confirm action", offer[2] .. " in this server.", call("Admin", offer[1]), "Admin")
            end)
        end
        local admin = self.admin
        if admin then
            text("Event", "Event · " .. (admin.event or "None"), 32, true)
            for _, flag in { "Rewards", "Hints", "Skips", "Shop", "Social", "Events" } do
                button("Flag" .. flag, flag .. (admin.flags[flag] and " · On" or " · Off"), function()
                    self:ask("Confirm flag change", "Change " .. flag .. " in this server.", call("Admin", "Flag", flag), "Admin")
                end)
            end
            for _, user in admin.users do
                text("User" .. user.id, string.format("%s · Level %d · %s · %d corrections",
                    user.name, user.stage, user.save and "Save available" or "Save unavailable", user.strikes), 39)
                if user.id ~= Players.LocalPlayer.UserId then
                    button("Pause" .. user.id, user.paused and "Restore social access" or "Pause social access", function()
                        self:ask("Confirm social access", user.name .. " · This action is reversible and lasts for this server.",
                            call("Admin", "PauseSocial", user.id), "Admin")
                    end)
                end
            end
            text("Levels", "Registered levels", 28, true)
            for index, line in admin.levels do text("Level" .. index, line, 28) end
            text("Alerts", "Recent alerts and actions", 28, true)
            for index, line in admin.alerts do text("Alert" .. index, line, 42) end
            for index, line in admin.audit do text("Audit" .. index, line, 32) end
        end
    end
    self.list.CanvasPosition = resetScroll and Vector2.zero or position
end

return Panel
