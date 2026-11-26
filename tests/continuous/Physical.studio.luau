-- Server-only isolated physical assertions; never a substitute for player completion.
local Run=game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId==0)
local Physics=require(game.ServerScriptService.Continuous.Physics)
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local folder=Instance.new("Folder")
folder.Name,folder.Parent="ContinuousPhysicalFixture",workspace
local center=Vector3.new(500,500,500)
local function platform(name,cf,size)
    local p=Instance.new("Part")
    p.Name,p.Anchored,p.CFrame,p.Size=name,true,cf,size
    p.Parent=folder
    return p
end
local floor=platform("Floor",CFrame.new(center-Vector3.yAxis),Vector3.new(80,2,80))
local cornerWall=platform("CornerWall",CFrame.new(center+Vector3.new(39,19,0)),Vector3.new(2,40,80))
local cornerBack=platform("CornerBack",CFrame.new(center+Vector3.new(0,19,-39)),Vector3.new(80,40,2))
local slopeFrame=CFrame.fromAxisAngle(Vector3.zAxis,math.rad(35))
local slope=platform("Slope",CFrame.new(center+Vector3.new(120,0,0))*slopeFrame,Vector3.new(40,2,40))
local player=game.Players:GetPlayers()[1]
assert(player and player.Character,"Start Play before this suite")
local original=player.Character
local archivable=original.Archivable
original.Archivable=true
local rig=original:Clone()
original.Archivable=archivable
for _,part in rig:GetDescendants() do
    if part:IsA("BaseScript") or part:IsA("Accessory") or part:IsA("ParticleEmitter")
        or part.Name=="ParallaxGravity" or part.Name=="ParallaxGravityBody" then part:Destroy() end
end
rig.Humanoid.EvaluateStateMachine,rig.Humanoid.AutoRotate=true,true
rig.Name,rig.Parent="PhysicalProbe",folder
local root=rig.HumanoidRootPart
root.CFrame=CFrame.new(center+Vector3.yAxis*5)
local physics=Physics.new(rig)
local direction,jump=Vector3.zero,false
local samples,total,worst=0,0,0
local connection=Run.PreSimulation:Connect(function(dt)
    local start=os.clock()
    physics:step(dt,direction,jump,start)
    jump=false
    local elapsed=os.clock()-start
    total+=elapsed; worst=math.max(worst,elapsed); samples+=1
end)
local results={}
local function waitFor(label,predicate,timeout)
    local deadline=os.clock()+(timeout or 4)
    repeat
        if predicate() then table.insert(results,label); return end
        task.wait()
    until os.clock()>deadline
    error(label.." failed: position "..tostring(root.Position).." up "..tostring(physics.base.up))
end
local ok,err=xpcall(function()
    waitFor("floor support",function() return physics.support==floor and physics.groundedSince and os.clock()-physics.groundedSince>0.4 end)
    assert(physics:begin(os.clock()))
    assert(not physics:begin(os.clock()),"duplicate suspension accepted")
    local held=root.Position
    direction=Vector3.xAxis
    for _=1,15 do physics.lastPacket=os.clock(); task.wait(0.02) end
    assert((root.Position-held).Magnitude<0.5,"suspension moved under walk input")
    assert(not root.Anchored and not physics.base.motor.Enabled)
    assert(physics:finish(CFrame.fromAxisAngle(Vector3.yAxis,0.42),os.clock()))
    assert(not physics.hold.Enabled and physics.base.motor.Enabled)
    direction=Vector3.zero
    waitFor("heading-only release",function() return O.angle(physics.frame,physics.target)<0.01 end)
    assert(physics.base.up:Dot(Vector3.yAxis)>0.999)
    local tilted=CFrame.fromAxisAngle(Vector3.zAxis,math.rad(35))
    physics.frame,physics.target=tilted,tilted
    waitFor("tilted gravity floor support",function() return physics.support==floor end)
    direction=tilted.RightVector
    waitFor("tilted gravity surface speed",function() return root.AssemblyLinearVelocity.X>10 end)
    for _=1,12 do
        task.wait(0.02)
        assert(physics.support==floor,"surface travel mistaken for airborne motion")
    end
    local beforeJump=root.Position
    jump=true
    waitFor("moving tilted gravity jump",function() return not physics.support and (root.Position-beforeJump):Dot(tilted.UpVector)>2 end)
    direction=Vector3.zero
    waitFor("moving tilted gravity landing",function() return physics.support==floor end)
    local cornerFrame=CFrame.fromAxisAngle(Vector3.zAxis,math.pi/4)
    root.CFrame=CFrame.new(center+Vector3.new(38-physics.base.height,physics.base.height,0))
    root.AssemblyLinearVelocity=Vector3.zero
    physics.frame,physics.target=cornerFrame,cornerFrame
    waitFor("diagonal corner support",function()
        return (physics.support==floor or physics.support==cornerWall) and physics.groundedSince
            and os.clock()-physics.groundedSince>0.4
    end)
    assert(physics.airRemaining==1.25,"corner support did not restore hold budget")
    -- Three supporting faces can contain gravity although no single normal
    -- passes the walkable-angle threshold (the actual Playground failure).
    local cornerUp=Vector3.new(-1,1,1).Unit
    local triFrame=CFrame.lookAlong(Vector3.zero,Vector3.new(0,1,-1).Unit,cornerUp)
    root.CFrame=CFrame.new(center+Vector3.new(38-physics.base.height,physics.base.height,-38+physics.base.height))*triFrame
    root.AssemblyLinearVelocity=Vector3.zero
    physics.frame,physics.target=triFrame,triFrame
    physics.airRemaining=0
    waitFor("three-face corner budget recovery",function() return physics.support and physics.airRemaining==1.25 end)
    local cornerPosition=root.Position
    jump=true
    waitFor("three-face corner jump",function() return not physics.support and (root.Position-cornerPosition):Dot(cornerUp)>2 end)
    waitFor("three-face corner landing",function() return physics.support~=nil end)
    -- Fixture placement only. The controller itself never anchors or teleports.
    local up=slopeFrame.UpVector
    root.CFrame=CFrame.new(slope.Position+up*(physics.base.height+1.05))
    root.AssemblyLinearVelocity=Vector3.zero
    physics.frame,physics.target=slopeFrame,slopeFrame
    waitFor("35 degree diagonal support",function() return physics.support==slope and root.CFrame.UpVector:Dot(up)>0.98 end)
    local from=root.Position
    direction=-Vector3.zAxis
    waitFor("diagonal walk",function() return (root.Position-from):Dot(-Vector3.zAxis)>4 and physics.support==slope end)
    direction=Vector3.zero
    waitFor("diagonal braking",function() return root.AssemblyLinearVelocity.Magnitude<1 end)
    local height=root.Position:Dot(up)
    jump=true
    waitFor("diagonal jump",function() return not physics.support and root.Position:Dot(up)>height+2 end)
    waitFor("diagonal landing",function() return physics.support==slope end)
    -- A tilt exceeding the actual normal's support angle is not walkable.
    physics.frame,physics.target=CFrame.fromAxisAngle(Vector3.xAxis,math.pi/2),CFrame.fromAxisAngle(Vector3.xAxis,math.pi/2)
    waitFor("unsupported gravity falls",function() return not physics.support and math.abs(root.Position.Z-from.Z)>25 end)
    assert(physics:begin(os.clock()))
    local remaining=physics.airRemaining
    task.wait(0.32)
    physics:finish(nil,os.clock())
    assert(physics.airRemaining<remaining-0.25,"air budget was not consumed")
    task.wait(0.27)
    assert(physics:begin(os.clock()))
    waitFor("watchdog releases suspension",function() return not physics.holding end,1.2)
    assert(physics.airRemaining<remaining-0.75,"air budget replenished without support")
    -- Exhaust the remaining budget and prove repeated regrabs cannot reset it.
    task.wait(0.27)
    if physics.airRemaining>0 then
        assert(physics:begin(os.clock()))
        while physics.holding do physics.lastPacket=os.clock(); task.wait(0.02) end
    end
    task.wait(0.27)
    assert(not physics:begin(os.clock()),"exhausted airborne hold accepted")
    table.insert(results,"bounded cumulative airborne budget")
end,debug.traceback)
connection:Disconnect()
physics:destroy()
assert(not rig.HumanoidRootPart:FindFirstChild("ParallaxGravity"))
assert(rig.Humanoid.EvaluateStateMachine,"stock state machine not restored")
folder:Destroy()
if not ok then error(err) end
return {passed=results,samples=samples,meanMs=total/math.max(1,samples)*1000,worstMs=worst*1000}
