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
        local data = {wallet=Rules.read(nil)}
        local player = {UserId=321}
        local ops = setmetatable({passes={VIP={id=12}},context={state=function() return data end}}, isolated)
        function ops:change(_, state, callback) return callback(state,state.wallet) end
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
