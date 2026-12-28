-- PP026: exact Jade authoring preservation, body topology and closed cut jewel.
local R=game.ReplicatedStorage
local G,Before=require(R.Continuous.GemSphere),require(R.BeforeSphere026.GemSphere)
local out={checks=0,unchangedJadeParts=0,topology={},closedJewel=false}
local function check(v,msg)assert(v,msg);out.checks+=1 end
local function capture(module,id)
 local records,active={}
 local function factory()
  local h,geometry,vertices,faces=0,0,0,0
  local function hash(s,full)
   for i=1,#s do if full then h=(h*31+s:byte(i))%4294967296 else geometry=(geometry*31+s:byte(i))%4294967296 end end
  end
  local function vertex(p,n,c,uv,alpha)
   local shape=tostring(p)..'/'..tostring(n)
   hash(shape,false);hash(shape..'/'..tostring(c)..'/'..tostring(uv)..'/'..tostring(alpha),true)
   vertices+=1;if vertices%1000==0 then task.wait()end;return vertices
  end
  local function face(a,b,c,reverse)
   local s=string.format('%d/%d/%d/%s',a,b,c,tostring(reverse));hash(s,false);hash(s,true);faces+=1
  end
  local function finish(name)
   local p=Instance.new('MeshPart');p.Name=name;p:SetAttribute('Triangles',faces)
   records[name]={hash=h,geometry=geometry,vertices=vertices,faces=faces};return p
  end
  return vertex,face,finish
 end
 module.build(function(p)
  local rec=records[p.Name];local material=p:FindFirstChildOfClass('SurfaceAppearance')
  rec.map=material and material.ColorMap;rec.tint=material and material.Color
  rec.transparency=p.Transparency;rec.layer=p:GetAttribute('SphereFrame');p:Destroy()
 end,factory,id)
 return records
end
local a,b=capture(Before,'Jade'),capture(G,'Jade')
for name,old in a do local current=b[name]
 check(current~=nil,'Jade part retained')
 for field,value in old do check(current[field]==value,'Exact Jade '..name..' '..field)end
 out.unchangedJadeParts+=1
end
local old,new=capture(Before,'Prismatic'),capture(G,'Prismatic')
for _,name in {'ToonBody','ToonBodyLow'}do
 check(old[name].geometry==new[name].geometry,'Exact body vertices/normals/face topology')
 out.topology[name]=new[name].faces
end
local c=R.Continuous.PrismaticFinish:Clone()
c.Source=c.Source:gsub('return P%s*$','P.testJewel=cutJewel;P.testStyle=jewelryStyle;return P');c.Parent=R.Continuous
local P=require(c);local s=P.testStyle(G.styles.Prismatic)
local center=s.orbit*Vector3.new(math.cos(s.angle)*1.12,math.sin(s.angle)*1.12,0)+Vector3.zAxis*s.forward
local edges,count,minRadius={},0,math.huge
local function key(p)return string.format('%.5f/%.5f/%.5f',p.X,p.Y,p.Z)end
P.testJewel(function(p,n,color,uv)
 check(math.abs(n.Magnitude-1)<1e-5,'Unit cut normal');check(uv.X>=0 and uv.X<=1 and uv.Y>=0 and uv.Y<=1,'Jewel UV bounds');return p
end,function(a,b,c)
 check((b-a):Cross(c-a).Magnitude>1e-10,'Nondegenerate cut jewel');count+=1
 for _,e in {{a,b},{b,c},{c,a}}do local x,y=key(e[1]),key(e[2]);local k=x<y and x..'/'..y or y..'/'..x;edges[k]=(edges[k]or 0)+1 end
 for i=0,6 do for j=0,6-i do minRadius=math.min(minRadius,(a*(i/6)+b*(j/6)+c*(1-(i+j)/6)).Magnitude)end end
end,s,center)
for _,n in edges do check(n==2,'Closed front rear sides')end
check(count==56,'Cut geometry remains 56 triangles');check(minRadius>.975,'Jewel body clearance')
out.closedJewel=true;out.jewelClearance=minRadius-.965;c:Destroy()
local h=Instance.new('Frame');h.Visible=false;h.Size=UDim2.fromOffset(94,94);h.Parent=game.Players.LocalPlayer.PlayerGui
local r=require(R.Continuous.Renderer).new(h,'sphere.prismatic.v1')
local p=require(R.Continuous.PrismaticFinish)
local cf=CFrame.fromAxisAngle(Vector3.new(1,2,3).Unit,1.8)
p.animate(r.sculpted,cf,0,3,true,G.styles.Prismatic)
local fixed={};for i=1,3 do fixed[i]=r.sculpted.parts['FacetOptics'..i].Transparency end
local ring=r.sculpted.parts.RibbonTravelLight;local fixedRing=ring.CFrame
p.animate(r.sculpted,cf,1000,3,true,G.styles.Prismatic)
for i=1,3 do check(r.sculpted.parts['FacetOptics'..i].Transparency==fixed[i],'Reduced Motion static facet polish')end
check(ring.CFrame==fixedRing,'Reduced Motion static jewelry polish')
p.animate(r.sculpted,cf,10,3,false,G.styles.Prismatic);local from=ring.CFrame
p.animate(r.sculpted,cf,11,3,false,G.styles.Prismatic);local _,angle=from:ToObjectSpace(ring.CFrame):ToAxisAngle()
check(math.abs(angle-.085)<1e-4,'Time based jewelry light motion')
p.animate(r.sculpted,cf,11,1,false,G.styles.Prismatic)
for i=1,3 do check(r.sculpted.parts['FacetOptics'..i].Transparency==1,'Low removes facet draw work')end
check(ring.Transparency==1,'Low removes traveling jewelry draw work')
check(r.sculpted.parts.PolishedViewReflectionLow.Transparency<1,'Low retains static brilliance')
r:destroy();h:Destroy();return out
