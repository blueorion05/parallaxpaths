-- Edit or Server: installed production modules and template, no live-player mutation.
assert(game:GetService("RunService"):IsStudio())
local function fresh(module)
    local m=module:Clone();m.Parent=module.Parent
    local ok,value=pcall(require,m);m:Destroy();assert(ok,value);return value
end
local registry=fresh(game.ReplicatedStorage.ParallaxLevelRegistry)
assert(#registry==4 and registry[4].placeholder == true and registry[1].id==1 and registry[2].id==2 and registry[3].id==3,"Unexpected catalogue change")
local level=registry[1]
local template=game.ServerStorage.ParallaxStages.Stage1
local room=template:Clone()
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local Cat=require(game.ReplicatedStorage.Continuous.OpticalCatalogue)
local Guard=fresh(game.ServerScriptService.ParallaxMovementGuard)
local puzzle=Cat.compile(room,level)[1]
local root=Instance.new("Part")
root.Position=room.StartPad.Position+Vector3.yAxis*3
local before={}
for _,p in room:GetDescendants() do
    if p:IsA("BasePart") then assert(p.Anchored);before[p]=p.CFrame end
end
local best,frame,count=math.huge,nil,0
for yaw=-180,179.5,0.5 do
    local f=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(yaw))
    local score,active=Cat.evaluate(puzzle,level,Camera.pose(level,room.CameraFocus.Position,root.Position,f),false,false,false)
    if score<best then best,frame=score,f end
    if active then count+=1 end
end
assert(best<1 and count>=24,"No forgiving horizontal-only solution")
assert(frame.UpVector:Dot(Vector3.yAxis)>0.99999)
assert(not select(2,Cat.evaluate(puzzle,level,Camera.pose(level,room.CameraFocus.Position,root.Position,CFrame.identity),false,false,true)),"Spawn already aligned")
for _,point in {room.StartPad.Position,room.NearFragment.Position,room.AlignmentRoute.AlignmentDeck.Position,room.FarFragment.Position,room.GoalPad.Position} do
    assert(select(2,Cat.evaluate(puzzle,level,Camera.pose(level,room.CameraFocus.Position,point,frame),false,false,false)),"Walking loses alignment")
end
local pose=Camera.pose(level,room.CameraFocus.Position,root.Position,frame)
local saved=room.FarLeft.CFrame
room.FarLeft.CFrame+=Vector3.yAxis*20
assert(not select(2,Cat.evaluate(puzzle,level,pose,false,false,true)),"Landmark geometry ignored")
room.FarLeft.CFrame=saved
for pitch=-180,180,30 do
    for yaw=-180,180,15 do
        Cat.evaluate(puzzle,level,Camera.pose(level,room.CameraFocus.Position,root.Position,
            CFrame.Angles(math.rad(pitch),math.rad(yaw),math.rad(37))),false,false,false)
    end
end
for p,cf in before do assert((p.CFrame.Position-cf.Position).Magnitude<1e-5 and p.CFrame.Rotation==cf.Rotation,"Camera moved geometry") end
assert(room.NearFragment.Size==room.FarFragment.Size)
assert(math.abs(room.NearFragment.Position.Y-room.FarFragment.Position.Y)<1e-4)
local deck=room.AlignmentRoute.AlignmentDeck
for _,edge in {{room.NearLeft,-1},{room.NearRight,1},{room.FarLeft,-1},{room.FarRight,1}} do
    local p=deck.CFrame:PointToObjectSpace(edge[1].Position)
    assert(math.abs(p.X-edge[2]*deck.Size.X/2)<1e-4 and math.abs(math.abs(p.Z)-deck.Size.Z/2)<1e-4,"Markers detached from walkable edges")
end
for _,fragment in {room.NearFragment,room.FarFragment} do
    assert(math.abs(fragment.Position.Y+fragment.Size.Y/2-(deck.Position.Y+deck.Size.Y/2))<1e-4,"Route requires a step/jump")
end
local data={continuous={physics={},active={true}},routeActive=true,gravitySupport=deck,
    gravityController={up=Vector3.yAxis,supportNormal=Vector3.yAxis}}
local stage={room=room,level=level,bridgeParts={[deck]=true}}
local function entry(t) root.Position=room.CrossingEntry.Position;Guard.recordCrossing(data,stage,root,t) end
local function exit(t) root.Position=room.CrossingExit.Position;Guard.recordCrossing(data,stage,root,t) end
exit(1);assert(not data.opticalCrossing,"Exit-first bypass")
entry(2);exit(2.1);assert(not data.opticalCrossing.complete,"Instant crossing accepted")
exit(2.7);assert(data.opticalCrossing.complete)
data.crossedBridges={[deck]=true};assert(Guard.crossed(data,stage))
data.gravitySupport=room.ExitTerrace;root.Position=room.GoalPad.Position
assert(Guard.goalSupported(data,stage,root))
root.Position=room.ExitTerrace.Position-Vector3.yAxis*3
assert(not Guard.goalSupported(data,stage,root),"Underside goal accepted")
data.opticalCrossing=nil;data.gravitySupport=deck;data.gravityController.up=-Vector3.yAxis
entry(3);exit(4);assert(not data.opticalCrossing,"Inverted bridge evidence accepted")
data.gravityController.up=Vector3.yAxis;root.Position=deck.Position-Vector3.yAxis*3
Guard.recordCrossing(data,stage,root,4);assert(not data.opticalCrossing,"Underside bridge accepted")
data.gravityController.supportNormal=Vector3.new(.5,.866,0)
entry(4.1);exit(4.7);assert(data.opticalCrossing.complete,"Rounded edge support rejected")
data.opticalCrossing=nil
data.gravityController.supportNormal=Vector3.yAxis;data.continuous.hold={}
entry(5);assert(not data.opticalCrossing,"Suspended avatar counted")
data.continuous.hold=nil;data.routeActive=false
entry(6);assert(not data.opticalCrossing and not Guard.crossed(data,stage),"Inactive crossing accepted")
data.routeActive=true;entry(7);data.gravitySupport=nil;Guard.recordCrossing(data,stage,root,7.2)
assert(not data.opticalCrossing,"Airborne shortcut retained partial evidence")
room:Destroy();root:Destroy()
return {horizontalWindowDegrees=count/2,bestScore=best,checks={"geometry-derived alignment","spawn disabled","walk-stable optics","fixed world transforms","matching edges and elevation","level continuous route","ordered supported crossing","underside/air/hold/inactive rejection","supported goal"}}
