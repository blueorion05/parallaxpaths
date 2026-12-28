-- PP-LV04-VISUAL-001. Isolated lifecycle and functional missing-mesh checks.
assert(game:GetService("RunService"):IsStudio())
local liveModules=Instance.new("Folder");liveModules.Name="LV04FreshModules";liveModules.Parent=game.ReplicatedStorage
for _,name in {"ParallaxCelestialPopEnvironment","ParallaxCelestialPopStyle","ParallaxCelestialPopScenery","ParallaxCelestialPopFoliage","ParallaxBrokenAqueductStyle","ParallaxCelestialPopMesh"}do
    local m=game.ReplicatedStorage[name]:Clone();m.Parent=liveModules
end
local p=Instance.new("ModuleScript");p.Name="ParallaxCelestialPopPalette";p.Source="return require(game.ReplicatedStorage.ParallaxCelestialPopPalette)";p.Parent=liveModules
local standard=Instance.new("ModuleScript");standard.Name="ParallaxLightingStandard";standard.Source="return require(game.ReplicatedStorage.ParallaxLightingStandard)";standard.Parent=liveModules
local Environment=require(liveModules.ParallaxCelestialPopEnvironment)
local Lighting=game.Lighting
local function snapshot()
    local s={}
    for _,k in {"Brightness","ClockTime","Ambient","OutdoorAmbient","ExposureCompensation","ColorShift_Top","ColorShift_Bottom","GlobalShadows","ShadowSoftness","EnvironmentDiffuseScale","EnvironmentSpecularScale","FogStart","FogEnd","FogColor"}do s[k]=Lighting[k]end
    return s
end
local initial=snapshot()
local skies={};for _,s in Lighting:GetChildren()do if s:IsA("Sky")then skies[s]=s.Parent end end
local room=game.ServerStorage.ParallaxStages.Stage4:Clone();room.Name="LV04LifecycleFixture";room.Parent=workspace.ParallaxRooms
local original={};for _,p in room:GetDescendants()do if p:IsA("BasePart")then original[p]=p.Transparency end end
local env=Environment.new()
for i=1,10 do
    env:apply(room,"BrokenAqueduct")
    local deadline=os.clock()+10
    repeat task.wait(.05)until room:FindFirstChild("CelestialCraft")or os.clock()>deadline
    assert(room:FindFirstChild("CelestialCraft")and room:FindFirstChild("CelestialScenery"),"Missing visual mount")
    assert(next(room.CelestialCraft:GetAttributes())==nil,"Mesh fallback")
    local meshes=0
    for _,p in room.CelestialCraft:GetChildren()do if p:IsA("MeshPart")then meshes+=1 end end
    assert(meshes==20,"Shell count")
    env:clear()
    assert(not room:FindFirstChild("CelestialCraft")and not room:FindFirstChild("CelestialScenery"),"Leaked model")
    for p,t in original do assert(p.Transparency==t,"Original visibility")end
    for k,v in initial do assert(Lighting[k]==v,"Lighting restoration "..k)end
    for sky,parent in skies do assert(sky.Parent==parent,"Original sky")end
end
room:Destroy()
local delayed=Instance.new("Model");delayed.Name="LV04DelayedFixture";delayed.Parent=workspace.ParallaxRooms
env:apply(delayed,"BrokenAqueduct")
assert(not delayed:FindFirstChild("CelestialScenery"))
local focus=Instance.new("Part");focus.Name="CameraFocus";focus.Parent=delayed
task.wait(.2);assert(delayed:FindFirstChild("CelestialScenery"),"Delayed marker")
env:clear();delayed:Destroy()
local stale=Instance.new("Model");stale.Name="LV04StaleFixture";stale.Parent=workspace.ParallaxRooms
env:apply(stale,"BrokenAqueduct");env:clear()
focus=Instance.new("Part");focus.Name="CameraFocus";focus.Parent=stale
task.wait(.2);assert(not stale:FindFirstChild("CelestialScenery"),"Stale mount");stale:Destroy()
local folder=Instance.new("Folder");folder.Name="LV04MeshFailureFixture";folder.Parent=game.ReplicatedStorage
for _,name in {"ParallaxCelestialPopStyle","ParallaxCelestialPopScenery","ParallaxCelestialPopFoliage","ParallaxBrokenAqueductStyle"}do
    local m=game.ReplicatedStorage[name]:Clone();m.Parent=folder
end
local palette=Instance.new("ModuleScript");palette.Name="ParallaxCelestialPopPalette";palette.Source="return require(game.ReplicatedStorage.ParallaxCelestialPopPalette)";palette.Parent=folder
local mesh=Instance.new("ModuleScript");mesh.Name="ParallaxCelestialPopMesh";mesh.Source="return {cached=function()error('Simulated mesh unavailable')end}";mesh.Parent=folder
room=game.ServerStorage.ParallaxStages.Stage4:Clone();room.Name="LV04FallbackFixture";room.Parent=workspace.ParallaxRooms
local craft=require(folder.ParallaxBrokenAqueductStyle).craft(room)
for _,p in room.CelestialRuins:GetChildren()do
    if p.Name=="IvoryColumn"or p.Name=="LimestoneTile"or p.Name=="AzureTile"then assert(p.Transparency==0,"Lost architecture fallback")end
end
local scenery=require(folder.ParallaxBrokenAqueductStyle).scenery(room)
for _,p in scenery:GetDescendants()do if p:IsA("BasePart")then assert(not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow)end end
craft.clear();scenery:Destroy();room:Destroy();folder:Destroy()
for k,v in initial do assert(Lighting[k]==v,"Final restoration "..k)end
liveModules:Destroy()
return {cycles=10,shells=20,checks={"Original lighting and Sky restored","Original source visibility restored","No duplicate craft/scenery","Delayed marker readiness","Context exit cancellation","Missing mesh keeps architecture visible","Passive primitive scenery fallback","Fixtures removed"}}

