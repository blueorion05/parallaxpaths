-- PP-UI-FIX-001: complete Level 2, then dismiss without Replay.
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Test=game:GetService("StudioTestService")
local remote=Storage.ParallaxSyncTest
local O=require(Storage.Continuous.Orientation)
local results={checks={},failures={},level=2}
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
task.delay(180,function() Test:EndTest({error="Completion dismissal timeout",partial=results}) end)
local ok,err=xpcall(function()
    assert(waitFor(function() return #Players:GetPlayers()==2 end,100))
    local ps=Players:GetPlayers();table.sort(ps,function(a,b) return a.UserId>b.UserId end)
    local a,b=ps[1],ps[2]
    assert(waitFor(function() return state(a).epoch and state(a).stage==2 and state(b).stage==2 end,20))
    task.wait(2)
    local room=workspace.ParallaxRooms.SharedStage2
    local root=a.Character.HumanoidRootPart
    local originalCharacter=a.Character
    call(a,"walkPlane",{target=room.RisingWall.Position+Vector3.new(0,-18,-6),up=Vector3.yAxis})
    assert(waitFor(function() return root.AssemblyLinearVelocity.Magnitude<0.5 end))
    task.wait(0.35)
    check("Vertical sphere input",call(a,"wallTurn")==true)
    check("Wall gravity",waitFor(function() return state(a).up:Dot(-Vector3.zAxis)>0.99 end))
    task.wait(0.75)
    call(a,"walkPlane",{target=room.GoalPad.Position,up=-Vector3.zAxis})
    check("Level 2 server-confirmed clear",waitFor(function() return state(a).stageCompleted and state(a).finished end))
    check("Release popup blocks sphere while open",waitFor(function() local s=state(a);return s.popup and s.modal and not s.enabled end))
    assert(waitFor(function() return root.AssemblyLinearVelocity.Magnitude<0.25 end),"Portal movement did not settle")
    local before=state(a)
    call(a,"dismissCompletion")
    check("Close restores HUD and sphere",waitFor(function() local s=state(a);return not s.modal and not s.popup and s.enabled end))
    check("Close retains completed Level 2 and character",state(a).finished and state(a).stage==2 and a.Character==originalCharacter,
        {finished=state(a).finished,stage=state(a).stage,sameCharacter=a.Character==originalCharacter,drift=(state(a).position-before.position).Magnitude})
    local position=root.Position
    call(a,"move",{x=1,z=0,seconds=0.25});task.wait(0.15)
    check("Completed avatar moves",(root.Position-position).Magnitude>1)
    task.wait(0.6)
    local up=state(a).up
    local jumpStart=root.Position
    call(a,"jump");task.wait(0.18)
    check("Completed avatar jumps off wall",(root.Position-jumpStart):Dot(up)>1)
    task.wait(1)
    check("Completed avatar center grab",call(a,"begin",{x=0,y=0})==true)
    local pose=state(a).pose
    call(a,"drag",{x=0.4,y=0});task.wait(0.35)
    check("Completed camera follows sphere",O.angle(state(a).pose.Rotation,pose.Rotation)>0.08)
    call(a,"finish",true);task.wait(0.35)
    check("Completed avatar rim grab",call(a,"begin",{x=0.8,y=0})==true)
    call(a,"drag",{x=0.7,y=0.2});task.wait(0.3)
    local desiredUp=state(a).frame.UpVector
    call(a,"finish",true);task.wait(0.3)
    check("Completed gravity accepts release",(state(a).up-desiredUp).Magnitude<0.08)
    call(a,"showCompletion");call(a,"dismissModal")
    check("Back dismissal restores controls",not state(a).modal and state(a).enabled)
    call(a,"showCompletion");call(a,"settings",true);call(a,"settings",false)
    check("Settings dismissal restores controls",not state(a).modal and state(a).enabled)
    check("Dismissal cannot duplicate rewards",state(a).stageCompleted and state(a).gleams==before.gleams and not state(b).stageCompleted and state(b).gleams==0,
        {before=before.gleams,after=state(a).gleams})
end,debug.traceback)
if not ok then results.error=err end
Test:EndTest(results)
