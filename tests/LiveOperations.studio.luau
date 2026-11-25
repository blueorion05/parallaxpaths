-- Run in Studio Edit mode through MCP. All stores below are in-memory test doubles.
local service = game:GetService("ServerScriptService")
local function fresh(module)
    local copy = module:Clone()
    local result = require(copy)
    copy:Destroy()
    return result
end
local Rules = fresh(service.ParallaxRewardRules)
local Progress = fresh(service.ParallaxProgression)
local Journal = fresh(service.ParallaxReceiptJournal)
local Config = fresh(service.ParallaxProductRegistry)
assert(not Config.purchasesEnabled and #Config.ownerUserIds == 0)
for _, item in Config.products do assert(item.id == 0) end
for _, pass in Config.passes do assert(pass.id == 0) end

local wallet = Rules.read(nil)
local today = 100 * Rules.daySeconds
assert(not Rules.hint(wallet, 9, 1, 3) and wallet.tickets == 0)
assert(Rules.claim(wallet, today) and wallet.tickets == 2)
assert(not Rules.claim(wallet, today + 600) and wallet.tickets == 2)
assert(not Rules.hint(wallet, 9, 2, 3))
assert(Rules.hint(wallet, 9, 1, 3) and wallet.tickets == 1)
assert(not Rules.hint(wallet, 9, 1, 3) and wallet.tickets == 1)
assert(Rules.claim(wallet, today + Rules.daySeconds * 2))
local trialStart = today + Rules.daySeconds * 3
assert(Rules.claim(wallet, trialStart))
assert(Rules.hasTrial(wallet, "Speed", trialStart + 899))
assert(not Rules.hasTrial(wallet, "Speed", trialStart + 900))
assert(not Rules.claim(wallet, trialStart + 60) and wallet.trials.Speed == trialStart + 900)
assert(Rules.onClear(wallet, trialStart, false))
assert(not Rules.onClear(wallet, trialStart + 100, true))
assert(wallet.gleams == 20 and Rules.streak(wallet, Rules.day(trialStart)) == 2)
assert(Rules.applyClears(wallet, { [9] = true }) == 1 and wallet.gleams == 30)
assert(Rules.applyClears(wallet, { [9] = true }) == 0 and wallet.gleams == 30)
assert(not Rules.buyTitle(wallet) and wallet.gleams == 30)
assert(Rules.applyClears(wallet, { [9] = true, [12] = true }) == 1)
assert(Rules.buyTitle(wallet) and wallet.gleamTitle and wallet.gleams == 5)
assert(not Rules.buyTitle(wallet) and Rules.read(wallet).gleams == 5)

local levels = { { id = 1 }, { id = 9 }, { id = 12 } }
local profile = { version = 2, highestUnlocked = 9, completed = { ["1"] = true } }
wallet.skips = 2
assert(Progress.spendSkip(profile, wallet, levels, 9))
assert(profile.highestUnlocked == 12 and wallet.skips == 1)
assert(not Progress.spendSkip(profile, wallet, levels, 9))
assert(not Progress.spendSkip(profile, wallet, levels, 12))
local progress = Progress.read(profile)
assert(progress.skipped[9] and not progress.completed[9])
progress.completed[9], progress.completed[12] = true, true
local replay = Progress.read(Progress.merge(profile, progress, levels))
local latest, won = Progress.resolve(replay, levels)
assert(latest == 12 and won and not replay.skipped[9])

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, entry in value do result[key] = copy(entry) end
    return result
end
local function fakeStore()
    local store = { records = {}, updates = 0 }
    function store:GetAsync(key)
        return copy(self.records[key])
    end
    function store:UpdateAsync(key, transform)
        self.updates += 1
        if self.failAt == self.updates then error("simulated write outage") end
        local old = self:GetAsync(key)
        transform(copy(old)) -- Simulate Roblox re-running a transform before committing.
        local new = transform(copy(old))
        if new then self.records[key] = copy(new) end
        return copy(new)
    end
    return store
end

local profiles, receipts = fakeStore(), fakeStore()
local product = { id = 42, balance = "skips", amount = 1 }
local first = { PurchaseId = "simulated-first", PlayerId = 123, ProductId = 42 }
local second = { PurchaseId = "simulated-second", PlayerId = 123, ProductId = 42 }
assert(not Journal.process(profiles, receipts, Rules, first, nil))
assert(not profiles:GetAsync("user_123"))
receipts.failAt = 2 -- The wallet committed, but the receipt acknowledgement did not.
assert(not pcall(Journal.process, profiles, receipts, Rules, first, product))
assert(profiles:GetAsync("user_123").rewards.skips == 1)
assert(Journal.process(profiles, receipts, Rules, second, product))
assert(Journal.process(profiles, receipts, Rules, first, product))
assert(Journal.process(profiles, receipts, Rules, second, product))
local final = profiles:GetAsync("user_123")
assert(final.rewards.skips == 2 and final.pendingReceipt == nil)
assert(receipts:GetAsync(first.PurchaseId).done and receipts:GetAsync(second.PurchaseId).done)
return "Daily, hints, trials, skips, migration, and receipt retry checks passed"
