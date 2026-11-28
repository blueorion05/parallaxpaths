-- Studio Edit or Server Play; deterministic doubles, never real badge awards or receipts.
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

test("returning nonowner retries on a new Player session", function()
    local b,c,p=fixture(); c.failOwn=true; b:join(p); c.queue[1]()
    c.failOwn=false
    b:join({UserId=p.UserId}); c.queue[2]()
    assert(c.award==1 and c.owns==4)
    b:join({UserId=p.UserId}); c.queue[3]()
    assert(c.award==1 and c.owns==5)
end)

test("uncertain award rechecks ownership before retrying", function()
    local b,c,p=fixture()
    function b.service:AwardBadgeAsync()
        c.award+=1; c.owned=true; error("response lost after award")
    end
    b:join(p); c.queue[1]()
    assert(c.award==1 and c.owns==2 and c.waits==1)
end)

test("false award result retries with two and four second backoff", function()
    local b,c,p=fixture(); local waits={}
    b.wait=function(seconds) table.insert(waits,seconds) end
    function b.service:AwardBadgeAsync() c.award+=1; return false end
    b:join(p); c.queue[1]()
    assert(c.award==3 and c.owns==3 and waits[1]==2 and waits[2]==4 and #waits==2)
end)

test("departure during service yield prevents later award", function()
    for _,method in {"UserHasBadgeAsync","GetBadgeInfoAsync"} do
        local b,c,p=fixture(); local original=b.service[method]
        b.service[method]=function(self,...) local result=original(self,...); c.left=true; return result end
        b:join(p); c.queue[1](); assert(c.award==0)
    end
end)

test("actual Studio default blocks every badge service call", function()
    assert(game:GetService("RunService"):IsStudio())
    local calls=0
    local trap=setmetatable({}, {__index=function() calls+=1; error("real API must not be reached") end})
    local b=Welcome.new(1732062848702578,{service=trap,spawn=function() calls+=1 end})
    b:join({UserId=123}); assert(calls==0)
end)

local Registry=require(S.ParallaxBadgeRegistry)
test("central registry exposes only Welcome; aliases retain IDs", function()
    local Config=require(S.ParallaxProductRegistry)
    assert(Registry.universeId==10772215833 and Registry.placeId==127176765363804)
    assert(Config.welcomeBadgeId==1732062848702578 and Config.currentBadgeId==0)
    local enabled=0
    for key,entry in Registry.entries do
        if entry.enabled then enabled+=1; assert(key=="Welcome")
        else assert(entry.id==0 and Registry.id(key)==0) end
    end
    assert(enabled==1 and Registry.id("unknown")==0)
end)

test("milestone rejects unlocks, skips, missing solves and truthy claims", function()
    local progress={highest=99,completed={},skipped={}}
    for id=1,12 do progress.skipped[id]=true end
    assert(not Registry.hasRequiredSolves("SolveTwelve",progress))
    for id=1,11 do progress.completed[id]=true; progress.skipped[id]=nil end
    assert(not Registry.hasRequiredSolves("SolveTwelve",progress))
    progress.completed[12]="true"
    assert(not Registry.hasRequiredSolves("SolveTwelve",progress))
    progress.completed[12]=true; progress.skipped[12]=nil
    assert(Registry.hasRequiredSolves("SolveTwelve",progress))
    assert(not Registry.hasRequiredSolves("Welcome",progress))
    assert(not Registry.hasRequiredSolves("SolveTwelve",nil))
end)

test("disabled milestone and Studio short-circuit without APIs", function()
    local Operations=require(S.ParallaxLiveOperations)
    local ops=setmetatable({context={levels={1,2,3,4,5}}},Operations)
    local data={progress={completed={}}}
    for id=1,12 do data.progress.completed[id]=true end
    ops:badge({UserId=123},data); assert(data.badgeChecked==nil)
end)

return {passed=#passed,cases=passed,realAwards=false,productionDataStores=false}
