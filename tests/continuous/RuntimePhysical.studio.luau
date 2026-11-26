-- Targeted main-runtime authority/lifecycle fixture, never a catalogue level.
local Run=game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId==0 and Run:IsRunning())
local Runtime=require(game.ServerScriptService.Continuous.Runtime)
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local Guard=require(game.ServerScriptService.ParallaxMovementGuard)
for _,level in {{id=0},{id=1},{id=13},{id=16},{id=17},{}} do
    assert(Runtime.physicalLevel(level) and Runtime.enabled(level),"Gravity depends on content ID")
end
assert(Runtime.physicalLevel(nil),"Empty content requires a controller")
local player=game.Players:GetPlayers()[1]
assert(player and player.Character,"Wait for the player to spawn")
local original=player.Character
local a=original.Archivable; original.Archivable=true
local rig=original:Clone();original.Archivable=a
for _,v in rig:GetDescendants() do
    if v:IsA("BaseScript") or v:IsA("Accessory") or v.Name=="ParallaxGravity" or v.Name=="ParallaxGravityBody" then v:Destroy() end
end
rig.Humanoid.EvaluateStateMachine,rig.Humanoid.AutoRotate=true,true
local room=Instance.new("Folder");room.Name,room.Parent="RuntimePhysicsFixture",workspace
local center=Vector3.new(500,800,500)
local floor=Instance.new("Part");floor.Name,floor.Anchored,floor.Size,floor.Position="Floor",true,Vector3.new(70,2,70),center-Vector3.yAxis;floor.Parent=room
floor:SetAttribute("ContinuousRoute",1)
local focus=Instance.new("Part");focus.Name,focus.Anchored,focus.CanCollide,focus.Position="CameraFocus",true,false,center;focus.Parent=room
rig.Name,rig.Parent="RuntimePhysicsProbe",room
local root=rig.HumanoidRootPart;root.CFrame=CFrame.new(center+Vector3.yAxis*5)
local level={id=17,radius=32,height=15,fov=55}
assert(Runtime.physicalLevel(level) and Runtime.physicalLevel({id=18}),"Future content did not default to universal gravity")
local stage={room=room,level=level,bridgeParts={[floor]=true},supportQueries={},continuousRoutes={}}
local data={stage=17}
Runtime.reset(data,root,level)
local s=data.continuous
assert(s.physics and data.gravityController==s.physics.base,"Controller alias lost")
local bodies,attachments=0,0
for _,v in rig:GetDescendants() do
    if v.Name=="ParallaxGravityBody" then bodies+=1 end
    if v.Name=="ParallaxGravity" then attachments+=1 end
end
assert(bodies==1 and attachments==1,"Duplicate physical controller")
Guard.reset(data,root)
local direction,jump=Vector3.zero,false
local connection=Run.PreSimulation:Connect(function(dt)
    data.gravitySupport=Runtime.motion(data,dt,direction,jump,os.clock(),16)
    jump=false
    Runtime.step(data,stage,root,os.clock())
end)
local passed={"universal gravity without legacy IDs","single production assembly"}
local function waitFor(name,predicate,timeout)
    local deadline=os.clock()+(timeout or 3)
    repeat if predicate() then table.insert(passed,name);return end;task.wait() until os.clock()>deadline
    error(name)
end
local sequence=0
local function packet(action,frame)
    sequence+=1
    return Runtime.message(data,root,{action=action,frame=frame or s.protocol.frame,epoch=s.protocol.epoch,sequence=sequence},os.clock())
end
local ok,err=xpcall(function()
    waitFor("runtime floor support",function() return data.gravitySupport==floor end)
    assert(packet("Begin"))
    assert(not packet("Begin"),"Duplicate hold accepted")
    s.active[1]=true
    assert(Guard.check(data,stage,root,"Default"))
    assert(not data.crossedBridges,"Hold counted as traversal")
    local proposal=CFrame.fromAxisAngle(Vector3.zAxis,0.22)
    assert(packet("Update",proposal))
    assert(packet("Cancel",CFrame.identity),"Stale preview acknowledgement blocked cancel")
    assert(O.angle(s.physics.target,CFrame.identity)<1e-4,"Cancel committed gravity")
    table.insert(passed,"cancel retains released gravity")
    task.wait(0.3)
    assert(packet("Begin"))
    assert(packet("Update",proposal))
    assert(packet("End"))
    waitFor("validated gravity release",function() return O.angle(s.physics.frame,proposal)<0.01 end)
    assert(not root.Anchored and not s.physics.hold.Enabled)
    direction=Vector3.zAxis
    local origin=root.Position
    waitFor("runtime movement",function() return (root.Position-origin).Z>3 and data.gravitySupport==floor end)
    direction=Vector3.zero
    task.wait(0.2)
    local height=root.Position:Dot(s.physics.base.up)
    jump=true
    waitFor("runtime jump",function() return root.Position:Dot(s.physics.base.up)>height+2 end)
    waitFor("runtime landing",function() return data.gravitySupport==floor end)
    s.active[1]=false;data.crossedBridges=nil;Guard.reset(data,root)
    assert(Guard.check(data,stage,root,"Default") and not data.crossedBridges,"Inactive route counted")
    s.active[1]=true
    assert(Guard.check(data,stage,root,"Default") and data.crossedBridges[floor],"Active support not counted")
    table.insert(passed,"private supported crossing evidence")
    assert(packet("Begin"))
    assert(packet("Update",CFrame.fromAxisAngle(Vector3.zAxis,0.35)))
    waitFor("runtime watchdog release",function() return not s.hold end,1.2)
    assert(O.angle(s.protocol.frame,proposal)<1e-4,"Timeout committed proposal")
    local epoch=s.protocol.epoch
    Runtime.reticket(data)
    assert(s.protocol.epoch~=epoch and not packet("Update"),"Reticket/hold gate failed")
    table.insert(passed,"reticket and update authorization")
    Runtime.destroy(data)
    assert(not data.gravityController and not data.continuous)
    assert(not root:FindFirstChild("ParallaxGravity") and not rig:FindFirstChild("ParallaxGravityBody"))
    assert(rig.Humanoid.EvaluateStateMachine and rig.Humanoid.AutoRotate)
    table.insert(passed,"runtime cleanup restores humanoid")
end,debug.traceback)
connection:Disconnect()
if data.continuous then Runtime.destroy(data) end
room:Destroy()
assert(ok,err)
return passed
