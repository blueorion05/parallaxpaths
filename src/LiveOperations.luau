local Theme=require(game:GetService("ReplicatedStorage").ParallaxTheme)
local Analytics = game:GetService("AnalyticsService")
local Badges = game:GetService("BadgeService")
local DataStore = game:GetService("DataStoreService")
local Http = game:GetService("HttpService")
local Market = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Run = game:GetService("RunService")

local Config = require(script.Parent.ParallaxProductRegistry)
local BadgeRegistry = require(script.Parent.ParallaxBadgeRegistry)
local StudioCommerce = require(script.Parent.ParallaxStudioCommerce)
local Hints = require(script.Parent.ParallaxPuzzleHints)
local Journal = require(script.Parent.ParallaxReceiptJournal)
local Progress = require(script.Parent.ParallaxProgression)
local Rules = require(script.Parent.ParallaxRewardRules)
local Coils = require(script.Parent.ParallaxCoilTools)
local Cosmetics = require(script.Parent.ParallaxCosmeticPresentation)
local GleamCatalogue = require(game:GetService("ReplicatedStorage").ParallaxGleamCatalogue)

local Score = require(script.Parent.ParallaxPerformanceScore)
local AdminState = require(script.Parent.ParallaxAdminState)
local DuoRewards=require(script.Parent.ParallaxDuoRecords)
local configuredPasses = table.clone(Config.passes)
for _,pass in Config.spherePasses or {} do table.insert(configuredPasses,pass) end
local Operations = {}
Operations.__index = Operations

local function validId(id)
    return type(id) == "number" and id > 0 and id < 2 ^ 52 and id % 1 == 0
end

local function copyProgress(progress)
    return { highest = progress.highest, completed = table.clone(progress.completed), skipped = table.clone(progress.skipped), tutorials = table.clone(progress.tutorials or {}) }
end

function Operations.new(context, remote)
    local self = setmetatable({
        context = context, remote = remote, flagged = {}, alerts = {}, audit = {}, cooldown = {},
        products = {}, options = {}, passes = {}, receiptViews = {}, event = nil,
        flags = { Rewards = false, Hints = true, Skips = true, Shop = true, Social = true, Events = true },
    }, Operations)
    self.studioCommerce = StudioCommerce.new(context.fixture)
    if self.studioCommerce then
        self.receipts = self.studioCommerce.store
    elseif not context.fixture then
        self.receipts = DataStore:GetDataStore("ParallaxPaths_ReceiptLedger_v1")
        self.auditStore = DataStore:GetDataStore("ParallaxPaths_AdminAudit_v1")
    end
    for _, group in { Config.products, Config.gleamPacks } do
        for _, product in group do
            if validId(product.id) and validId(product.amount) then
                assert(not self.products[product.id], "Duplicate Parallax developer product ID")
                self.products[product.id] = product
            end
            self.options[product.key] = product
        end
    end
    for _, pass in configuredPasses do
        if validId(pass.id) then
            assert(not self.passIds or not self.passIds[pass.id], "Duplicate Parallax gamepass ID")
            self.passIds = self.passIds or {}
            self.passIds[pass.id] = true
        end
        self.passes[pass.key] = pass
        self.options[pass.key] = pass
    end
    remote.OnServerEvent:Connect(function(player, action, first, second, ...)
        if select("#", ...) ~= 0 then return end
        self:receive(player, action, first, second)
    end)
    Market.ProcessReceipt = function(info)
        return self:receipt(info)
    end
    Market.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
        self:passFinished(player, passId, purchased)
    end)
    Market.PromptProductPurchaseFinished:Connect(function(userId, productId, purchased)
        StudioCommerce.record(self.studioCommerce,"productFinished",{id=productId,purchased=purchased})
        -- Cancellation only. This event never grants or consumes a product.
        if purchased or not validId(self.options.Skip.id) or productId ~= self.options.Skip.id then return end
        local player = Players:GetPlayerByUserId(userId)
        local data = player and context.state(player)
        if data and data.skipIntent and not data.skipIntent.consuming then
            self:cancelSkip(data)
            self:send(player, "Skip cancelled. Any credited purchase stays in your wallet.")
        end
    end)
    return self
end

function Operations:passFinished(player, passId, purchased)
    StudioCommerce.record(self.studioCommerce,"passFinished",{id=passId,purchased=purchased})
    local data = self.context.state(player)
    if not data then return end
    for _, pass in configuredPasses do
        if validId(pass.id) and pass.id == passId then
            StudioCommerce.completePass(self.studioCommerce, player.UserId, passId, purchased)
            -- The production event is not an entitlement: always query Roblox on the server.
            self:checkPass(player, data, pass.key, true)
            if self.context.state(player) ~= data then return end
            self:send(player, purchased and (self:owns(data, pass.key)
                and "Permanent benefit unlocked." or "Ownership verification pending. Please reopen the collection shortly.")
                or "Purchase cancelled. Your owned items are unchanged.")
            return
        end
    end
end

function Operations:metric(player, name, level)
    if Run:IsStudio() or player.Parent ~= Players then return end
    local fields = level and { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = tostring(level) } or nil
    pcall(function() Analytics:LogCustomEvent(player, name, 1, fields) end)
end

function Operations:owner(player)
    if Run:IsStudio() and self.context.fixture and self.context.testOwner == player.UserId then return true end
    for _, userId in Config.ownerUserIds do
        if validId(userId) and player.UserId == userId then return true end
    end
    return false
end

function Operations:refresh(data, record)
    if type(record) ~= "table" then return end
    local wallet = Rules.read(record.rewards)
    if not data.wallet or wallet.revision >= data.wallet.revision then data.wallet = wallet end
    DuoRewards.apply(data.wallet,data.duoRewards)
    for id in data.gleamPending or {} do
        local run=data.gleamPending[id]
        local r=wallet.performance.levels[tostring(run.stage)]
        local best=r and (run.assisted and r.assistedMs or r.bestMs)
        if best and best<=run.milliseconds then data.gleamPending[id]=nil end
    end
    local progress = Progress.read(record)
    data.progress.highest = math.max(data.progress.highest, progress.highest)
    for id in progress.tutorials do data.progress.tutorials[id] = true end
    for id in progress.completed do data.progress.completed[id] = true end
    for id in progress.skipped do data.progress.skipped[id] = true end
    for id in data.progress.completed do data.progress.skipped[id] = nil end
end

function Operations:change(player, data, transform)
    if not data.canSave then return false, "Saved features are unavailable this session." end
    local snapshot = copyProgress(data.progress)
    local pending = table.clone(data.gleamPending or {})
    local accepted, message, latest, payload
    local now = os.time()
    self.context.saveDelta(1)
    local ok, issue = pcall(function()
        self.context.store:UpdateAsync("user_" .. player.UserId, function(old)
            local record = Progress.merge(old, snapshot, self.context.levels)
            local wallet = Rules.read(record.rewards)
            DuoRewards.apply(wallet,data.duoRewards)
            local expired = wallet.pendingPrank and wallet.pendingPrank.expires <= now
            if expired then
                wallet.pranks += 1
                wallet.pendingPrank = nil
            end
            local awarded = Rules.applyClears(wallet, pending)
            accepted, message, payload = transform(record, wallet, now, awarded)
            latest = old
            if not accepted and not expired and awarded == 0 then return nil end
            wallet.revision += 1
            record.rewards = wallet
            latest = record
            return record
        end)
    end)
    self.context.saveDelta(-1)
    if not ok then
        self:alert("Profile write", data.stage, tostring(issue))
        return false, "Save service unavailable. Try again shortly.", nil, true
    end
    self:refresh(data, latest)
    return accepted == true, message, payload
end

function Operations:receipt(info)
    if (Run:IsStudio() and (not self.studioCommerce or self.context.fixture ~= true))
        or type(info) ~= "table" then return Enum.ProductPurchaseDecision.NotProcessedYet end
    if self.studioCommerce then
        StudioCommerce.record(self.studioCommerce,"receipt",info)
        if type(info.PurchaseId) == "string" then self.studioCommerce.receipts[info.PurchaseId] = table.clone(info) end
    end
    local product = self.products[info.ProductId]
    if not product then return Enum.ProductPurchaseDecision.NotProcessedYet end
    self.context.saveDelta(1)
    local ok, granted, record, finalized = pcall(Journal.process, self.context.store, self.receipts, Rules, info, product)
    self.context.saveDelta(-1)
    if not ok or not granted then
        self:alert("Purchase pending", 0, ok and product.key or "DataStore unavailable")
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end
    local player = Players:GetPlayerByUserId(info.PlayerId)
    local data = player and self.context.state(player)
    if data and record then
        self:refresh(data, record)
        self:send(player, "Purchase credited.")
        if product.key == "Skip" then self:skipCredited(player, data) end
        if finalized then self:metric(player, "PurchaseCredited") end
    elseif player and record then
        self.receiptViews[player] = record
        task.delay(30, function()
            if self.receiptViews[player] == record then self.receiptViews[player] = nil end
        end)
    end
    return Enum.ProductPurchaseDecision.PurchaseGranted
end

function Operations:skipValid(player, data, intent)
    return self.context.state(player) == data and data.skipIntent == intent
        and data.stage == intent.stage and (data.commerceAttempt or 0) == intent.attempt
        and self:canSkip(data) and self.context.eligible(player)
end

function Operations:cancelSkip(data)
    if not data.skipIntent or data.skipIntent.consuming then return false end
    data.skipIntent = nil
    return true
end

function Operations:consumeSkip(player, data, intent)
    if intent.consuming or not self:skipValid(player, data, intent) then
        if data.skipIntent == intent then data.skipIntent = nil end
        return false, "Skip no longer eligible. Your credit is saved."
    end
    intent.consuming, data.skipPending = true, true
    local accepted, message, reason = self:change(player, data, function(record, wallet)
        -- Recheck after storage yields, before touching credit or progression.
        if not self:skipValid(player, data, intent) then return false, "Skip no longer eligible. Your credit is saved." end
        if wallet.skips < 1 then return false, "No Skip Credit available.", "Purchase" end
        return Progress.spendSkip(record, wallet, self.context.levels, intent.stage)
    end)
    intent.consuming, data.skipPending = false, false
    if accepted then
        data.skipIntent = nil -- Take ownership before level entry or another receipt can yield.
        if self.context.state(player) == data then
            self:metric(player, "LevelSkipped", intent.stage)
            self.context.enter(player, self.context.successor[intent.stage])
        end
    elseif reason ~= "Purchase" and data.skipIntent == intent then data.skipIntent = nil end
    return accepted, message, reason
end

function Operations:requestSkip(player, data, stage)
    if stage ~= data.stage or not self:canSkip(data) or not self.context.eligible(player) then
        return "Skip is unavailable here. Your credits are saved."
    end
    if data.skipIntent or data.skipPending then return "A skip request is already pending." end
    local intent = {stage=stage,attempt=data.commerceAttempt or 0}
    data.skipIntent = intent
    local accepted, message, reason = self:consumeSkip(player, data, intent)
    if accepted or reason ~= "Purchase" then return message end
    if not self:skipValid(player, data, intent) then data.skipIntent = nil; return "Skip cancelled. Your credit is saved." end
    intent.awaitingReceipt = true
    message = self:prompt(player, data, "Skip", stage)
    if message and data.skipIntent == intent then data.skipIntent = nil end
    return message
end

function Operations:skipCredited(player, data)
    local intent = data.skipIntent
    if not intent or not intent.awaitingReceipt or intent.queued then return end
    intent.queued = true -- Duplicate/concurrent receipts share this single request.
    task.defer(function()
        while data.opsBusy and self:skipValid(player, data, intent) do task.wait(0.05) end
        if not self:skipValid(player, data, intent) then
            if data.skipIntent == intent then data.skipIntent = nil end
            return
        end
        data.opsBusy = true
        local _, message = self:consumeSkip(player, data, intent)
        data.opsBusy = false
        self:send(player, message)
    end)
end

function Operations:canSkip(data)
    local highest = Progress.resolve(data.progress, self.context.levels)
    local current = self.context.byId[data.stage]
    local successor = self.context.byId[self.context.successor[data.stage]]
    return data.stage > 0 and current ~= nil and not current.placeholder
        and successor ~= nil and not successor.placeholder
        and self.flags.Skips and data.canSave and not data.finished and data.stage == highest
        and not data.progress.completed[data.stage] and self.context.successor[data.stage] ~= nil
end

function Operations:owns(data, key)
    local cached = data.entitlements and data.entitlements[key]
    return cached ~= nil and cached.owned == true
end

function Operations:rewardMultiplier(data)
    return 1
end

function Operations:dailyBonus(data)
    return 0
end

function Operations:ownedPasses(data)
    local owned = {}
    for _, key in Coils.keys do owned[key] = self:owns(data, key) end
    return owned
end

function Operations:inSocial(player, data)
    local level = self.context.byId[data.stage]
    return self.flags.Social and not self.flagged[player.UserId] and level ~= nil and level.socialReplay == true
        and data.progress.completed[data.stage] == true and self.context.eligible(player)
end

function Operations:checkPass(player, data, key, force)
    local pass = self.passes[key]
    if not pass or not validId(pass.id) then return false end
    local now = os.time()
    data.entitlements = data.entitlements or {}
    local cached = data.entitlements[key]
    if cached and cached.checking then
        -- A purchase finishing during an older query must get a fresh lookup.
        if force then cached.refreshRequested = true end
        return cached.owned
    end
    if not force and cached and cached.expires > now then return cached.owned end
    cached = cached or { owned = false, expires = 0 }
    data.entitlements[key] = cached
    cached.checking = true
    local ok, ownership = pcall(function()
        if self.studioCommerce then
            return StudioCommerce.owns(self.studioCommerce, player.UserId, pass.id)
        end
        return Market:UserOwnsGamePassAsync(player.UserId, pass.id)
    end)
    if self.context.state(player) ~= data then cached.checking = false; return false end
    if cached.refreshRequested then
        cached.refreshRequested, cached.checking = nil, false
        return self:checkPass(player, data, key, true)
    end
    -- An outage is not proof of revocation. Keep the last verified entitlement.
    if ok and type(ownership) == "boolean" then
        cached.owned = ownership
        cached.verified = true
    else ok = false end
    cached.expires, cached.checking, cached.lookupOK = now + (ok and 90 or 15), false, ok
    if self.context.state(player) ~= data then return false end
    if pass.sphere and cached.owned and not data.wallet.ownedSpheres[pass.sphere] then
        self:change(player,data,function(_,wallet)
            if wallet.ownedSpheres[pass.sphere] then return false end
            wallet.ownedSpheres[pass.sphere]=true
            return true
        end)
    end
    if key=="VIP" and cached.owned then
        local needsGrant=false
        for _,item in require(game.ReplicatedStorage.ParallaxSphereCatalogue).items do
            if item.entitlement==key and not data.wallet.ownedSpheres[item.key] then needsGrant=true;break end
        end
        if needsGrant then self:change(player,data,function(_,wallet) return Score.entitlement(wallet,key) end) end
    end
    if key == "VIP" and player.Parent == Players then player:SetAttribute("ParallaxVIP", cached.owned) end
    return cached.owned
end

function Operations:movement(player, data, humanoid)
    local now = os.time()
    data.coilTools = data.coilTools or {}
    data.coilEligibility = data.coilEligibility or {}
    local usable = not data.tutorialMode and not data.isDriver and self.context.canUseCoils(player)
    for _, key in Coils.keys do
        local cached = data.entitlements and data.entitlements[key]
        data.coilEligibility[key] = Rules.hasTrial(data.wallet, key, now)
            or (cached and cached.owned) or false
    end
    local coil = Coils.reconcile(player, data.coilTools, data.coilEligibility, usable)
    local changed = data.equippedCoil ~= coil
    data.equippedCoil = coil
    if data.isDriver then return end
    local enabled = coil and usable
    if enabled then Score.assist(data, "Coil: "..coil) end
    local fast = enabled and (coil == "Speed" or coil == "Dual")
    local high = enabled and (coil == "Jump" or coil == "Dual")
    data.allowedJump = high and Config.benefits.jumpMultiplier or 1
    data.allowedSpeed = 16 * (fast and Config.benefits.speedMultiplier or 1)
    data.allowedRise = 12 * data.allowedJump ^ 2
    if humanoid.WalkSpeed ~= data.allowedSpeed then humanoid.WalkSpeed = data.allowedSpeed end
    local power, height = 50 * data.allowedJump, 7.2 * data.allowedJump ^ 2
    if humanoid.JumpPower ~= power then humanoid.JumpPower = power end
    if humanoid.JumpHeight ~= height then humanoid.JumpHeight = height end
    if changed then self:send(player) end
end

-- This state lives on the session data, never inside wallet/profile records.
function Operations:cosmeticTesting(data)
    local mode=game.ServerStorage:GetAttribute("ParallaxStudioProfile")
    return Run:IsStudio() and (mode=="Manual" or mode=="Ephemeral") and data.studioSpheres==true
end
function Operations:cosmeticEquip(data,key)
    if not self:cosmeticTesting(data) or not require(game.ReplicatedStorage.ParallaxSphereCatalogue).byKey[key] then
        return false,"Studio sphere testing is unavailable."
    end
    data.studioSphere=key
    return true,"Testing sphere equipped."
end
function Operations:visibleSphere(data)
    return self:cosmeticTesting(data) and data.studioSphere or data.wallet.equippedSphere
end

function Operations:public(data)
    local wallet=data.wallet
    DuoRewards.apply(wallet,data.duoRewards)
    local hint=Hints.get(data.stage)
    local revealed = {}
    if hint then
        for tier=1,math.min(wallet.hints[tostring(data.stage)] or 0,#hint.text) do revealed[tier] = hint.text[tier] end
    end
    local collection,nextSphere=Score.collection(wallet,self.context.levels)
    local testing=self:cosmeticTesting(data)
    if testing then for _,item in collection do
        item.owned=true;item.equipped=item.key==self:visibleSphere(data);item.requirement="Studio cosmetic test"
    end end
    return {
        tickets=AdminState.tickets(wallet),skips=wallet.skips,pranks=wallet.pranks,title=wallet.title,
        optIn=wallet.optIn,trial=wallet.trials,stage=data.stage,
        gleams=AdminState.iq(wallet),earnedIQ=wallet.performance.total,adminIQ=wallet.admin.adjustment,performance=Score.summary(wallet,self.context.levels),collection=collection,nextSphere=nextSphere,
        vip=self:owns(data,"VIP"),vipAura=wallet.vipAura,
        speedMultiplier=Config.benefits.speedMultiplier,jumpMultiplier=Config.benefits.jumpMultiplier,
        studioSpheres=testing,ownedSpheres=AdminState.owned(wallet,"Sphere"),equippedSphere=self:visibleSphere(data),preferences=wallet.preferences,
        duoAchievements=data.duoRewards,ownedCosmetics=AdminState.owned(wallet,"Title"),equippedCosmetics=wallet.equippedCosmetics,
        hintCount=hint and #hint.text or 0,hintTier=wallet.hints[tostring(data.stage)] or 0,revealedHints=revealed,
        hintCost=Rules.hintCost,canSkip=self:canSkip(data),save=data.canSave,
        nextStage=self.context.successor[data.stage],claimable=false,
        shop=self.flags.Shop and self:checkoutEnabled(),
    }
end

function Operations:send(player, message, tier, stageId, claimed, preferenceAck)
    local data = self.context.state(player)
    if not data or player.Parent ~= Players then return end
    local view = self:public(data)
    view.owner = false -- Legacy Creator commands retired; AdminControl has independent authorization.
    view.preferenceAck = preferenceAck
    view.canSkip = view.canSkip and self.context.eligible(player)
    view.social = self:inSocial(player, data)
    view.gleamCatalogue = {} -- Retired; old clients cannot offer score spending.
    view.catalogue = {}
    for _, entry in Config.products do
        if entry.legacy and entry.id == 0 then continue end
        if entry.key ~= "Skip" or self:canSkip(data) then
            table.insert(view.catalogue, { key = entry.key, name = entry.label,
                ready = view.shop and view.save and self.products[entry.id] == entry and (entry.key~="Hints" or self:canBuyHints(player,data)),
                id = validId(entry.id) and entry.id or nil, description = entry.description, icon = entry.icon })
        end
    end
    view.gleamPacks = {}
    for _, entry in configuredPasses do
        table.insert(view.catalogue, { key = entry.key, name = entry.label, pass = true,
            ready = view.shop and view.save and validId(entry.id), id = validId(entry.id) and entry.id or nil,
            sphere = entry.sphere, owned = self:owns(data, entry.key), description = entry.description, icon = entry.icon,
            equipped = data.equippedCoil == entry.key, usable = data.coilEligibility and data.coilEligibility[entry.key] })
    end
    if tier and Hints.get(stageId) and data.stage == stageId and (data.wallet.hints[tostring(stageId)] or 0) >= tier then
        local hint = Hints.get(stageId)
        view.hint = { tier = tier, text = hint.text[tier], clues = tier == #hint.text and hint.clues or nil }
    end
    local stats=player:FindFirstChild("leaderstats")
    local stat=stats and stats:FindFirstChild("IQ")
    if stat then stat.Value=AdminState.iq(data.wallet) end
    player:SetAttribute("ParallaxSphereSkin",self:visibleSphere(data))
    player:SetAttribute("ParallaxStudioSpheres",self:cosmeticTesting(data))
    player:SetAttribute("ParallaxMastery",view.performance.mastery)
    player:SetAttribute("ParallaxEfficiency",view.performance.efficiency)
    player:SetAttribute("ParallaxEligibleClears",view.performance.eligibleClears)
    self.remote:FireClient(player, "State", view, message)
    if claimed then self.remote:FireClient(player, "Claimed", claimed) end
end

function Operations:join(player, data, profile)
    data.wallet = Rules.read(profile and profile.rewards)
    player:SetAttribute("ParallaxSyncPaused", self.flagged[player.UserId] or nil)
    if self.receiptViews[player] then
        self:refresh(data, self.receiptViews[player])
        self.receiptViews[player] = nil
    end
    self:send(player)
    if type(profile) == "table" and profile.lastPlayed then self:metric(player, "ReturningPlayer") end
    task.spawn(function()
        for _, pass in configuredPasses do
            if player.Parent ~= Players then return end
            self:checkPass(player, data, pass.key, false)
        end
        local release
        for _, level in self.context.levels do
            if not level.placeholder then release = level end
        end
        if not release then return end -- No automatic release writes with empty content.
        local latest = release.id
        local returning = data.wallet.seenRelease > 0 and data.wallet.seenRelease < latest
        if data.wallet.seenRelease < latest or data.wallet.pendingPrank then
            self:change(player, data, function(_, wallet)
                if wallet.seenRelease >= latest then return false end
                wallet.seenRelease = latest
                return true
            end)
        end
        self:send(player, returning and ("Welcome back! Released levels now reach Level " .. latest .. ".") or nil)
        self:badge(player, data)
        self:recoverPrank(player, data)
    end)
end

function Operations:recoverPrank(player, data)
    local pending = data.wallet.pendingPrank
    if not pending then return end
    task.delay(math.max(1, pending.expires - os.time() + 1), function()
        if self.context.state(player) ~= data then return end
        self:change(player, data, function() return false end)
        self:send(player)
    end)
end

function Operations:badge(player, data)
    if #self.context.levels == 0 then return end
    if Run:IsStudio() or not validId(Config.currentBadgeId) or data.badgeChecked then return end
    if not BadgeRegistry.hasRequiredSolves("SolveTwelve", data.progress) then return end
    data.badgeChecked = true
    local ok, owned = pcall(function() return Badges:UserHasBadgeAsync(player.UserId, Config.currentBadgeId) end)
    if ok and not owned then pcall(function() Badges:AwardBadgeAsync(player.UserId, Config.currentBadgeId) end) end
end

function Operations:clear(player, data, replay, id)
    self:metric(player,replay and "LevelReplayed" or "LevelSolved",id)
    task.spawn(function()
        local function recordClear() return false end -- Pending performance and progress commit together.
        local _,message,_,retry=self:change(player,data,recordClear)
        for attempt=1,2 do
            if not retry then break end
            task.wait(attempt)
            _,message,_,retry=self:change(player,data,recordClear)
        end
        self:send(player,message)
        self:badge(player,data)
    end)
end

function Operations:alert(kind, level, detail)
    table.insert(self.alerts, 1, os.date("!%H:%M") .. "  " .. kind .. " · L" .. level .. " · " .. string.sub(detail, 1, 120))
    if #self.alerts > 25 then table.remove(self.alerts) end
end

function Operations:checkoutEnabled()
    if Run:IsStudio() then return self.studioCommerce ~= nil and self.context.fixture == true end
    return Config.purchasesEnabled
end

function Operations:canBuyHints(player,data)
    local hint=Hints.get(data.stage)
    return data.stage>=4 and hint~=nil and self.context.byId[data.stage]~=nil
        and not data.finished and self.flags.Hints and self.context.eligible(player)
        and (data.wallet.hints[tostring(data.stage)] or 0)<#hint.text and AdminState.tickets(data.wallet)<Rules.hintCost
end
function Operations:prompt(player, data, key, expectedStage)
    if player:GetAttribute("ParallaxDuoBusy") then return "Leave Duo before checkout." end
    local item = self.options[key]
    local function hintIntentValid()
        return type(expectedStage)=="table" and expectedStage.stage==data.stage
            and expectedStage.tier==(data.wallet.hints[tostring(data.stage)] or 0)+1
            and self:canBuyHints(player,data)
    end
    if key=="Hints" and not hintIntentValid() then return "Hint purchase is unavailable here. Existing tickets are saved." end
    if item and item.balance=="gleams" then return "IQ is earned through eligible level performance." end
    if not self.flags.Shop or not self:checkoutEnabled() or not item or not validId(item.id)
        or not data.canSave or (key == "Skip" and (expectedStage ~= data.stage or not self:canSkip(data)
            or not self.context.eligible(player) or data.wallet.skips ~= 0)) then
        return "This item is unavailable."
    end
    local ok, prompted = pcall(function()
        local info = Market:GetProductInfoAsync(item.id, item.balance and Enum.InfoType.Product or Enum.InfoType.GamePass)
        if info.IsForSale ~= true or not validId(info.PriceInRobux) then return false end
        if item.balance then
            if self.products[item.id] ~= item or info.ProductId ~= item.id then return false end
            if key=="Hints" and (not hintIntentValid() or expectedStage.price~=info.PriceInRobux) then return false end
            if key == "Skip" and (not data.skipIntent or not self:skipValid(player,data,data.skipIntent)) then return false end
            if key == "Skip" and data.wallet.skips > 0 then
                -- A receipt may have credited the wallet while pricing yielded.
                -- Fulfil the requested skip instead of opening another checkout.
                self:skipCredited(player,data)
                return true
            end
            Market:PromptProductPurchase(player, item.id)
        else
            local owned = self:checkPass(player, data, key, true)
            local entitlement = data.entitlements and data.entitlements[key]
            if not entitlement or entitlement.checking or not entitlement.lookupOK
                or self.context.state(player) ~= data or player:GetAttribute("ParallaxDuoBusy") then return false end
            if not owned then Market:PromptGamePassPurchase(player, item.id) end
        end
        return true
    end)
    if not ok or not prompted then return "Roblox purchase prompt unavailable." end
end

function Operations:prank(player, data, userId)
    local target = Players:GetPlayerByUserId(userId)
    local other = target and self.context.state(target)
    local now = os.time()
    local function eligible()
        return self.context.state(player) == data and target and target.Parent == Players and player.Parent == Players
            and other and target ~= player and data.stage == other.stage and other.wallet.optIn
            and self:inSocial(player, data) and self:inSocial(target, other)
    end
    if not eligible() or now < (data.nextPrank or 0) or now < (other.nextReceivedPrank or 0) then
        return "Confetti is limited to opted-in players in the Plaza replay."
    end
    local token = Http:GenerateGUID(false)
    data.nextPrank, other.nextReceivedPrank = now + 15, now + 15
    local reserved, message = self:change(player, data, function(_, wallet, stamp)
        if wallet.pranks < 1 or wallet.pendingPrank then return false, "No available confetti charge." end
        wallet.pranks -= 1
        wallet.pendingPrank = { token = token, expires = stamp + 120 }
        return true
    end)
    if not reserved then return message end
    local fired = false
    if eligible() then
        fired = pcall(function() self.remote:FireClient(target, "Confetti") end)
    end
    local settled = self:change(player, data, function(_, wallet)
        if not wallet.pendingPrank or wallet.pendingPrank.token ~= token then return false end
        wallet.pendingPrank = nil
        if not fired then wallet.pranks += 1 end
        return true
    end)
    if not settled then self:recoverPrank(player, data) end
    return fired and "Confetti sent." or "Confetti cancelled. Credit returned or queued for recovery."
end

function Operations:adminView(player)
    local levels, users = {}, {}
    for _, level in self.context.levels do table.insert(levels, level.id .. " · " .. level.name) end
    for _, other in Players:GetPlayers() do
        local data = self.context.state(other)
        if data then
            table.insert(users, { id = other.UserId, name = other.DisplayName, stage = data.stage,
                save = data.canSave, strikes = data.movementStrikes or 0, paused = self.flagged[other.UserId] == true })
        end
    end
    self.remote:FireClient(player, "Admin", { flags = self.flags, audit = self.audit, alerts = self.alerts,
        levels = levels, users = users, event = self.event and self.event.expires > os.time() and self.event.name or nil })
end

function Operations:admin(player, action, argument)
    if not self:owner(player) then return end
    if action == "Inspect" and argument == nil then self:adminView(player); return end
    local isFlag = action == "Flag" and argument ~= "Rewards" and type(argument) == "string" and self.flags[argument] ~= nil
    local isPause = action == "PauseSocial" and type(argument) == "number" and argument % 1 == 0
        and Players:GetPlayerByUserId(argument) ~= nil and player.UserId ~= argument
    local presets = { Lanterns = "Lantern festival", Celebrate = "Plaza celebration", Stop = "End event",
        Bonus = "Daily bonus ticket", Announce = "New puzzles are waiting. Explore your Levels menu!" }
    if not isFlag and not isPause and (not presets[action] or argument ~= nil) then return end
    if action == "Stop" and not self.event then self:adminView(player); return end
    local now = os.time()
    local cooldownKey = action == "Bonus" and "Bonus" or "Admin"
    if action ~= "Stop" and now < (self.cooldown[cooldownKey] or 0) then return end
    if action == "Stop" then self.event = nil end
    self.cooldown[cooldownKey] = now + (action == "Bonus" and 300 or 2)
    local entry = { at = now, owner = player.UserId, action = action, detail = argument,
        reason = isPause and "Owner review of social access" or "Creator operations" }
    if not Run:IsStudio() then
        local saved = pcall(function() self.auditStore:SetAsync(Http:GenerateGUID(false), entry) end)
        if not saved then self:send(player, "Audit unavailable. Changes paused."); return end
    elseif not self.context.fixture then
        return
    end
    table.insert(self.audit, 1, os.date("!%H:%M", now) .. "  " .. action .. (argument and (" · " .. tostring(argument)) or ""))
    if #self.audit > 25 then table.remove(self.audit) end
    if isFlag then
        self.flags[argument] = not self.flags[argument]
        if argument == "Events" and not self.flags.Events then self.event = nil end
    elseif isPause then
        self.flagged[argument] = not self.flagged[argument]
        local target = Players:GetPlayerByUserId(argument)
        if target then target:SetAttribute("ParallaxSyncPaused", self.flagged[argument] or nil) end
    elseif action == "Announce" then
        for _, other in Players:GetPlayers() do self:send(other, presets.Announce) end
    elseif self.flags.Events and (action == "Lanterns" or action == "Celebrate") then
        self.event = { name = action, expires = now + 60 }
    elseif self.flags.Events and action == "Bonus" then
        for _, other in Players:GetPlayers() do
            local data = self.context.state(other)
            if data and self:inSocial(other, data) and data.wallet.optIn then
                task.spawn(function()
                    local ok = self:change(other, data, function(_, wallet, stamp)
                        local day = Rules.day(stamp)
                        if wallet.lastBonus >= day then return false end
                        wallet.lastBonus = day
                        wallet.tickets += 1
                        return true
                    end)
                    self:send(other, ok and "Plaza bonus. +1 Hint Ticket." or nil)
                end)
            end
        end
    end
    self:adminView(player)
end

function Operations:tick(player, data, humanoid)
    self:movement(player, data, humanoid)
    Cosmetics.apply(data, humanoid)
    if data.skipIntent and not self:skipValid(player, data, data.skipIntent) and not data.skipIntent.consuming then data.skipIntent = nil end
    local root = humanoid.RootPart
    local showAura = self:owns(data, "VIP") and data.wallet.vipAura and humanoid.Health > 0
    if data.vipEffect and (data.vipEffect.Parent ~= root or not showAura) then
        data.vipEffect:Destroy()
        data.vipEffect = nil
    end
    if showAura and root and not data.vipEffect then
        local aura = Instance.new("Sparkles") -- Built-in texture; no invented asset ID.
        aura.Name, aura.SparkleColor = "ParallaxVIPAura", Color3.fromRGB(255, 211, 146)
        aura.Parent, data.vipEffect = root, aura
    end
    local social = data.wallet.optIn and self:inSocial(player, data)
    if player:GetAttribute("ParallaxSocialEffects") ~= social then
        player:SetAttribute("ParallaxSocialEffects", social)
    end
    local head = humanoid.Parent:FindFirstChild("Head")
    local label = head and head:FindFirstChild("ParallaxTitle")
    local vip = player:GetAttribute("ParallaxVIP")
    local chosenTitle = Cosmetics.title(data.wallet)
    local title = chosenTitle and (vip and ("VIP · " .. chosenTitle) or chosenTitle) or (vip and "VIP EXPLORER")
    if head and title and not label then
        label = Instance.new("BillboardGui")
        label.Name, label.Size = "ParallaxTitle", UDim2.fromOffset(110, 18)
        label.StudsOffsetWorldSpace = Vector3.new(0, 2.15, 0)
        label.MaxDistance = 45
        local text = Instance.new("TextLabel")
        text.Size, text.BackgroundTransparency = UDim2.fromScale(1, 1), 1
        text.TextColor3, text.TextStrokeTransparency = Color3.fromRGB(255, 211, 146), 0.45
        text.Font, text.TextSize = Theme.fonts.headingEnum, 11
        text.Text = title
        text.Parent, label.Parent = label, head
    elseif label and not title then
        label:Destroy()
    elseif label and label.TextLabel.Text ~= title then
        label.TextLabel.Text = title
    end
    if label and label.Parent then
        local crown=label:FindFirstChild("VIPCrown")
        if vip and not crown then
            crown=Instance.new("ImageLabel");crown.Name="VIPCrown";crown.BackgroundTransparency=1
            crown.Size,crown.Position=UDim2.fromOffset(18,18),UDim2.fromOffset(0,0)
            crown.Image=require(game.ReplicatedStorage.ParallaxUIAssets).slot("VIP").image
            crown.ScaleType,crown.Parent=Enum.ScaleType.Fit,label
        elseif crown and not vip then crown:Destroy()end
        label.TextLabel.Position=UDim2.fromOffset(vip and 20 or 0,0)
        label.TextLabel.Size=UDim2.new(1,vip and -20 or 0,1,0)
    end
    local now = os.time()
    local visual = self.event and self.event.expires > now and self.flags.Events and data.wallet.optIn
        and self:inSocial(player, data) and self.event.name or nil
    if data.eventVisual ~= visual then
        data.eventVisual = visual
        self.remote:FireClient(player, "Event", visual)
    end
    if now >= (data.nextEntitlementRefresh or 0) then
        data.nextEntitlementRefresh = now + 60
        task.spawn(function()
            for key in self.passes do
                if player.Parent ~= Players then return end
                self:checkPass(player, data, key, true)
            end
            if self.context.state(player) == data then self:send(player) end
        end)
    end
end

function Operations:receive(player, action, first, second)
    if player:GetAttribute("ParallaxDuoBusy") and table.find({"Hint","HintUsed","Skip","Buy","Purchase","Prompt"},action) then self:send(player,"Leave Duo before using Hint, Skip or checkout. Your credits are saved.");return end
    local data = self.context.state(player)
    if not data or not data.wallet or type(action) ~= "string" or #action > 18 then return end
    if action=="HintUsed" and first==data.stage and second==nil then
        if data.performanceAttempt then data.performanceAttempt.hinted=true end
        return
    end
    if data.tutorialMode and not (action=="EquipSphere" and self:cosmeticTesting(data)) then return end
    local stamp = os.clock()
    if stamp < (data.nextOps or 0) then return end
    data.nextOps = stamp + 0.25
    if action == "Open" and first == nil and second == nil then self:send(player); return end
    if action == "Admin" then return end -- Stale generic admin packets never mutate production state.
    if data.opsBusy then return end
    data.opsBusy = true
    local message, shownTier, expected, claimed, preferenceAck
    if action == "Claim" then
        message = "Daily rewards are paused."
    elseif action == "Hint" and first == data.stage and type(second) == "number"
        and second >= 1 and second % 1 == 0 and Hints.get(first) and second <= #Hints.get(first).text then
        if data.performanceAttempt then data.performanceAttempt.hinted=true end
        local tier = data.wallet.hints[tostring(first)] or 0
        if tier >= second then
            shownTier, expected = second, first
        elseif second ~= tier + 1 then
            message = "Unlock the earlier hint first."
        elseif AdminState.tickets(data.wallet) < Rules.hintCost then
            message = "Later-level hints require Hint Tickets. Use the hint control to review Robux checkout."
        elseif self.flags.Hints and self.context.eligible(player) then
            local ok
            ok, message = self:change(player, data, function(_, wallet)
                return Rules.hint(wallet, first, second, #Hints.get(first).text)
            end)
            if (data.wallet.hints[tostring(first)] or 0) >= second then shownTier, expected = second, first end
            if ok then self:metric(player, "HintUnlocked", first) end
        end
    elseif action == "Skip" and type(first) == "number" and second == nil then
        message = self:requestSkip(player, data, first)
    elseif action == "Purchase" and type(first) == "string" and #first <= 32
        and ((first == "Skip" and type(second) == "number") or (first == "Hints" and type(second) == "table")
            or (first ~= "Skip" and first ~= "Hints" and second == nil)) then
        if first == "Skip" then message = self:requestSkip(player, data, second)
        else message = self:prompt(player, data, first, second) end
    elseif action == "BuyGleamsItem" then
        message="IQ cannot be spent."
    elseif action == "EquipCosmetic" and type(first) == "string" and #first <= 40 and type(second) == "string" and #second <= 12 then
        local _
        _, message = self:change(player, data, function(_, wallet) return Rules.equipCosmetic(wallet, first, second) end)
    elseif action == "EquipCoil" and type(first) == "string" and second == nil then
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid and self.context.canUseCoils(player) and (first == "None" or table.find(Coils.keys, first)) then
            self:movement(player, data, humanoid)
            local tool = data.coilTools[first]
            if first == "None" or (tool and data.coilEligibility[first]) then
                humanoid:UnequipTools()
                if tool then humanoid:EquipTool(tool) end
                self:movement(player, data, humanoid)
                message = first == "None" and "Coil unequipped." or "Coil equipped."
            else message = "This coil is not owned and has no active trial." end
        end
    elseif action == "VIPAura" and type(first) == "boolean" and second == nil and self:owns(data, "VIP") then
        local _
        _, message = self:change(player, data, function(_, wallet)
            if wallet.vipAura == first then return false end
            wallet.vipAura = first
            return true, first and "VIP aura enabled." or "VIP aura disabled."
        end)
    elseif action == "EquipSphere" and type(first) == "string" and #first <= 32 and second == nil then
        local _
        if self:cosmeticTesting(data) then _,message=self:cosmeticEquip(data,first)
        else _, message = self:change(player, data, function(_, wallet) return Rules.equip(wallet, first) end) end
    elseif action == "Preferences" and type(first) == "table" and validId(second) then
        local values = {}
        for key in Rules.preferences do
            if Rules.validPreference(key, first[key]) then values[key] = first[key] end
        end
        if next(values) then
            preferenceAck = second
            local _
            _, message = self:change(player, data, function(_, wallet)
                local changed = false
                for key, value in values do
                    if wallet.preferences[key] ~= value then changed = true end
                    wallet.preferences[key] = value
                end
                return changed
            end)
        end
    elseif action == "BuyTitle" then
        message="IQ cannot be spent."
    elseif action == "OptIn" and type(first) == "boolean" and second == nil and first ~= data.wallet.optIn
        and (not first or stamp >= (data.nextOptIn or 0)) then
        if first then data.nextOptIn = stamp + 4 end
        local _
        _, message = self:change(player, data, function(_, wallet)
            if wallet.optIn == first then return false end
            wallet.optIn = first
            return true
        end)
    elseif action == "Prank" and type(first) == "number" and math.abs(first) < 2 ^ 52
        and first % 1 == 0 and second == nil and data.wallet.pranks > 0 then
        message = self:prank(player, data, first)
    end
    data.opsBusy = false
    self:send(player, message, shownTier, expected, claimed, preferenceAck)
end

return Operations
