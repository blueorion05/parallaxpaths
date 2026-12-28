local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")
local Tween = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Kit = require(script.Parent.ParallaxMenuKit)
local Skins = require(script.Parent.Continuous.Skins)
local SphereRenderer = require(script.Parent.Continuous.Renderer)
local SphereAssets=require(script.Parent.ParallaxUIAssets)
local AudioCatalogue = require(script.Parent.ParallaxAudioCatalogue)
local C = Kit.colors
local Theme=require(script.Parent.ParallaxTheme)
local categories = { "Gamepasses", "Collection", "Owned cosmetics" }
local products = {
    Speed = { "Gamepasses", "SpeedCoil", "Permanent movement boost while equipped." },
    Jump = { "Gamepasses", "JumpCoil", "Permanent jump boost while equipped." },
    Dual = { "Gamepasses", "DualCoil", "Permanent speed and jump boosts while equipped." },
    VIP = { "VIP", "VIP", "VIP chat tag, nameplate and aura." },
    Hints = { "Hint Tickets", "Ticket", "Unlock optional clues in Levels 4 and later." },
    Skip = { "Skip Level", "Credit", "Unlock the immediate next eligible level." },
    Pranks = { "Social", "ConfettiCharges", "Send confetti to opted-in players in the Plaza replay." },
}
local pages = {
    Hints = { "Level hints", "Hint", 520 },
    Rewards = { "Sphere Collection", "StarterSphere", 650 }, Shop = { "Shop", "Shop", 650 },
    Gleams = { "Performance IQ", "Gem", 650 }, Settings = { "Settings", "Settings", 520 },
    Skip = { "Skip Level", "Skip", 420 }, Sync = { "Sync", "Friends", 570 },
    Aurora = { "Aurora Sphere unlocked", "Completion", 468 }, Confirm = { "Confirm", "Hint", 430 },
    Admin = { "Creator controls", "Settings", 550 },
}
local Panel = {}
Panel.__index = Panel

function Panel.new(gui, remote, presentation)
    local self = setmetatable({ remote = remote, presentation = presentation, state = {}, page = "Rewards",
        category = "Gamepasses", prices = {}, preferences = {
            quality = 2, reduceMotion = false, volume = 75, masterVolume = 100, musicVolume = 40,
            ambienceVolume = 15, audioMuted = false, cameraSpeed = 1, hints = true,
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
            if payload.hint then
                self.readHintStage,self.readHintTier = payload.stage,payload.hint.tier
                if self.open and self.page == "Hints" then self:render(false) end
                if self.onHint then self.onHint(payload.stage, payload.hint) end
            end
        elseif event == "Admin" and self.state.owner then
            self.admin = payload
            if self.open and self.page == "Admin" then self:render(false) end
        elseif self.onEffect and (event == "Confetti" or event == "Event") then
            self.onEffect(event, payload)
        end
    end)
    game:GetService("RunService").RenderStepped:Connect(function(dt)
        if not self.open or not self.previewRenderer then return end
        self.previewElapsed=(self.previewElapsed or 0)+dt
        if self.previewElapsed<1/30 then return end
        self.previewElapsed=0
        local preview=self.previewRenderer
        preview.quality,preview.reduceMotion=self.preferences.quality,self.preferences.reduceMotion
        preview:paint(CFrame.Angles(self.previewPitch or 0,self.previewYaw or 0,0),false,false,false)
    end)
    Input.InputChanged:Connect(function(input)
        local drag=self.previewDrag
        if not drag or not self.open then return end
        if input.UserInputType==Enum.UserInputType.MouseMovement or input==drag.input then
            local point=Vector2.new(input.Position.X,input.Position.Y)
            local delta=point-drag.point;drag.point=point
            self.previewYaw=(self.previewYaw or 0)+delta.X*.012
            self.previewPitch=math.clamp((self.previewPitch or 0)+delta.Y*.012,-1.2,1.2)
        end
    end)
    Input.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or (self.previewDrag and input==self.previewDrag.input)then self.previewDrag=nil end
    end)
    return self
end

function Panel:feedback(message)
    if message == "Purchase credited." or message == "Permanent benefit unlocked." then self.presentation:cue("Purchase") end
    local lower=tostring(message):lower()
    if lower:find("unavailable") or lower:find("cannot") or lower:find("failed") or lower:find("could not") then self.presentation:cue("Error") end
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
    self.previewGeneration=(self.previewGeneration or 0)+1;self.previewTarget=nil
    self.previewDrag=nil
    if self.previewRenderer then self.previewRenderer:destroy();self.previewRenderer=nil end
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

-- Long guidance uses natural text height inside the existing safe-area scroll panel.
function Panel:hintCopy(name, value)
    local row = self:row(name, 0)
    row.BackgroundTransparency, row.AutomaticSize = 1, Enum.AutomaticSize.Y
    local text = Kit.text(row, "Text", value, UDim2.new(1,-12,0,0), UDim2.fromOffset(6,0),16,C.text)
    text.AutomaticSize, text.TextTruncate = Enum.AutomaticSize.Y, Enum.TextTruncate.None
    text.TextYAlignment = Enum.TextYAlignment.Top
    if name=="Policy"then
        Kit.art(row,"Ticket",50,UDim2.fromOffset(4,4))
        text.Position,text.Size=UDim2.fromOffset(64,0),UDim2.new(1,-70,0,0)
    end
end
function Panel:showHints()
    local s = self.state
    if not s.stage or s.stage < 4 then
        self:hintCopy("Tutorial", "Levels 1-3 have free tutorials. Use Replay tutorial in the level.")
        return
    end
    self:hintCopy("Policy", "Level "..s.stage.." | "..(s.tickets or 0).." Hint Tickets. New tiers cost 1 ticket each. Rereading is free. Hints do not deduct Puzzle IQ.")
    if not s.hintCount or s.hintCount == 0 then
        self:hintCopy("Unavailable", "Verified guidance is unavailable for this level. Hint purchases are disabled; your tickets are saved.")
        return
    end
    for tier=1,math.min(s.hintTier,s.hintCount) do
        self:button("Reread"..tier,"Reopen hint "..tier.." - free",function() self:hint(s.stage,tier) end)
        if self.readHintStage == s.stage and self.readHintTier == tier then
            self:hintCopy("HintText"..tier,(s.revealedHints or {})[tier] or "Loading your unlocked guidance...")
        end
    end
    local nextTier = s.hintTier+1
    if nextTier <= s.hintCount then
        self:button("NewHint", "Unlock NEW hint "..nextTier.." of "..s.hintCount.." - 1 ticket",
            function() self:hint(s.stage,nextTier) end,"primary")
    else self:hintCopy("AllRead","All authored hints unlocked. Reopen any tier free anytime.") end
end
function Panel:hint(stage, tier)
    local s = self.state
    if s.stage ~= stage or stage < 4 or not s.hintCount or tier > s.hintCount then
        self:feedback("Verified guidance is unavailable for this level.")
    elseif tier <= s.hintTier then
        self.readHintStage,self.readHintTier = stage,tier
        self:show("Hints")
        self.remote:FireServer("Hint", stage, tier)
    elseif tier ~= s.hintTier+1 then
        self:feedback("Unlock the earlier hint first.")
    elseif s.tickets < s.hintCost then
        local offer
        for _,item in s.catalogue or {} do if item.key=="Hints" then offer=item end end
        if offer and offer.ready then
            local price=self:price(offer)
            if price then
                self:ask("Buy ticket for hint "..tier.." of "..s.hintCount,
                    "Level "..stage..", NEW hint "..tier..". Buy 1 Hint Ticket for "..price.." Robux. After the receipt arrives, confirm spending the ticket here to reveal this tier. Canceling checkout grants nothing.",
                    function() self.remote:FireServer("Purchase","Hints",{stage=stage,tier=tier,price=price}) end,"Hints")
            else self:feedback("Checking Roblox price. Try again shortly.") end
        else self:feedback("Hint checkout is unavailable here. Existing Hint Tickets remain usable.") end
    else
        self:ask("Unlock NEW hint "..tier.." of "..s.hintCount,
            "Level "..stage..": spend 1 Hint Ticket to reveal hint "..tier..". You have "..s.tickets..". Reopening it afterward is free.",
            self:call("Hint", stage, tier),"Hints")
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
            if self.open and (self.page == "Rewards" or self.page == "Shop" or self.page == "Gleams" or self.page == "Skip") then self:render(false) end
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
    local balance = Kit.text(bar, "Score", value, UDim2.new(1, -59, 1, 0), UDim2.fromOffset(52, 0), 24, C.text, true)
    if name == "Score" then self.walletLabel = balance end
end

function Panel:animateBalance(from, to)
    local label = self.walletLabel
    if not label then return end
    label.TextColor3 = C.text
    Tween:Create(label, TweenInfo.new(0.52), { TextColor3 = C.text }):Play()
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

function Panel:grid(entries, maxColumns)
    if #entries == 0 then self:copy("Empty", "No offers are available here."); return end
    local height, gap = 278, 10
    local cards={}
    local grid = self:row("Collectibles", height)
    grid.BackgroundTransparency = 1
    local layout = Instance.new("UIGridLayout")
    layout.CellPadding, layout.SortOrder, layout.Parent = UDim2.fromOffset(gap, gap), Enum.SortOrder.LayoutOrder, grid
    layout.HorizontalAlignment=Enum.HorizontalAlignment.Center
    local function resize()
        local width = math.max(1, self.list.AbsoluteSize.X - 7)
        local compact=self.list.AbsoluteSize.Y<280
        height=compact and 172 or 278
        local columns = math.min(#entries,math.clamp(math.floor((width + gap) / (compact and 280 or 184)), 1, math.min(maxColumns or 3,compact and 2 or 3)))
        layout.FillDirectionMaxCells = columns
        layout.CellSize = UDim2.fromOffset(math.max(1, math.min(compact and 400 or 250,math.floor((width - gap * (columns - 1)) / columns))), height)
        grid.Size = UDim2.new(1, -7, 0, math.ceil(#entries / columns) * (height + gap) - gap)
        for _,card in cards do
            local well,name,detail,status=card.Artwork,card.NameLabel,card:FindFirstChild("Description"),card:FindFirstChild("Status")
            well.Position=UDim2.fromOffset(8,compact and 8 or 34)
            well.Size=compact and UDim2.fromOffset(82,72)or UDim2.new(1,-16,0,94)
            if well:FindFirstChild("Icon")then well.Icon.Size=UDim2.fromOffset(compact and 72 or 86,compact and 72 or 86)end
            name.Position=UDim2.fromOffset(compact and 100 or 6,4)
            name.Size=compact and UDim2.new(1,-108,0,22)or UDim2.new(1,-12,0,26)
            if detail then detail.Position=UDim2.fromOffset(compact and 100 or 8,compact and 28 or 132);detail.Size=UDim2.new(1,compact and -108 or -16,0,50)end
            if status then status.Position=UDim2.fromOffset(compact and 100 or 8,compact and 83 or 184);status.Size=UDim2.new(1,compact and -108 or -16,0,36)end
        end
    end
    self.resizeGrid = resize
    resize()
    for index, item in entries do
        local card = Kit.surface(grid, item.key, UDim2.fromScale(1, 1),nil,item.key=="VIP" and C.reward or C.card)
        card.LayoutOrder = index
        Kit.round(card)
        local name = Kit.text(card, "NameLabel", item.name, UDim2.new(1, -12, 0, 26), UDim2.fromOffset(6, 4), 16, C.text, true)
        name.TextXAlignment=Enum.TextXAlignment.Center
        local well = Kit.surface(card, "Artwork", UDim2.new(1, -16, 0, 94), UDim2.fromOffset(8, 34), item.key=="VIP" and C.cream or C.inset)
        Kit.round(well, 9)
        if item.art and SphereAssets.spheres[item.art] then
            local art=Instance.new("ImageButton")
            art.Name="Icon";art.BackgroundTransparency=1;art.Size=UDim2.fromScale(1,1);art.Image=SphereAssets.spheres[item.art]
            art.AnchorPoint=Vector2.one/2;art.Position=UDim2.fromScale(.5,.5)
            art.ScaleType=Enum.ScaleType.Fit;art.Parent=well
            local fallback=Kit.text(well,"ArtFallback","Preview",UDim2.fromScale(1,1),nil,12,C.muted,true)
            fallback.TextXAlignment=Enum.TextXAlignment.Center
            local function artworkReady()
                fallback.Visible=not art.IsLoaded and game:GetService("ContentProvider"):GetAssetFetchStatus(art.Image)==Enum.AssetFetchStatus.Failure
            end
            art:GetPropertyChangedSignal("IsLoaded"):Connect(artworkReady);artworkReady()
            task.delay(2,function()if art.Parent then artworkReady()end end)
            art.Activated:Connect(function()
                if item.skinId=="sphere.blue.v1" or item.skinId=="sphere.amber.v1" or item.skinId=="sphere.jade.v1" or item.skinId=="sphere.prismatic.v1" then
                    self.previewPitch,self.previewYaw,self.previewDrag=0,0,nil
                end
                self.previewSphere=item.skinId;self:render(true)
            end)
        elseif item.skinId and item.skinId ~= Skins.defaultId and item.skinId ~= Skins.auroraId then
            local preview=SphereRenderer.new(well,item.skinId)
            preview.model:PivotTo(CFrame.Angles(0,0.35,0))
        else
            local art = Kit.art(well, item.skinId == Skins.defaultId and "StarterSphere" or item.skinId==Skins.auroraId and "Aurora" or item.icon, item.size or 86, UDim2.fromScale(0.5, 0.5))
            art.AnchorPoint = Vector2.one / 2
        end
        if item.detail then
            Kit.text(card, "Description", item.detail, UDim2.new(1, -16, 0, 38),
                UDim2.fromOffset(8, 132), 12, C.muted).TextXAlignment = Enum.TextXAlignment.Center
        end
        if item.status ~= item.caption then
            local status=Kit.text(card, "Status", item.status, UDim2.new(1, -16, 0, 20),
                UDim2.fromOffset(8, 168), 12, C.text, true)
            status.TextXAlignment=Enum.TextXAlignment.Center
            if item.expires then table.insert(self.trialTimers,{label=status,expires=item.expires}) end
        end
        local button = Kit.action(card, "Action", item.caption or item.status, UDim2.new(1, -16, 0, 44),
            UDim2.new(0, 8, 1, -50), item.callback, item.callback and "primary" or item.caption=="Equipped" and "syncAccept" or "inset")
        button.TextSize = 13
        table.insert(cards,card)
    end
    resize()
end

function Panel:purchase(item, label)
    if not item.ready then return end
    if item.pass and item.sphere then
        self:close()
        self.remote:FireServer("Purchase", item.key)
        return
    end
    if item.key == "Hints" then self:hint(self.state.stage,(self.state.hintTier or 0)+1); return end
    self:ask("Review " .. item.name, "Current price is " .. label .. ". Review the transaction in Roblox checkout.",
        function()
            self:close()
            self.remote:FireServer("Purchase", item.key)
        end, self.page)
end

function Panel:showShop()
    local s = self.state
    local tabs = self:row("Categories", 44)
    tabs.BackgroundTransparency = 1
    for index, category in categories do
        Kit.action(tabs, category, category, UDim2.new(1/#categories, -4, 0, 44),
            UDim2.new((index - 1) / #categories, 2, 0, 0), function()
                if category=="Collection"then self:show("Rewards");return end
                if category == self.category then return end
                self.modal:fadeContent(function()
                    if not self.open or self.page ~= "Shop" then return end
                    self.category = category
                    self:render(true)
                end)
            end, category == self.category and "primary" or "inset").TextSize = 12
    end
    if self.category == "Collection" then self:showCollection(); return end
    if self.category == "Owned cosmetics" then self:showOwnedCosmetics();return end
    local entries = {}
    for _, offer in s.catalogue or {} do
        if not offer.pass or offer.sphere then continue end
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
    self:copy("Permanent",string.format("Coils: %sx speed / %sx jump. Boosted runs have separate records. VIP adds cosmetic benefits; IQ rules are the same.",tostring(s.speedMultiplier or 1),tostring(s.jumpMultiplier or 1)),48)
    if s.vip then self:button("VIPAura", s.vipAura and "Disable VIP aura" or "Enable VIP aura",
        self:call("VIPAura", not s.vipAura), "inset") end
    for _, offer in s.catalogue or {} do
        if offer.equipped then self:button("UnequipCoil", "Unequip coil", self:call("EquipCoil", "None"), "inset"); break end
    end
    if s.canSkip then self:button("SkipLevel", "Skip Level", function() self:skip(s.stage) end, "inset") end
end

function Panel:showOwnedCosmetics()
    self:copy("Retained","Previously owned trails, titles and effects remain available. IQ are never required to equip them.",52)
    local s,entries=self.state,{}
    for _,kind in {"Title","Trail","Completion"} do
        if s.equippedCosmetics and s.equippedCosmetics[kind]~="" then
            self:button("Remove"..kind,"Unequip "..kind,self:call("EquipCosmetic","",kind),"inset")
        end
    end
    local catalogue=require(script.Parent.ParallaxGleamCatalogue)
    for key in s.ownedCosmetics or {} do
        local item=catalogue.byKey[key]
        if item and item.kind~="Sphere" and item.kind~="Trial" then
            local equipped=s.equippedCosmetics and s.equippedCosmetics[item.kind]==key
            table.insert(entries,{key=key,name=item.name,icon=item.icon or "Title",detail=item.kind,
                status="Owned · permanent",available=true,caption=equipped and "Equipped" or "Equip",
                callback=not equipped and self:call("EquipCosmetic",key,item.kind) or nil})
        end
    end
    if #entries>0 then self:grid(entries) else self:copy("Empty","No legacy cosmetics owned.",36) end
end
function Panel:queueSpherePreview(well,key)
    self.previewTarget={well=well,key=key,generation=self.previewGeneration}
    if self.previewWorker then return end
    self.previewWorker=true
    task.spawn(function()
        while self.previewTarget do
            local target=self.previewTarget;self.previewTarget=nil
            -- Keep construction outside the rendered tree so closing/rebuilding the
            -- menu cannot destroy a model while AssetService is yielding.
            local staging=Instance.new("Frame");staging.Size=UDim2.fromScale(1,1)
            local ok,preview=pcall(SphereRenderer.new,staging,target.key)
            local current=self.open and target.generation==self.previewGeneration and target.well.Parent~=nil
            if ok and current then
                preview.viewport.Parent=target.well;preview.rim.Parent=target.well;preview.parent=target.well
                preview.quality,preview.reduceMotion=self.preferences.quality,self.preferences.reduceMotion
                self.previewRenderer=preview
                preview:paint(CFrame.Angles(self.previewPitch or 0,self.previewYaw or 0,0),false,false,false)
                local loading=target.well:FindFirstChild("LoadingPreview");if loading then loading:Destroy()end
            elseif ok then preview:destroy()
            elseif current then
                local loading=target.well:FindFirstChild("LoadingPreview");if loading then loading.Text="Preview unavailable"end
                warn("Sphere preview failed: "..tostring(preview))
            end
            staging:Destroy()
        end
        self.previewWorker=false
    end)
end
function Panel:showCollection()
    local s=self.state
    local filters={"All","Earnable","VIP","Premium","Owned"}
    local tabs=self:row("CollectionFilters",44);tabs.BackgroundTransparency=1
    for index,filter in filters do
        Kit.action(tabs,filter,filter,UDim2.new(1/5,-4,0,44),UDim2.new((index-1)/5,2,0,0),function()
            self.collectionFilter=filter;self.previewSphere=nil;self:render(true)
        end,(self.collectionFilter or "All")==filter and "primary"or "inset").TextSize=12
    end
    local selected
    for _,item in s.collection or {} do if item.key==self.previewSphere then selected=item;break end end
    if selected then
        local row=self:row("LivePreview",168)
        local well=Instance.new("TextButton");well.Name="RotatePreview";well.Text="";well.AutoButtonColor=false
        well.BackgroundTransparency=1;well.Size=UDim2.new(.47,0,1,0);well.Parent=row
        Kit.text(well,"LoadingPreview","Loading preview…",UDim2.fromScale(1,1),nil,13,C.muted)
        self:queueSpherePreview(well,selected.key)
        well.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                self.previewDrag={input=input,point=Vector2.new(input.Position.X,input.Position.Y)}
            end
        end)
        well.Activated:Connect(function(input)
            if input and input.UserInputType==Enum.UserInputType.Gamepad1 then self.previewYaw=(self.previewYaw or 0)+.6 end
        end)
        Kit.text(row,"PreviewName",selected.name,UDim2.new(.53,-12,0,30),UDim2.new(.47,0,0,8),18,C.text,true)
        Kit.text(row,"PreviewDescription",selected.detail or "Retained legacy sphere",UDim2.new(.53,-12,0,50),UDim2.new(.47,0,0,34),13,C.text)
        Kit.text(row,"PreviewHelp","Drag to rotate; gamepad A turns the preview.",UDim2.new(.53,-12,0,34),UDim2.new(.47,0,0,86),12,C.muted)
        Kit.action(row,"ClosePreview","Back to collection",UDim2.new(.53,-12,0,40),UDim2.new(.47,0,0,122),function()
            self.previewSphere=nil;self:render(true)
        end,"inset").TextSize=12
    end
    local entries={}
    for _,item in s.collection or {} do
        if item.legacy and not item.owned then continue end
        local filter=self.collectionFilter or "All"
        if filter=="Owned"and not item.owned then continue end
        if filter~="All"and filter~="Owned"and filter~=item.category then continue end
        local callback=item.owned and not item.equipped and (s.save or s.studioSpheres) and self:call("EquipSphere",item.key) or nil
        local caption=item.equipped and "Equipped"or item.owned and "Equip"or item.kind=="Premium"and "Unavailable"or item.kind=="VIP"and "VIP exclusive"or "Locked"
        local requirement=item.requirement
        if item.kind=="Premium" and item.owned then requirement="Permanent cosmetic" end
        if item.kind=="Premium" and not item.owned then
            for _,offer in s.catalogue or {} do
                if offer.sphere==item.key then
                    local price,status=self:price(offer)
                    requirement="Locked · Permanent cosmetic · "..status
                    if price and offer.ready then callback=function() self:purchase(offer,price.." Robux") end;caption="Buy · "..price.." Robux" end
                end
            end
        end
        table.insert(entries,{key=item.key,name=item.name,skinId=item.key,
            art=item.art,detail=item.detail or "Retained legacy sphere",status=(item.owned and "Owned · "or "")..requirement,
            available=item.owned,caption=caption,callback=callback})
    end
    self:grid(entries,2)
end
function Panel:showPerformanceSummary()
    local s=self.state
    local summary=s.performance or {}
    local function paragraph(name,value,height,strong)
        local row=self:row(name,0)
        row.BackgroundTransparency,row.AutomaticSize=1,Enum.AutomaticSize.Y
        local text=Kit.text(row,"Text",value,UDim2.new(1,-12,0,0),UDim2.fromOffset(6,0),strong and 16 or 14,C.text,strong)
        text.AutomaticSize,text.TextYAlignment,text.TextTruncate=Enum.AutomaticSize.Y,Enum.TextYAlignment.Top,Enum.TextTruncate.None
    end
    local achievements=s.duoAchievements or {}
    paragraph("DuoAchievements","Twin Paths · "..(achievements.perfect and "Perfect Synchrony earned"or "Perfect Synchrony: finish with zero team deaths"),36)
    if achievements.linked then
        self:button("LinkedMinds","Linked Minds · "..(s.equippedCosmetics.Title=="title.linkedminds"and "Unequip"or "Equip"),
            self:call("EquipCosmetic",s.equippedCosmetics.Title=="title.linkedminds"and ""or "title.linkedminds","Title"),"inset")
    end
    paragraph("SkillScore",string.format("%d earned IQ · %.1f%% overall mastery%s",s.earnedIQ or s.gleams or 0,(summary.mastery or 0)*100,(s.adminIQ or 0)~=0 and (" · "..tostring(s.gleams).." displayed") or ""),30,true)
    if s.nextSphere then paragraph("NextSphere",string.format("Next: %s · %d / %d IQ · %d available to earn",s.nextSphere.name,s.nextSphere.progress,s.nextSphere.total,summary.remaining or 0),30) end
    paragraph("ReplayProgress",string.format("%d IQ available through replay and new clears. Eligible-clear efficiency: %.1f%% across %d levels.",summary.remaining or 0,(summary.efficiency or 0)*100,summary.eligibleClears or 0),44)
    paragraph("Fairness","Only unassisted runs earn IQ. Coils and Guide use separate times. Hints are allowed. Skips earn no score. Restart without assistance for a competitive run.",48)
end
function Panel:showRewards() self:showCollection() end
function Panel:showGleams()
    self:balance("IQ","Score",(self.state.gleams or 0).." IQ")
    self:showPerformanceSummary()
    self:button("ViewCollection","View sphere collection",function()self:show("Rewards")end,"purple")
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
    local function volumeRow(key, title)
        local audio = self:row(key, 86)
        local level = Kit.text(audio, "Volume", "", UDim2.new(1, -24, 0, 27), UDim2.fromOffset(12, 5), 14, C.text, true)
        local track = Kit.surface(audio, "Track", UDim2.new(1, -142, 0, 6), UDim2.fromOffset(71, 53), C.inset)
        Kit.round(track, 3)
        local fill = Kit.surface(track, "Fill", UDim2.fromScale(0, 1), nil, C.cyan)
        Kit.round(fill, 3)
        local knob = Kit.surface(track, "Knob", UDim2.fromOffset(16, 16), nil, C.text)
        knob.AnchorPoint = Vector2.one / 2
        Kit.round(knob, 8)
        local function refresh()
            level.Text = title .. "  |  " .. settings[key] .. "%"
            fill.Size = UDim2.fromScale(settings[key] / 100, 1)
            knob.Position = UDim2.fromScale(settings[key] / 100, 0.5)
        end
        local function setVolume(value)
            self:preference(key, math.clamp(value, 0, 100))
            refresh()
        end
        Kit.action(audio, "Quieter", "−", UDim2.fromOffset(44, 42), UDim2.fromOffset(8, 35),
            function() setVolume(settings[key] - 5) end, "inset")
        Kit.action(audio, "Louder", "+", UDim2.fromOffset(44, 42), UDim2.new(1, -52, 0, 35),
            function() setVolume(settings[key] + 5) end, "inset")
        local hit = Kit.surface(audio, "Slider", UDim2.new(1, -128, 0, 42), UDim2.fromOffset(64, 35), nil, "TextButton")
        hit.Text, hit.BackgroundTransparency, hit.Selectable = "", 1, false
        local drag
        local function update(x)
            if track.AbsoluteSize.X <= 0 then return end
            setVolume(math.round(math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1) * 20) * 5)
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
    end
    volumeRow("masterVolume", "Master Volume")
    volumeRow("musicVolume", "Music")
    volumeRow("volume", "Sound Effects")
    volumeRow("ambienceVolume", "Ambience")
    toggle("audioMuted", "Mute all audio", settings.audioMuted, function()
        self:preference("audioMuted", not settings.audioMuted); self:render(false)
    end, "Keep your channel levels while muted.")
    self:button("ResetAudio", "Reset audio to defaults", function()
        for key,value in AudioCatalogue.defaults do self:preference(key,value) end
        self:render(false)
    end, "inset")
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
    self.previewGeneration=(self.previewGeneration or 0)+1;self.previewTarget=nil
    self.previewDrag=nil
    if self.previewRenderer then self.previewRenderer:destroy();self.previewRenderer=nil end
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
    if page == "Hints" then
        self:showHints()
    elseif page == "Rewards" then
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
        self:showCollection()
    elseif page == "Confirm" and self.confirm then
        local confirm = self.confirm
        self:hintCopy("Confirmation", confirm.message)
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
            for _, flag in { "Hints", "Skips", "Shop", "Social", "Events" } do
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
