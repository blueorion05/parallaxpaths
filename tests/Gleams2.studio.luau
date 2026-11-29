-- Deterministic Studio assertions. Memory stores only; never native purchases.
local RS=game.ReplicatedStorage
local SS=game.ServerScriptService
local Rules=require(SS.ParallaxRewardRules)
local Score=require(SS.ParallaxPerformanceScore)
local Config=require(RS.ParallaxLevelRewards)
local Spheres=require(RS.ParallaxSphereCatalogue)
local Products=require(SS.ParallaxProductRegistry)
local Journal=require(SS.ParallaxReceiptJournal)
local Progress=require(SS.ParallaxProgression)
local Registry=require(RS.ParallaxLevelRegistry)
local passed={}
local function test(name,fn) fn();table.insert(passed,name) end
local function run(id,seconds,assisted)
    return {stage=id,milliseconds=math.ceil(seconds*1000),assisted=assisted==true,season=Config.season,epoch=1}
end
local function copy(v)
    if type(v)~="table" then return v end
    local out={} for k,x in v do out[k]=copy(x) end return out
end
local function store()
    local db={records={},writes=0}
    function db:GetAsync(key) if self.interleave then coroutine.yield() end return copy(self.records[key]) end
    function db:UpdateAsync(key,fn)
        if self.interleave then coroutine.yield() end
        self.writes+=1
        if self.before==self.writes then error("before commit") end
        local old=copy(self.records[key])
        fn(copy(old)) -- Retried callback cannot mutate persisted input.
        local value=fn(copy(old))
        if value then self.records[key]=copy(value) end
        if self.after==self.writes then error("lost response") end
        return copy(value)
    end
    return db
end
test("example interpolation, boundaries, half-up rounding and invalid times",function()
    for seconds,expected in {[1]=100,[60]=100,[90]=80,[120]=60,[150]=40,[180]=20,[999]=20} do
        assert(Config.score(seconds*1000,Config.defaults)==expected)
    end
    assert(Config.score(60750,Config.defaults)==100 and Config.score(60751,Config.defaults)==99)
    for _,v in {0,-1,0/0,math.huge,1.5} do assert(Config.score(v)==nil) end
end)
test("metadata/defaults and invalid reward configurations",function()
    assert(Config.config({id=999}).mastery==60)
    assert(Config.config({id=99,rewards={minimum=7,maximum=9,mastery=3,standard=10}}).maximum==9)
    assert(Config.config({id=1,rewards={minimum=-1}})==Config.defaults)
    for _,level in Registry do assert(Config.valid(Config.config(level))) end
end)
test("old currency is retained separately and never becomes skill score",function()
    local w=Rules.read({gleams=19900,tickets=3,skips=2,trials={Speed=123456789},ownedSpheres={[Rules.auroraSphere]=true},equippedSphere=Rules.auroraSphere})
    assert(w.gleams==0 and w.legacyGleams==19900 and w.skips==2 and w.tickets==3)
    assert(w.trials.Speed==123456789 and w.equippedSphere==Rules.auroraSphere)
    assert(Rules.read(w).legacyGleams==19900)
end)
test("first clear, equal/slower replay, positive difference and cap",function()
    local w=Rules.read(nil)
    assert(Score.applyPending(w,{run(1,90)})==1 and w.gleams==20)
    assert(Score.applyPending(w,{run(1,90),run(1,99)})==0 and w.gleams==20)
    assert(Score.applyPending(w,{run(1,37.5)})==1 and w.gleams==60)
    assert(Score.applyPending(w,{run(1,1)})==1 and w.gleams==100)
    assert(Score.applyPending(w,{run(1,1)})==0 and w.gleams==100)
    assert(not w.ownedSpheres["sphere.amber.v1"])
end)
test("faster PB without whole-Gleam gain survives serialization",function()
    local w=Rules.read(nil)
    Score.applyPending(w,{run(1,37.5)})
    assert(Score.applyPending(w,{run(1,37.49)})==1 and w.gleams==60)
    w=Rules.read(game.HttpService:JSONDecode(game.HttpService:JSONEncode(w)))
    assert(w.gleams==60 and w.performance.levels["1"].bestMs==37490)
end)
test("aggregate drift and invalid per-level rewards are recomputed",function()
    local raw={total=999999,levels={["1"]={bestMs=37500,reward=999999},["01"]={bestMs=1,reward=100},["2"]={bestMs=-1,reward=100},["999"]={bestMs=1,reward=100}}}
    local score=Score.read(raw)
    assert(score.total==60 and score.levels["1"].reward==60 and score.levels["999"]==nil)
end)
test("coil/Guide taint is sticky; restart and character/epoch guards",function()
    local d={stage=1,commerceAttempt=1};local char={}
    Score.begin(d,10,char);Score.assist(d,"Coil: Speed");Score.assist(d,"Guide")
    local r=Score.finish(d,20,char)
    assert(r.assisted and r.milliseconds==10000 and not Score.finish(d,21,char))
    local w=Rules.read(nil);Score.applyPending(w,{r});assert(w.gleams==0 and w.performance.levels["1"].assistedMs==10000)
    Score.begin(d,30,char);assert(not Score.finish(d,31,{}))
    d.commerceAttempt=2;assert(not Score.finish(d,31,char))
    Score.begin(d,40,char);r=Score.finish(d,45,char);assert(not r.assisted)
    Score.applyPending(w,{r});assert(w.gleams==100 and w.performance.levels["1"].assistedMs==10000)
end)
test("Skip advances progression without a clear or performance award",function()
    local record=Progress.merge(nil,Progress.read(nil),Registry);local w=Rules.read({skips=1})
    assert(Progress.spendSkip(record,w,Registry,1))
    assert(w.gleams==0 and not Progress.read(record).completed[1] and Progress.read(record).skipped[1])
end)
test("legacy daily/challenge/spending paths cannot grant or deduct score",function()
    local w=Rules.read(nil);Score.applyPending(w,{run(1,1)})
    assert(not Rules.claim(w,10000000) and not Rules.onClear(w,10000000,false,99) and not Rules.firstClear(w,2,99))
    assert(not Rules.buyTitle(w) and not Rules.buyGleams(w,"trial.speed",10000000,{}))
    assert(w.gleams==100 and w.trials.Speed==0)
end)
test("collection progress, all ten requirements, equip and reconnect",function()
    assert(#Spheres.items==10)
    local score={total=2500,levels={}};local levels={}
    for id=1,10 do levels[id]={id=id};score.levels[tostring(id)]={reward=100} end
    local item=Spheres.byKey["sphere.mastery1.v2"]
    local n,total=Spheres.progress(item,score,levels,Config);assert(n==10 and total==10)
    levels[10]=nil;n=Spheres.progress(item,score,levels,Config);assert(n==9)
    local w=Rules.read(nil);for id=1,5 do Score.applyPending(w,{run(id,1)}) end
    assert(w.gleams==500 and w.ownedSpheres["sphere.amber.v1"] and not w.ownedSpheres[item.key])
    assert(Rules.equip(w,"sphere.amber.v1") and not Rules.equip(w,"sphere.premium1.v2"))
    w=Rules.read(copy(w));assert(w.equippedSphere=="sphere.amber.v1" and w.gleams==500)
    local summary=Score.summary(w,Registry)
    assert(summary.mastery==5/#Registry and summary.efficiency==1 and summary.eligibleClears==5 and summary.remaining==(#Registry-5)*100)
end)
test("historical packs deliver exact retained credit, never competitive Gleams",function()
    local profiles,receipts=store(),store();local total=0
    for index,p in Products.gleamPacks do
        local info={PlayerId=321,ProductId=p.id,PurchaseId="pack"..index}
        assert(Journal.process(profiles,receipts,Rules,info,p));assert(Journal.process(profiles,receipts,Rules,info,p))
        total+=p.amount
        local w=Rules.read(profiles.records.user_321.rewards)
        assert(w.legacyGleams==total and w.gleams==0 and not profiles.records.user_321.pendingReceipt)
    end
    assert(total==19900)
end)
test("receipt crash/retry at every durable boundary preserves entitlements",function()
    for _,balance in {"skips","gleams","tickets"} do
        local product={id=77,balance=balance,amount=100}
        for _,target in {"profiles","receipts"} do for _,timing in {"before","after"} do
            for boundary=1,(target=="profiles" and 3 or 2) do
                local profiles,receipts=store(),store()
                local broken=target=="profiles" and profiles or receipts;broken[timing]=boundary
                local info={PlayerId=321,ProductId=77,PurchaseId=target..timing..boundary}
                assert(not pcall(Journal.process,profiles,receipts,Rules,info,product));broken[timing]=nil
                for _=1,3 do assert(Journal.process(profiles,receipts,Rules,info,product)) end
                local w=Rules.read(profiles.records.user_321.rewards)
                assert(w[balance=="gleams" and "legacyGleams" or balance]==100 and w.gleams==0)
                assert(receipts.records[info.PurchaseId].done)
            end
        end end
    end
end)
test("concurrent receipts retain exact historical credits",function()
    local profiles,receipts=store(),store();profiles.interleave=true;receipts.interleave=true
    local product={id=88,balance="gleams",amount=100};local workers={}
    for index=1,12 do table.insert(workers,coroutine.create(function()
        local info={PlayerId=321,ProductId=88,PurchaseId="parallel"..(index%3)}
        for _=1,12 do if Journal.process(profiles,receipts,Rules,info,product) then return end end
        error("unsettled receipt")
    end)) end
    local remaining
    for _=1,500 do remaining=false for _,worker in workers do if coroutine.status(worker)~="dead" then
        remaining=true;local ok,issue=coroutine.resume(worker);assert(ok,issue)
    end end if not remaining then break end end
    assert(not remaining and profiles.records.user_321.rewards.legacyGleams==300 and profiles.records.user_321.rewards.gleams==0)
end)
test("pending pre-redesign gleams receipt retains slot mapping and journal",function()
    local profiles,receipts=store(),store()
    profiles.records.user_321={receiptSequence=1,pendingReceipt={id="old",productId=9,sequence=1,balance="gleams",amount=100},rewards={gleams=50,ownedCosmetics={["title.gleamkeeper"]=true}}}
    assert(Journal.process(profiles,receipts,Rules,{PlayerId=321,ProductId=9,PurchaseId="old"},{id=9,balance="gleams",amount=100}))
    local w=Rules.read(profiles.records.user_321.rewards)
    assert(w.legacyGleams==150 and w.gleams==0 and w.ownedCosmetics["title.gleamkeeper"])
end)
test("out-of-order performance saves and retried transforms are monotonic",function()
    local db=store()
    for _,r in {run(1,37.5),run(1,50),run(1,20),run(1,20)} do
        db:UpdateAsync("user_1",function(old)
            local record=Progress.merge(old,{highest=1,completed={[1]=true},skipped={}},Registry)
            local w=Rules.read(record.rewards);Score.applyPending(w,{r});record.rewards=w;return record
        end)
    end
    local w=Rules.read(db.records.user_1.rewards)
    assert(w.gleams==91 and w.performance.levels["1"].bestMs==20000)
end)
test("future 30-level fixture grants and permanently retains chapter mastery",function()
    local module=SS.ParallaxPerformanceScore:Clone()
    local source=module.Source
    local old='local Registry=require(Replicated.ParallaxLevelRegistry)'
    local a,b=source:find(old,1,true);assert(a)
    module.Source=source:sub(1,a-1)..'local Registry={} for id=1,30 do table.insert(Registry,{id=id,available=true}) end'..source:sub(b+1)
    module.Parent=SS
    local ok,issue=pcall(function()
        local future=require(module)
        local w=Rules.read(nil)
        for id=1,10 do future.applyPending(w,{run(id,1)}) end
        assert(w.gleams==1000 and w.ownedSpheres["sphere.mastery1.v2"])
        assert(Rules.equip(w,"sphere.mastery1.v2"))
        local result=future.read(copy(w.performance))
        assert(result.total==1000)
        for id=11,30 do future.applyPending(w,{run(id,1)}) end
        assert(w.gleams==3000 and w.ownedSpheres["sphere.mastery2.v2"] and w.ownedSpheres["sphere.mastery3.v2"])
        assert(w.ownedSpheres["sphere.aurora.v1"] and not w.ownedSpheres["sphere.premium1.v2"])
    end)
    module:Destroy();assert(ok,issue)
end)
test("Operations retry after a lost response cannot duplicate score or unlocks",function()
    local Operations=require(SS.ParallaxLiveOperations)
    local db=store()
    db.records.user_321=Progress.merge(nil,{highest=1,completed={[1]=true},skipped={},tutorials={}},Registry)
    local d={stage=1,canSave=true,progress=Progress.read(db.records.user_321),wallet=Rules.read(nil),gleamPending={one=run(1,37.5)}}
    local ops=setmetatable({context={store=db,levels=Registry,state=function() return d end,saveDelta=function() end}},Operations)
    function ops:alert() end
    db.after=1
    local _,_,_,retry=ops:change({UserId=321},d,function()return false end)
    assert(retry and Rules.read(db.records.user_321.rewards).gleams==60)
    db.after=nil
    ops:change({UserId=321},d,function()return false end)
    assert(d.wallet.gleams==60 and next(d.gleamPending)==nil)
    d.gleamPending.two=run(1,20)
    ops:change({UserId=321},d,function()return false end)
    assert(d.wallet.gleams==91 and Rules.read(db.records.user_321.rewards).gleams==91)
end)
test("new Gleams checkout is blocked before any marketplace request",function()
    local Operations=require(SS.ParallaxLiveOperations)
    local offer=Products.gleamPacks[1]
    local ops=setmetatable({options={[offer.key]=offer}},Operations)
    assert(ops:prompt({}, {}, offer.key)=="IQ is earned through eligible level performance.")
end)
return {passed=#passed,cases=passed,productionDataAccess=false,nativePurchases=false}
