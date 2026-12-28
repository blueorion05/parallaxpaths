-- Isolated Edit fixtures: lifecycle, readiness, cancellation, leases and fallbacks.
local RS=game.ReplicatedStorage
local modules=Instance.new("Folder");modules.Name="LV07LifecycleModules";modules.Parent=RS
for _,name in {"ParallaxTurningGateStyle","ParallaxCelestialPopStyle","ParallaxCelestialPopMesh","ParallaxCelestialPopBevel","ParallaxCelestialPopFoliage","ParallaxCelestialPopScenery","ParallaxCelestialPopEnvironment"}do RS[name]:Clone().Parent=modules end
for _,name in {"ParallaxCelestialPopPalette","ParallaxLightingStandard","ParallaxObjectIsolation"}do local m=Instance.new("ModuleScript");m.Name=name;m.Source="return require(game.ReplicatedStorage."..name..")";m.Parent=modules end
local Environment=require(modules.ParallaxCelestialPopEnvironment)
local Gate=require(modules.ParallaxTurningGateStyle)
local Style=require(modules.ParallaxCelestialPopStyle)
local Mesh=require(modules.ParallaxCelestialPopMesh)
local env=Environment.new();local fixtures={}
local function keep(m)table.insert(fixtures,m);return m end
local function clone()local r=keep(game.ServerStorage.ParallaxStages.Stage7:Clone());r.Name="LV07LifecycleFixture";r.Parent=workspace;return r end
local function waitFor(fn,timeout)local t=os.clock()+(timeout or 10);repeat if fn()then return end;task.wait(.03)until os.clock()>t;error("Fixture readiness timeout")end
local baseline={};for _,k in {"Brightness","ClockTime","GlobalShadows","Ambient","OutdoorAmbient","ExposureCompensation","EnvironmentDiffuseScale","EnvironmentSpecularScale","FogStart","FogEnd","FogColor"}do baseline[k]=game.Lighting[k]end
local skies={};for _,s in game.Lighting:GetChildren()do if s:IsA("Sky")then skies[s]=s.Parent end end
local ok,result=xpcall(function()
 local room=clone();local original={};for _,p in room:GetDescendants()do if p:IsA("BasePart")then original[p]=p.Transparency end end
 for i=1,10 do
  env:apply(room,"TurningGate");waitFor(function()return room:FindFirstChild("CelestialCraft")end)
  assert(#room.CelestialCraft:GetChildren()==13 and next(room.CelestialCraft:GetAttributes())==nil,"Incomplete stationary craft")
  env:clear();assert(not room:FindFirstChild("CelestialCraft")and not room:FindFirstChild("CelestialScenery"),"Leaked presentation")
  for p,v in original do assert(p.Transparency==v,"Source restoration")end
  for k,v in baseline do assert(game.Lighting[k]==v,"Lighting restoration "..k)end
  for s,parent in skies do assert(s.Parent==parent,"Sky restoration")end
 end
 -- Replication arrives nine seconds after markers, without timeout abandonment.
 local delayed=clone();local held={}
 for _,c in delayed:GetChildren()do if c.Name~="CameraFocus"then table.insert(held,c);c.Parent=nil end end
 env:apply(delayed,"TurningGate");task.wait(9)
 assert(not delayed:FindFirstChild("CelestialCraft"),"Partial room mounted")
 for _,c in held do c.Parent=delayed end
 waitFor(function()return delayed:FindFirstChild("CelestialCraft")end);env:clear()
 local stale=clone();env:apply(stale,"TurningGate");env:clear();task.wait(.2);assert(not stale:FindFirstChild("CelestialCraft"),"Cancelled room committed")
 local p=keep(Instance.new("Part"));p.Name="Lease";p.Transparency=.2;p.Parent=room
 local a=Style.hideSources(room,function(v)return v==p end);local b=Style.hideSources(room,function(v)return v==p end)
 a();assert(p.Transparency==1);p.Transparency=.35;task.wait();assert(p.Transparency==1);b();assert(math.abs(p.Transparency-.35)<1e-6)
 local authors,done=0,0
 for i=1,2 do task.spawn(function()local m=Mesh.cached("LV07Concurrent",function(v,f)authors+=1;task.wait(.1);Mesh.box(v,f,CFrame.identity,Vector3.one,.1,Color3.new(1,1,1),false)end);m:Destroy();done+=1 end)end
 waitFor(function()return done==2 end);assert(authors==1,"Duplicate mesh author")
 local cancelled=Gate.architecture(room,Gate.origin(room),false,function()return false end);assert(not cancelled.model.Parent);cancelled.clear()
 local fallback=keep(Instance.new("Folder"));fallback.Name="LV07FallbackModules";fallback.Parent=RS
 for _,s in modules:GetChildren()do s:Clone().Parent=fallback end
 fallback.ParallaxCelestialPopMesh.Source="return {cached=function()error('Simulated missing mesh')end}"
 local r=clone();local craft=require(fallback.ParallaxTurningGateStyle).architecture(r,Gate.origin(r),false)
 for _,g in Gate.groups(r,Gate.origin(r),false)do for _,source in g.parts do assert(source.Transparency==0,"Fallback lost source")end end
 craft.clear()
 local scenery=require(fallback.ParallaxTurningGateStyle).scenery(r)
 for _,v in scenery:GetDescendants()do if v:IsA("BasePart")then assert(not v.CanCollide and not v.CanTouch and not v.CanQuery and not v.CastShadow)end end;scenery:Destroy()
 return {restorationCycles=10,descendantDelaySeconds=9,concurrentAuthors=authors,sharedLeases=true,cancellation=true,missingMeshFallback=true,passiveSceneryFallback=true}
end,debug.traceback)
env:clear();for _,f in fixtures do f:Destroy()end;modules:Destroy();assert(ok,result);return result
