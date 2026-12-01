-- Installed only under ServerStorage.UnitTest.Cases for Ephemeral verification.
return function(t)
    local S=game.ServerScriptService
    local R=require(S.ParallaxDuoRecords)
    local Storage=require(S.ParallaxDuoStorage)
    local C=require(S.ParallaxDuoCompetition)
    local e=t.expect
    local function run(n,a,b,ms,stamp,deaths)
        local value={id=string.format("00000000-0000-4000-8000-%012d",n),pilot=a or 101,pathfinder=b or 202,
            ms=ms or 120000,finished=stamp or 1796032800,deaths=deaths or 0,season=R.season}
        value.team=R.team(value.pilot,value.pathfinder);value.week=R.week(value.finished);return value
    end
    -- Team identity must survive swapped controls.
    t.test("immutable pair identity survives role reversal",function()e.equal(R.team(101,202),R.team(202,101));e.throws(function()R.team(1,1)end)end)
    -- Full course results belong to exactly one Monday UTC partition.
    t.test("UTC rollover isolates old-week delayed writes",function()
        local m=Storage.memory();local c=C.new(m);local a=run(1);local _,_,boundary=R.week(a.finished)
        a.finished=boundary-1;a.week=R.week(a.finished);local b=run(2,101,202,130000,boundary)
        c:submit(b);c:submit(a)
        e.equal(c:top("Weekly",a.week)[1].ms,120000);e.equal(c:top("Weekly",b.week)[1].ms,130000)
        e.equal(c:partner(101,202).best.ms,120000)
    end)
    -- Slower legitimate replays remain latest without worsening the best.
    t.test("slower replay retains best and updates latest",function()
        local c=C.new(Storage.memory());c:submit(run(1));local result=c:submit(run(2,202,101,150000,1796032805,2))
        e.equal(result.bestMs,120000);e.falsy(result.improved);e.equal(c:partner(101,202).latest.deaths,2)
    end)
    -- A faster result reports improvement and updates projections.
    t.test("faster replay updates canonical and index",function()
        local c=C.new(Storage.memory());c:submit(run(1));local r=c:submit(run(2,202,101,100001,1796032805))
        e.equal(r.improvementMs,19999);e.truthy(r.improved);e.equal(c:top("All-Time")[1].ms,100001)
    end)
    -- Unique teams occupy one row each, independent of usernames.
    t.test("two pairs rank in integer millisecond order",function()
        local c=C.new(Storage.memory());c:submit(run(1,101,202,100001));c:submit(run(2,101,303,100000))
        local rows=c:top("All-Time");e.equal(#rows,2);e.equal(rows[1].team,"101_303");e.equal(rows[2].ms,100001)
    end)
    -- Repeated finish delivery cannot duplicate entitlements or rows.
    t.test("duplicate completion is idempotent across backend restart",function()
        local m=Storage.memory();local c=C.new(m);local a=run(1);c:submit(a);C.new(m):submit(a)
        e.equal(#c:top("All-Time"),1);e.equal(c.rewards:GetAsync("101").orbitRun,a.id)
        local forged=table.clone(a);forged.ms=1;e.throws(function()c:submit(forged)end)
    end)
    -- Concurrency-safe minima must withstand a stale update callback being rerun.
    t.test("concurrent server improvements commute",function()
        local m=Storage.memory();local c=C.new(m);local other=C.new(m);c:submit(run(1))
        local function conflict(name,key)
            if name=="Teams"and key=="101_202"then other:submit(run(3,202,101,90000,1796032810))else m.beforeCommit=conflict end
        end
        m.beforeCommit=conflict
        c:submit(run(2,101,202,100000,1796032805))
        e.equal(c:partner(101,202).best.ms,90000);e.equal(c:top("All-Time")[1].ms,90000)
    end)
    -- Each write interruption must be recoverable through retry/durable outbox.
    for step=1,11 do t.test("storage interruption "..step.." recovers without losing either reward",function()
        local m=Storage.memory();local c=C.new(m);local a=run(1);m.failAt.update=step
        pcall(c.submit,c,a);m.failAt={};C.new(m):repair(50);c:submit(a)
        e.equal(c:partner(101,202).best.ms,120000);e.truthy(c.rewards:GetAsync("101").orbit);e.truthy(c.rewards:GetAsync("202").perfect)
        e.truthy(c.journal:GetAsync(a.id).delivered);e.equal(#c:top("All-Time"),1)
    end)end
    -- A canonical commit with a failed ordered write is discoverable after shutdown.
    t.test("outbox repairs partial index and offline entitlement delivery",function()
        local m=Storage.memory();local c=C.new(m);m.failAt.update=5;local a=run(1)
        e.throws(function()c:submit(a)end);e.truthy(c.journal:GetAsync(a.id));m.failAt={}
        C.new(m):repair(5);e.equal(c:top("All-Time")[1].ms,a.ms);e.truthy(c.rewards:GetAsync("202").orbit)
    end)
    -- A mismatched projection must never silently appear as a verified rank.
    t.test("reader detects and repairs a stale ordered projection",function()
        local m=Storage.memory();local c=C.new(m);c:submit(run(1));m.data.All["101_202"]=130000
        local rows,repair=c:top("All-Time");e.truthy(repair);e.equal(#rows,0);e.equal(c:top("All-Time")[1].ms,120000)
    end)
    -- Both roles can be earned with different partners.
    t.test("role mastery spans partners and grants each participant fairly",function()
        local c=C.new(Storage.memory());c:submit(run(1,101,202));c:submit(run(2,303,101))
        e.truthy(c.rewards:GetAsync("101").linked);e.falsy(c.rewards:GetAsync("202").linked);e.truthy(c.rewards:GetAsync("303").orbit)
    end)
    -- Deaths affect only deathless achievement, never ordinary rank eligibility.
    t.test("ordinary deaths remain ranked without granting deathless",function()
        local c=C.new(Storage.memory());c:submit(run(1,101,202,180000,1796032800,3))
        e.equal(#c:top("All-Time"),1);e.falsy(c.rewards:GetAsync("101").perfect);e.truthy(c.rewards:GetAsync("202").orbit)
    end)
    -- Independent reward delivery must preserve bought and IQ cosmetics.
    t.test("Duo overlay preserves Solo and purchased entitlements",function()
        local wallet={ownedSpheres={["sphere.premium1.v2"]=true,["sphere.amber.v1"]=true},ownedCosmetics={["title.trailblazer"]=true},tickets=7}
        R.apply(wallet,{orbit=true,linked=true});e.truthy(wallet.ownedSpheres["sphere.premium1.v2"]);e.truthy(wallet.ownedSpheres["sphere.amber.v1"]);e.equal(wallet.tickets,7);e.truthy(wallet.ownedCosmetics[R.title])
    end)
    -- Exact pair lookup does not depend on ranking inside Top 50.
    t.test("partner lookup includes unranked pairs and reversed roles",function()
        local c=C.new(Storage.memory());for i=1,55 do c:submit(run(i,101,1000+i,100000+i))end
        e.equal(#c:top("All-Time",nil,50),50);e.equal(c:partner(1055,101).best.ms,100055)
        e.equal(#c:top("All-Time",nil,20,101),20)
    end)
    -- Missing identities and empty storage are ordinary empty states.
    t.test("empty ranks and missing partner history return safely",function()
        local c=C.new(Storage.memory());e.equal(#c:top("All-Time"),0);e.equal(c:partner(101,202),nil)
    end)
    -- Studio must not obtain a production storage adapter.
    t.test("Studio storage is memory-only",function()e.truthy(Storage.open().memory)end)
    -- Timing and completion proof originate on the server.
    t.test("unfinished course and malformed timing cannot verify",function()
        local Run=require(S.ParallaxDuoRun);local r=Run.new(nil,{})
        e.falsy(r:verified());e.falsy(R.valid({id="forged",ms=1}));r:begin(10);e.throws(function()r:begin(11)end)
    end)
    -- Current identity lookup may fail or change without changing the stored team.
    t.test("identity outages and changed usernames preserve UserId identity",function()
        local Service=require(S.ParallaxDuoCompetitionService)
        local reader=setmetatable({names={},nameLookup=function()error("Identity outage")end},Service)
        local rows={{users={101,202}}};reader:identities(rows);e.equal(rows[1].names[1],"User 101")
        reader.nameLookup=function()return {{Id=101,Username="CurrentUsername"},{Id=202,Username="ChangedName"}}end
        reader:identities(rows);e.equal(rows[1].names[1],"CurrentUsername");e.equal(rows[1].users[1],101)
        reader.names[101].at=-10000;reader.nameLookup=function()return {{Id=101,Username="RenamedAgain"}}end
        reader:identities(rows);e.equal(rows[1].names[1],"RenamedAgain")
    end)
    -- Friends coverage must come from reliable user indexes, beyond the global Top 50.
    t.test("bounded Friends sample finds teams outside the global page",function()
        local Service=require(S.ParallaxDuoCompetitionService)
        local c=C.new(Storage.memory());for i=1,55 do c:submit(run(i,900,1000+i,100000+i))end
        c:submit(run(56,101,202,900000));c:submit(run(57,303,404,800000))
        local reader=setmetatable({backend=c,names={},cache={},friendLookup=function()return {GetCurrentPage=function()return {{Id=303}}end}end,
            nameLookup=function()return {}end},Service)
        local value=reader:query({UserId=101},"Friends")
        e.equal(#value.rows,2);e.equal(value.rows[1].team,"303_404");e.equal(value.rows[2].team,"101_202")
        e.truthy(value.coverage:find("Sample",1,true))
    end)
    -- A repaired receipt must still report its original comparison and unlocks.
    t.test("delivery retry preserves victory comparison and first rewards",function()
        local m=Storage.memory();local c=C.new(m);c:submit(run(1,101,202,140000))
        local a=run(2,202,101,120000);m.failAt.remove=(m.calls.remove or 0)+1
        e.throws(function()c:submit(a)end);m.failAt={};c:repair(50);local result=c:submit(a)
        e.equal(result.previousMs,140000);e.equal(result.improvementMs,20000);e.truthy(result.improved)
        e.equal(result.rewards["101"].linkedRun,a.id)
    end)
end
