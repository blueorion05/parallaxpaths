assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local c=game.ReplicatedStorage.ParallaxLevelRegistry:Clone();c.Parent=game.ReplicatedStorage
local registry=require(c);c:Destroy();assert(#registry>=7 and registry[7].objects and not registry[7].developmentDependency)
for i=1,6 do assert(game.ServerStorage.ParallaxStages["Stage"..i]) end
local room=game.ServerStorage.ParallaxStages.Stage7:Clone();room.Name="TurningGateGeometryCheck";room.Parent=workspace
local ok,result=xpcall(function()
    local cube=room.TurningMonument
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={room};params.RespectCanCollide=true
    local ray=workspace:Raycast(Vector3.new(0,12,-22),Vector3.new(0,0,44),params)
    assert(ray and ray.Instance:IsDescendantOf(cube),"Initial passage is already connected")
    assert(cube:GetAttribute("InitialYaw")==90)
    assert(room.CelestialRuins.GoldenObjectSphere.Shape==Enum.PartType.Ball)
    for _,name in {"DestinationRoof","DestinationBack","DestinationWest","DestinationEast","FrontBarrier","EntranceJamb","EntranceOverhang","PortalBaffle"} do
        assert(not room:FindFirstChild(name),"Destination must remain open: "..name)
    end
    cube:PivotTo(cube:GetAttribute("AlignedPivot"))
    local samples=0
    for _,x in {-4,0,4} do for z=-44,44,4 do
        local from=Vector3.new(x,12,z)
        local floor=workspace:Raycast(from,Vector3.new(0,-8,0),params)
        assert(floor and math.abs(floor.Position.Y-8)<.01,"Aligned walkway has a gap")
        assert(not workspace:Raycast(from,Vector3.new(0,12,0),params),"Passage lacks avatar clearance")
        samples+=1
    end end
    cube:PivotTo(cube:GetAttribute("AlignedPivot")*CFrame.Angles(0,math.pi,0))
    for _,x in {-4,0,4} do for z=-44,44,4 do
        local hit=workspace:Raycast(Vector3.new(x,12,z),Vector3.new(0,-8,0),params)
        assert(hit and math.abs(hit.Position.Y-8)<.01,"Reversed aligned passage has a gap")
        samples+=1
    end end
    assert(not workspace:Raycast(Vector3.new(0,11,22),Vector3.new(0,0,55),params),"Exit path must be unobstructed")
    for _,p in room:GetDescendants() do if p:IsA("BasePart") then assert(p.Anchored) end end
    return {result="PASS",alignedFloorSamples=samples,openDestination=true,initialYaw=90}
end,debug.traceback)
room:Destroy();assert(ok,result);return result
