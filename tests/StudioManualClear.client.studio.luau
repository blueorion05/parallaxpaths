-- Fresh isolated Manual Stage1 profile. Production remotes and real physics.
-- No teleport, jump, completion injection, gravity or progression mutation.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[1]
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

local results={}
local ok,issue=xpcall(function()
remotes.Action:FireServer("Sync")
waitFor("manual Stage1",function() return snapshot and snapshot.stage==1 and state end)
assert(player:GetAttribute("ParallaxStudioProfileMode")=="Manual" and not player:GetAttribute("ParallaxStudioTarget"))
local root=player.Character.HumanoidRootPart
waitFor("settled",function() return root.AssemblyLinearVelocity.Magnitude<1 end)
sequence,epoch=snapshot.sequence,snapshot.epoch
rotate(CFrame.Angles(0,math.rad(-27),0))
assert(snapshot.active[1])
local room=workspace.ParallaxRooms.SharedStage1
walk(room.NearFragment.Position,Vector3.yAxis)
walk(room.GoalPad.Position,Vector3.yAxis)
waitFor("real server clear",function() return state.completed and state.stage==1 end)
assert(table.find(state.progression.completed,1))
waitFor("successor",function() return state.stage==2 end,6)
table.insert(results,"Real Level1 clear; Level2 unlocked and active (save before Stop)")
table.insert(results,"IQ in session: "..player.leaderstats.IQ.Value)
end,debug.traceback)
a:Disconnect();b:Disconnect()
assert(ok,issue)
return results