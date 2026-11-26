-- Focused final regression for completed helpers and replay input restoration.
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Test=game:GetService("StudioTestService")
local remote=Storage.ParallaxSyncTest
local results={checks={},failures={}}
local function check(name,ok,detail)
    table.insert(results.checks,{name=name,passed=ok==true,detail=detail})
    if not ok then table.insert(results.failures,name) end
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
task.delay(180,function() Test:EndTest({error="Replay regression timeout",partial=results}) end)
local ok,err=xpcall(function()
    assert(waitFor(function() return #Players:GetPlayers()==2 end,100))
    local ps=Players:GetPlayers();table.sort(ps,function(a,b) return a.UserId>b.UserId end)
    local a,b=ps[1],ps[2]
    assert(waitFor(function() return state(a).epoch~=nil and state(b).epoch~=nil end,20))
    task.wait(2)
    local room=workspace.ParallaxRooms.SharedStage1
    local level=require(Storage.ParallaxLevelRegistry)[1]
    local Camera=require(Storage.Continuous.Camera)
    local Cat=require(Storage.Continuous.OpticalCatalogue)
    local O=require(Storage.Continuous.Orientation)
    local puzzle=Cat.compile(room,level)[1]
    local best,yaw=math.huge,0
    for degrees=-180,179,1 do
        local f=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(degrees))
        local score=Cat.evaluate(puzzle,level,Camera.pose(level,room.CameraFocus.Position,a.Character.HumanoidRootPart.Position,f),false,false,false)
        if score<best then best,yaw=score,math.rad(degrees) end
    end
    check("Own optical sphere",call(a,"aimYaw",yaw)==true)
    task.wait(0.5)
    check("Target route active",a.Character.HumanoidRootPart.CollisionGroup=="ParallaxContinuous1")
    drive(a,b)
    local helperBefore=state(b)
    check("Helper inherits continuous orientation",O.angle(state(a).frame,state(b).frame)<0.001)
    call(b,"walkTo",room.NearFragment.Position)
    call(b,"walkTo",room.FarFragment.Position)
    call(b,"walkTo",room.GoalPad.Position)
    check("Assisted clear",waitFor(function() return state(a).completed end))
    task.wait(0.5)
    check("Rewards stay with owner",state(a).gleams==15 and state(b).gleams==helperBefore.gleams and not state(b).completed)
    check("Clear ends Drive",not state(a).role and not state(b).role)
    drive(b,a)
    check("Completed helper can begin sphere",call(a,"begin",{x=0,y=0})==true)
    call(a,"drag",{x=0.45,y=-0.2});task.wait(0.35)
    check("Completed helper rotates assisted sphere",state(a).dragging and O.angle(state(a).frame,CFrame.identity)>0.08)
    call(a,"cancel");control(a,"Stop")
    call(a,"select",1)
    check("Replay closes dialog and restores controls",waitFor(function() return state(a).enabled end))
    check("Replay preserves progress and currency",state(a).completed and state(a).gleams==15)
    check("Replay resets own continuous sphere",O.angle(state(a).frame,CFrame.identity)<0.001)
    check("Replay sphere accepts input",call(a,"begin",{x=0.8,y=0})==true)
    call(a,"drag",{x=0.5,y=0.6});task.wait(0.35);call(a,"cancel")
    task.wait(0.3)
    check("Cancelled replay hold restores control",not state(a).dragging and not state(a).holding)
end,debug.traceback)
if not ok then results.error=err end
Test:EndTest(results)
