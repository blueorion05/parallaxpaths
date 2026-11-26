-- Temporary Studio multiplayer scenario; not mapped by default.project.json.
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Test=game:GetService("StudioTestService")
local remote=Storage.ParallaxSyncTest
local O=require(Storage.Continuous.Orientation)
local results={checks={},failures={}}
local function check(name,ok,detail)
    table.insert(results.checks,{name=name,passed=ok==true,detail=detail})
    if not ok then table.insert(results.failures,name) end
    print("[PP-SYNC-001]",name,ok,detail)
end
local function call(p,action,data) return remote:InvokeClient(p,action,data) end
local function state(p) return call(p,"state") end
local function awaitCondition(fn,seconds)
    local deadline=os.clock()+(seconds or 6)
    repeat if fn() then return true end;task.wait(0.1) until os.clock()>deadline
    return false
end
local function stop(p) call(p,"control",{action="Stop"});task.wait(0.35) end
local function drive(a,b)
    call(a,"control",{action="Request",id=b.UserId});task.wait(0.25)
    call(b,"control",{action="Accept",id=a.UserId});task.wait(0.7)
    check("Drive consent roles",awaitCondition(function() return state(a).role=="Owner" and state(b).role=="Driver" end))
end
task.delay(300,function() Test:EndTest({error="Scenario timeout",partial=results}) end)
local ok,err=xpcall(function()
    local deadline=os.clock()+120
    repeat task.wait(0.2) until #Players:GetPlayers()>=4 or os.clock()>deadline
    local ps=Players:GetPlayers()
    table.sort(ps,function(a,b) return a.UserId>b.UserId end)
    assert(#ps==4,"Four network clients required")
    local a,b,c,d=table.unpack(ps)
    for _,p in ps do
        repeat task.wait(0.1) until p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p:FindFirstChild("leaderstats")
    end
    task.wait(3)
    results.players={a.UserId,b.UserId,c.UserId,d.UserId}
    for _,p in ps do assert(awaitCondition(function() local s=state(p);return s.epoch~=nil end,15),"Client state not ready") end
    local cBefore=state(c).frame
    drive(a,b)
    local bOwnEpoch=state(b).epoch
    task.wait(0.6)
    check("Delegated sphere epoch stays stable",state(b).epoch==bOwnEpoch and state(a).epoch==bOwnEpoch)
    local start=a.Character.HumanoidRootPart.Position
    call(b,"move",{x=1,z=0,seconds=0.5});task.wait(0.2)
    check("Drive movement",(a.Character.HumanoidRootPart.Position-start).Magnitude>2)
    task.wait(0.5)
    local y=a.Character.HumanoidRootPart.Position.Y
    call(b,"jump");task.wait(0.18)
    check("Drive jump",a.Character.HumanoidRootPart.Position.Y>y+1)
    task.wait(1)
    local root=a.Character.HumanoidRootPart
    local holdPos=root.Position
    check("Drive center begins",call(b,"begin",{x=0,y=0})==true)
    call(b,"drag",{x=0.65,y=0.3});task.wait(0.4)
    local held=state(b)
    check("Continuous center rotation",held.dragging and O.angle(held.frame,CFrame.identity)>0.1)
    check("Remote suspension",(root.Position-holdPos).Magnitude<1)
    check("Remote upright presentation",held.proxy and state(a).proxy)
    check("Owner cannot conflict",(function() call(a,"forgeSphere");task.wait(0.15);return state(b).dragging end)())
    local f=state(b).frame
    call(b,"finish",true);task.wait(0.3)
    check("Gravity release at arbitrary angle",(root:GetAttribute("ParallaxContinuousUp")-f.UpVector).Magnitude<0.1)
    check("No sphere snapping",O.angle(state(b).frame,f)<0.02)
    check("Unrelated viewpoint stays independent",O.angle(cBefore,state(c).frame)<0.0001)
    local sa,sb=state(a),state(b)
    check("Drive camera stationary match",(sa.pose.Position-sb.pose.Position).Magnitude<0.15 and O.angle(sa.pose.Rotation,sb.pose.Rotation)<0.01)
    -- Private collision authorization is still per character, including helper's frozen body.
    local physics=game:GetService("PhysicsService")
    check("Avatar collision isolation",not physics:CollisionGroupsAreCollidable(root.CollisionGroup,b.Character.HumanoidRootPart.CollisionGroup))
    check("Helper has no bridge support",b.Character.HumanoidRootPart.CollisionGroup=="ParallaxContinuous0")
    stop(a)
    check("Owner STOP restores both",state(a).role==nil and state(b).role==nil and not b.Character.HumanoidRootPart.Anchored)
    check("Helper restores original sphere",O.angle(state(b).frame,CFrame.identity)<0.01)
    -- Second pair tests isolation while first pair observes.
    call(b,"control",{action="Watch",id=a.UserId});task.wait(0.8)
    check("Watch begins",state(b).watching==a.UserId and state(a).watchedBy~="")
    local watchStart=state(b).position
    call(b,"move",{x=1,z=0,seconds=0.4});call(b,"forgeSphere");task.wait(0.2)
    check("Watch has no controls",not state(b).enabled and not state(a).holding and (state(b).position-watchStart).Magnitude<0.8)
    drive(c,d)
    check("Simultaneous independent sessions",state(b).watching==a.UserId and state(d).partner==c.UserId)
    stop(d)
    check("Helper STOP restores pair",state(c).role==nil and state(d).role==nil)
    check("Watch center begins",call(a,"begin",{x=0,y=0})==true)
    call(a,"drag",{x=-0.45,y=0.2});task.wait(0.5)
    local wa,wb=state(a),state(b)
    check("Watch receives rendered camera",wb.packets>=2 and wb.packet and (wb.packet.pose.Position-wa.pose.Position).Magnitude<0.3)
    check("Watch interpolated camera matches",(wb.pose.Position-wa.pose.Position).Magnitude<0.3 and O.angle(wb.pose.Rotation,wa.pose.Rotation)<0.02)
    call(a,"cancel");task.wait(0.35)
    check("Cancelled hold releases suspension",not state(a).holding and not state(a).dragging)
    stop(a)
    check("Watched target STOP",state(b).watching==nil and state(a).watchedBy=="")
    call(b,"control",{action="Watch",id=a.UserId});task.wait(0.5);stop(b)
    check("Watcher STOP",state(b).watching==nil and state(a).watchedBy=="")
    -- Reverse pair avoids invitation cooldown and exercises the outer rim.
    task.wait(0.3);drive(b,a)
    check("Drive rim begins",call(a,"begin",{x=0.85,y=0})==true)
    call(a,"drag",{x=0.5,y=0.7});task.wait(0.4)
    check("Drive rim rotates",state(a).dragging and O.angle(state(a).frame,CFrame.identity)>0.1)
    b.Character.Humanoid.Health=0;task.wait(0.3)
    check("Death ends Drive and releases hold",state(a).role==nil and not state(a).dragging and not a.Character.HumanoidRootPart.Anchored)
    task.wait(3)
    check("Respawn restores independent sphere",state(b).role==nil and state(b).enabled and not state(b).holding)
    call(a,"control",{action="Watch",id=b.UserId});task.wait(0.6)
    b.Character.Humanoid.Health=0;task.wait(0.4)
    check("Death ends Watch",state(a).watching==nil)
    task.wait(3)
    call(a,"control",{action="Watch",id=b.UserId});task.wait(0.5)
    call(b,"leave");task.wait(1)
    check("Disconnect ends Watch",awaitCondition(function() return b.Parent~=Players and state(a).watching==nil end,10),{connected=b.Parent==Players})
    results.errorCount=0
end,debug.traceback)
if not ok then results.error=err end
Test:EndTest(results)
