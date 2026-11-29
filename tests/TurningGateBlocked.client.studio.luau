-- Fresh memory-profile Stage7. Production sphere/movement packets and physics.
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

remotes.Action:FireServer("Sync")
waitFor("Stage7",function() return snapshot and state and snapshot.stage==7 end)
local room=workspace.ParallaxRooms.SharedStage7
assert(not room:GetAttribute("QAAlignedFixture"))
local offset=room.StartPad.Position-Vector3.new(6,8.3,-61)
local root=player.Character.HumanoidRootPart
sequence,epoch=snapshot.sequence,snapshot.epoch
walk(offset+Vector3.new(0,11,-24),Vector3.yAxis)
local untilTime=os.clock()+2
repeat
local forward=Camera.direction(snapshot.frame,level,Vector2.new(0,1),Vector3.yAxis)
local move=Vector3.zAxis
remotes.Action:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(Vector3.yAxis)),0,move:Dot(forward)))
task.wait(.065)
until os.clock()>untilTime
remotes.Action:FireServer("StopMotion")
local stopped=root.Position-offset
assert(stopped.Z< -18 and stopped.Z> -24 and not state.completed)
rotate(CFrame.Angles(-math.pi/2,0,0))
task.wait(.8)
assert(not state.completed and (root.Position-offset).Z< -18,"Direct gravity approach bypassed cube")
local result={result="PASS",initialWallStop=tostring(stopped),directGravityBlocked=true,initialMisalignmentBlocked=true}
remotes.Action:FireServer("ReturnToStart")
task.wait(.6)
a:Disconnect();b:Disconnect()
return result