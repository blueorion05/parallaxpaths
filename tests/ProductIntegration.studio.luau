-- Server Play; deterministic doubles, never real badge awards or receipts.
local S = game:GetService("ServerScriptService")
local Welcome = require(S.ParallaxWelcomeBadge)
local passed = {}
local function test(name, fn) fn(); table.insert(passed, name) end
local function fixture()
    local c = {owns=0,info=0,award=0,waits=0,queue={}}
    local service = {}
    function service:UserHasBadgeAsync()
        c.owns += 1
        if c.failOwn then error("unavailable") end
        return c.owned or false
    end
    function service:GetBadgeInfoAsync()
        c.info += 1
        if c.failInfo then error("unavailable") end
        return {IsEnabled=not c.disabled}
    end
    function service:AwardBadgeAsync()
        c.award += 1
        if c.failAward then error("unavailable") end
        c.owned = true; return true
    end
    local badge = Welcome.new(1732062848702578, {service=service,studio=false,
        connected=function() return not c.left end,
        spawn=function(fn) table.insert(c.queue,fn) end,
        wait=function() c.waits += 1; if c.recover then c.failOwn=false end end})
    return badge, c, {UserId=123}
end
test("join schedules without blocking; nonowner awarded once", function()
    local b,c,p=fixture(); b:join(p); b:join(p)
    assert(c.award==0 and #c.queue==1)
    c.queue[1](); b:join(p)
    assert(c.owns==1 and c.info==1 and c.award==1 and #c.queue==1)
end)
test("existing owner needs no award or metadata call", function()
    local b,c,p=fixture(); c.owned=true; b:join(p); c.queue[1]()
    assert(c.owns==1 and c.award==0 and c.info==0)
end)
test("ownership failures never assume nonownership; bounded retries", function()
    local b,c,p=fixture(); c.failOwn=true; b:join(p); c.queue[1]()
    assert(c.owns==3 and c.waits==2 and c.award==0)
end)
test("transient ownership failure recovers", function()
    local b,c,p=fixture(); c.failOwn=true; c.recover=true; b:join(p); c.queue[1]()
    assert(c.owns==2 and c.award==1)
end)
test("award and metadata outages bounded; disabled badge stops", function()
    for _,key in {"failAward","failInfo","disabled"} do
        local b,c,p=fixture(); c[key]=true; b:join(p); c.queue[1]()
        assert(c.owns==(key=="disabled" and 1 or 3))
        assert(c.award==(key=="failAward" and 3 or 0))
    end
end)
test("disconnect and Studio never award", function()
    local b,c,p=fixture(); b:join(p); c.left=true; c.queue[1](); assert(c.owns==0)
    local a,d,q=fixture(); a.studio=true; a:join(q); assert(#d.queue==0)
end)
test("configured receipts settle once while checkout is disabled", function()
    local module=S.ParallaxLiveOperations:Clone()
    module.Name="PP004ReceiptFixture"
    module.Source=module.Source:gsub('local Run = game:GetService%("RunService"%)','local Run = {IsStudio=function() return false end}')
    module.Parent=S
    local ok,issue=pcall(function()
        local Config=require(S.ParallaxProductRegistry)
        assert(not Config.purchasesEnabled)
        local function store()
            return {records={},GetAsync=function(self,k) return self.records[k] end,
                UpdateAsync=function(self,k,fn) self.records[k]=fn(self.records[k]); return self.records[k] end}
        end
        local profiles,receipts=store(),store()
        local delta=0
        local ops=setmetatable({products={},receipts=receipts,receiptViews={},context={store=profiles,
            saveDelta=function(n) delta+=n end,state=function() return nil end},alert=function() error("unexpected pending receipt") end},require(module))
        for _,group in {Config.products,Config.gleamPacks} do
            for _,p in group do if p.id>0 then ops.products[p.id]=p end end
        end
        for id in ops.products do
            local receipt={PlayerId=987654321,ProductId=id,PurchaseId="integration-"..id}
            assert(ops:receipt(receipt)==Enum.ProductPurchaseDecision.PurchaseGranted)
            assert(ops:receipt(receipt)==Enum.ProductPurchaseDecision.PurchaseGranted)
        end
        assert(delta==0 and profiles.records.user_987654321.rewards.gleams==19900)
        assert(profiles.records.user_987654321.rewards.skips==1)
        assert(ops:receipt({ProductId=999})==Enum.ProductPurchaseDecision.NotProcessedYet)
    end)
    module:Destroy(); assert(ok,issue)
end)
return {passed=#passed,cases=passed,realAwards=false,realPurchases=false}
