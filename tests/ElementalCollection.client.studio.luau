local R=game.ReplicatedStorage
local New,Before=require(R.Continuous.Renderer),require(R.BeforeSphere027.Renderer)
local Jewelry,G=require(R.Continuous.OrbitalJewelry),require(R.Continuous.ElementalSphere)
local h=Instance.new('Frame');h.Visible=false;h.Parent=game.Players.LocalPlayer.PlayerGui
local out={checks=0,unchangedSkins=0,geometry={},gemClearance={}}
local function check(ok,msg)assert(ok,msg);out.checks+=1 end
for _,id in {'Frostbite','Magma'}do
 local key=id=='Frostbite'and 'sphere.frostbite.v1'or 'sphere.magma.v1'
 for _,size in {94,84}do h.Size=UDim2.fromOffset(size,size)
  local r=New.new(h,key);check(r.sculpted and r.sculpted.solid,'New renderer mounted')
  check(#r.sculpted.fx==0,'No old particle-like effects')
  check((r.sculpted.parts.SnowflakeRelief~=nil)==(id=='Frostbite'),'Distinct identity motif')
  for _,q in {3,1}do
   r.quality=q;r.reduceMotion=false;r:paint(CFrame.identity,false,false,false)
   local count={parts=0,triangles=0}
   for _,p in r.sculpted.parts do
    check(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery,'Passive')
    if p.Transparency<1 then count.parts+=1;count.triangles+=p:GetAttribute('Triangles')end
   end
   out.geometry[id..'/'..q]=count
   for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}do for i=0,24 do
    local cf=CFrame.fromAxisAngle(axis,i*math.pi/12);r:paint(cf,false,false,false)
    check((r.model:GetPivot().UpVector-cf.UpVector).Magnitude<1e-5,'Unrestricted connected rotation')
    local radius=r.sculpted.parts.IconOrbitalJewelry:GetAttribute('Radius')
    check(radius<6*math.sin(math.rad(r.viewport.CurrentCamera.FieldOfView/2)),'Passive clipping')
   end end
   r.reduceMotion=true;r:paint(CFrame.identity,false,false,false)
   check(not r.sculpted.solid.sparkle or r.sculpted.solid.sparkle.part.Transparency==1,'Reduced Motion')
   check(r.sculpted.parts[q==1 and 'IconOrbitalJewelryLow'or 'IconOrbitalJewelry'].Transparency==0,'Jewelry retained')
  end
  r:destroy()
 end
end
for _,item in require(R.ParallaxSphereCatalogue).items do
 if not item.official or item.art=='Frostbite'or item.art=='Magma'then continue end
 local a,b=Before.new(h,item.key),New.new(h,item.key)
 check(a.sculpted and b.sculpted,'Unchanged skin mounts')
 local n,m=0,0
 for name,p in a.sculpted.parts do local q=b.sculpted.parts[name];n+=1
  check(q and q.Size==p.Size and q.Color==p.Color and q.Transparency==p.Transparency and q.CFrame==p.CFrame and q:GetAttribute('Triangles')==p:GetAttribute('Triangles'),'Preserved '..item.name..' '..name)
 end
 for _ in b.sculpted.parts do m+=1 end;check(n==m and #a.sculpted.fx==#b.sculpted.fx,'Cardinality preserved')
 a:destroy();b:destroy();out.unchangedSkins+=1
end
local failure=R.Continuous:Clone();failure.Name='GemAllocationFailureQA';failure.Parent=R
failure.ToonSphere.Source=failure.ToonSphere.Source:gsub('local function builder%(scratch, reuseNormals%)','local function builder(scratch, reuseNormals) error("Injected allocation denial")',1)
for _,key in {'sphere.frostbite.v1','sphere.magma.v1'}do
 local r=require(failure.Renderer).new(h,key)
 check(not r.sculpted and r.model.PrimaryPart~=nil,'Functional primitive fallback')
 r:paint(CFrame.Angles(.4,.6,.2),true,true,true);check(r.stroke.Transparency<1,'Fallback input feedback')
 r:destroy()
end
failure:Destroy();h:Destroy();return out

