-- Fresh memory-profile Stage4. Production sphere/movement packets and physics.
-- No teleport, jump, completion injection, gravity or progression mutation.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[4]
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
    sequence+=1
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
    waitFor("fresh Stage4",function() return snapshot and snapshot.stage==4 and snapshot.physical and state end)
    assert(not state.completed and not snapshot.active[1])
    assert(not player.PlayerGui.ParallaxTutorialSpotlight.Tutorial.Visible,"Level4 tutorial visible")
    sequence,epoch=snapshot.sequence,snapshot.epoch
    local room=workspace.ParallaxRooms.SharedStage4
    local root=player.Character.HumanoidRootPart
    local poses={}
    for _,p in room:GetDescendants() do if p:IsA("BasePart") and not p:IsDescendantOf(room.ParallaxGateway) then poses[p]=p.CFrame end end
    waitFor("spawn settle",function() return root.AssemblyLinearVelocity.Magnitude<.5 end)
    rotate(CFrame.Angles(0,-math.pi/2,0))
    assert(snapshot.active[1] and snapshot.mask==1,"Aqueduct did not align")
    assert(snapshot.up:Dot(Vector3.yAxis)>.999,"Horizontal alignment changed gravity")
    table.insert(results,"Horizontal alignment activates all three private spans; floor gravity retained; no tutorial")
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    -- Touch the middle of every private span, then approach the wall on safe floor.
    for _,z in {-32,-16,0,16,32,48,55} do
        walk(room.StartTerrace.Position+basis:VectorToWorldSpace(Vector3.new(0,2,z+48)),Vector3.yAxis)
    end
    table.insert(results,"Crossed three optical spans and two intermediate walkways alive, no jumps")
    -- Once on permanent ground, explore a clearer tower view before pitching.
    -- The camera's end-on optical orbit otherwise passes below the aqueduct.
    rotate(CFrame.Angles(0,math.rad(30),0))
    assert(not snapshot.active[1],"Leaving the alignment retained the spans")
    local up=basis:VectorToWorldSpace(-Vector3.zAxis)
    local axis=Vector3.yAxis:Cross(up).Unit
    local target=CFrame.fromAxisAngle(axis,math.pi/2)*snapshot.frame
    rotate(target)
    task.wait(1)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={room.TowerWall}
    assert(workspace:Raycast(root.Position,-up*9,params),"No wall support")
    assert(room.GoalPad.CFrame.UpVector:Dot(up)>.999,"Portal up mismatch")
    walk(room.GoalPad.Position,up)
    remotes.Action:FireServer("Sync")
    waitFor("server-confirmed clear",function() return state and state.completed end)
    table.insert(results,"Safe terrace view adjustment removes optical support; vertical gravity reorientation, supported tower ascent and server-confirmed Level4 completion")
    for p,cf in poses do assert(p.CFrame==cf,"Geometry moved") end
    table.insert(results,"All permanent geometry stationary")
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect()
assert(ok,issue)
return results
