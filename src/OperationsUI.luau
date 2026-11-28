local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")
local Tween = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Kit = require(script.Parent.ParallaxMenuKit)
local Skins = require(script.Parent.Continuous.Skins)
local C = Kit.colors
local categories = { "Gamepasses", "Gleams", "Cosmetics", "Trials" }
local products = {
    Speed = { "Gamepasses", "SpeedCoil", "Permanent movement boost while equipped." },
    Jump = { "Gamepasses", "JumpCoil", "Permanent jump boost while equipped." },
    Dual = { "Gamepasses", "DualCoil", "Permanent speed and jump boosts while equipped." },
    VIP = { "VIP", "VIP", "Permanent VIP benefits." },
    Hints = { "Skip Level", "Ticket", "Unlock optional clues in Levels 9 and later." },
    Skip = { "Skip Level", "Credit", "Unlock the immediate next eligible level." },
    Pranks = { "Social", "ConfettiCharges", "Send confetti to opted-in players in the Plaza replay." },
}
local pages = {
    Rewards = { "Daily Rewards", "Gift", 590 }, Shop = { "Shop", "Shop", 650 },
    Gleams = { "Get Gleams", "Gem", 590 }, Settings = { "Settings", "Settings", 520 },
    Skip = { "Skip Level", "Skip", 420 }, Sync = { "Sync", "Friends", 570 },
    Aurora = { "Aurora Sphere unlocked", "Completion", 468 }, Confirm = { "Confirm", "Hint", 430 },
    Admin = { "Creator controls", "Settings", 550 },
}
local Panel = {}
Panel.__index = Panel

function Panel.new(gui, remote, presentation)
    local self = setmetatable({ remote = remote, presentation = presentation, state = {}, page = "Rewards",
        category = "Gamepasses", prices = {}, preferences = {
            quality = 2, reduceMotion = false, volume = 60, cameraSpeed = 1, hints = true,
        }, pendingPreferences = {} }, Panel)
    self.modal = Kit.modal(gui, function() return presentation.reduceMotion end, function() self:close() end)
    self.overlay, self.list, self.closeButton = self.modal.overlay, self.modal.list, self.modal.closeButton
    self.list:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if self.resizeGrid then self.resizeGrid() end
    end)
    remote.OnClientEvent:Connect(function(event, payload, message)
        if event == "State" then
            local before = self.state
            self.state = payload
            local updatedSettings = false
            if payload.preferences then
                for key, value in payload.preferences do
                    if payload.preferenceAck == self.preferenceSequence and self.pendingPreferences[key] == value then
                        self.pendingPreferences[key] = nil
                    end
                    if self.pendingPreferences[key] == nil and self.preferences[key] ~= value then updatedSettings = true end
                    local pending = self.pendingPreferences[key]
                    self.preferences[key] = if pending == nil then value else pending
                end
                if self.onPreferences then self.onPreferences(self.preferences) end
            end
            if self.onState then self.onState(payload, before) end
            if self.open and self.page ~= "Sync" and (self.page ~= "Settings"
                or updatedSettings or payload.optIn ~= before.optIn
                or payload.owner ~= before.owner or payload.save ~= before.save) then
                self:render(false)
                if before.gleams and payload.gleams > before.gleams then self:animateBalance(before.gleams, payload.gleams) end
            end
            if message then self:feedback(message) end
            if payload.hint and self.onHint then self.onHint(payload.stage, payload.hint) end
        elseif event == "Claimed" then
            self.presentation:cue("Complete")
            if payload.sphere == Skins.auroraId then
                self.auroraCelebration = true
                if self.open and self.page == "Rewards" then self:show("Aurora") end
            elseif self.open and self.page == "Rewards" and self.today then
                self.today.BackgroundColor3 = C.reward
                Tween:Create(self.today, TweenInfo.new(0.58), { BackgroundColor3 = C.surface }):Play()
            end
        elseif event == "Admin" and self.state.owner then
            self.admin = payload
            if self.open and self.page == "Admin" then self:render(false) end
        elseif self.onEffect and (event == "Confetti" or event == "Event") then
            self.onEffect(event, payload)
        end
    end)
    task.spawn(function()
        while gui.Parent do
            task.wait(0.25)
            if self.open and self.page == "Shop" and self.category == "Trials" then
                for _,timer in self.trialTimers or {} do
                    if timer.label.Parent then
                        local seconds=math.max(0,math.ceil(timer.expires-workspace:GetServerTimeNow()))
                        timer.label.Text=seconds>0 and string.format("Temporary · %d:%02d left",math.floor(seconds/60),seconds%60) or "Trial expired"
                        if seconds==0 and os.clock()>(self.nextTrialPoll or 0) then
                            self.nextTrialPoll=os.clock()+4
                            self.remote:FireServer("Open")
                        end
                    end
                end
            end
            if self.open and self.page == "Rewards" and self.resetLabel then
                local remaining = math.max(0, math.ceil(self.state.resetAt - workspace:GetServerTimeNow()))
                self.resetLabel.Text = string.format("Resets in %02d:%02d:%02d UTC",
                    math.floor(remaining / 3600), math.floor(remaining / 60) % 60, remaining % 60)
                if remaining == 0 and os.clock() > (self.nextResetPoll or 0) then
                    self.nextResetPoll = os.clock() + 4
                    self.remote:FireServer("Open")
                end
            end
        end
    end)
    return self
end

function Panel:feedback(message)
    if self.open then
        self.feedbackText=tostring(message)
        self:render(false)
    elseif self.onMessage then self.onMessage(message) end
end

function Panel:show(page)
    if page == "Rewards" and self.auroraCelebration then page = "Aurora" end
    if self.onOpening then self.onOpening() end
    if self.page~=page then self.feedbackText=nil end
    self.page, self.open = page, true
    self:render(true)
    self.modal:showContent()
    self.modal:open()
    if self.onModal then self.onModal() end
end

function Panel:close(immediate)
    if not self.overlay.Visible or (not immediate and not self.open) then return end
    self.open, self.confirm = false, nil
    if self.page == "Aurora" then self.auroraCelebration = nil end
    self.modal:showContent()
    self.modal:close(immediate, function()
        if self.onModal then self.onModal() end
    end)
end

function Panel:skip(stage)
    if self.state.stage ~= stage or not self.state.nextStage then return end
    self.skipStage = stage
    self:show("Skip")
end

function Panel:ask(title, message, callback, cancelPage)
    self.confirm = { title = title, message = message, callback = callback, back = cancelPage }
    self:show("Confirm")
end

function Panel:hint(stage, tier)
    local s = self.state
    if s.stage ~= stage or not s.hintCount or tier > s.hintCount then
        self.remote:FireServer("Open")
    elseif tier <= s.hintTier then
        self.remote:FireServer("Hint", stage, tier)
    elseif s.tickets < s.hintCost then
        self:show("Rewards")
        if self.onMessage then self.onMessage("Earn a Hint Ticket in Daily Rewards to unlock this clue.") end
    else
        self:ask("Unlock hint " .. tier, "Spend 1 Hint Ticket. You have " .. s.tickets .. ". Reread unlocked clues anytime.",
            self:call("Hint", stage, tier))
    end
end

function Panel:price(item)
    -- Quotes remain readable while checkout is disabled. Only ready permits buying.
    if type(item.id) ~= "number" or item.id <= 0 then return nil, "Unavailable" end
    local key = item.key .. ":" .. item.id
    local quote = self.prices[key]
    if not quote or (quote.expires and quote.expires <= os.clock()) then
        quote = {}
        self.prices[key] = quote
        task.spawn(function()
            local ok, info = pcall(Market.GetProductInfoAsync, Market, item.id,
                item.pass and Enum.InfoType.GamePass or Enum.InfoType.Product)
            if ok and type(info) == "table" and info.IsForSale == true and type(info.PriceInRobux) == "number"
                and info.PriceInRobux > 0 and (item.pass or info.ProductId == item.id) then quote.price = info.PriceInRobux end
            quote.expires = os.clock() + (quote.price and 60 or 12)
            if self.open and (self.page == "Shop" or self.page == "Gleams" or self.page == "Skip") then self:render(false) end
        end)
    end
    return quote.price, quote.price and (quote.price .. " Robux") or (quote.expires and "Unavailable" or "Checking price…")
end

function Panel:row(name, height, color)
    local row = Kit.surface(self.list, name, UDim2.new(1, -7, 0, height), nil, color)
    self.order += 1
    row.LayoutOrder = self.order
    Kit.round(row)
    return row
end

function Panel:copy(name, value, height, strong)
    local row = self:row(name, height or 36)
    row.BackgroundTransparency = 1
    return Kit.text(row, "Text", value, UDim2.new(1, -12, 1, 0), UDim2.fromOffset(6, 0),
        strong and 16 or 14, strong and C.cyan or C.muted, strong)
end

function Panel:button(name, caption, callback, style)
    local row = self:row(name, 44)
    row.BackgroundTransparency = 1
    return Kit.action(row, "Action", caption, UDim2.fromScale(1, 1), nil, callback, style)
end

function Panel:call(action, first, second)
    return function() self.remote:FireServer(action, first, second) end
end

function Panel:balance(icon, name, value)
    local bar = self:row(name, 42, C.inset)
    Kit.art(bar, icon, 32, UDim2.fromOffset(10, 5))
    local balance = Kit.text(bar, "Balance", value, UDim2.new(1, -59, 1, 0), UDim2.fromOffset(52, 0), 14, C.gold, true)
    if name == "Wallet" then self.walletLabel = balance end
end

function Panel:animateBalance(from, to)
    local label = self.walletLabel
    if not label then return end
    label.TextColor3 = C.text
    Tween:Create(label, TweenInfo.new(0.52), { TextColor3 = C.gold }):Play()
    if self.presentation.reduceMotion then return end
    local prefix = label.Text:match("^%d+(.*)$")
    if not prefix then return end
    local counter = Instance.new("NumberValue")
    counter.Value = from
    counter.Changed:Connect(function(value)
        if label.Parent then label.Text = math.round(value) .. prefix end
    end)
    local tween = Tween:Create(counter, TweenInfo.new(0.42), { Value = to })
    tween.Completed:Once(function() counter:Destroy() end)
    tween:Play()
end

local function rewardDetails(reward)
    if reward.sphere then return "Aurora", "Aurora Sphere", "Sphere" end
    if reward.tickets then return "Ticket", reward.tickets .. (reward.tickets == 1 and " Hint Ticket" or " Hint Tickets"), tostring(reward.tickets) end
    return "Gem", reward.gleams .. " Gleams", tostring(reward.gleams)
end

function Panel:showRewards()
    local s = self.state
    if not s.reward then self:copy("Loading", "Loading daily rewards…"); return end
    self:balance("Gem", "Wallet", string.format("%d Gleams  ·  %d Hint Tickets", s.gleams, s.tickets))
    local icon, title = rewardDetails(s.reward)
    local today = self:row("Today", 82)
    self.today = today
    Kit.art(today, icon, 66, UDim2.fromOffset(8, 8))
    Kit.text(today, "Day", "TODAY  ·  DAY " .. s.claimNumber, UDim2.new(1, -98, 0, 25),
        UDim2.fromOffset(84, 8), 12, C.cyan, true)
    Kit.text(today, "Reward", title, UDim2.new(1, -98, 0, 38), UDim2.fromOffset(84, 31), 21, C.gold, true)
    self:button("Claim", s.claimedToday and "Claimed today" or (s.claimable and s.save and "Claim reward" or "Claim unavailable"),
        s.claimable and s.save and self:call("Claim") or nil, s.claimable and s.save and "reward" or "inset")
    if s.vip then
        self:copy("VIPDaily", "VIP: eligible Gleams multiplied by " .. tostring(s.vipMultiplier)
            .. "; +" .. s.vipDailyGleams .. " extra daily Gleams included with this claim.", 45)
    end
    local streak = self:row("Streak", 45, C.inset)
    Kit.text(streak, "Progress", s.claimProgress .. (s.introductory and " / 7 consecutive days" or " / 7 weekly rewards"),
        UDim2.new(0.55, -8, 0, 35), UDim2.fromOffset(10, 0), 12, C.text, true)
    self.resetLabel = Kit.text(streak, "Reset", "", UDim2.new(0.45, -12, 0, 35), UDim2.new(0.55, 2, 0, 0), 11, C.muted)
    self.resetLabel.TextXAlignment = Enum.TextXAlignment.Right
    local fill = Kit.surface(streak, "Track", UDim2.new(1, -20, 0, 3), UDim2.fromOffset(10, 35), C.surface)
    Kit.surface(fill, "Progress", UDim2.fromScale(s.claimProgress / 7, 1), nil, C.gold)
    if s.introductory then
        local hero = self:row("Milestone", 120)
        Kit.wash(hero, Color3.fromRGB(46, 65, 96), Color3.fromRGB(37, 33, 77))
        Kit.art(hero, "Aurora", 116, UDim2.fromOffset(0, 2))
        Kit.text(hero, "Milestone", "DAY 7  ·  STREAK REWARD", UDim2.new(1, -129, 0, 22),
            UDim2.fromOffset(116, 8), 11, C.gold, true)
        Kit.text(hero, "Featured", "Aurora Sphere", UDim2.new(1, -129, 0, 30),
            UDim2.fromOffset(116, 29), 20, C.text, true)
        Kit.text(hero, "Requirement", "Claim on seven consecutive UTC days. A missed day restarts the streak.",
            UDim2.new(1, -129, 0, 53), UDim2.fromOffset(116, 59), 13, C.muted)
    end
    local schedule = self:row("Calendar", 196)
    schedule.BackgroundTransparency=1
    local calendar=Instance.new("UIGridLayout")
    calendar.CellPadding=UDim2.fromOffset(6,6)
    calendar.SortOrder,calendar.Parent=Enum.SortOrder.LayoutOrder,schedule
    local function resizeCalendar()
        local width=math.max(1,self.list.AbsoluteSize.X-7)
        local columns=width>=500 and 7 or 4
        calendar.CellSize=UDim2.fromOffset(math.floor((width-(columns-1)*6)/columns),94)
        calendar.FillDirectionMaxCells=columns
        schedule.Size=UDim2.new(1,-7,0,math.ceil(#s.schedule/columns)*100-6)
    end
    self.resizeGrid=resizeCalendar
    resizeCalendar()
    for day,reward in s.schedule do
        local art,_,quantity=rewardDetails(reward)
        local done,current=day<=s.claimProgress,day==s.claimNumber
        local claimable=current and not done and s.claimable and s.save
        local cell=Kit.surface(schedule,"Day"..day,UDim2.fromScale(1,1),nil,claimable and C.primary or done and C.surface or C.inset)
        cell.LayoutOrder=day
        Kit.round(cell,9)
        cell:SetAttribute("RewardState",done and "Claimed" or claimable and "Claimable" or "Locked")
        Kit.text(cell,"Day","Day "..day,UDim2.new(1,0,0,22),nil,12,current and C.gold or C.muted,true).TextXAlignment=Enum.TextXAlignment.Center
        local view=Kit.art(cell,art,34,UDim2.new(.5,0,0,24));view.AnchorPoint=Vector2.new(.5,0)
        Kit.text(cell,"Quantity",quantity,UDim2.new(1,0,0,16),UDim2.fromOffset(0,60),12,C.text,true).TextXAlignment=Enum.TextXAlignment.Center
        Kit.text(cell,"State",done and "Claimed" or claimable and "Ready" or "Locked",UDim2.new(1,0,0,16),UDim2.fromOffset(0,77),10,claimable and C.cyan or C.muted).TextXAlignment=Enum.TextXAlignment.Center
    end
    self:copy("Challenges", "Daily Challenges", 27, true)
    local challenge = self:row("Challenge", 51, C.inset)
    Kit.art(challenge, "Chest", 36, UDim2.fromOffset(5, 8))
    Kit.text(challenge, "Goal", s.challenge .. "  ·  +" .. s.challengeGleams .. " Gleams"
        .. (s.challengeDone and "  ·  Complete" or ""), UDim2.new(1, -58, 1, 0),
        UDim2.fromOffset(49, 0), 13, s.challengeDone and C.gold or C.text, true)
end
function Panel:grid(entries, maxColumns)
    if #entries == 0 then self:copy("Empty", "No offers are available here."); return end
    local height, gap = 228, 10
    local grid = self:row("Collectibles", height)
    grid.BackgroundTransparency = 1
    local layout = Instance.new("UIGridLayout")
    layout.CellPadding, layout.SortOrder, layout.Parent = UDim2.fromOffset(gap, gap), Enum.SortOrder.LayoutOrder, grid
    local function resize()
        local width = math.max(1, self.list.AbsoluteSize.X - 7)
        local columns = math.min(#entries,math.clamp(math.floor((width + gap) / 184), 1, maxColumns or 3))
        layout.FillDirectionMaxCells = columns
        layout.CellSize = UDim2.fromOffset(math.max(1, math.min(250,math.floor((width - gap * (columns - 1)) / columns))), height)
        grid.Size = UDim2.new(1, -7, 0, math.ceil(#entries / columns) * (height + gap) - gap)
    end
    self.resizeGrid = resize
    resize()
    for index, item in entries do
        local card = Kit.surface(grid, item.key, UDim2.fromScale(1, 1))
        card.LayoutOrder = index
        Kit.round(card)
        local well = Kit.surface(card, "Artwork", UDim2.new(1, -16, 0, 84), UDim2.fromOffset(8, 8), C.inset)
        Kit.round(well, 9)
        local art = Kit.art(well, item.icon, item.size or 76, UDim2.fromScale(0.5, 0.5))
        art.AnchorPoint = Vector2.one / 2
        local name = Kit.text(card, "Name", item.name, UDim2.new(1, -12, 0, 29), UDim2.fromOffset(8, 96), 15, C.text, true)
        name.TextXAlignment = Enum.TextXAlignment.Center
        if item.detail then
            Kit.text(card, "Description", item.detail, UDim2.new(1, -16, 0, 34),
                UDim2.fromOffset(8, 125), 12, C.muted).TextXAlignment = Enum.TextXAlignment.Center
        end
        if item.status ~= item.caption then
            local status=Kit.text(card, "Status", item.status, UDim2.new(1, -16, 0, 20),
                UDim2.fromOffset(8, 161), 12, item.available and C.gold or C.muted, true)
            status.TextXAlignment=Enum.TextXAlignment.Center
            if item.expires then table.insert(self.trialTimers,{label=status,expires=item.expires}) end
        end
        local button = Kit.action(card, "Action", item.caption or item.status, UDim2.new(1, -16, 0, 44),
            UDim2.new(0, 8, 1, -50), item.callback, item.callback and "primary" or "inset")
        button.TextSize = 13
    end
end

function Panel:purchase(item, label)
    if not item.ready then return end
    self:ask("Review " .. item.name, "Current price is " .. label .. ". Review the transaction in Roblox checkout.",
        function()
            self:close()
            self.remote:FireServer("Purchase", item.key)
        end, self.page)
end

function Panel:showShop()
    local s = self.state
    self:balance("Gem", "Wallet", s.save == false and "Balance unavailable" or ((s.gleams or 0) .. " Gleams"))
    local tabs = self:row("Categories", 44)
    tabs.BackgroundTransparency = 1
    for index, category in categories do
        Kit.action(tabs, category, category, UDim2.new(0.25, -4, 0, 44),
            UDim2.new((index - 1) / 4, 2, 0, 0), function()
                if category == self.category then return end
                self.modal:fadeContent(function()
                    if not self.open or self.page ~= "Shop" then return end
                    self.category = category
                    self:render(true)
                end)
            end, category == self.category and "primary" or "inset").TextSize = 12
    end
    if self.category == "Gleams" then self:showGleams(true); return end
    if self.category == "Cosmetics" then self:showCosmetics(); return end
    if self.category == "Trials" then self:showTrials(); return end
    self:copy("Permanent", string.format("Permanent passes. Coils: %sx speed / %sx jump strength; equip one in Backpack. VIP: %sx earned Gleams, +%d daily, chat tag, nameplate and aura.",
        tostring(s.speedMultiplier or 1), tostring(s.jumpMultiplier or 1), tostring(s.vipMultiplier or 2), s.vipDailyGleams or 0), 72)
    if s.vip then self:button("VIPAura", s.vipAura and "Disable VIP aura" or "Enable VIP aura",
        self:call("VIPAura", not s.vipAura), "inset") end
    for _, offer in s.catalogue or {} do
        if offer.equipped then self:button("UnequipCoil", "Unequip coil", self:call("EquipCoil", "None"), "inset"); break end
    end
    if s.canSkip then self:button("SkipLevel", "Skip Level", function() self:skip(s.stage) end, "inset") end
    local entries = {}
    for _, offer in s.catalogue or {} do
        if not offer.pass then continue end
        local product = products[offer.key]
        local price, status = self:price(offer)
        local caption = price and offer.ready and "Buy" or "Unavailable"
        local callback = price and offer.ready and function() self:purchase(offer, price .. " Robux") end or nil
        if offer.owned then
            status, caption, callback = "Owned · permanent", "Owned", nil
            if offer.key ~= "VIP" then
                caption = offer.equipped and "Equipped" or "Equip"
                callback = not offer.equipped and self:call("EquipCoil", offer.key) or nil
            end
        elseif s.trial and (s.trial[offer.key] or 0) > workspace:GetServerTimeNow() then
            status = "Trial active · " .. status
        end
        table.insert(entries, {key=offer.key,name=offer.name,detail=product[3],icon=offer.icon or product[2],
            available=offer.owned or price ~= nil,status=status,caption=caption,callback=callback})
    end
    self:grid(entries)
end

function Panel:buyGleamsItem(offer)
    local detail = offer.kind == "Trial" and " The 15-minute timer continues while offline." or " This unlock is permanent; equip it after purchase."
    self:ask("Unlock " .. offer.name .. "?", "Spend " .. offer.cost .. " Gleams." .. detail,
        self:call("BuyGleamsItem", offer.key), "Shop")
end

function Panel:showTrials()
    local s, entries = self.state, {}
    self:copy("TrialInfo", "Fifteen minutes of real time, including offline time. Equip in Backpack. Matching or superior permanent coils need no trial.", 58)
    local now = workspace:GetServerTimeNow()
    for _, offer in s.gleamCatalogue or {} do
        if offer.kind ~= "Trial" then continue end
        local ownExpiry = (s.trial and s.trial[offer.coil]) or 0
        local superiorExpiry = offer.coil ~= "Dual" and s.trial and s.trial.Dual or 0
        local expiry = math.max(ownExpiry, superiorExpiry)
        local active = expiry > now
        local equippedKey = offer.permanentCoil or (superiorExpiry > now and "Dual" or offer.coil)
        local caption, status, callback = "Unavailable", offer.cost .. " Gleams · 15 min", nil
        if offer.permanent then
            status, caption = "Owned · permanent", "Equip"
            callback = self:call("EquipCoil", equippedKey)
        elseif active then
            local seconds = math.max(0, math.ceil(expiry-now))
            status, caption = string.format("Temporary · %d:%02d left", math.floor(seconds/60), seconds%60), "Equip trial"
            callback = self:call("EquipCoil", equippedKey)
        elseif offer.ready then
            caption = s.gleams >= offer.cost and "Buy trial" or "More Gleams needed"
            callback = s.gleams >= offer.cost and function() self:buyGleamsItem(offer) end or nil
        end
        for _, pass in s.catalogue or {} do
            if pass.key == equippedKey and pass.equipped then caption,callback="Equipped",nil end
        end
        local detail=offer.permanent and "Covered by your permanent coil. No trial needed."
            or (superiorExpiry>now and ownExpiry<=now and "Covered by your active Dual Coil trial.") or offer.detail
        table.insert(entries,{key=offer.key,name=offer.name,icon=offer.icon,detail=detail,expires=active and not offer.permanent and expiry or nil,
            available=callback ~= nil or active or offer.permanent,status=status,caption=caption,callback=callback})
    end
    self:grid(entries)
end

function Panel:showCosmetics()
    local s, entries = self.state, {}
    local types = {{"Sphere","Spheres"},{"Trail","Trails"},{"Title","Titles"},{"Completion","Effects"}}
    local filter = self.cosmeticKind or "Sphere"
    local row = self:row("CosmeticTypes",44)
    row.BackgroundTransparency=1
    for index, kind in types do
        Kit.action(row,kind[1],kind[2],UDim2.new(0.25,-4,0,44),UDim2.new((index-1)/4,2,0,0),function()
            self.cosmeticKind=kind[1];self:render(true)
        end,filter==kind[1] and "primary" or "inset").TextSize=12
    end
    if filter ~= "Sphere" and s.equippedCosmetics and s.equippedCosmetics[filter] ~= "" then
        self:button("UnequipCosmetic","Unequip "..filter,self:call("EquipCosmetic","",filter),"inset")
    end
    if filter == "Sphere" then
        for _, sphere in {
            {key=Skins.defaultId,name="Starter Blue Sphere",icon="StarterSphere",detail="Your original perspective sphere."},
            {key=Skins.auroraId,name="Aurora Sphere",icon="Aurora",detail="Earned with a seven-day streak."},
        } do
            local owned = Skins.owns(s.ownedSpheres,sphere.key)
            local equipped = (s.equippedSphere or Skins.defaultId)==sphere.key
            sphere.available, sphere.status = owned, equipped and "Equipped" or (owned and "Owned · earned" or "Earned reward")
            sphere.caption = equipped and "Equipped" or (owned and "Equip" or "View Daily Rewards")
            sphere.callback = not owned and function() self:show("Rewards") end
                or (not equipped and s.save and self:call("EquipSphere",sphere.key) or nil)
            table.insert(entries,sphere)
        end
    elseif filter == "Title" then
        for _, legacy in {{"title.gleamkeeper","Gleamkeeper",s.gleamTitle},{"title.trailblazer","Trailblazer",s.ownedCosmetics and s.ownedCosmetics["title.trailblazer"]}} do
            if not legacy[3] and legacy[1] == "title.trailblazer" then continue end
            local equipped = s.equippedCosmetics and s.equippedCosmetics.Title==legacy[1]
            local callback
            if legacy[3] and not equipped then callback=self:call("EquipCosmetic",legacy[1],"Title")
            elseif not legacy[3] and s.save and s.gleams >= s.gleamTitleCost then
                callback=function() self:ask("Unlock Gleamkeeper?","Spend "..s.gleamTitleCost.." Gleams.",self:call("BuyTitle"),"Shop") end
            end
            table.insert(entries,{key=legacy[1],name=legacy[2],icon="Title",detail="Existing title; prior ownership retained.",
                available=legacy[3] or callback~=nil,status=legacy[3] and "Owned · permanent" or (s.gleamTitleCost.." Gleams"),
                caption=equipped and "Equipped" or (legacy[3] and "Equip" or (callback and "Buy" or "More Gleams needed")),callback=callback})
        end
    end
    for _, offer in s.gleamCatalogue or {} do
        if offer.kind ~= filter then continue end
        local caption = offer.owned and (offer.equipped and "Equipped" or "Equip")
            or (offer.ready and s.gleams >= offer.cost and "Buy" or "More Gleams needed")
        local callback
        if offer.owned and not offer.equipped and s.save then
            callback = filter=="Sphere" and self:call("EquipSphere",offer.key) or self:call("EquipCosmetic",offer.key,filter)
        elseif not offer.owned and offer.ready and s.gleams >= offer.cost then
            callback=function() self:buyGleamsItem(offer) end
        end
        table.insert(entries,{key=offer.key,name=offer.name,icon=offer.icon,detail=offer.detail,
            available=offer.owned or callback~=nil,status=offer.owned and "Owned · permanent" or (offer.cost.." Gleams"),
            caption=caption,callback=callback})
    end
    self:grid(entries)
end

function Panel:showGleams(inShop)
    local s = self.state
    if not inShop then self:balance("Gem", "Wallet", s.save == false and "Balance unavailable" or ((s.gleams or 0) .. " Gleams")) end
    self:copy("Earn", "Earn Gleams through puzzles and daily rewards. Packs are repeatable purchases; VIP does not multiply them.", 49)
    local entries = {}
    for index, offer in s.gleamPacks or {} do
        local price, status = self:price(offer)
        table.insert(entries, { key = offer.key, name = offer.name, icon = offer.icon or "Gem", size = 62 + index * 3,
            detail = offer.amount and (offer.amount .. " Gleams") or nil,
            available = price ~= nil, status = status, caption = price and offer.ready and "Buy" or "Unavailable",
            callback = price and offer.ready and function() self:purchase(offer, status) end or nil })
    end
    self:grid(entries, 2)
end

function Panel:showSkip()
    local s = self.state
    if s.stage ~= self.skipStage or not s.nextStage then
        self:copy("Unavailable", "This skip offer is no longer available.", 52)
        return
    end
    local route = self:row("Route", 59, C.inset)
    for index, level in { s.stage, s.nextStage } do
        local chip = Kit.surface(route, "Level" .. level, UDim2.new(0.5, -37, 1, -16),
            UDim2.new(index - 1, index == 1 and 8 or -8, 0, 8), index == 1 and C.surface or C.primary)
        if index == 2 then chip.AnchorPoint = Vector2.new(1, 0) end
        Kit.round(chip, 9)
        Kit.text(chip, "Level", "Level " .. level, UDim2.fromScale(1, 1), nil, 17, C.text, true).TextXAlignment =
            Enum.TextXAlignment.Center
    end
    local arrow = Kit.art(route, "Right", 36, UDim2.fromScale(0.5, 0.5))
    arrow.AnchorPoint = Vector2.one / 2
    local credits = s.skips or 0
    self:balance("Credit", "Credits", credits .. (credits == 1 and " Skip Credit available" or " Skip Credits available"))
    self:copy("Explanation", "Unlock the next level; this level stays unsolved. A purchase will attempt this skip once. If eligibility changes, the credit stays saved.", 64)
    local skipOffer
    for _, item in s.catalogue or {} do if item.key == "Skip" then skipOffer = item; break end end
    local price = skipOffer and self:price(skipOffer)
    if s.canSkip and s.skips > 0 then
        self:button("ConfirmSkip", "Spend 1 Skip Credit", function()
            self:close()
            self.remote:FireServer("Skip", s.stage)
        end, "primary")
    elseif s.canSkip and skipOffer and skipOffer.ready and price then
        self:button("BuySkip", "Buy & skip · " .. price .. " Robux", function()
            self:close();self.remote:FireServer("Skip",s.stage)
        end, "primary")
    else
        self:button("Unavailable", s.canSkip and "No Skip Credits available" or "Skip unavailable", nil, "inset")
    end
end

function Panel:preference(key, value)
    if self.preferences[key] == value then return end
    self.preferences[key], self.pendingPreferences[key] = value, value
    if self.onPreferences then self.onPreferences(self.preferences) end
    local sequence = (self.preferenceSequence or 0) + 1
    self.preferenceSequence = sequence
    task.delay(0.35, function()
        for attempt = 1, 4 do
            if sequence ~= self.preferenceSequence or not next(self.pendingPreferences) or self.state.save == false then return end
            self.remote:FireServer("Preferences", table.clone(self.pendingPreferences), sequence)
            task.wait(attempt)
        end
        if sequence == self.preferenceSequence and next(self.pendingPreferences) and self.onMessage then
            self:feedback("Settings changed for this session. The save could not be confirmed.")
        end
    end)
end

function Panel:showSettings()
    local settings, state = self.preferences, self.state
    local function segmented(key, name, items)
        local row = self:row(key, 50)
        Kit.text(row, "Label", name, UDim2.new(0.41, -16, 1, 0), UDim2.fromOffset(12, 0), 14, C.text, true)
        for index, item in items do
            local width = 0.59 / #items
            Kit.action(row, item[2], item[2], UDim2.new(width, -5, 0, 40),
                UDim2.new(0.41 + (index - 1) * width, 1, 0, 5), function()
                    self:preference(key, item[1])
                    self:render(false)
                end, settings[key] == item[1] and "primary" or "inset").TextSize = 12
        end
    end
    local function toggle(key, name, enabled, callback, description)
        local row = self:row(key, 68)
        Kit.text(row, "Label", name, UDim2.new(1, -118, 0, 30), UDim2.fromOffset(12, 2), 14, C.text, true)
        Kit.text(row, "Description", description, UDim2.new(1, -118, 0, 32),
            UDim2.fromOffset(12, 29), 12, C.muted)
        Kit.action(row, "Toggle", enabled and "On" or "Off", UDim2.fromOffset(88, 42), UDim2.new(1, -98, 0.5, -21),
            callback, enabled and "primary" or "inset")
    end
    self:copy("Graphics", "Graphics and performance", 27, true)
    segmented("quality", "Effects quality", { { 1, "Low" }, { 2, "Medium" }, { 3, "High" } })
    self:copy("Audio", "Audio", 27, true)
    local audio = self:row("Sound", 86)
    local level = Kit.text(audio, "Volume", "", UDim2.new(1, -24, 0, 27), UDim2.fromOffset(12, 5), 14, C.text, true)
    local track = Kit.surface(audio, "Track", UDim2.new(1, -142, 0, 6), UDim2.fromOffset(71, 53), C.inset)
    Kit.round(track, 3)
    local fill = Kit.surface(track, "Fill", UDim2.fromScale(0, 1), nil, C.cyan)
    Kit.round(fill, 3)
    local knob = Kit.surface(track, "Knob", UDim2.fromOffset(16, 16), nil, C.text)
    knob.AnchorPoint = Vector2.one / 2
    Kit.round(knob, 8)
    local function refresh()
        level.Text = "Sound effects volume  ·  " .. settings.volume .. "%"
        fill.Size = UDim2.fromScale(settings.volume / 100, 1)
        knob.Position = UDim2.fromScale(settings.volume / 100, 0.5)
    end
    local function setVolume(value)
        self:preference("volume", math.clamp(value, 0, 100))
        refresh()
    end
    Kit.action(audio, "Quieter", "−", UDim2.fromOffset(44, 42), UDim2.fromOffset(8, 35),
        function() setVolume(settings.volume - 20) end, "inset")
    Kit.action(audio, "Louder", "+", UDim2.fromOffset(44, 42), UDim2.new(1, -52, 0, 35),
        function() setVolume(settings.volume + 20) end, "inset")
    local hit = Kit.surface(audio, "Slider", UDim2.new(1, -128, 0, 42), UDim2.fromOffset(64, 35), nil, "TextButton")
    hit.Text, hit.BackgroundTransparency, hit.Selectable = "", 1, false
    local drag
    local function update(x)
        if track.AbsoluteSize.X <= 0 then return end
        setVolume(math.round(math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1) * 5) * 20)
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = input
            update(input.Position.X)
        end
    end)
    local movement = Input.InputChanged:Connect(function(input)
        if drag and self.open and (input == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement)) then update(input.Position.X) end
    end)
    local release = Input.InputEnded:Connect(function(input) if input == drag then drag = nil end end)
    hit.Destroying:Once(function() movement:Disconnect(); release:Disconnect() end)
    refresh()
    self:copy("Gameplay", "Gameplay and accessibility", 27, true)
    toggle("reduceMotion", "Reduce motion", settings.reduceMotion, function()
        self:preference("reduceMotion", not settings.reduceMotion); self:render(false)
    end, "Use simpler camera and UI transitions.")
    toggle("hints", "Tutorial hints", settings.hints, function()
        self:preference("hints", not settings.hints); self:render(false)
    end, "Show tutorial prompts and puzzle hints.")
    segmented("cameraSpeed", "Camera speed", { { 0.7, "Slow" }, { 1, "Standard" }, { 1.5, "Fast" } })
    toggle("plazaEffects", "Plaza effects", state.optIn, state.save and self:call("OptIn", not state.optIn) or nil,
        "Allow social effects in the solved Plaza replay.")
    if state.owner then
        self:button("Creator", "Creator controls", function()
            self:show("Admin")
            self.remote:FireServer("Admin", "Inspect")
        end)
    end
end
local function selectionPath(list, selected)
    if not selected or not selected:IsDescendantOf(list) then return nil end
    local names = {}
    while selected ~= list do
        table.insert(names, 1, selected.Name)
        selected = selected.Parent
    end
    return names
end

function Panel:render(resetScroll)
    local position = self.list.CanvasPosition
    local path = selectionPath(self.list, GuiService.SelectedObject)
    self.order, self.resizeGrid, self.resetLabel, self.today, self.walletLabel = 0, nil, nil, nil, nil
    self.trialTimers={}
    for _, node in self.list:GetChildren() do
        if node:IsA("GuiObject") then node:Destroy() end
    end
    local page, state = self.page, self.state
    local heading = pages[page]
    if not heading then return end
    self.modal:heading(self.confirm and page == "Confirm" and self.confirm.title or heading[1], heading[2], heading[3])
    if self.feedbackText then self:copy("Feedback",self.feedbackText,56,true) end
    if page == "Rewards" then
        self:showRewards()
    elseif page == "Shop" then
        self:showShop()
    elseif page == "Gleams" then
        self:showGleams()
    elseif page == "Settings" then
        self:showSettings()
    elseif page == "Skip" then
        self:showSkip()
    elseif page == "Sync" and self.onSync then
        self.onSync(self)
    elseif page == "Aurora" then
        local hero = self:row("Unlocked", 170, C.inset)
        local preview = Kit.art(hero, "Aurora", 164, UDim2.fromScale(0.5, 0.5))
        preview.AnchorPoint = Vector2.one / 2
        self:copy("UnlockedDescription", "Seven consecutive days! Aurora Sphere is now in your collection.", 48, true)
        self:button("Cosmetics", "View in Cosmetics", function()
            self.auroraCelebration = nil
            self.category = "Cosmetics"
            self:show("Shop")
        end, "reward")
        self:button("Return", "Back to Daily Rewards", function()
            self.auroraCelebration = nil
            self:show("Rewards")
        end)
    elseif page == "Confirm" and self.confirm then
        local confirm = self.confirm
        self:copy("Confirmation", confirm.message, 65)
        self:button("Confirm", "Confirm", function()
            self.confirm = nil
            if confirm.back then self:show(confirm.back) else self:close() end
            confirm.callback()
        end, "primary")
        self:button("Cancel", "Cancel", function()
            self.confirm = nil
            if confirm.back then self:show(confirm.back) else self:close() end
        end)
    elseif page == "Admin" and state.owner then
        local function text(name, value, height, strong) self:copy(name, value, height, strong) end
        local function button(name, value, callback) self:button(name, value, callback) end
        local function call(...) return self:call(...) end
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
    if path and Input.PreferredInput == Enum.PreferredInput.Gamepad then
        local object = self.list
        for _, name in path do object = object and object:FindFirstChild(name) end
        GuiService.SelectedObject = object and object.Selectable and object or self.closeButton
    end
end

return Panel
