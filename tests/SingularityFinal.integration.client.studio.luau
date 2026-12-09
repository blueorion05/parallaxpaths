-- Actual-place, memory-only renderer, fallback and other-skin regression checks.
local R=game.ReplicatedStorage
local Renderer=require(R.Continuous.Renderer)
local Before=require(R.SingularityBefore.Renderer)
local result={checks=0,unchangedSkins=0,counts={}}
local function check(ok,why)assert(ok,why);result.checks+=1 end
local function close(a,b)return (a.UpVector-b.UpVector).Magnitude<2e-5 and (a.RightVector-b.RightVector).Magnitude<2e-5 end
local host=Instance.new("Frame");host.Size=UDim2.fromOffset(94,94);host.Visible=false;host.Parent=game.Players.LocalPlayer.PlayerGui.ParallaxHUD
local function counts(r)
 local c={residentParts=0,residentTriangles=0,visibleParts=0,visibleTriangles=0}
 for _,p in r.sculpted.parts do
  c.residentParts+=1;c.residentTriangles+=p:GetAttribute("Triangles")or 0
  if p.Transparency<1 then c.visibleParts+=1;c.visibleTriangles+=p:GetAttribute("Triangles")or 0 end
 end
 return c
end
local a,b=Renderer.new(host,"sphere.singularity.v1"),Renderer.new(host,"sphere.singularity.v1")
check(a.sculpted~=nil and b.sculpted~=nil,"Integrated meshes mount")
check(a.sculpted.entry==b.sculpted.entry,"Shared cached mesh templates")
check(a.sculpted.interior~=b.sculpted.interior,"Per-instance motion isolation")
check(#a.sculpted.fx==0,"No exterior effects")
for _,hz in {30,60,144}do
 local r=Renderer.new(host,"sphere.singularity.v1");local s=r.sculpted
 local module=require(R.Continuous.SingularitySphere);local Toon=require(R.Continuous.ToonSphere)
 for i=0,hz*8 do
  local t=i/hz;local cf=CFrame.fromAxisAngle(Vector3.xAxis,t*8)*CFrame.fromAxisAngle(Vector3.yAxis,math.sin(t*4)*3)*CFrame.fromAxisAngle(Vector3.zAxis,t*-5)
  r.model:PivotTo(cf);Toon.animate(s,cf,t,3,false)
  check(close(r.model:GetPivot(),cf),"Shell copies continuous input")
  check(s.interior.tilt.Magnitude<.60,"Bounded mixed-axis following")
  local rel=s.parts.LavenderOrbitAndBezel.CFrame:ToObjectSpace(s.parts.AttachedBlackHoleOrnament.CFrame)
  check(rel.Position.Magnitude<1e-5 and close(rel,CFrame.identity),"Ornament and band share one orbit frame")
 end
 local held=s.interior.shell
 for i=1,hz*4 do Toon.animate(s,held,8+i/hz,3,false)end
 check(s.interior.tilt.Magnitude<1e-6,"Upright recovery with held shell")
 check(s.interior.shell==held,"Gameplay frame unmodified")
 local phase=s.interior.swirlPhase
 Toon.animate(s,CFrame.Angles(1,2,3),13,3,true)
 for i=1,hz do Toon.animate(s,CFrame.fromAxisAngle(Vector3.zAxis,i/hz),13+i/hz,3,true)end
 check(s.interior.swirlPhase==phase and s.interior.tilt.Magnitude==0,"Reduced Motion freezes upright contents")
 Toon.animate(s,held,15,1,false);result.counts.low=counts(r)
 for i=1,hz do Toon.animate(s,held,15+i/hz,1,false)end
 check(s.interior.swirlPhase==phase,"Low Effects freezes ambient phases")
 Toon.animate(s,held,17,3,false);result.counts.full=counts(r)
 check(result.counts.low.visibleTriangles<result.counts.full.visibleTriangles*.65,"Low Effects reduces rendered geometry")
 check(result.counts.low.visibleParts<result.counts.full.visibleParts,"Low Effects reduces visible part count")
 for _,p in s.parts do
  check(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery and not p.CastShadow,"Passive cosmetic part")
  if p:GetAttribute("SphereFrame")=="Interior"or p:GetAttribute("SphereFrame")=="Energy"or p:GetAttribute("SphereFrame")=="Stars"then check(p:GetAttribute("AuthoredRadius")+.006<.965,"Animated containment")end
 end
 r:destroy()
end
a:destroy();b:destroy()
for _,item in require(R.ParallaxSphereCatalogue).items do
 if not item.official or item.art=="Singularity"then continue end
 local old,new=Before.new(host,item.key),Renderer.new(host,item.key)
 check(old.sculpted~=nil and new.sculpted~=nil,item.name.." mounts")
 local nc,oc=0,0
 for name,p in old.sculpted.parts do
  oc+=1;local q=new.sculpted.parts[name]
  check(q and q.Size==p.Size and q.CFrame==p.CFrame and q.Color==p.Color and q.Transparency==p.Transparency
   and q:GetAttribute("Triangles")==p:GetAttribute("Triangles")and q:GetAttribute("SphereFrame")==p:GetAttribute("SphereFrame"),item.name.." exact mesh "..name)
 end
 for _ in new.sculpted.parts do nc+=1 end
 check(nc==oc and #new.sculpted.fx==#old.sculpted.fx,item.name.." exact cardinality")
 for _,mode in {{3,true},{1,false},{3,false}}do
  old.quality,old.reduceMotion=mode[1],mode[2];new.quality,new.reduceMotion=mode[1],mode[2]
  old:paint(CFrame.Angles(.2,.5,.1),false,false,false);new:paint(CFrame.Angles(.2,.5,.1),false,false,false)
  check(new.sculpted.layers.Floating==nil or old.sculpted.layers.Floating~=nil,item.name.." preference layers preserved")
 end
 old:destroy();new:destroy();result.unchangedSkins+=1
end
local failure=R.Continuous:Clone();failure.Name="SingularityAssetFailure";failure.Parent=R
failure.SingularitySphere.Source=failure.SingularitySphere.Source:gsub("134187332225528","1")
failure.SingularitySphere.AccretionSurface.ColorMap="rbxassetid://1"
local Bad=require(failure.Renderer)
local fallback=Bad.new(host,"sphere.singularity.v1")
check(fallback.degraded and not fallback.sculpted,"Real failed image fetch enters fallback")
check(fallback.independent:FindFirstChild("ContainedBlackHole")~=nil,"Texture-free black-hole fallback")
fallback:paint(CFrame.Angles(1,2,3),true,true,true)
check(fallback.model.PrimaryPart~=nil and fallback.stroke.Transparency<1,"Fallback controls remain functional")
fallback:destroy()
local Nav=require(failure.Navigator)
local prior=Bad.new(host,"sphere.blue.v1")
local n=setmetatable({grip=host,skinId="sphere.blue.v1",renderer=prior},{__index=Nav})
n:setSkin("sphere.singularity.v1",{["sphere.singularity.v1"]=true})
local deadline=os.clock()+12
while n.skinLoading and os.clock()<deadline do task.wait()end
check(not n.skinLoading and n.renderer==prior and not prior.destroyed,"Previous renderer retained after real texture failure")
check(n.skinRetryAfter>os.clock(),"Failure retries are bounded")
prior:destroy();failure:Destroy()
host:Destroy()
result.cache=require(R.Continuous.ToonSphere).stats()
return result
