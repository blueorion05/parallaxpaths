local R=game.ReplicatedStorage
local Current,Before=require(R.Continuous.Renderer),require(R.SolidBeforeQA.Renderer)
local h=Instance.new('Frame');h.Visible=false;h.Size=UDim2.fromOffset(94,94);h.Parent=game.Players.LocalPlayer.PlayerGui
local out={checks=0,unchangedSkins=0,geometry={}}
local function check(v,s)assert(v,s);out.checks+=1 end
for _,id in {'StarterBlue','Amber'}do
 local key=id=='Amber'and'sphere.amber.v1'or'sphere.blue.v1'
 local a,b=Current.new(h,key),Current.new(h,key)
 check(a.sculpted.entry==b.sculpted.entry,'Shared production cache')
 check(a.sculpted.solid.sparkle~=b.sculpted.solid.sparkle,'Independent optical state')
 for _,q in {3,1}do
  a.quality=q;a.reduceMotion=false;a:paint(CFrame.identity,false,false,false)
  local c={parts=0,triangles=0};for _,p in a.sculpted.parts do if p.Transparency<1 then c.parts+=1;c.triangles+=p:GetAttribute('Triangles')end;check(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery,'Passive geometry')end
  out.geometry[id..q]=c
 end
 a.quality=3
 local s=a.sculpted.solid.sparkle;s.mode='full';s.start=os.clock()-.425;s.position=s.placements[1]
 local p=s.part.CFrame
 for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}do
  for i=1,60 do local cf=CFrame.fromAxisAngle(axis,i*math.pi*2/60);a:paint(cf,false,false,false);check((a.model:GetPivot().UpVector-cf.UpVector).Magnitude<1e-5,'All-axis immediate shell');local expected=a.viewport.CurrentCamera.CFrame.Rotation:PointToWorldSpace(s.position and Vector3.new(s.position.X,s.position.Y,math.sqrt(.982^2-s.position:Dot(s.position))+.025)or Vector3.zero);check((s.part.Position-expected).Magnitude<1e-5,'Sparkle remains view-relative')end
 end
 a.reduceMotion=true;a:paint(CFrame.identity,false,false,false)
 check(s.part.Transparency==1,'Reduced Motion hides optical pulses')
 check(a.sculpted.parts.CurvedReflections.Transparency<1,'Polish preserved')
 if id=='Amber'then check(a.sculpted.parts.CrystalRibbon:GetAttribute('Triangles')==4712,'Framed orbital diamond preserved')end
 a:destroy();b:destroy()
end
for _,item in require(R.ParallaxSphereCatalogue).items do
 if not item.official or item.art=='StarterBlue'or item.art=='Amber'then continue end
 local old,new=Before.new(h,item.key),Current.new(h,item.key)
 check(new.sculpted and old.sculpted,'Other skin mounts')
 local a,b=0,0
 for name,p in old.sculpted.parts do local q=new.sculpted.parts[name];a+=1;check(q and q.Size==p.Size and q.Color==p.Color and q.Transparency==p.Transparency and q.CFrame==p.CFrame and q:GetAttribute('Triangles')==p:GetAttribute('Triangles'),'Unchanged '..item.name..' '..name)end
 for _ in new.sculpted.parts do b+=1 end;check(a==b and #new.sculpted.fx==#old.sculpted.fx,'Unchanged other skin cardinality')
 old:destroy();new:destroy();out.unchangedSkins+=1
end
local failure=R.Continuous:Clone();failure.Name='SolidAllocationFailureQA';failure.Parent=R
failure.ToonSphere.Source=failure.ToonSphere.Source:gsub('local function builder%(scratch, reuseNormals%)','local function builder(scratch, reuseNormals) error("Injected allocation denial")',1)
for _,key in {'sphere.blue.v1','sphere.amber.v1'}do local f=require(failure.Renderer).new(h,key);check(not f.sculpted and f.model.PrimaryPart~=nil,'Functional primitive fallback');f:paint(CFrame.Angles(.2,.3,.4),true,true,true);check(f.stroke.Transparency<1,'Fallback input feedback');f:destroy()end
failure:Destroy();h:Destroy();return out
