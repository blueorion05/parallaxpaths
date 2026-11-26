-- Two real clients; invitation/lifecycle, private route and assisted clear tests.
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Test=game:GetService("StudioTestService")
local remote=Storage.ParallaxSyncTest
local results={checks={},failures={}}
local function check(name,ok,detail)
    table.insert(results.checks,{name=name,passed=ok==true,detail=detail})
    if not ok then table.insert(results.failures,name) end
    print("[PP-SYNC-001 lifecycle]",name,ok,detail)
end
local function call(p,action,data) return remote:InvokeClient(p,action,data) end
local function state(p) return call(p,"state") end
local function waitFor(fn,seconds)
    local untilTime=os.clock()+(seconds or 6)
    repeat if fn() then return true end;task.wait(0.1) until os.clock()>untilTime
    return false
end
local function control(p,action,other) call(p,"control",{action=action,id=other and other.UserId});task.wait(0.3) end
local function drive(a,b)
    control(a,"Request",b);control(b,"Accept",a)
    assert(waitFor(function() return state(a).role=="Owner" and state(b).role=="Driver" end),"Drive did not start")
end
task.delay(300,function() Test:EndTest({error="Lifecycle timeout",partial=results}) end)
local ok,err=xpcall(function()
    assert(waitFor(function() return #Players:GetPlayers()==2 end,120),"Two clients did not connect")
    local ps=Players:GetPlayers();table.sort(ps,function(a,b) return a.UserId>b.UserId end)
    local a,b=ps[1],ps[2]
    assert(waitFor(function() return state(a).epoch~=nil and state(b).epoch~=nil end,20),"Clients not ready")
    task.wait(2)
    control(a,"Request",b);control(b,"Decline",a);control(b,"Accept",a)
    check("Declined invite cannot grant Drive",not state(a).role and not state(b).role)
    control(b,"Request",a);control(b,"Stop");control(a,"Accept",b)
    check("STOP cancels pending invite",not state(a).role and not state(b).role)
    task.wait(8)
    control(a,"Request",b)
    local invitedAt=os.clock()
    control(b,"Watch",a)
    check("Watch starts during pending consent",waitFor(function() return state(b).watching==a.UserId end))
    -- Derive a horizontal solution from the actual installed room, then use the
    -- production sphere's continuous drag to reach it.
    local room=workspace.ParallaxRooms.SharedStage1
    local level=require(Storage.ParallaxLevelRegistry)[1]
    local camera=require(Storage.Continuous.Camera)
    local cat=require(Storage.Continuous.OpticalCatalogue)
    local puzzle=cat.compile(room,level)[1]
    local best,yaw=math.huge,0
    for degrees=-180,180,1 do
        local f=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(degrees))
        local score=cat.evaluate(puzzle,level,camera.pose(level,room.CameraFocus.Position,a.Character.HumanoidRootPart.Position,f),false,false,false)
        if score<best then best,yaw=score,math.rad(degrees) end
    end
    check("Optical sphere begins after cancelled invite",call(a,"aimYaw",yaw)==true)
    task.wait(0.5)
    local deck=room.AlignmentRoute.AlignmentDeck
    local function hit(p)
        local query=RaycastParams.new()
        query.FilterType=Enum.RaycastFilterType.Include;query.FilterDescendantsInstances={deck}
        query.CollisionGroup=p.Character.HumanoidRootPart.CollisionGroup;query.RespectCanCollide=true
        return workspace:Raycast(deck.Position+Vector3.yAxis*6,-Vector3.yAxis*12,query)~=nil
    end
    check("Real private bridge collision isolation",hit(a) and not hit(b),{ownerGroup=a.Character.HumanoidRootPart.CollisionGroup,watcherGroup=b.Character.HumanoidRootPart.CollisionGroup})
    local targetView=state(a)
    local watcherView=state(b)
    local O=require(Storage.Continuous.Orientation)
    check("Watch position orientation focus FOV match",(targetView.pose.Position-watcherView.pose.Position).Magnitude<0.3
        and O.angle(targetView.pose.Rotation,watcherView.pose.Rotation)<0.02
        and (targetView.focus.Position-watcherView.focus.Position).Magnitude<0.1
        and math.abs(targetView.fov-watcherView.fov)<0.01)
    call(a,"stallCamera")
    check("Stalled Watch restores control",waitFor(function() return not state(b).watching end,6))
    if os.clock()-invitedAt<21 then task.wait(21-(os.clock()-invitedAt)) end
    control(b,"Accept",a)
    check("Expired invite cannot grant Drive",not state(a).role and not state(b).role)
    drive(a,b)
    local helperBefore=state(b)
    call(b,"walkTo",room.NearFragment.Position)
    call(b,"walkTo",room.FarFragment.Position)
    call(b,"walkTo",room.GoalPad.Position)
    check("Assisted supported crossing completes owner",waitFor(function() return state(a).completed end),{position=a.Character.HumanoidRootPart.Position})
    task.wait(0.5)
    local helperAfter=state(b)
    check("Completion ends Drive",not state(a).role and not helperAfter.role)
    check("Helper receives no completion or reward",not helperAfter.completed and helperAfter.gleams==helperBefore.gleams,
        {before=helperBefore.gleams,after=helperAfter.gleams,owner=state(a).gleams})
    -- Registered replay is a real attempt reset; it retains earned progress.
    call(a,"select",1);task.wait(1)
    check("Replay restores independent sphere",state(a).enabled and not state(a).holding)
    task.wait(8)
    drive(a,b)
    task.wait(85)
    check("Drive remains active within grant",state(a).role=="Owner" and state(b).role=="Driver")
    check("Drive timeout restores both",waitFor(function() return not state(a).role and not state(b).role end,9)
        and not b.Character.HumanoidRootPart.Anchored)
    drive(b,a)
    call(a,"leave")
    check("Helper disconnect restores owner control",waitFor(function() return a.Parent~=Players and not state(b).role and state(b).enabled end,10))
    results.errorCount=0
end,debug.traceback)
if not ok then results.error=err end
Test:EndTest(results)
