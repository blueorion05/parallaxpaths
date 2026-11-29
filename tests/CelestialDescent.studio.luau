-- Installed Level6 content validation. No player or shared-mechanics changes.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local copy=game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
copy.Parent=game.ReplicatedStorage
local registry=require(copy);copy:Destroy()
assert(#registry==6 and registry[6].id==6 and registry[6].available)
local level=registry[6]
assert(not level.opticalBridges and not level.puzzle and not level.gravity)
assert(level.camera.lockOrigin==false)
for i=1,5 do assert(game.ServerStorage.ParallaxStages["Stage"..i]) end
local room=game.ServerStorage.ParallaxStages.Stage6:Clone()
room.Name="DescentGeometryCheck";room.Parent=workspace
local ok,result=xpcall(function()
    local solidCount=0
    for _,p in room:GetDescendants() do if p:IsA("BasePart") then
        assert(p.Anchored and not p:GetAttribute("RequiredView"))
        if p.CanCollide then solidCount+=1 end
        if p:IsDescendantOf(room.CelestialRuins) then
            assert(not p.CanCollide and not p.CanQuery and not p.CanTouch,"Decorative support")
        end
    end end
    assert(room.LandingMonolith.Size.Y>=80 and room.LandingMonolith.Size.Z>=40)
    assert(room.TransferPlatform.Size.X>=60 and room.TransferPlatform.Size.Z>=44)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={room};params.RespectCanCollide=true
    local rays=0
    local function blocked(from,to)
        assert(workspace:Raycast(from,to-from,params),"Direct gravity shortcut "..tostring(from))
        rays+=1
    end
    -- Spawn footprint, goal volume and common exterior/roof approaches.
    for _,x in {-54,-46,-38} do for _,z in {-32,-24,-16} do
        for _,goal in {Vector3.new(-3,-5,58),Vector3.new(0,-5,59),Vector3.new(3,-3,60)} do
            blocked(Vector3.new(x,55,z),goal)
        end
    end end
    for i=0,31 do
        local a=i*math.pi/16
        blocked(Vector3.new(8+math.cos(a)*90,-2,46+math.sin(a)*90),room.GoalPad.Position)
    end
    for _,x in {-12,0,12,24} do for _,z in {32,44,56} do
        blocked(Vector3.new(x,70,z),room.GoalPad.Position)
        blocked(Vector3.new(x,-35,z),room.GoalPad.Position)
    end end
    -- Clear, broad intended landing rays; all use existing solid architecture.
    for _,y in {20,40,55,65} do for _,z in {-32,-24,-14} do
        local hit=workspace:Raycast(Vector3.new(-30,y,z),Vector3.new(25,0,0),params)
        assert(hit and hit.Instance==room.LandingMonolith,"Monolith landing blocked")
    end end
    for _,x in {-22,-18,-15} do for _,z in {-22,-14,0} do
        local hit=workspace:Raycast(Vector3.new(x,8,z),Vector3.new(0,-25,0),params)
        assert(hit and hit.Instance==room.TransferPlatform,"Transfer landing blocked")
    end end
    for _,x in {16,20,24} do
        local hit=workspace:Raycast(Vector3.new(x,-5,22),Vector3.new(0,0,48),params)
        assert(hit and hit.Instance==room.DestinationBack,"Entrance blocked")
    end
    return {result="PASS",solidParts=solidCount,blockedShortcutRays=rays,landingRays=24}
end,debug.traceback)
room:Destroy()
assert(ok,result)
return result
