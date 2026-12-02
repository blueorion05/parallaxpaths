-- Server Play, existing assert-suite convention. All persistence/checkout are
-- isolated doubles; no real products, API calls, or live player entitlements.
local service = game.ServerScriptService
local Rules = require(service.ParallaxRewardRules)
local Ops = require(service.ParallaxLiveOperations)
local Progress = require(service.ParallaxProgression)
local Journal = require(service.ParallaxReceiptJournal)
local Catalogue = require(game.ReplicatedStorage.ParallaxGleamCatalogue)
local passed = {}
local function test(name, fn) fn();table.insert(passed,name) end
local function copy(value)
    if type(value) ~= "table" then return value end
    local result={};for key,v in value do result[key]=copy(v) end;return result
end
local function store(initial)
    local s={records=initial or {}}
    function s:GetAsync(key) return copy(self.records[key]) end
    function s:UpdateAsync(key, fn)
        if self.interleave then coroutine.yield() end
        if self.hook then local hook=self.hook;self.hook=nil;hook() end
        if self.fail then error("Test storage unavailable") end
        local old=self:GetAsync(key)
        fn(copy(old)) -- Roblox callback retry.
        local result=fn(copy(old))
        if result then self.records[key]=copy(result) end
        return copy(result)
    end
    return s
end
local function setup(wallet, shared)
    local levels={{id=1},{id=2},{id=3},{id=4},{id=5}}
    local profile=Progress.merge(nil,{highest=1,completed={},skipped={},tutorials={}},levels)
    profile.rewards=Rules.read(wallet)
    local db=shared or store({user_321=profile})
    local data={stage=1,commerceAttempt=7,progress=Progress.read(db.records.user_321),wallet=Rules.read(db.records.user_321.rewards),canSave=true}
    local player={UserId=321,GetAttribute=function()return nil end}
    local current=data
    local context={store=db,levels=levels,byId={[0]={},[1]=levels[1],[2]=levels[2],[3]=levels[3],[4]=levels[4],[5]=levels[5]},
        successor={[1]=2,[2]=3,[3]=4,[4]=5},state=function() return current end,
        eligible=function() return true end,saveDelta=function() end}
    local ops=setmetatable({context=context,flags={Skips=true,Shop=true},alerts={},entered={},prompts=0},Ops)
    function ops:metric() end
    function ops:send() end
    function ops:alert() end
    function ops:prompt() self.prompts+=1;return self.promptFailure end
    context.enter=function(_,id) table.insert(ops.entered,id);data.stage=id;data.commerceAttempt+=1;data.skipIntent=nil end
    return ops,player,data,db,function() current=nil end
end
local function drain() for _=1,4 do task.wait() end end
local function concurrent(workers)
    for _=1,50 do
        local running=false
        for _,co in workers do
            if coroutine.status(co)~="dead" then running=true;local ok,issue=coroutine.resume(co);assert(ok,issue) end
        end
        if not running then return end
    end
    error("Concurrent test did not settle")
end

test("existing Skip Credit spends immediately and only once",function()
    local ops,p,d,db=setup({skips=2})
    ops:requestSkip(p,d,1)
    assert(#ops.entered==1 and ops.entered[1]==2 and ops.prompts==0)
    assert(db.records.user_321.rewards.skips==1 and db.records.user_321.skipped['1'] and not db.records.user_321.completed['1'])
    ops:requestSkip(p,d,1)
    assert(#ops.entered==1 and db.records.user_321.rewards.skips==1)
end)

test("durable receipt attempts original skip once despite duplicate callbacks",function()
    local ops,p,d,db=setup({skips=0})
    ops:requestSkip(p,d,1);ops:requestSkip(p,d,1)
    assert(ops.prompts==1 and d.skipIntent and d.skipIntent.awaitingReceipt)
    local receipts=store()
    local info={PurchaseId='synthetic-skip',PlayerId=321,ProductId=700}
    local product={id=700,balance='skips',amount=1}
    assert(Journal.process(db,receipts,Rules,info,product))
    assert(Journal.process(db,receipts,Rules,info,product))
    ops:refresh(d,db.records.user_321)
    ops:skipCredited(p,d);ops:skipCredited(p,d);drain()
    assert(#ops.entered==1 and db.records.user_321.rewards.skips==0)
    assert(not d.skipIntent and db.records.user_321.highestUnlocked==2)
end)

test("cancelled, disconnected, changed, finished and ineligible intents retain credits",function()
    for _,mode in {'cancel','disconnect','stage','attempt','progress','finished','ineligible'} do
        local ops,p,d,db,disconnect=setup({skips=0})
        ops:requestSkip(p,d,1)
        if mode=='cancel' then assert(ops:cancelSkip(d))
        elseif mode=='disconnect' then disconnect()
        elseif mode=='stage' then d.stage=2
        elseif mode=='attempt' then d.commerceAttempt+=1
        elseif mode=='progress' then d.progress.highest=2
        elseif mode=='finished' then d.finished=true
        else ops.context.eligible=function() return false end end
        db.records.user_321.rewards.skips=1
        db.records.user_321.rewards.revision+=1
        ops:refresh(d,db.records.user_321);ops:skipCredited(p,d);drain()
        assert(#ops.entered==0 and db.records.user_321.rewards.skips==1,mode)
    end
end)

test("a credit arriving during price lookup avoids a redundant checkout",function()
    -- Disposable module/service doubles only; production config and marketplace
    -- callbacks remain untouched, including the real Studio purchase guard.
    local module=service.ParallaxLiveOperations:Clone()
    module.Name="Mon2CheckoutFixture"
    local function replace(old,new)
        local first,last=module.Source:find(old,1,true);assert(first)
        module.Source=module.Source:sub(1,first-1)..new..module.Source:sub(last+1)
    end
    replace('local Market = game:GetService("MarketplaceService")','local Market = require(script.FakeMarket)')
    replace('local Run = game:GetService("RunService")','local Run = {IsStudio=function() return false end}')
    replace('local Config = require(script.Parent.ParallaxProductRegistry)','local Config = {purchasesEnabled=true,passes={},spherePasses={}}')
    local fake=Instance.new("ModuleScript");fake.Name="FakeMarket"
    fake.Source=[[local m={prompts=0};function m:GetProductInfoAsync() if self.onInfo then self.onInfo() end return {IsForSale=true,PriceInRobux=19,ProductId=700} end;function m:PromptProductPurchase() self.prompts+=1 end;return m]]
    fake.Parent,module.Parent=module,service
    local ok,issue=pcall(function()
        local cloned,market=require(module),require(fake)
        local ops,p,d,db=setup({skips=0})
        setmetatable(ops,cloned);ops.prompt=nil
        local product={id=700,key="Skip",balance="skips",amount=1}
        ops.options,ops.products={Skip=product},{[700]=product}
        market.onInfo=function()
            db.records.user_321.rewards.skips=1
            db.records.user_321.rewards.revision+=1
            ops:refresh(d,db.records.user_321)
        end
        ops:requestSkip(p,d,1);drain()
        assert(market.prompts==0 and #ops.entered==1 and db.records.user_321.rewards.skips==0)
    end)
    module:Destroy();assert(ok,issue)
end)

test("ineligibility during storage and unavailable checkout cannot consume",function()
    local ops,p,d,db=setup({skips=1})
    db.hook=function() d.commerceAttempt+=1 end
    ops:requestSkip(p,d,1)
    assert(#ops.entered==0 and db.records.user_321.rewards.skips==1)
    local a,q,w=setup({skips=0})
    a.promptFailure='Unconfigured product'
    assert(a:requestSkip(q,w,1)=='Unconfigured product' and not w.skipIntent)
    w.stage=5;w.progress.highest=5
    a:requestSkip(q,w,5)
    assert(a.prompts==1 and #a.entered==0)
end)

return {passed=#passed,cases=passed,realPurchases=false,realDataStores=false}
