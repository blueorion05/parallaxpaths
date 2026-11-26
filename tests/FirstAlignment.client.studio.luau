-- Run on a fresh Studio Client. Real production remotes and physics; no teleport,
-- jump, injected completion, or mutation of server progression. Respawn afterwards.
assert(game:GetService("RunService"):IsStudio())
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[1]
local snapshot,state
local a=remotes.SphereState.OnClientEvent:Connect(function(s) snapshot=s end)
local b=remotes.State.OnClientEvent:Connect(function(s) state=s end)
local function waitFor(name,predicate,timeout)
    local deadline=os.clock()+(timeout or 3)
    repeat if predicate() then return end;task.wait() until os.clock()>deadline
    error(name.." timed out")
end
local sequence,epoch
local function packet(action,frame)
    sequence+=1
    remotes.Action:FireServer("Sphere",{action=action,frame=frame,epoch=epoch,sequence=sequence})
    waitFor(action,function() return snapshot.sequence>=sequence or snapshot.epoch~=epoch end,1)
    assert(snapshot.epoch==epoch and not snapshot.rejected,"Sphere request rejected: "..action)
    task.wait(.075)
end
local function rotate(target,cancel)
    task.wait(.35)
    local from=snapshot.frame
    local root=player.Character.HumanoidRootPart
    local origin=root.Position
    packet("Begin",from)
    assert(snapshot.holding)
    for i=1,12 do packet("Update",from:Lerp(target,i/12):Orthonormalize()) end
    local drift=(root.Position-origin).Magnitude
    assert(drift<.65,"Suspension moved the avatar")
    packet(cancel and "Cancel" or "End",target)
    local expected=cancel and from or target
    waitFor("gravity release",function() return root:GetAttribute("ParallaxContinuousUp"):Dot(expected.UpVector)>.999 end)
    assert(O.angle(snapshot.frame,expected)<.001)
    return drift
end
local function walk(target)
    local root=player.Character.HumanoidRootPart
    local deadline=os.clock()+8
    repeat
        if player.Character.HumanoidRootPart~=root or player.Character.Humanoid.Health<=0 then break end
        if state and state.completed then break end
        local delta=target-root.Position;delta=Vector3.new(delta.X,0,delta.Z)
        if delta.Magnitude<.6 then break end
        local move=delta.Unit*math.min(1,delta.Magnitude/5)
        local forward=Camera.direction(snapshot.frame,level,Vector2.new(0,1),Vector3.yAxis)
        remotes.Action:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(Vector3.yAxis)),0,move:Dot(forward)))
        task.wait(.065)
    until os.clock()>deadline
    remotes.Action:FireServer("StopMotion")
end
local passed={}
local ok,issue=xpcall(function()
    waitFor("physical sphere",function() return snapshot and snapshot.stage==1 and snapshot.physical end)
    remotes.Action:FireServer("Sync")
    waitFor("state",function() return state~=nil end)
    assert(not state.completed and not snapshot.active[1],"Use a fresh attempt")
    local room=workspace.ParallaxRooms.SharedStage1
    local poses={}
    for _,p in room:GetDescendants() do if p:IsA("BasePart") then poses[p]=p.CFrame end end
    local root=player.Character.HumanoidRootPart
    waitFor("spawn settled",function() return root.AssemblyLinearVelocity.Magnitude<.5 end)
    sequence,epoch=snapshot.sequence,snapshot.epoch
    local hint=player.PlayerGui.ParallaxHUD.SafeArea.Gameplay.Hints.HintCard
    assert(hint.Hint.Text=="Drag the blue sphere sideways.")
    rotate(CFrame.fromAxisAngle(Vector3.yAxis,-.10))
    waitFor("second tutorial step",function() return hint.Hint.Text=="Align the paths." end)
    local drift=rotate(CFrame.fromAxisAngle(Vector3.yAxis,math.rad(-27)))
    assert(snapshot.active[1] and snapshot.mask==1 and snapshot.up:Dot(Vector3.yAxis)>.999)
    waitFor("third tutorial step",function() return hint.Hint.Text=="Walk to the portal." end)
    table.insert(passed,"three progressive tutorial steps; yaw-only alignment; stationary hold drift "..string.format("%.3f",drift))
    -- Cancellation retains released gravity and the current private route.
    rotate(snapshot.frame*CFrame.Angles(.3,0,.2),true)
    assert(snapshot.active[1])
    walk(room.NearFragment.Position)
    walk(room.GoalPad.Position)
    remotes.Action:FireServer("Sync")
    waitFor("server-confirmed completion",function() return state and state.completed end)
    assert(not hint.Visible,"Completed tutorial remains visible")
    for p,cf in poses do assert(p.CFrame==cf,"Input moved island/path geometry") end
    table.insert(passed,"full-speed supported traversal without jumping; server-confirmed clear; tutorial dismissed; geometry stationary")
    -- Replay restores independent attempt state without changing saved completion.
    local oldEpoch=snapshot.epoch
    remotes.Action:FireServer("SelectLevel",1)
    waitFor("replay epoch",function() return snapshot.epoch~=oldEpoch end)
    assert(not snapshot.active[1] and snapshot.mask==0 and not state.completed)
    table.insert(passed,"replay resets optical and gravity state")
    sequence,epoch=snapshot.sequence,snapshot.epoch
    rotate(CFrame.Angles(.3,.12,.2))
    assert(snapshot.up:Dot(Vector3.yAxis)<.98,"Arbitrary physical gravity did not release")
    rotate(CFrame.Angles(.45,.1,.3),true)
    rotate(CFrame.identity)
    assert(not snapshot.active[1] and snapshot.mask==0,"Incorrect alignment retained bridge")
    table.insert(passed,"arbitrary pitch/yaw/roll gravity release; cancellation; misalignment removes support")
    local oldCharacter,oldAttempt=player.Character,snapshot.epoch
    walk(room.GoalPad.Position)
    waitFor("fall death and respawn",function() return player.Character~=oldCharacter and snapshot.epoch~=oldAttempt end,6)
    assert(not snapshot.active[1] and snapshot.mask==0 and snapshot.up:Dot(Vector3.yAxis)>.999)
    assert(not state.completed and hint.Hint.Text=="Drag the blue sphere sideways.")
    table.insert(passed,"unaligned crossing falls; death/respawn resets gravity, optics and tutorial without a completion bypass")
    local Physics=game:GetService("PhysicsService")
    assert(not Physics:CollisionGroupsAreCollidable("ParallaxContinuous0","ParallaxOptical1"))
    assert(Physics:CollisionGroupsAreCollidable("ParallaxContinuous1","ParallaxOptical1"))
    assert(not Physics:CollisionGroupsAreCollidable("ParallaxContinuous0","ParallaxContinuous1"))
    table.insert(passed,"private bridge collision mask and noncolliding avatar groups")
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect()
assert(ok,issue)
return passed
