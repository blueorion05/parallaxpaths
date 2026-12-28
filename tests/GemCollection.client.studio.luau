local R=game.ReplicatedStorage
local New,Before=require(R.Continuous.Renderer),require(R.BeforeSphere022.Renderer)
local Jewelry,G=require(R.Continuous.OrbitalJewelry),require(R.Continuous.GemSphere)
local h=Instance.new('Frame');h.Visible=false;h.Parent=game.Players.LocalPlayer.PlayerGui
local out={checks=0,unchangedSkins=0,geometry={},gemClearance={}}
local function check(ok,msg)assert(ok,msg);out.checks+=1 end
for _,id in {'Jade','Prismatic'}do
 local faces={}
 Jewelry.build(function(p,n,c)
  check(math.abs(n.Magnitude-1)<1e-5,'Unit jewelry normal');return p
 end,function(a,b,c)
  check((b-a):Cross(c-a).Magnitude>1e-9,'Degenerate jewelry face');table.insert(faces,{a,b,c})
 end,G.styles[id],false)
 local edges,minRadius={},math.huge
 local function key(p)return string.format('%.5f,%.5f,%.5f',p.X,p.Y,p.Z)end
 for i=#faces-55,#faces do local t=faces[i]
  for _,e in {{t[1],t[2]},{t[2],t[3]},{t[3],t[1]}}do local a,b=key(e[1]),key(e[2]);local k=a<b and a..'/'..b or b..'/'..a;edges[k]=(edges[k]or 0)+1 end
  for a=0,10 do for b=0,10-a do minRadius=math.min(minRadius,(t[1]*(a/10)+t[2]*(b/10)+t[3]*(1-(a+b)/10)).Magnitude)end end
 end
 for _,n in edges do check(n==2,'Closed finished gemstone')end
 check(minRadius>.975,'Gemstone intersects body');out.gemClearance[id]=minRadius-.965
 local key=id=='Jade'and 'sphere.jade.v1'or 'sphere.prismatic.v1'
 for _,size in {94,84}do h.Size=UDim2.fromOffset(size,size)
  local r=New.new(h,key);check(r.sculpted and r.sculpted.solid,'New renderer mounted')
  check(#r.sculpted.fx==0,'No old particle-like effects')
  check((r.sculpted.parts.DimensionalLeaf~=nil)==(id=='Jade'),'Distinct identity motif')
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
   check(r.sculpted.solid.sparkle.part.Transparency==1,'Reduced Motion')
   check(r.sculpted.parts[q==1 and 'IconOrbitalJewelryLow'or 'IconOrbitalJewelry'].Transparency==0,'Jewelry retained')
  end
  r:destroy()
 end
end
for _,item in require(R.ParallaxSphereCatalogue).items do
 if not item.official or item.art=='Jade'or item.art=='Prismatic'then continue end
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
for _,key in {'sphere.jade.v1','sphere.prismatic.v1'}do
 local r=require(failure.Renderer).new(h,key)
 check(not r.sculpted and r.model.PrimaryPart~=nil,'Functional primitive fallback')
 r:paint(CFrame.Angles(.4,.6,.2),true,true,true);check(r.stroke.Transparency<1,'Fallback input feedback')
 r:destroy()
end
failure:Destroy();h:Destroy();return out
