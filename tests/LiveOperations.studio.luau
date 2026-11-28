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
for _, item in Config.products do assert(item.legacy and item.id == 0 or item.key == "Skip" and item.id == 3737168417) end
for _, pass in Config.passes do assert(pass.id > 0) end

local wallet = Rules.read({
    tickets = 8, skips = 2, pranks = 3, gleams = 10, title = true, gleamTitle = true,
    lastDay = 99, claimHistory = { 96, 97, 98, 99 }, claims = 23, trials = { Speed = 10000000 },
    preferences = { quality = 3, volume = 40, hints = false, cameraSpeed = 3 },
})
local today = 100 * Rules.daySeconds
assert(wallet.tickets == 8 and wallet.title and wallet.gleamTitle and wallet.trials.Speed == 10000000)
assert(wallet.preferences.quality == 3 and wallet.preferences.hints == false and wallet.preferences.cameraSpeed == 1)
assert(wallet.equippedSphere == Rules.starterSphere and not Rules.equip(wallet, Rules.auroraSphere))
assert(Rules.calendar(wallet, 100) == Rules.intro)
assert(Rules.claim(wallet, today) and wallet.tickets == 9)
assert(not Rules.claim(wallet, today + 600) and wallet.tickets == 9)
assert(not Rules.hint(wallet, 9, 2, 3))
assert(Rules.hint(wallet, 9, 1, 3) and wallet.tickets == 8)
assert(not Rules.hint(wallet, 9, 1, 3) and wallet.tickets == 8)
local _, restarted = Rules.calendar(wallet, 102)
assert(restarted == 1)
for day = 102, 108 do
    local ok, _, reward = Rules.claim(wallet, day * Rules.daySeconds)
    assert(ok and not Rules.claim(wallet, day * Rules.daySeconds + 60))
    assert((reward.sphere == Rules.auroraSphere) == (day == 108))
    wallet = Rules.read(wallet)
end
assert(wallet.gleams == 100 and wallet.tickets == 12 and Rules.streak(wallet, 108) == 7)
assert(wallet.ownedSpheres[Rules.auroraSphere] and Rules.equip(wallet, Rules.auroraSphere))
wallet = Rules.read(wallet)
assert(wallet.equippedSphere == Rules.auroraSphere)
assert(Rules.calendar(wallet, 108) == Rules.intro)
assert(Rules.calendar(wallet, 109) == Rules.weekly)
for day = 109, 115 do
    local ok, _, reward = Rules.claim(wallet, day * Rules.daySeconds)
    assert(ok and reward.sphere == nil)
end
local _, weeklyIndex, inCycle = Rules.calendar(wallet, 116)
assert(weeklyIndex == 1 and inCycle == 0 and wallet.gleams == 265 and wallet.tickets == 14)
assert(Rules.onClear(wallet, 115 * Rules.daySeconds, false))
assert(not Rules.onClear(wallet, 115 * Rules.daySeconds + 100, true))
assert(wallet.gleams == 270 and wallet.tickets == 14)
assert(Rules.applyClears(wallet, { [9] = true }) == 1 and wallet.gleams == 280)
assert(Rules.applyClears(wallet, { [9] = true }) == 0 and wallet.gleams == 280)
local titleWallet = Rules.read({ gleams = 36 })
assert(Rules.buyTitle(titleWallet) and titleWallet.gleamTitle and titleWallet.gleams == 1)
assert(not Rules.buyTitle(titleWallet) and Rules.read(titleWallet).gleams == 1)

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
local gleams = { id = 43, balance = "gleams", amount = 25 }
local currencyReceipt = { PurchaseId = "simulated-gleams", PlayerId = 123, ProductId = 43 }
assert(Journal.process(profiles, receipts, Rules, currencyReceipt, gleams))
assert(Journal.process(profiles, receipts, Rules, currencyReceipt, gleams))
assert(profiles:GetAsync("user_123").rewards.gleams == 25)
return "Daily streak and reset, Aurora ownership and equip, hints, skips, legacy settings and rewards, and receipt retry checks passed"
