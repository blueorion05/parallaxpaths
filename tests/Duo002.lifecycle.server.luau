-- Memory-only real-client lifecycle checks. Requires Duo002 fixtures.
local P=game.Players
local probe=game.ServerStorage.ParallaxDuo002Test
local remote=game.ReplicatedStorage.ParallaxDuo002Client
local results={kind="Real multiplayer server; scripted setup and remote intent",checks={}}
local function check(name,ok,detail)
    table.insert(results.checks,{name=name,passed=ok==true,detail=detail})
    print("[PP-DUO-002]",name,ok)
end
local function state()return probe:Invoke("snapshot")end
local function same(a,b)
    if type(a)~=type(b)then return false end
    if type(a)~="table"then return a==b end
    for k,v in a do if k~="lastPlayed" and not same(v,b[k])then return false end end
    for k in b do if k~="lastPlayed" and a[k]==nil then return false end end
    return true
end
local function command(action,p,role)return probe:Invoke(action,{player=p.Name,role=role})end
local function call(p,a,v)return remote:InvokeClient(p,a,v)end
local function await(fn,seconds)
    local deadline=os.clock()+(seconds or 10)
    repeat if fn()then return true end;task.wait(.1)until os.clock()>deadline
    return false
end
local function restored()
    local s=state()
    return next(s.members)==nil and s.focusCount==0 and s.players.Player1.stage==0 and s.players.Player2.stage==0
        and not s.players.Player1.anchored and not s.players.Player2.anchored
        and not s.players.Player1.holdConstraint and not s.players.Player2.holdConstraint
end
local ok,issue=xpcall(function()
    local a,b,c=P.Player1,P.Player2,P.Player3
    command("trial",b);task.wait(.2)
    b.Character.Humanoid:EquipTool(b.Backpack:FindFirstChild("Dual Coil"));task.wait(.3)
    check("memory-only Dual trial has ordinary Solo movement benefit",state().players.Player2.speed==24 and state().players.Player2.jumpMultiplier==1.2)
    local baseline=game.HttpService:JSONDecode(game.HttpService:JSONEncode(state()))
    command("pod",a,"Pilot");task.wait(.3)
    local reserved=state();check("walk-in uses reversible hold without anchoring",reserved.reservations.Player1=="Pilot" and reserved.players.Player1.holdConstraint and not reserved.players.Player1.anchored)
    command("pod",c,"Pilot");task.wait(.2)
    check("same-pod contention retains original owner",state().reservations.Player1=="Pilot" and state().reservations.Player3==nil)
    probe:Invoke("pose",{player=c.Name,pose=CFrame.new(-720,3,42),reset=true})
    command("pod",b,"Pathfinder");task.wait(.4);call(a,"leave");task.wait(.1)
    command("pod",a,"Pilot");task.wait(.2)
    check("immediate re-entry is guarded",state().reservations.Player1==nil)
    probe:Invoke("pose",{player=a.Name,pose=CFrame.new(-720,3,42),reset=true})
    task.wait(3)
    check("Exit interrupts countdown and restores movement",next(state().members)==nil and not state().players.Player1.holdConstraint and state().reservations.Player2=="Pathfinder")
    command("pod",a,"Pilot");task.wait(.4);command("kill",a);task.wait(3.2)
    check("queued death cancels countdown",next(state().members)==nil and state().reservations.Player1==nil and not state().players.Player1.anchored)
    call(b,"leave");task.wait(2.7)
    command("pod",a,"Pilot");command("pod",c,"Pathfinder");task.wait(.4);call(c,"disconnect")
    task.wait(3.3)
    check("queued disconnect cancels countdown",P:FindFirstChild("Player3")==nil and next(state().members)==nil and state().reservations.Player1=="Pilot")
    call(a,"leave");task.wait(2.7)
    local function pair()
        command("pod",a,"Pilot");command("pod",b,"Pathfinder")
        assert(await(function()local s=state().members.Player1;return s and s.phase=="Playing"end,15),"Pair did not become playable")
    end
    pair();local fresh=state();local id=fresh.members.Player1.id
    check("new session begins at zero with a playable server clock",fresh.members.Player1.checkpoint==0 and fresh.members.Player1.elapsed<1 and fresh.players.Player2.position.X<6020)
    check("paid movement benefit disabled while Duo retains trial",fresh.players.Player2.speed==16 and fresh.players.Player2.jumpMultiplier==1 and fresh.players.Player2.wallet.trial.Dual==baseline.players.Player2.wallet.trial.Dual)
    call(a,"watch",b.UserId);call(a,"control",{action="Request",id=b.UserId});call(a,"commerce",{action="Hint",first=1,second=1});call(b,"commerce",{action="Skip",first=1});task.wait(.2)
    local isolated=state()
    check("Guide Watch Hint and Skip remain isolated",not isolated.players.Player1.guide and not isolated.players.Player1.watch and isolated.players.Player1.wallet.tickets==baseline.players.Player1.wallet.tickets and isolated.players.Player2.wallet.skips==baseline.players.Player2.wallet.skips)
    local cleared=game.ServerStorage.Duo002Driver:Invoke(1)
    check("final authored builder physically clears first checkpoint",cleared.members.Player1.checkpoint==1)
    local before=state();command("kill",b)
    assert(await(function()local s=state().members.Player1;return s and s.phase=="Playing" and s.epoch~=before.members.Player1.epoch end,12),"Checkpoint recovery failed")
    local recovered=state()
    check("death keeps GUID and checkpoint and continues clock",recovered.members.Player1.id==id and recovered.members.Player1.checkpoint==1 and recovered.members.Player1.elapsed>before.members.Player1.elapsed and recovered.members.Player1.deaths==1)
    check("checkpoint recovery restores floor gravity",recovered.players.Player2.up:Dot(Vector3.yAxis)>.99 and math.abs(recovered.players.Player2.position.X-6112)<4)
    -- Explicitly staged ceiling pose is a recovery fixture, never a clear.
    call(a,"rotate",CFrame.Angles(math.pi,0,0))
    probe:Invoke("pose",{player=b.Name,pose=CFrame.new(6534,81.35,0),reset=true});task.wait(.15);command("kill",b)
    assert(await(function()local s=state().members.Player1;return s and s.phase=="Playing" and s.deaths==2 end,12),"Ceiling recovery failed")
    check("staged ceiling death restores valid checkpoint view",state().players.Player2.up:Dot(Vector3.yAxis)>.99 and state().members.Player1.checkpoint==1 and not call(a,"state").proxy)
    check("wrong order duplicate and direct finish rejected",probe:Invoke("wrongCheckpoint",{index=10})==false and probe:Invoke("wrongCheckpoint",{index=1})==false)
    probe:Invoke("pose",{player=b.Name,pose=CFrame.new(7191,62.65,0)})
    check("full-course coordinate warp invalidates attempt",await(restored,4))
    pair();check("fresh run discards previous checkpoints",state().members.Player1.checkpoint==0)
    b:LoadCharacter();check("unexpected character replacement cleans both grants",await(restored,8))
    pair();local count=state().audit.ended or 0
    task.spawn(function()call(a,"leave")end);task.spawn(function()call(b,"leave")end)
    assert(await(restored,5));task.wait(.2)
    check("simultaneous leave is idempotent",state().audit.ended==count+1)
    check("independent sphere control restored",call(a,"begin",Vector2.zero)==true);call(a,"finish",true)
    call(a,"watch",b.UserId);task.wait(.3);check("ordinary Watch works after Duo",call(a,"state").watch==b.UserId)
    call(a,"control",{action="Stop"});task.wait(.2)
    call(a,"control",{action="Request",id=b.UserId});task.wait(.3);call(b,"acceptGuide");task.wait(.4)
    check("ordinary consented Guide works after Duo",state().players.Player1.guide and state().players.Player2.guide)
    call(a,"control",{action="Stop"});task.wait(.3)
    local final=state()
    check("Solo progress IQ and best records unchanged",same(final.players.Player1.progress,baseline.players.Player1.progress)and same(final.players.Player2.progress,baseline.players.Player2.progress)
        and same(final.players.Player1.wallet.performance,baseline.players.Player1.wallet.performance)and same(final.players.Player2.wallet.performance,baseline.players.Player2.wallet.performance))
    pair();call(a,"stopCamera")
    check("lost camera controller cleans both grants",await(restored,8) and not call(b,"state").proxy)
    pair();call(b,"disconnect")
    check("active disconnect returns remaining player safely",await(function()local s=state();return P:FindFirstChild("Player2")==nil and next(s.members)==nil and s.focusCount==0 and s.players.Player1.stage==0 and not s.players.Player1.anchored end,8))
end,debug.traceback)
if not ok then results.error=tostring(issue)end
results.passed=ok
for _,c in results.checks do if not c.passed then results.passed=false end end
workspace:SetAttribute("Duo002Lifecycle",game.HttpService:JSONEncode(results))
