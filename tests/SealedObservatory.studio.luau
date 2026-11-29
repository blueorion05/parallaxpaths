-- Installed content checks. No shared controller/physics modifications.
assert(not game:GetService("RunService"):IsRunning())
local c=game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
c.Parent=game.ReplicatedStorage
local levels=require(c);c:Destroy()
assert(#levels==7 and levels[5].id==5 and levels[5].available)
for i=1,4 do assert(game.ServerStorage.ParallaxStages["Stage"..i]) end
local level=levels[5]
local source=game.ServerStorage.ParallaxStages.Stage5
assert(source:GetAttribute("BuildId")=="PP-LV05-BUILD-002")
local room=source:Clone();room.Name="ObservatoryGeometryCheck";room.Parent=workspace
local ok,result=xpcall(function()
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    local Cat=require(game.ReplicatedStorage.Continuous.OpticalCatalogue)
    local Camera=require(game.ReplicatedStorage.Continuous.Camera)
    local Rules=require(game.ServerScriptService.ParallaxPuzzleRules)
    assert(Rules.bridgeViews(room,level)[room.ApproachRoute.OpticalSpan1]==1)
    local puzzle=Cat.compile(room,level)[1]
    local function active(frame)
        return select(2,Cat.evaluate(puzzle,level,Camera.pose(level,room.CameraFocus.Position,room.StartPad.Position,frame),false,false,false))
    end
    assert(active(CFrame.Angles(0,-math.pi/2,0)))
    assert(not active(CFrame.identity) and not active(CFrame.Angles(0,math.pi/2,0)))
    local accepted=0
    for yaw=-180,179.5,.5 do if active(CFrame.Angles(0,math.rad(yaw),0)) then accepted+=1 end end
    assert(accepted>=15 and accepted<100,"Unusable or overly broad alignment")
    for _,p in room.CelestialRuins:GetDescendants() do
        if p:IsA("BasePart") then assert(not p.CanCollide and not p.CanQuery and not p.CanTouch,"Decorative shortcut") end
    end
    local floor,roof={},{}
    for _,p in room:GetChildren() do
        if p:IsA("BasePart") and p.Name:sub(1,5)=="Floor" then table.insert(floor,p) end
        if p:IsA("BasePart") and p.Name:sub(1,4)=="Roof" then table.insert(roof,p) end
    end
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include
    local tested=0
    for x=-36,36,4 do for z=4,76,4 do
        if math.abs(x)+math.abs(z-40)<54 then
            local point=basis:PointToWorldSpace(Vector3.new(x,25,z))
            params.FilterDescendantsInstances=floor
            assert(workspace:Raycast(point,Vector3.new(0,-20,0),params),"Floor gap")
            params.FilterDescendantsInstances=roof
            assert(workspace:Raycast(point,Vector3.new(0,30,0),params),"Roof gap")
            tested+=1
        end
    end end
    params.FilterDescendantsInstances={room}
    params.RespectCanCollide=true
    -- Direct exterior flights toward the goal must strike physical enclosure.
    local goal=basis:PointToWorldSpace(Vector3.new(0,20,56))
    for i=0,31 do
        local a=i*math.pi/16
        local from=basis:PointToWorldSpace(Vector3.new(math.cos(a)*85,20,40+math.sin(a)*85))
        assert(workspace:Raycast(from,goal-from,params),"Direct exterior shortcut")
    end
    local from=basis:PointToWorldSpace(Vector3.new(0,20,-10))
    assert(workspace:Raycast(from,goal-from,params).Instance==room.PassageBarrier,"Entrance has direct goal route")
    local Guard=require(game.ServerScriptService.ParallaxMovementGuard)
    local stage={level=level,bridgeParts={}}
    for _,p in room.ApproachRoute:GetChildren() do stage.bridgeParts[p]=true end
    assert(not Guard.crossed({crossedBridges={[room.ApproachRoute.OpticalSpan1]=true}},stage))
    assert(Guard.crossed({crossedBridges={[room.ApproachRoute.OpticalSpan1]=true,[room.ApproachRoute.OpticalSpan2]=true}},stage))
    local waiting=require(game.ReplicatedStorage.ParallaxCompletionWaiting).create(workspace)
    assert(waiting:GetAttribute("ParallaxWaitingPlatform") and waiting.Platform.Size.X>=80)
    assert(waiting.StartPad.Position.Y>waiting.Platform.Position.Y)
    waiting:Destroy()
    for _,l in levels do assert(l.id>0 and l.template~="SharedStage0") end
    return {yawSamples=accepted,sealedFloorAndRoofSamples=tested,exteriorRays=32,result="PASS"}
end,debug.traceback)
room:Destroy()
assert(ok,result)
return result
