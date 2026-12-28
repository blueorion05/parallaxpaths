-- PP027: closed material geometry, bounded optics, presets and independent caches.
local R=game.ReplicatedStorage
local c=R.Continuous.ElementalSphere:Clone()
c.Source=c.Source:gsub('return E%s*$','E.testIce=iceFaces;E.testIceJewel=iceJewel;E.testHex=hexGem;E.testSnow=snowflake;E.testLava=lava;E.testPoint=point;return E')
c.Parent=R.Continuous;local E=require(c)
local out={checks=0,closed={},ice={},snowflakeTriangles=0,jewelClearance={}}
local function check(v,msg)assert(v,msg);out.checks+=1 end
local function key(p)local function z(x)return math.abs(x)<1e-6 and 0 or x end;return string.format('%.5f,%.5f,%.5f',z(p.X),z(p.Y),z(p.Z))end
local function closure(author)
 local edges,count,minimum={},0,math.huge
 local function vertex(p,n,color,uv,alpha)
  check(p.X==p.X and math.abs(n.Magnitude-1)<1e-5,'Finite position/unit normal')
  if uv then check(uv.X>=0 and uv.X<=1 and uv.Y>=0 and uv.Y<=1,'UV bounds')end
  if alpha then check(alpha>=0 and alpha<=1,'Bounded opacity')end
  return {p=p,n=n}
 end
 local function face(a,b,c,reverse)
  if reverse then b,c=c,b end
  check((b.p-a.p):Cross(c.p-a.p).Magnitude>1e-10,'Nondegenerate face')
  check((b.p-a.p):Cross(c.p-a.p):Dot(a.n)>0,'Outward authored normal')
  for _,e in {{a.p,b.p},{b.p,c.p},{c.p,a.p}}do local x,y=key(e[1]),key(e[2]);local k=x<y and x..'/'..y or y..'/'..x;edges[k]=(edges[k]or 0)+1 end
  for i=0,5 do for j=0,5-i do minimum=math.min(minimum,(a.p*(i/5)+b.p*(j/5)+c.p*(1-(i+j)/5)).Magnitude)end end
  count+=1
 end
 author(vertex,face)
 for _,n in edges do check(n==2,'Closed front rear sides')end
 return count,minimum
end
for _,low in {false,true}do
 local count=closure(function(v,f)E.testIce(low,function(a,b,c,n)f(v(a,n),v(b,n),v(c,n))end)end)
 out.ice[low and 'Low'or 'Full']=count
end
for _,id in {'Frostbite','Magma'}do
 local s=E.styles[id];local center=s.orbit*Vector3.new(math.cos(s.angle)*1.12,math.sin(s.angle)*1.12,0)+Vector3.zAxis*s.forward
 local count,minimum=closure(function(v,f)(id=='Frostbite'and E.testIceJewel or E.testHex)(v,f,s,center)end)
 check(minimum>.975,'Jewelry clear of body');out.closed[id]=count;out.jewelClearance[id]=minimum-.965
end
-- Each snowflake spoke/twig is a separately closed extrusion. Shared junctions overlap.
local snowVertices,snowFaces={},0
E.testSnow(function(p,n)check(math.abs(n.Magnitude-1)<1e-5,'Snowflake finished normals');return {p=p,n=n}end,function(a,b,c)
 check((b.p-a.p):Cross(c.p-a.p):Dot(a.n)>0,'Snowflake finished outward surfaces');snowFaces+=1
end,false);out.snowflakeTriangles=snowFaces
c:Destroy()
local renderer=require(R.Continuous.Renderer)
local h=Instance.new('Frame');h.Visible=false;h.Size=UDim2.fromOffset(94,94);h.Parent=game.Players.LocalPlayer.PlayerGui
local module=require(R.Continuous.ElementalSphere)
for _,key in {'sphere.frostbite.v1','sphere.magma.v1'}do
 local a,b=renderer.new(h,key),renderer.new(h,key)
 check(a.sculpted.entry==b.sculpted.entry,'Shared cached content')
 if a.sculpted.id=='Frostbite'then
  check(a.sculpted.solid.sparkle~=b.sculpted.solid.sparkle,'Independent optical schedules')
  module.animate(a.sculpted,CFrame.identity,1,3,true)
  local fixed=a.sculpted.parts.CrystalLight1.Transparency
  module.animate(a.sculpted,CFrame.identity,1000,3,true)
  check(a.sculpted.parts.CrystalLight1.Transparency==fixed,'Reduced Motion static ice polish')
  check(a.sculpted.solid.sparkle.part.Transparency==1,'Reduced Motion no sparkle pulses')
  module.animate(a.sculpted,CFrame.identity,1001,1,false)
  check(a.sculpted.parts.CrystalLight1.Transparency==1,'Low removes optional ice light geometry')
 else
  check(not a.sculpted.solid.sparkle,'No exterior ember/sparkle clutter')
  module.animate(a.sculpted,CFrame.identity,1,3,true);local fixed=a.sculpted.parts.LavaHeat0.Color
  module.animate(a.sculpted,CFrame.identity,1000,3,true)
  check(a.sculpted.parts.LavaHeat0.Color==fixed,'Reduced Motion static heat')
  module.animate(a.sculpted,CFrame.identity,3,3,false);local from=a.sculpted.parts.LavaHeat0.Color
  module.animate(a.sculpted,CFrame.identity,7,3,false)
  check(a.sculpted.parts.LavaHeat0.Color~=from,'Irregular internal heat varies')
  check(a.sculpted.parts.LavaHeat0.Color~=a.sculpted.parts.LavaHeat1.Color,'Independent heat branch phases')
  module.animate(a.sculpted,CFrame.identity,9,1,false);local low=a.sculpted.parts.LavaHeat0Low.Color
  module.animate(a.sculpted,CFrame.identity,100,1,false)
  check(a.sculpted.parts.LavaWarmEdge.Transparency==1,'Low removes warm-edge overlay')
  check(a.sculpted.parts.LavaHeat0Low.Color==low,'Low fixed heat avoids frame updates')
 end
 a:destroy();b:destroy()
end
h:Destroy();return out
