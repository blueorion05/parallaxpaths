-- Fresh memory-profile Stage3 attempt. Uses production remotes, no jumps/teleports.
assert(game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[3]
local snapshot,state
local a=remotes.SphereState.OnClientEvent:Connect(function(s) snapshot=s end)
local b=remotes.State.OnClientEvent:Connect(function(s) state=s end)
local function waitFor(label,fn,timeout)
    local deadline=os.clock()+(timeout or 3)
    repeat if fn() then return end task.wait() until os.clock()>deadline
    error(label.." timed out")
end
local function walk(target,up)
    local root=p.Character.HumanoidRootPart
    local deadline=os.clock()+9
    repeat
        assert(p.Character.Humanoid.Health>0,"Traversal killed avatar")
        local delta=target-root.Position
        delta-=up*delta:Dot(up)
        if delta.Magnitude<.45 or (state and state.completed) then break end
        local move=delta.Unit*math.min(1,delta.Magnitude/4)
        local forward=camera.direction(snapshot.frame,level,Vector2.new(0,1),up)
        remotes.Action:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(up)),0,move:Dot(forward)))
        task.wait(.065)
    until os.clock()>deadline
    remotes.Action:FireServer("StopMotion")
    assert((target-root.Position-up*(target-root.Position):Dot(up)).Magnitude<1.5 or (state and state.completed),"Walk failed")
end
local results={}
local ok,issue=xpcall(function()
    remotes.Action:FireServer("Sync")
    waitFor("Stage3 snapshot",function() return snapshot and snapshot.stage==3 and snapshot.physical end)
    local room=workspace.ParallaxRooms.SharedStage3
    local root=p.Character.HumanoidRootPart
    local poses={}
    for _,part in room:GetDescendants() do if part:IsA("BasePart") and not part:IsDescendantOf(room.ParallaxGateway) then poses[part]=part.CFrame end end
    -- Roll directly from the safe bottom interior spawn.
    waitFor("walking velocity settled",function() return root.AssemblyLinearVelocity.Magnitude<.5 end)
    task.wait(.35)
    local epoch,sequence=snapshot.epoch,snapshot.sequence
    local function packet(action,frame)
        sequence+=1
        remotes.Action:FireServer("Sphere",{action=action,frame=frame,epoch=epoch,sequence=sequence})
        waitFor(action,function() return snapshot.sequence>=sequence end,1)
        assert(snapshot.epoch==epoch and not snapshot.rejected,"Rejected sphere request")
        task.wait(.075)
    end
    local from=snapshot.frame
    local target=CFrame.Angles(0,0,math.pi/2)
    local origin=root.Position
    packet("Begin",from)
    for i=1,12 do packet("Update",from:Lerp(target,i/12):Orthonormalize()) end
    local drift=(root.Position-origin).Magnitude
    assert(drift<.65,"Suspension drift")
    packet("End",target)
    waitFor("wall gravity",function() return root:GetAttribute("ParallaxContinuousUp"):Dot(-Vector3.xAxis)>.999 end)
    task.wait(1.5)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={room.RightSurface}
    local landing=workspace:Raycast(root.Position,Vector3.xAxis*8,params)
    assert(landing and landing.Normal:Dot(-Vector3.xAxis)>.999,"Missing right interior support")
    waitFor("settled right-face landing",function() return root.Position.X>room.RightSurface.Position.X-10 and root.Position.X<room.RightSurface.Position.X-2 and math.abs(root.AssemblyLinearVelocity.X)<1 end,4)
    table.insert(results,"Circular 90-degree roll, hold drift "..string.format("%.3f",drift).." studs; wall landing alive")
    assert(room.GoalPad.CFrame.UpVector:Dot(-Vector3.xAxis)>.999)
    assert(room.GoalPad.CFrame.LookVector:Dot(-Vector3.yAxis)>.999)
    walk(room.GoalPad.Position,-Vector3.xAxis)
    remotes.Action:FireServer("Sync")
    waitFor("server-confirmed clear",function() return state and state.completed end)
    for part,cf in poses do assert(part.CFrame==cf,"Level geometry moved") end
    table.insert(results,"Spawn to right interior to correctly oriented portal: server-confirmed clear, no jumps, teleports or moving geometry")
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect()
assert(ok,issue)
return results
