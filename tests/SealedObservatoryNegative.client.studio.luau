-- Start on a fresh/replayed Stage5. No teleports or injected progress.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local snapshot,state,cleared
local a=remotes.SphereState.OnClientEvent:Connect(function(s) snapshot=s end)
local b=remotes.State.OnClientEvent:Connect(function(s)
    state=s
    if s.completion then cleared=true end
end)
local ok,result=xpcall(function()
    remotes.Action:FireServer("Sync")
    task.wait(.5)
    assert(state.stage==5 and not state.completed and not snapshot.active[1])
    local epoch=snapshot.epoch
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    local Camera=require(game.ReplicatedStorage.Continuous.Camera)
    local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[5]
    local move=basis:VectorToWorldSpace(Vector3.zAxis)
    local forward=Camera.direction(snapshot.frame,level,Vector2.new(0,1),Vector3.yAxis)
    local input=Vector3.new(move:Dot(forward:Cross(Vector3.yAxis)),0,move:Dot(forward))
    local deadline=os.clock()+9
    repeat
        remotes.Action:FireServer("GravityMove",input)
        task.wait(.07)
    until snapshot.epoch~=epoch or os.clock()>deadline
    assert(snapshot.epoch~=epoch,"No recovery after unaligned gap")
    assert(not cleared and not state.completed,"Unaligned traversal completed")
    return "PASS: unaligned gap falls and recovers with a new epoch, no completion"
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect()
assert(ok,result)
return result
