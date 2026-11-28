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
    local player={UserId=321}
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

test("every permanent purchase is atomic, persistent and duplicate-protected",function()
    local ops,p,d,db=setup({gleams=30000})
    local total=0
    for _,item in Catalogue.items do
        if item.kind=="Trial" then continue end
        assert(ops:change(p,d,function(_,wallet,now) return Rules.buyGleams(wallet,item.key,now,{}) end))
        total+=item.cost
        assert(not ops:change(p,d,function(_,wallet,now) return Rules.buyGleams(wallet,item.key,now,{}) end))
        if item.kind=="Sphere" then
            assert(ops:change(p,d,function(_,wallet) return Rules.equip(wallet,item.key) end))
            assert(Rules.read(db.records.user_321.rewards).equippedSphere==item.key)
        else
            assert(ops:change(p,d,function(_,wallet) return Rules.equipCosmetic(wallet,item.key,item.kind) end))
            assert(Rules.read(db.records.user_321.rewards).equippedCosmetics[item.kind]==item.key)
        end
    end
    assert(d.wallet.gleams==30000-total and total==10750)
    assert(not Rules.equipCosmetic(Rules.read(nil),"trail.azure","Trail"))
    assert(Rules.equipCosmetic(d.wallet,"","Trail") and d.wallet.equippedCosmetics.Trail=="")
end)

test("earned cosmetics and old titles migrate without any charge",function()
    local wallet=Rules.read({gleams=17,title=true,gleamTitle=true,ownedSpheres={[Rules.auroraSphere]=true},equippedSphere=Rules.auroraSphere})
    assert(wallet.gleams==17 and wallet.equippedSphere==Rules.auroraSphere)
    assert(wallet.ownedCosmetics['title.trailblazer'] and wallet.ownedCosmetics['title.gleamkeeper'])
    assert(wallet.equippedCosmetics.Title=='title.gleamkeeper')
    assert(Rules.equipCosmetic(wallet,'','Title'))
    assert(Rules.read(wallet).equippedCosmetics.Title=='')
end)

test("insufficient funds, failed saves and forged item types spend nothing",function()
    local ops,p,d,db=setup({gleams=149})
    assert(not ops:change(p,d,function(_,w,t) return Rules.buyGleams(w,'sphere.amber.v1',t,{}) end))
    assert(not Rules.buyGleams(d.wallet,'forged.negative',1000,{}))
    assert(not Rules.equipCosmetic(d.wallet,'sphere.amber.v1','Trail'))
    assert(db.records.user_321.rewards.gleams==149)
    db.fail=true
    assert(not ops:change(p,d,function(_,w,t) return Rules.buyGleams(w,'title.wayfarer',t,{}) end))
    assert(db.records.user_321.rewards.gleams==149 and not db.records.user_321.rewards.ownedCosmetics['title.wayfarer'])
end)

test("concurrent sessions cannot overspend or buy the same item twice",function()
    for _,same in {true,false} do
        local a,p,da,db=setup({gleams=300})
        local b,q,dbb=setup(nil,db)
        db.interleave=true
        local accepted=0
        local workers={}
        for index,entry in {{a,p,da,'sphere.amber.v1'},{b,q,dbb,same and 'sphere.amber.v1' or 'trail.azure'}} do
            workers[index]=coroutine.create(function()
                if entry[1]:change(entry[2],entry[3],function(_,w,t) return Rules.buyGleams(w,entry[4],t,{}) end) then accepted+=1 end
            end)
        end
        concurrent(workers)
        assert(accepted==1 and db.records.user_321.rewards.gleams==150)
    end
end)

test("trials use absolute expiry, refuse redundancy and honor permanent priority",function()
    local wallet=Rules.read({gleams=500})
    assert(Rules.buyGleams(wallet,'trial.speed',1000,{}) and wallet.trials.Speed==1900)
    assert(not Rules.buyGleams(wallet,'trial.speed',1001,{}) and wallet.gleams==450)
    wallet=Rules.read(wallet)
    assert(Rules.read({trials={Speed=1600}}).trials.Speed==1600,"Existing expiry was extended")
    assert(wallet.trials.Speed==1900 and Rules.hasTrial(wallet,'Speed',1899) and not Rules.hasTrial(wallet,'Speed',1900))
    assert(Rules.buyGleams(wallet,'trial.speed',1900,{}) and wallet.trials.Speed==2800 and wallet.gleams==400)
    assert(Rules.buyGleams(wallet,'trial.dual',1600,{}) and wallet.gleams==320)
    assert(not Rules.buyGleams(wallet,'trial.jump',1601,{}) and wallet.gleams==320)
    for _,key in {'trial.speed','trial.jump','trial.dual'} do
        assert(not Rules.buyGleams(wallet,key,3000,{Dual=true}) and wallet.gleams==320)
    end
    assert(Catalogue.permanentCovers({Speed=true},'Speed') and not Catalogue.permanentCovers({Speed=true},'Jump'))
    assert(not Catalogue.permanentCovers({Speed=true,Jump=true},'Dual'))
end)

test("in-flight ownership verification cannot charge a redundant trial",function()
    local ops,p,d,db=setup({gleams=500})
    ops.passes={Speed={id=12},Dual={id=0}}
    function ops:checkPass(_,data,key)
        data.entitlements=data.entitlements or {}
        data.entitlements[key]={owned=false,lookupOK=true,checking=true}
        return false
    end
    ops:receive(p,"BuyGleamsItem","trial.speed")
    assert(db.records.user_321.rewards.gleams==500 and db.records.user_321.rewards.trials.Speed==0)
end)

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
    replace('local Config = require(script.Parent.ParallaxProductRegistry)','local Config = {purchasesEnabled=true}')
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
