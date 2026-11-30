-- PP-DUO-001: three real network clients, fixture-driven protocol/physics QA.
-- Install only with Duo.server.fixture and Duo.client.fixture, Ephemeral profile.
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local Test=game:GetService("StudioTestService")
local probe=ServerStorage:WaitForChild("ParallaxDuoTest",30)
local remote=Storage:WaitForChild("ParallaxDuoTestClient",30)
local O=require(Storage.Continuous.Orientation)
local results={kind="three real Studio clients; scripted setup/intent",checks={},measurements={}}
local function check(name,ok,detail)
    table.insert(results.checks,{name=name,passed=ok==true,detail=detail})
    print("[PP-DUO-001]",name,ok,detail)
end
local function call(p,action,arg) return remote:InvokeClient(p,action,arg) end
local function state() return probe:Invoke("snapshot") end
local function command(action,p,role) return probe:Invoke(action,{player=p.Name,role=role}) end
local function awaitCondition(fn,seconds)
    local deadline=os.clock()+seconds
    repeat if fn() then return true end;task.wait(.1) until os.clock()>deadline
    return false
end
local function equal(a,b)
    if type(a)~=type(b) then return false end
    if type(a)~="table" then return a==b end
    for k,v in a do if k~="lastPlayed" and not equal(v,b[k]) then return false end end
    for k in b do if k~="lastPlayed" and a[k]==nil then return false end end
    return true
end
task.delay(210,function() Test:EndTest({error="Duo scenario timeout",partial=results}) end)
local ok,issue=xpcall(function()
    local deadline=os.clock()+60
    repeat task.wait(.2) until #Players:GetPlayers()==3 or os.clock()>deadline
    local a,b,c=Players:FindFirstChild("Player1"),Players:FindFirstChild("Player2"),Players:FindFirstChild("Player3")
    assert(a and b and c,"Three network clients required")
    repeat task.wait(.2) until a:GetAttribute("ParallaxJoinGateReleased") and b:GetAttribute("ParallaxJoinGateReleased") and c:GetAttribute("ParallaxJoinGateReleased")
    local baseline=state()
    local function pair(pathfinder)
        command("setup",a,"Pilot");command("setup",pathfinder,"Pathfinder")
        assert(command("reserve",a,"Pilot"));assert(command("reserve",pathfinder,"Pathfinder"))
        task.wait(3.6)
        assert(state().members[a.Name],"Pair did not start")
    end
    command("setup",a,"Pilot");check("single pod waiting",command("reserve",a,"Pilot") and state().reservations[a.Name]=="Pilot")
    check("duplicate role reservation rejected",not command("reserve",a,"Pathfinder"))
    command("setup",c,"Pilot");check("same pod contention rejected",not command("reserve",c,"Pilot"))
    command("setup",b,"Pathfinder");command("reserve",b,"Pathfinder");task.wait(.5)
    command("setup",b,"Pilot");task.wait(.3)
    check("leaving pod cancels countdown",state().members[a.Name]==nil and state().reservations[b.Name]==nil)
    command("release",a);check("cancel releases reservation",state().reservations[a.Name]==nil)
    pair(b)
    local sa,sb=call(a,"state"),call(b,"state")
    check("explicit roles and one shared subject",sa.session.role=="Pilot" and sb.session.role=="Pathfinder" and sa.subject==b.UserId and sb.subject==b.UserId)
    check("only pilot sphere enabled",sa.sphereEnabled and not sb.sphereEnabled)
    check("Solo tutorial suppressed without completion",not sa.tutorial and not sb.tutorial)
    local before=state();local session=before.members[a.Name]
    local packet={id=session.id,epoch=session.epoch,subjectId=b.UserId,character=b.Character,sequence=10000,action="GravityMove",value=Vector3.xAxis}
    probe:Invoke("raw",{player=a.Name,action="Input",packet=packet})
    packet.action="Sphere";probe:Invoke("raw",{player=b.Name,action="Input",packet=packet})
    packet.epoch="stale";probe:Invoke("raw",{player=a.Name,action="Input",packet=packet})
    packet.epoch=session.epoch;packet.character=a.Character;probe:Invoke("raw",{player=a.Name,action="Input",packet=packet})
    packet.character=b.Character;probe:Invoke("raw",{player=c.Name,action="Input",packet=packet})
    check("wrong role and stale/foreign targets rejected",state().audit.roleRejected>=2 and state().audit.staleRejected>=3)
    call(a,"watch",c.UserId);call(a,"control",{action="Request",id=c.UserId});task.wait(.2)
    check("conflicting Guide/Watch rejected",not call(a,"state").role and not call(a,"state").watch)
    call(a,"commerce",{action="Hint",first=1,second=1});call(b,"commerce",{action="Skip",first=1});task.wait(.2)
    check("Hint Tickets and Skip credits unchanged",state().players[a.Name].wallet.tickets==before.players[a.Name].wallet.tickets and state().players[b.Name].wallet.skips==before.players[b.Name].wallet.skips)
    for _,surface in {{"floor",CFrame.identity},{"wall",CFrame.Angles(0,0,math.pi/2)},{"ceiling",CFrame.Angles(math.pi,0,0)},{"diagonal",CFrame.Angles(0,0,math.pi/4)}} do
        local name,frame=table.unpack(surface)
        task.wait(.35)
        assert(call(a,"rotate",frame),"Rotation fixture could not begin")
        task.wait(.25)
        probe:Invoke("surface",{player=b.Name,frame=CFrame.new(0,20,60)*frame})
        task.wait(.9)
        local root=b.Character.HumanoidRootPart
        local at=root.Position;local began=call(a,"begin",Vector2.zero)
        task.wait(.4)
        local held=state();local drift=(root.Position-at).Magnitude
        local va,vb=call(a,"state"),call(b,"state")
        results.measurements[name]={drift=drift,upError=(held.players[b.Name].up-frame.UpVector).Magnitude,
            cameraPositionError=(va.pose.Position-vb.pose.Position).Magnitude,cameraAngleError=O.angle(va.pose.Rotation,vb.pose.Rotation)}
        check(name.." physical hold (staged surface)",began and held.players[b.Name].holding and drift<.7 and (held.players[b.Name].up-frame.UpVector).Magnitude<.02)
        if name=="floor" then
            call(b,"forge",{action="MoveJump"});call(b,"forge",{action="GravityMove",value=Vector3.xAxis});task.wait(.15)
            check("held movement/jump never queued",state().players[b.Name].jump==nil and state().players[b.Name].move==nil)
            call(b,"settings",true);task.wait(.25)
            check("Pathfinder menu cancels Pilot hold",not state().players[b.Name].holding and not call(a,"state").dragging)
            call(b,"settings",false)
        else call(a,"finish",true) end
    end
    call(b,"leave");task.wait(.5)
    check("either role leaves and restores both",next(state().members)==nil and not state().players[a.Name].anchored and not state().players[b.Name].anchored)
    if workspace:FindFirstChild("DuoHoldFixture") then workspace.DuoHoldFixture:Destroy() end
    pair(b)
    call(a,"rotate",CFrame.fromAxisAngle(Vector3.yAxis,math.rad(-27)));task.wait(.4)
    check("Duo optical alignment authorizes only shared body",b.Character.HumanoidRootPart.CollisionGroup=="ParallaxContinuous1" and c.Character.HumanoidRootPart.CollisionGroup=="ParallaxContinuous0")
    local room=workspace.ParallaxRooms.SharedStage1
    local goal=room.GoalPad.Position
    call(b,"walkTo",room.NearFragment.Position);call(b,"walkTo",goal);task.wait(.5)
    local cleared=state()
    check("real supported First Alignment clear grants no Solo completion",(cleared.audit.completed or 0)==1 and next(cleared.members)==nil and not cleared.players[a.Name].progress.completed[1] and not cleared.players[b.Name].progress.completed[1],cleared.lastEnd and cleared.lastEnd.reason)
    results.measurements.clear=cleared.lastEnd
    pair(b)
    check("repeat pairing and hold",call(a,"begin",Vector2.zero)==true)
    call(a,"leave");task.wait(.5)
    check("leaving during hold removes both proxies",not call(a,"state").proxy and not call(b,"state").proxy)
    pair(b);b.Character.Humanoid.Health=0;task.wait(3)
    check("death/respawn revokes Duo and restores Solo",next(state().members)==nil and state().players[a.Name].stage==0 and state().players[b.Name].stage==0 and b.Character.Humanoid.Health>0)
    local final=state();local unchanged=true
    for name,data in final.players do
        local old=baseline.players[name]
        if not equal(data.progress,old.progress) or not equal(data.wallet.performance,old.wallet.performance) or data.wallet.gleams~=old.wallet.gleams then unchanged=false end
    end
    check("all Solo progression and performance records unchanged",unchanged)
    call(a,"watch",c.UserId);task.wait(.3)
    check("ordinary Watch after Duo",call(a,"state").watch==c.UserId)
    call(a,"control",{action="Stop"});task.wait(.2)
    call(a,"control",{action="Request",id=c.UserId});task.wait(.2);call(c,"control",{action="Accept",id=a.UserId});task.wait(.4)
    check("ordinary Guide after Duo",call(a,"state").role=="Owner" and call(c,"state").role=="Driver")
    call(c,"control",{action="Stop"});task.wait(.3)
    command("setup",a,"Pilot");command("setup",b,"Pathfinder");command("reserve",a,"Pilot");command("reserve",b,"Pathfinder");task.wait(.5)
    call(b,"disconnect")
    local bLeft=awaitCondition(function() return b.Parent~=Players end,8)
    check("network disconnect during countdown releases pod",bLeft and state().members[a.Name]==nil and state().reservations[b.Name]==nil and state().reservations[a.Name]=="Pilot")
    command("release",a);pair(c)
    call(c,"disconnect")
    local cLeft=awaitCondition(function() return c.Parent~=Players and next(state().members)==nil end,8)
    check("network disconnect during gameplay restores survivor",cLeft and state().players[a.Name].stage==0 and not state().players[a.Name].anchored)
    results.audit=state().audit
end,debug.traceback)
if not ok then results.error=tostring(issue) end
results.passed=ok
for _,entry in results.checks do if not entry.passed then results.passed=false end end
Test:EndTest(results)
