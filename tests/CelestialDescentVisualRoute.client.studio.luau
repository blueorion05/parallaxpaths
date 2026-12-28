-- Fresh memory-profile Stage6. Production sphere/movement packets and physics.
-- No teleport, jump, completion injection, gravity or progression mutation.
local player=game.Players.LocalPlayer
local remotes=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[6]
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
local function gate(label)
 _G.LV06Checkpoint=label
 while _G.LV06Continue~=label do task.wait(.05)end
 _G.LV06Continue=nil
end
local ok,issue=xpcall(function()
    remotes.Action:FireServer("Sync")
    waitFor("Stage6",function() return snapshot and snapshot.stage==6 and state end)
    local root=player.Character.HumanoidRootPart
    local room=workspace.ParallaxRooms.SharedStage6
    local offset=room.StartPad.Position-Vector3.new(-46,52.3,-24)
    local function position() return root.Position-offset end
    local function move(x,y,z,up) walk(offset+Vector3.new(x,y,z),up or Vector3.yAxis) end
    local function landed(label,predicate)
        waitFor(label,function() return predicate(position()) and root.AssemblyLinearVelocity.Magnitude<1 end,6)
        assert(player.Character.HumanoidRootPart==root,"Respawned")
        table.insert(results,label..": "..tostring(position()))
    end
    local poses={}
    for _,p in room:GetDescendants() do if p:IsA("BasePart") and not p:IsDescendantOf(room.ParallaxGateway) then poses[p]=p.CFrame end end
    sequence,epoch=snapshot.sequence,snapshot.epoch
    local began=os.clock()
    _G.DescentRoute={phase="monolith",results=results}
    gate("Start");rotate(CFrame.Angles(0,0,math.pi/2))
    landed("Monolith landing",function(v) return v.X>-16 and v.X< -12 end)
    gate("Monolith");move(-15,8,-14,-Vector3.xAxis)
    _G.DescentRoute.phase="transfer"
    rotate(CFrame.identity)
    landed("Transfer landing",function(v) return v.Y< -4 and v.Y> -8 end)
    gate("Transfer");move(-18,-5,14)
    move(20,-5,14)
    _G.DescentRoute.phase="entrance"
    rotate(CFrame.Angles(-math.pi/2,0,0))
    landed("Destination landing",function(v) return v.Z>60 and v.Z<66 end)
    rotate(CFrame.identity)
    landed("Recess floor",function(v) return v.Y< -4 and v.Y> -8 end)
    _G.DescentRoute.phase="portal"
    gate("Interior");move(20,-5,54)
    move(0,-5,54)
    move(0,-5,59)
    waitFor("server clear",function() return state.completed and state.stage==6 end)
    table.insert(results,"Server-confirmed clear after "..string.format("%.2f",os.clock()-began).." seconds; no jumps, teleports or completion injection")
    for p,cf in poses do assert(p.CFrame==cf,"Geometry moved") end
    waitFor("Level7 successor",function() return state.stage==7 end,6)
    local successor=workspace.ParallaxRooms:WaitForChild("SharedStage7")
    successor:WaitForChild("StartPad")
    waitFor("safe successor spawn",function() return (root.Position-successor.StartPad.Position).Magnitude<10 end)
    assert(player.leaderstats.Level.Value==7 and table.find(state.progression.completed,6))
    assert(not table.find(state.progression.completed,0))
    table.insert(results,"Level6 advanced safely to Level7; zero excluded from progression")
    _G.DescentRoute.phase="passed"
end,debug.traceback)
remotes.Action:FireServer("StopMotion")
a:Disconnect();b:Disconnect()
if not ok then _G.DescentRoute=_G.DescentRoute or {};_G.DescentRoute.phase="failed";_G.DescentRoute.error=issue end
assert(ok,issue)
_G.LV06RouteResult=results;return results
