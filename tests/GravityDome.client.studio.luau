-- Fresh memory-profile Stage5. Production sphere/movement packets and physics.
-- No teleport, jump, completion injection, gravity or progression mutation.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[5]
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
    waitFor("fresh Stage5",function() return snapshot and snapshot.stage==5 and snapshot.physical and state end)
    assert(not state.completed and not snapshot.active[1])
    sequence,epoch=snapshot.sequence,snapshot.epoch
    local room=workspace.ParallaxRooms.SharedStage5
    local root=player.Character.HumanoidRootPart
    local poses={}
    for _,p in room:GetDescendants() do if p:IsA("BasePart") then poses[p]=p.CFrame end end
    waitFor("spawn settle",function() return root.AssemblyLinearVelocity.Magnitude<.5 end)
    rotate(CFrame.Angles(0,-math.pi/2,0))
    assert(snapshot.active[1] and snapshot.mask==1,"Approach did not align")
    assert(snapshot.up:Dot(Vector3.yAxis)>.999,"Horizontal alignment changed gravity")
    table.insert(results,"Horizontal alignment activates both private spans; floor gravity retained; no tutorial")
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    -- Touch the middle of every private span, then approach the wall on safe floor.
    local function localWalk(x,y,z,up)
        walk(room.StartTerrace.Position+basis:VectorToWorldSpace(Vector3.new(x,y+2,z+76)),up)
    end
    for _,z in {-62,-48,-34,-20,-5} do localWalk(0,0,z,Vector3.yAxis) end
    table.insert(results,"Crossed both required optical spans and reached wall apron")
    rotate(CFrame.Angles(0,math.rad(30),0))
    assert(not snapshot.active[1],"Misalignment kept bridges active")
    local up=basis:VectorToWorldSpace(-Vector3.zAxis)
    rotate(CFrame.fromAxisAngle(Vector3.yAxis:Cross(up).Unit,math.pi/2)*snapshot.frame)
    localWalk(0,18,-5,up)
    task.wait(1)
    local entered=basis:PointToObjectSpace(root.Position-room.StartTerrace.Position)+Vector3.new(0,-2,-76)
    assert(entered.Z>2,"Did not enter recessed opening")
    table.insert(results,"Wall gravity ascent entered elevated recess; no jump or teleport")
    rotate(CFrame.Angles(0,math.rad(30),0))
    task.wait(1)

    localWalk(23,14,14,Vector3.yAxis)
    local up=Vector3.new(-.774450779,-.580031216,.252566665).Unit
    rotate(CFrame.fromAxisAngle(Vector3.yAxis:Cross(up).Unit,math.acos(up.Y)))
    local expectedCorner=room.StartTerrace.Position+basis:VectorToWorldSpace(Vector3.new(22.64998,41.35005,143.34258))
    waitFor("acute roof corner settle",function()
        return (root.Position-expectedCorner).Magnitude<.12 and root.AssemblyLinearVelocity.Magnitude<.1
    end,6)
    task.wait(.6)
    local cornerPosition=root.Position
    assert((cornerPosition-expectedCorner).Magnitude<1,"Did not reach reproduced acute corner")
    packet("Begin",snapshot.frame)
    local started=os.clock()
    repeat
        packet("Update",snapshot.frame)
        assert(snapshot.holding,"Supported corner hold expired as airborne")
    until os.clock()-started>1.6
    assert(snapshot.air==1.25,"Supported corner consumed airborne suspension")
    packet("Cancel",snapshot.frame)
    table.insert(results,"Acute roof/wall/passage corner: supported hold exceeds airborne budget without consuming it")
    task.wait(.4)
    remotes.Action:FireServer("MoveJump")
    waitFor("corner jump escape",function() return (root.Position-cornerPosition):Dot(up)>2 end,2)
    waitFor("corner landing",function()
        return (root.Position-expectedCorner).Magnitude<.15 and root.AssemblyLinearVelocity.Magnitude<.1
    end,4)
    task.wait(.6)
    assert(snapshot.air==1.25)
    table.insert(results,"Server-authorized jump escapes the actual corner; landing restores availability")
    packet("Begin",snapshot.frame)
    packet("Cancel",snapshot.frame)
    for p,cf in poses do assert(p.CFrame==cf,"Geometry moved") end
    table.insert(results,"Regrab after landing; unchanged dome geometry")
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect()
assert(ok,issue)
return results
