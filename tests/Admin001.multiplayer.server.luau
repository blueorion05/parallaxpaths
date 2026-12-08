local Players=game:GetService("Players")
local Test=game:GetService("StudioTestService")
local rpc=game.ReplicatedStorage.Admin001Client
local out={checks={},failures={}}
local function check(n,v)table.insert(out.checks,{name=n,passed=v==true});if not v then table.insert(out.failures,n)end end
local function await(fn,t)local endAt=os.clock()+(t or 8);repeat if fn()then return true end task.wait(.1)until os.clock()>endAt return false end
local function call(p,a,v)return rpc:InvokeClient(p,a,v)end
local function request(p,v,arg)task.wait(.8);return call(p,"request",{verb=v,packet=arg})end
local probe
local function snapshot(p)return probe:Invoke("snapshot",p)end
local function preview(p,action,target,value,key,prior)
    return request(p,"Preview",{action=action,target=target and target.UserId,value=value,key=key,prior=prior,reason="PP-ADMIN-001 isolated multiplayer QA"})
end
local function commit(p,r)task.wait(2.1);return request(p,"Commit",{id=r.id,confirm=true})end
task.delay(240,function()Test:EndTest({timeout=true,partial=out})end)
local ok,err=xpcall(function()
    assert(await(function()return #Players:GetPlayers()==3 and game.ServerStorage:FindFirstChild("Admin001Probe")end,90),"Three clients or probe missing")
    local ps=Players:GetPlayers();table.sort(ps,function(a,b)return a.Name<b.Name end)
    local owner,moderator,ordinary=table.unpack(ps);probe=game.ServerStorage.Admin001Probe
    probe:Invoke("identity",owner,moderator)
    task.wait(8)
    for _,p in ps do call(p,"join")end
    assert(await(function()return call(owner,"state").gate end,20),"Join gate not released")
    out.identities={owner=owner.UserId,moderator=moderator.UserId,ordinary=ordinary.UserId}
    check("configured owner receives server authority",request(owner,"Access").role=="Owner")
    check("moderator receives restricted authority",request(moderator,"Access").role=="Moderator")
    check("ordinary user has no admin GUI",not call(ordinary,"state").admin)
    check("ordinary forged remote fails closed",request(ordinary,"Preview",{action="Tickets",target=ordinary.UserId,value=50,reason="forged",admin=true}).status=="Forbidden")
    check("moderator cannot grant IQ",preview(moderator,"IQAdd",ordinary,100).status=="Rejected")
    check("moderator cannot kick owner",preview(moderator,"Kick",owner).status=="Rejected")
    check("owner cannot kick equally privileged self",preview(owner,"Kick",owner).status=="Rejected")
    check("malformed quantity rejected",preview(owner,"Tickets",ordinary,1.5).status=="Rejected")
    local v=preview(owner,"IQAdd",ordinary,125)
    check("preview authoritative before and after",v.status=="Preview" and v.preview.before.effectiveIQ==0 and v.preview.after.effectiveIQ==125)
    check("explicit confirmation required",request(owner,"Commit",{id=v.id}).status=="Rejected")
    local r=commit(owner,v);check("IQ add commits through real remote",r.status=="Committed")
    r=commit(owner,v);check("duplicate confirmation cannot apply twice",r.status=="Committed" and snapshot(ordinary).wallet.gleams==125)
    check("IQ adjustment leaves earned evidence intact",snapshot(ordinary).wallet.performance.earned==0)
    local original=v.id
    v=preview(owner,"IQDeduct",ordinary,25);check("IQ deduct",commit(owner,v).status=="Committed" and snapshot(ordinary).wallet.gleams==100)
    v=preview(owner,"IQSet",ordinary,200);check("IQ set",commit(owner,v).status=="Committed" and snapshot(ordinary).wallet.gleams==200)
    v=preview(owner,"Reverse",ordinary,nil,nil,original);check("IQ compensating reversal",commit(owner,v).status=="Committed" and snapshot(ordinary).wallet.gleams==75)
    v=preview(owner,"IQAdd",ordinary,1);probe:Invoke("earned",ordinary)
    check("concurrent earned IQ invalidates stale preview",commit(owner,v).status=="Rejected")
    probe:Invoke("seed",ordinary)
    v=preview(owner,"Tickets",ordinary,3);check("Hint Tickets commit",commit(owner,v).status=="Committed" and snapshot(ordinary).wallet.tickets==10)
    v=preview(owner,"Sphere",ordinary,nil,"sphere.twinorbit.v1");commit(owner,v);local grant=v.id
    v=preview(owner,"Reverse",ordinary,nil,nil,grant);commit(owner,v)
    check("grant reversal retains legitimate Twin Orbit",snapshot(ordinary).wallet.ownedSpheres["sphere.twinorbit.v1"]==true)
    v=preview(owner,"Title",ordinary,nil,"title.linkedminds");check("Linked Minds promotional title",commit(owner,v).status=="Committed" and snapshot(ordinary).wallet.ownedCosmetics["title.linkedminds"]==true)
    v=preview(owner,"Unlock",ordinary,4);check("unlock repair additive and non-scoring",commit(owner,v).status=="Committed" and snapshot(ordinary).progress.highestUnlocked>=4 and not snapshot(ordinary).progress.completed["4"])
    check("affected Studio target marked noncompetitive",snapshot(ordinary).test==true)
    local reloaded=probe:Invoke("reload",ordinary);check("online profile reload retains IQ and grants",reloaded.adminIQ~=0 and reloaded.ownedCosmetics["title.linkedminds"]==true)
    local inspected=request(owner,"Inspect",ordinary.UserId);check("live inspector includes earned and effective IQ",inspected.iq and inspected.iq.earnedIQ>0 and inspected.iq.adjustment~=0)
    local audit=request(owner,"Audit");check("owner sees durable-adapter mutation journal",#audit.rows>=9)
    check("moderator cannot see sensitive mutation history",#request(moderator,"Audit").rows==0)
    call(owner,"open");task.wait(1);local ui=call(owner,"state");out.desktop=ui
    check("panel opening blocks sphere and movement modal",ui.panel and ui.scrim)
    check("native Backpack remains available",ui.backpack==true)
    call(owner,"close");task.wait(1);ui=call(owner,"state");check("closing restores Solo presentation",not ui.panel and not ui.scrim and not snapshot(owner).panel)
    -- Use existing physical pod capture. No session or checkpoint fabrication.
    probe:Invoke("pod",owner,"Pilot");probe:Invoke("pod",moderator,"Pathfinder")
    assert(await(function()local s=snapshot(moderator);return s.member and s.member.state=="Playing"end,25),"Duo did not physically launch")
    local s=snapshot(owner).member;out.duoId=s.id;check("live Duo inspector identifies roles",s.pilot==owner.UserId and s.pathfinder==moderator.UserId)
    call(owner,"open");task.wait(1);check("panel opens during Duo and pauses input",call(owner,"state").panel and not snapshot(moderator).held)
    call(owner,"close");task.wait(1);check("closing preserves Duo role",call(owner,"state").duo.role=="Pilot")
    local recovery=preview(owner,"TestRecovery",moderator)
    check("Ephemeral recovery requires reasoned preview",recovery.status=="Preview")
    check("Ephemeral recovery uses existing lifecycle",commit(owner,recovery).status=="Completed")
    check("checkpoint recovery restores existing pair unranked",await(function()local recovered=snapshot(moderator).member;return recovered and recovered.id==out.duoId and recovered.state=="Playing" and recovered.rankInvalid and recovered.checkpoint==0 end,20))
    local records=request(owner,"Records",{view="All-Time"});check("read-only All-Time competition diagnostics",records.rows~=nil and records.pendingSample~=nil)
    task.wait(5.1)
    records=request(owner,"Records",{view="Weekly"});check("read-only Weekly competition diagnostics",records.rows~=nil and records.pendingSample~=nil)
    v=preview(owner,"EndDuo",moderator);check("safe end session commits",commit(owner,v).status=="Completed")
    check("Duo cleanup returns both bodies to Nexus",await(function()local a,b=snapshot(owner),snapshot(moderator);return not a.member and not b.member and a.stage==0 and b.stage==0 and not a.body and not b.body and not a.focus end))
    call(owner,"control",{action="Request",id=moderator.UserId});task.wait(.4);call(moderator,"control",{action="Accept",id=owner.UserId})
    check("Guide consent works after admin Duo cleanup",await(function()return snapshot(owner).guide and snapshot(moderator).guide end))
    call(moderator,"control",{action="Stop"});task.wait(.5)
    call(moderator,"control",{action="Watch",id=owner.UserId});check("Watch works after cleanup",await(function()return snapshot(moderator).watch end))
    call(moderator,"control",{action="Stop"});task.wait(.4)
    local modKick=preview(moderator,"Kick",ordinary);check("moderator can preview ordinary-player kick",modKick.status=="Preview")
    -- Real text filter availability is reported, not mocked.
    local announcement=preview(owner,"Announce",nil,nil,"PP ADMIN isolated Studio test")
    local announced=commit(owner,announcement);out.announcement=announced
    check("announcement fails closed or filters and sends",announced.status=="Completed" or (announced.status=="Rejected" and announced.message:find("filtering")))
    local kick=commit(moderator,modKick);out.kick=kick
    check("kick filtered success or explicit filter outage",kick.status=="Completed" or (kick.status=="Rejected" and kick.message:find("filtering")))
end,debug.traceback)
if not ok then out.error=tostring(err)end
out.passed=ok and #out.failures==0
Test:EndTest(out)
