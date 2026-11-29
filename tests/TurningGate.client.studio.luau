-- Disposable aligned Stage7 geometry fixture. Production movement and physics.
-- No teleport, jump, completion injection, gravity or progression mutation.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[7]
local snapshot,state
local a=remotes.SphereState.OnClientEvent:Connect(function(s) snapshot=s end)
local b=remotes.State.OnClientEvent:Connect(function(s) state=s end)
local function waitFor(label,fn,timeout)
    local deadline=os.clock()+(timeout or 4)
    repeat if fn() then return end task.wait() until os.clock()>deadline
    error(label.." timed out")
end
local sequence,epoch
local function packet(action,frame)
    sequence=snapshot.sequence+1;epoch=snapshot.epoch
    remotes.Action:FireServer("Sphere",{action=action,frame=frame,epoch=epoch,sequence=sequence})
    waitFor(action,function() return snapshot.sequence>=sequence end,1)
    assert(snapshot.epoch==epoch and not snapshot.rejected,"Rejected sphere packet")
    task.wait(.075)
end
local function rotate(target)
    task.wait(.4)
    local from=snapshot.frame
    packet("Begin",from)
    for i=1,12 do packet("Update",from:Lerp(target,i/12):Orthonormalize()) end
    packet("End",target)
    waitFor("gravity release",function() return player.Character.HumanoidRootPart:GetAttribute("ParallaxContinuousUp"):Dot(target.UpVector)>.999 end)
end
local function walk(target,up)
    local root=player.Character.HumanoidRootPart
    local deadline=os.clock()+12
    repeat
        assert(player.Character.HumanoidRootPart==root and player.Character.Humanoid.Health>0,"Traversal died/respawned")
        local delta=target-root.Position
        delta-=up*delta:Dot(up)
        if delta.Magnitude<.5 or (state and state.completed) then break end
        local move=delta.Unit*math.min(1,delta.Magnitude/4)
        local forward=Camera.direction(snapshot.frame,level,Vector2.new(0,1),up)
        remotes.Action:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(up)),0,move:Dot(forward)))
        task.wait(.065)
    until os.clock()>deadline
    remotes.Action:FireServer("StopMotion")
    assert((target-root.Position-up*(target-root.Position):Dot(up)).Magnitude<1.5 or (state and state.completed),"Walk failed")
end
local result={}
local ok,issue=xpcall(function()
    remotes.Action:FireServer("Sync")
    waitFor("Stage7",function() return snapshot and snapshot.stage==7 and state end)
    local room=workspace.ParallaxRooms.SharedStage7
    assert(room:GetAttribute("QAAlignedFixture"),"Requires explicit temporary aligned geometry fixture; object control is absent")
    local root=player.Character.HumanoidRootPart
    local offset=room.StartPad.Position-Vector3.new(6,8.3,-61)
    local beforeIQ=player.leaderstats.IQ.Value
    local target=player:GetAttribute("ParallaxStudioTarget")==true
    local function move(x,z) walk(offset+Vector3.new(x,11,z),Vector3.yAxis) end
    sequence,epoch=snapshot.sequence,snapshot.epoch
    for _,point in {Vector2.new(0,-44),Vector2.new(0,-28),Vector2.new(0,-12),Vector2.new(0,12),Vector2.new(0,32),Vector2.new(0,42),Vector2.new(5,42),Vector2.new(5,56),Vector2.new(10,56),Vector2.new(10,74),Vector2.new(0,74),Vector2.new(0,79)} do
        move(point.X,point.Y)
    end
    waitFor("server-confirmed clear",function() return state.completed and state.stage==7 end)
    result.serverClear=true;result.alignmentFixture=true;result.targeted=target
    if target then
        task.wait(.5)
        assert(not table.find(state.progression.completed,7) and player.leaderstats.IQ.Value==beforeIQ)
        result.noTargetProgressOrReward=true
    else
        waitFor("waiting platform",function() return state.stage==0 end,6)
        local waiting=workspace.ParallaxRooms:WaitForChild("SharedStage0")
        waiting:WaitForChild("StartPad")
        waitFor("safe spawn",function() return (root.Position-waiting.StartPad.Position).Magnitude<10 end)
        assert(player.leaderstats.Level.Value==0 and table.find(state.progression.completed,7))
        result.waiting=true
    end
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect()
assert(ok,issue)
return result