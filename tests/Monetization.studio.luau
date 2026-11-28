-- Run as a temporary ModuleScript in Studio Server Play, after Rojo sync.
-- Conforms to the existing assert-based Studio suites. No real API purchases,
-- DataStores, entitlement injection into live players, or production test remote.
local service = game:GetService("ServerScriptService")
local Rules = require(service.ParallaxRewardRules)
local Journal = require(service.ParallaxReceiptJournal)
local Progress = require(service.ParallaxProgression)
local Config = require(service.ParallaxProductRegistry)
local Operations = require(service.ParallaxLiveOperations)
local passed = {}
local function test(name, run)
    run()
    table.insert(passed, name)
end
local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, entry in value do result[key] = copy(entry) end
    return result
end
local function store()
    local result = { records = {}, writes = 0 }
    function result:GetAsync(key)
        if self.interleave then coroutine.yield() end
        return copy(self.records[key])
    end
    function result:UpdateAsync(key, transform)
        if self.interleave then coroutine.yield() end
        self.writes += 1
        if self.before == self.writes then error("Persistence failed before commit") end
        local old = copy(self.records[key])
        transform(copy(old)) -- UpdateAsync may retry a callback.
        local updated = transform(copy(old))
        if updated then self.records[key] = copy(updated) end
        if self.after == self.writes then error("Response lost after durable commit") end
        return copy(updated)
    end
    return result
end
local function receipt(id, productId)
    return { PurchaseId = id, PlayerId = 321, ProductId = productId }
end

test("11 verified offerings with checkout disabled and legacy mappings retained", function()
    assert(not Config.purchasesEnabled)
    assert(#Config.passes == 4 and #Config.gleamPacks == 6)
    local expected = {VIP=2100337602,Speed=2098807534,Jump=2099725718,Dual=2098309544,
        GleamsSmall=3737168212,GleamsMedium=3737168251,GleamsLarge=3737168296,
        GleamsPremium=3737168332,GleamsVault=3737168362,GleamsTreasury=3737168388,Skip=3737168417}
    local count = 0
    for _, group in {Config.passes, Config.gleamPacks, Config.products} do
        for _, item in group do
            if item.legacy then assert(item.id == 0)
            else assert(item.id == expected[item.key]); count += 1 end
        end
    end
    assert(count == 11)
    assert(Config.benefits.speedMultiplier == 1.5 and Config.benefits.jumpMultiplier == 1.2)
end)

test("all six pack amounts, exact rewards and duplicate delivery", function()
    local profiles, receipts = store(), store()
    local expected = {100, 300, 750, 1750, 5000, 12000}
    local total = 0
    for index, offer in Config.gleamPacks do
        assert(offer.amount == expected[index])
        local product = copy(offer)
        product.id = 1000 + index -- Synthetic test-double IDs only.
        local info = receipt("pack-" .. index, product.id)
        assert(Journal.process(profiles, receipts, Rules, info, product))
        assert(Journal.process(profiles, receipts, Rules, info, product))
        total += expected[index]
        assert(profiles.records.user_321.rewards.gleams == total)
    end
    assert(total == 19900)
end)

test("receipt outages at every write boundary recover exactly once", function()
    local product = {id = 77, balance = "skips", amount = 1}
    for _, target in {"profiles", "receipts"} do
        for _, timing in {"before", "after"} do
            for boundary = 1, (target == "profiles" and 3 or 2) do
                local profiles, receipts = store(), store()
                local broken = target == "profiles" and profiles or receipts
                broken[timing] = boundary
                local info = receipt(target .. timing .. boundary, 77)
                assert(not pcall(Journal.process, profiles, receipts, Rules, info, product))
                broken[timing] = nil
                -- A new invocation/server gets only the stores, no prior local state.
                for _ = 1, 3 do assert(Journal.process(profiles, receipts, Rules, info, product)) end
                assert(profiles.records.user_321.rewards.skips == 1)
                assert(receipts.records[info.PurchaseId].done)
            end
        end
    end
end)

test("concurrent duplicate and distinct receipts across sessions", function()
    local profiles, receipts = store(), store()
    profiles.interleave, receipts.interleave = true, true
    local product = {id = 88, balance = "gleams", amount = 100}
    local workers = {}
    for index = 1, 12 do
        table.insert(workers, coroutine.create(function()
            local info = receipt("concurrent-" .. (index % 3), 88)
            for _ = 1, 12 do
                if Journal.process(profiles, receipts, Rules, info, product) then
                    assert((profiles.records.user_321.rewards.gleams or 0) >= 100)
                    return
                end
            end
            error("Receipt failed to settle")
        end))
    end
    local remaining = true
    for _ = 1, 500 do
        remaining = false
        for _, worker in workers do
            if coroutine.status(worker) ~= "dead" then
                remaining = true
                local ok, issue = coroutine.resume(worker)
                assert(ok, issue)
            end
        end
        if not remaining then break end
    end
    assert(not remaining and profiles.records.user_321.rewards.gleams == 300)
end)

test("receipt identifiers and reward validation fail closed", function()
    local profiles, receipts = store(), store()
    local product = {id = 99, balance = "gleams", amount = 100}
    assert(not Journal.process(profiles, receipts, Rules, receipt("unknown", 100), product))
    assert(not Journal.process(profiles, receipts, Rules, receipt("", 99), product))
    for _, invalid in {{id=99,balance="highestUnlocked",amount=100}, {id=99,balance="gleams",amount=-5}} do
        assert(not Journal.process(profiles, receipts, Rules, receipt("bad", 99), invalid))
    end
    assert(next(profiles.records) == nil)
    assert(Journal.process(profiles, receipts, Rules, receipt("collision", 99), product))
    local other = receipt("collision", 99)
    other.PlayerId = 999
    assert(not Journal.process(profiles, receipts, Rules, other, product))
end)

test("VIP gameplay rewards, flat daily extra and exclusions", function()
    local wallet = Rules.read(nil)
    assert(Rules.firstClear(wallet, 1, 2) and wallet.gleams == 20)
    assert(not Rules.firstClear(wallet, 1, 2))
    assert(Rules.onClear(wallet, 101 * Rules.daySeconds, false, 2) and wallet.gleams == 30)
    assert(Rules.claim(wallet, 101 * Rules.daySeconds, 2, 25) and wallet.gleams == 55)
    assert(not Rules.claim(wallet, 101 * Rules.daySeconds, 2, 25))
    assert(Rules.claim(wallet, 102 * Rules.daySeconds, 2, 25) and wallet.gleams == 110)
    -- Exact receipt grant even when a profile has previously earned VIP rewards.
    local profiles, receipts = store(), store()
    profiles.records.user_321 = {rewards = copy(wallet)}
    assert(Journal.process(profiles, receipts, Rules, receipt("vip-pack", 11), {id=11,balance="gleams",amount=100}))
    assert(profiles.records.user_321.rewards.gleams == 210)
    -- Existing creator grants remain flat writes, outside the gameplay functions.
    wallet.gleams += 5
    assert(wallet.gleams == 115)
    assert(Rules.applyClears(wallet, {[2]=2, [3]=true}) == 2 and wallet.gleams == 145)
    assert(Rules.read({vipAura=false}).vipAura == false and Rules.read(nil).vipAura)
end)

test("skip unlock and consumption are one transaction; latest and waiting refuse", function()
    local levels = {{id=1}, {id=2}, {id=3}, {id=4}, {id=5}}
    local profile = Progress.merge(nil, {highest=4,completed={},skipped={},tutorials={}}, levels)
    local wallet = Rules.read({skips=2})
    assert(not Progress.spendSkip(profile, wallet, levels, 3) and wallet.skips == 2)
    assert(Progress.spendSkip(profile, wallet, levels, 4))
    assert(profile.highestUnlocked == 5 and wallet.skips == 1 and profile.skipped['4'])
    assert(not profile.completed['4'])
    assert(not Progress.spendSkip(profile, wallet, levels, 5) and wallet.skips == 1)
    local ops = setmetatable({context={levels=levels,byId={[0]={},[4]=levels[4],[5]=levels[5]},successor={[4]=5}},flags={Skips=true}}, Operations)
    local data = {stage=0,progress=Progress.read(profile),canSave=true}
    assert(not ops:canSkip(data))
    data.stage = 5
    assert(not ops:canSkip(data))
end)

test("verified ownership survives API failures; failed lookups grant nothing", function()
    -- Isolate MarketplaceService in a disposable clone; never replace the game's
    -- service, production constructor, or a real player's entitlements.
    local module = service.ParallaxLiveOperations:Clone()
    module.Name = "MonetizationOwnershipFixture"
    module.Source = module.Source:gsub('local Market = game:GetService%("MarketplaceService"%)', 'local Market = require(script.FakeMarket)')
    local stub = Instance.new("ModuleScript")
    stub.Name = "FakeMarket"
    stub.Source = [[local m={value=true};function m:UserOwnsGamePassAsync() if self.onCall then return self.onCall() end if self.fail then error("API outage") end return self.value end;return m]]
    stub.Parent, module.Parent = module, service
    local ok, issue = pcall(function()
        local market = require(stub)
        local isolated = require(module)
        local data = {}
        local player = {UserId=321}
        local ops = setmetatable({passes={VIP={id=12}},context={state=function() return data end}}, isolated)
        assert(ops:checkPass(player, data, "VIP", true))
        market.fail = true
        assert(ops:checkPass(player, data, "VIP", true) and ops:owns(data, "VIP"))
        data.entitlements = nil -- Fresh rejoin starts without assumed ownership.
        assert(not ops:checkPass(player, data, "VIP", true) and not ops:owns(data, "VIP"))
        market.fail, market.value = false, true
        assert(ops:checkPass(player, data, "VIP", true))
        market.value = false
        assert(not ops:checkPass(player, data, "VIP", true))
        market.onCall = function()
            market.onCall, market.value = nil, true
            ops:checkPass(player, data, "VIP", true) -- Purchase completes during the older lookup.
            return false -- Stale pre-purchase result.
        end
        assert(ops:checkPass(player, data, "VIP", true) and ops:owns(data, "VIP"))
    end)
    module:Destroy()
    assert(ok, issue)
end)

test("coil switching, no stacking, expiry, respawn and per-owner independence", function()
    local folder = Instance.new("Folder")
    local ok, issue = pcall(function()
        local function avatar()
            local character, backpack = Instance.new("Model"), Instance.new("Backpack")
            character.Parent, backpack.Parent = folder, folder
            local human = Instance.new("Humanoid")
            human.Parent = character
            local player = {Character=character,FindFirstChildOfClass=function(_, name) return name == "Backpack" and backpack or nil end}
            local data = {wallet=Rules.read(nil),entitlements={Speed={owned=true},Jump={owned=true},Dual={owned=true}}}
            local ops = setmetatable({context={canUseCoils=function() return true end,state=function() return data end}}, Operations)
            return player,data,ops,human,backpack
        end
        local player,data,ops,human,backpack = avatar()
        ops:movement(player,data,human)
        for _, key in {"Speed","Jump","Dual"} do
            for _, tool in data.coilTools do tool.Parent = backpack end
            data.coilTools[key].Parent = player.Character
            ops:movement(player,data,human)
            assert(data.allowedSpeed == (key == "Jump" and 16 or 24))
            assert(data.allowedJump == (key == "Speed" and 1 or 1.2))
        end
        data.coilTools.Speed.Parent, data.coilTools.Jump.Parent = player.Character, player.Character
        ops:movement(player,data,human)
        local count = 0
        for _, tool in data.coilTools do if tool.Parent == player.Character then count += 1 end end
        assert(count == 1 and data.allowedSpeed == 24 and data.allowedJump == 1)
        local other,otherData,otherOps,otherHuman = avatar()
        otherOps:movement(other,otherData,otherHuman)
        assert(otherData.allowedSpeed == 16 and otherData.allowedJump == 1)
        data.entitlements, data.wallet.trials = {}, {Speed=os.time()+900}
        ops:movement(player,data,human)
        assert(data.coilTools.Speed and not data.coilTools.Dual and not data.coilTools.Jump)
        data.wallet.trials.Speed = 0
        ops:movement(player,data,human)
        assert(not data.coilTools.Speed and data.allowedSpeed == 16)
        data.entitlements.Dual = {owned=true}
        ops:movement(player,data,human)
        local old = data.coilTools.Dual
        old:Destroy() -- Character removal destroys an equipped Tool.
        ops:movement(player,data,human)
        assert(data.coilTools.Dual ~= old and data.coilTools.Dual.Parent == backpack)
    end)
    folder:Destroy()
    assert(ok, issue)
end)

test("jump impulse and movement follow all signed axes and arbitrary gravity", function()
    local Gravity = require(service.ParallaxGravityController)
    local ups = {Vector3.xAxis,-Vector3.xAxis,Vector3.yAxis,-Vector3.yAxis,Vector3.zAxis,-Vector3.zAxis,
        Vector3.new(1,2,3).Unit,Vector3.new(-2,1,-3).Unit}
    for _, up in ups do
        local impulse
        local root = {AssemblyMass=10,AssemblyLinearVelocity=Vector3.zero,CollisionGroup="Default",
            ApplyImpulse=function(_, v) impulse=v end}
        local face = math.abs(up:Dot(Vector3.zAxis)) < 0.9 and Vector3.zAxis or Vector3.xAxis
        local direction = (face-up*face:Dot(up)).Unit
        local hit = {Instance={},Normal=up}
        local controller = setmetatable({root=root,up=up,facing=direction,jumpUntil=0,
            query={},motor={},force={},orientation={},probeSupport=function() return hit end}, Gravity)
        local _, launched = controller:step(direction,true,24,1.2)
        assert(launched and (impulse-up*10*math.sqrt(2*workspace.Gravity*6)*1.2).Magnitude < 0.001)
        assert(math.abs(controller.motor.PlaneVelocity.Magnitude-24) < 0.001)
        impulse = nil
        controller.probeSupport = function() return nil end
        assert(not select(2,controller:step(direction,true,24,1.2)) and impulse == nil)
    end
end)

return {passed=#passed, cases=passed, realPurchases=false, realDataStores=false}
