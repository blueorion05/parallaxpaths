-- Installed geometry and production optical/support contracts; Edit mode.
assert(not game:GetService("RunService"):IsRunning())
local m=game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
m.Parent=game.ReplicatedStorage
local levels=require(m);m:Destroy()
local level=levels[4]
assert(#levels>=8 and level.id==4 and not level.placeholder and level.available)
local room=game.ServerStorage.ParallaxStages.Stage4
assert(room:GetAttribute("BuildId")=="PP-LV04-BUILD-001" and not room:GetAttribute("ParallaxPlaceholder"))
local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
local Cat=require(game.ReplicatedStorage.Continuous.OpticalCatalogue)
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local puzzle=Cat.compile(room,level)[1]
local aligned=CFrame.Angles(0,-math.pi/2,0)
local function active(frame,position)
    return select(2,Cat.evaluate(puzzle,level,Camera.pose(level,room.CameraFocus.Position,position or room.StartPad.Position,frame),false,false,false))
end
assert(not active(CFrame.identity) and active(aligned))
assert(not active(CFrame.Angles(0,math.pi/2,0)),"Reverse-depth alignment accepted")
local accepted=0
for yaw=-180,179.5,.5 do
    if active(CFrame.Angles(0,math.rad(yaw),0)) then accepted+=1 end
end
assert(accepted>=30 and accepted<100,"Alignment window is not usable/bounded")
local solid,arch=0,0
for _,p in room:GetDescendants() do
    if p:IsA("BasePart") then
        assert(p.Anchored and not p:IsA("Seat"))
        if p.CanCollide then
            solid+=1
            assert(p.Parent==room or p.Parent==room.AqueductRoute,"Decoration provides a shortcut")
        end
        if p:IsDescendantOf(room.CelestialRuins) then assert(not p.CanCollide and not p.CanQuery and not p.CanTouch) end
        if p.Name=="ArchVoussoir" then arch+=1 end
    end
end
assert(solid==8 and arch==72)
for i,z in {-48,-16,16,48} do
    local name=({"StartTerrace","FirstWalkway","SecondWalkway","DestinationTerrace"})[i]
    local p=room[name]
    assert(math.abs(p.Position.Y+p.Size.Y/2)<1e-4 and p.Size.X==24)
    assert(math.abs(basis:PointToObjectSpace(p.Position).Z-z)<1e-4)
    assert(active(aligned,p.Position),"Walking changes alignment")
end
for i,z in {-32,0,32} do
    local deck=room.AqueductRoute["OpticalSpan"..i]
    assert(deck.Size==Vector3.new(12,2,12) and math.abs(deck.Position.Y+1)<1e-4)
    for _,side in {{"Left",-6},{"Right",6}} do
        for _,endCap in {{"Near",-6},{"Far",6}} do
            local point=deck.CFrame:PointToObjectSpace(room[endCap[1]..i..side[1]].Position)
            assert((point-Vector3.new(side[2],1,endCap[2])).Magnitude<1e-4,"Detached optical marker")
        end
    end
end
local up=basis:VectorToWorldSpace(-Vector3.zAxis)
assert(room.GoalPad.CFrame.UpVector:Dot(up)>.999 and room.GoalPad.CFrame.LookVector:Dot(-Vector3.yAxis)>.999)
local goal=basis:PointToObjectSpace(room.GoalPad.Position)
assert(math.abs(goal.Y-34)<1e-4 and goal.Y<44-7 and math.abs(goal.X)<1e-4)
local Rules=require(game.ServerScriptService.ParallaxPuzzleRules)
assert(Rules.bridgeViews(room,level)[room.AqueductRoute.OpticalSpan1]==1)
-- All three span supports are required before a goal proximity check may clear.
local Guard=require(game.ServerScriptService.ParallaxMovementGuard)
local stage={level=level,bridgeParts={}}
for _,p in room.AqueductRoute:GetChildren() do stage.bridgeParts[p]=true end
local data={crossedBridges={}}
assert(not Guard.crossed(data,stage))
data.crossedBridges[room.AqueductRoute.OpticalSpan1]=true
data.crossedBridges[room.AqueductRoute.OpticalSpan2]=true
assert(not Guard.crossed(data,stage),"Skipping a span can complete")
data.crossedBridges[room.AqueductRoute.OpticalSpan3]=true
assert(Guard.crossed(data,stage))
return {acceptedYawSamples=accepted,colliders=solid,archStones=arch,
    result="PASS: stationary aqueduct, bounded horizontal alignment, depth rejection, three-span evidence, clear surfaces, wall-relative portal; decoration cannot support shortcuts"}
