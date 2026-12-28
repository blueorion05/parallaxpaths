-- Real pedestal interaction and validated object packets. Production movement and physics.
-- No teleport, jump, completion injection, gravity or progression mutation.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[7]
local snapshot,state
if _G.LV07Visual then snapshot,state=_G.LV07Visual.sphere,_G.LV07Visual.state end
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
local object
local c=remotes.ObjectControl.OnClientEvent:Connect(function(s) object=s end)
local result={}
local ok,issue=xpcall(function()
    remotes.Action:FireServer("Sync")
    waitFor("Stage7",function() return snapshot and snapshot.stage==7 and state end)
    local room=workspace.ParallaxRooms.SharedStage7
    local offset=room.StartPad.Position-Vector3.new(6,8.3,-61)
    local function owned()
        for _,m in workspace.ParallaxObjectInstances:GetChildren() do if m:GetAttribute("ObjectOwnerId")==player.UserId then return m end end
    end
    waitFor("private object",function() return owned() end)
    assert(math.abs(owned():GetAttribute("ObjectYaw")-90)<.001,"Use a fresh visit")
    local before=snapshot.frame
    local beforePart=owned().PassageWest.CFrame
    local beforeIQ=player.leaderstats.IQ.Value
    local beforeCompleted=table.find(state.progression.completed,7)~=nil
    local targeted=player:GetAttribute("ParallaxStudioTarget")==true
    walk(offset+Vector3.new(-4,11,-59),Vector3.yAxis)
    local prompt=room.CelestialRuins.GoldenObjectSphere.ObjectControlPrompt
    prompt:InputHoldBegin();task.wait(.1);prompt:InputHoldEnd()
    waitFor("real golden control",function() return object and object.event~="Close" and player:GetAttribute("ParallaxObjectControlActive") end)
    local function packet(action,yaw)
        remotes.ObjectControl:FireServer({action=action,id=object.id,epoch=object.epoch,sequence=object.sequence+100,
            angles={pitch=0,yaw=yaw or 0,roll=0}})
        task.wait(.12)
    end
    _G.LV07RoutePhase="Control";repeat task.wait()until _G.LV07Continue=="Control";packet("Begin",90)
    for i=1,18 do packet("Update",90*(1-i/18)) end
    packet("End",0)
    waitFor("connected physical geometry",function() return math.abs(owned():GetAttribute("ObjectYaw"))<.2 end)
    assert((owned().PassageWest.Position-beforePart.Position).Magnitude>10,"Only visuals rotated")
    _G.LV07RoutePhase="Aligned";repeat task.wait()until _G.LV07Continue=="Aligned";packet("Close")
    waitFor("released control",function() return not player:GetAttribute("ParallaxObjectControlActive") end)
    assert(snapshot.frame.UpVector:Dot(before.UpVector)>.99999 and snapshot.frame.LookVector:Dot(before.LookVector)>.99999)
    for _,z in {-44,-28,-12,12,32,52,64,79} do walk(offset+Vector3.new(0,11,z),Vector3.yAxis);if z==-12 then _G.LV07RoutePhase="Interior";repeat task.wait()until _G.LV07Continue=="Interior"end end
    waitFor("server clear",function() return state.completed and state.stage==7 end)
    result={realPrompt=true,physicalRotation=true,personalFramePreserved=true,serverClear=true,targeted=targeted}
    if targeted then
        assert((table.find(state.progression.completed,7)~=nil)==beforeCompleted and player.leaderstats.IQ.Value==beforeIQ)
        result.noTargetGrants=true
    else
        waitFor("Level8 successor",function() return state.stage==8 end,6)
        local successor=workspace.ParallaxRooms:WaitForChild("SharedStage8")
        local pad=successor:WaitForChild("StartPad")
        waitFor("safe successor spawn",function() return (player.Character.HumanoidRootPart.Position-pad.Position).Magnitude<10 end)
        result.successor=8
    end
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect();c:Disconnect()
assert(ok,issue)
return result

