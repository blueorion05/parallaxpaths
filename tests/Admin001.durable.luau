-- Real storage integration, ONLY a fresh isolated QA scope. No normal player keys/stores.
local Test=game:GetService("StudioTestService")
local args=Test:GetTestArgs()
assert(game:GetService("RunService"):IsStudio() and type(args)=="table" and args.admin001==true)
assert(type(args.scope)=="string" and args.scope:match("^qa_[%x%-]+$") and #args.scope<50)
local DSS=game:GetService("DataStoreService")
local S=game.ServerScriptService
local Tx=require(S.ParallaxAdminTransactions)
local Actions=require(S.ParallaxAdminActions)
local Rules=require(S.ParallaxRewardRules)
local State=require(S.ParallaxAdminState)
local Progress=require(S.ParallaxProgression)
local profile=DSS:GetDataStore("ParallaxPaths_QA_Admin001_Profiles_v1",args.scope)
local journal=DSS:GetDataStore("ParallaxPaths_QA_Admin001_Journal_v1",args.scope)
local results={scope=args.scope,phase=args.phase,checks={}}
local function check(name,v)table.insert(results.checks,{name=name,passed=v==true});assert(v,name)end
local function change(_,_,fn)
    local accepted,message,proof
    local ok,r=pcall(function()return profile:UpdateAsync("synthetic_202",function(old)
        local record=Progress.merge(old,Progress.read(old),{})
        local wallet=Rules.read(record.rewards)
        accepted,message,proof=fn(record,wallet)
        if not accepted then return nil end
        wallet.revision+=1;record.rewards=wallet;return record
    end)end)
    if not ok then return false,"Unavailable",nil,true end
    return accepted,message,proof
end
local tx=Tx.new(journal,change)
local entries={
    {id="00000000-0000-4000-8000-000000000001",action="IQAdd",value=37},
    {id="00000000-0000-4000-8000-000000000002",action="Tickets",value=3},
    {id="00000000-0000-4000-8000-000000000003",action="Sphere",key="sphere.twinorbit.v1"},
    {id="00000000-0000-4000-8000-000000000004",action="Title",key="title.linkedminds"},
}
local ok,issue=xpcall(function()
    if args.phase=="write" then
        for _,v in entries do
            local en={id=v.id,action=v.action,at=args.at,admin=101,target=202,reason="Isolated QA durability verification",fingerprint=args.scope..v.id,
                args={value=v.value,key=v.key}}
            local r=tx:commit(en,{}, {},function(record,wallet)return Actions.reduce(en,record,wallet)end)
            check(v.action.." real isolated durable commit",r.status=="Committed")
        end
    else
        local r=profile:GetAsync("synthetic_202");assert(r,"Isolated record missing in fresh server")
        local w=Rules.read(r.rewards)
        check("fresh server restores effective IQ",State.iq(w)==37)
        check("earned Solo evidence remains empty",w.performance.total==0 and next(w.performance.levels)==nil)
        check("fresh server restores promotional tickets",State.tickets(w)==3 and w.tickets==0)
        check("fresh server restores Twin Orbit promotional source",State.owns(w,"Sphere","sphere.twinorbit.v1") and not w.ownedSpheres["sphere.twinorbit.v1"])
        check("fresh server restores Linked Minds promotional source",State.owns(w,"Title","title.linkedminds"))
        local en={id=entries[1].id,action="IQAdd",at=args.at,admin=101,target=202,reason="Isolated QA durability verification",fingerprint=args.scope..entries[1].id,args={value=37}}
        check("fresh server same-ID retry confirmed",tx:commit(en,{}, {},function(record,wallet)return Actions.reduce(en,record,wallet)end).status=="Committed")
        check("fresh server same-ID retry does not duplicate IQ",State.iq(Rules.read(profile:GetAsync("synthetic_202").rewards))==37)
        check("durable audit retains four original entries",#tx:recent("Owner",101,os.date("!%Y-%m",args.at))==4)
    end
end,debug.traceback)
results.passed=ok;results.error=not ok and tostring(issue)or nil
Test:EndTest(results)
