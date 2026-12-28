-- PP028: exact Frostbite authoring and unchanged Magma structural geometry.
local R=game.ReplicatedStorage
local G,Before=require(R.Continuous.ElementalSphere),require(R.BeforeSphere028.ElementalSphere)
local out={checks=0,unchangedFrostbiteParts=0,topology={}}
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
local a,b=capture(Before,'Frostbite'),capture(G,'Frostbite')
for name,old in a do local current=b[name]
 check(current~=nil,'Frostbite part retained')
 for field,value in old do check(current[field]==value,'Exact Frostbite '..name..' '..field)end
 out.unchangedFrostbiteParts+=1
end
local old,new=capture(Before,'Magma'),capture(G,'Magma')
for _,suffix in {'','Low'}do for _,name in {'ToonBody','IconOrbitalJewelry','GemBezel','GemStone'}do
 check(old[name..suffix].geometry==new[name..suffix].geometry,'Approved structural positions/normals/topology '..name..suffix)
 out.topology[name..suffix]=new[name..suffix].faces
end end
local beforeTriangles,afterTriangles=0,0
for _,part in old do beforeTriangles+=part.faces end
for _,part in new do afterTriangles+=part.faces end
check(afterTriangles<beforeTriangles,'Reduced resident fissure geometry')
out.beforeTriangles,out.afterTriangles=beforeTriangles,afterTriangles
local renderer=require(R.Continuous.Renderer)
local M=require(R.Continuous.MagmaFinish)
local h=Instance.new('Frame');h.Visible=false;h.Size=UDim2.fromOffset(94,94);h.Parent=game.Players.LocalPlayer.PlayerGui
local a,b=renderer.new(h,'sphere.magma.v1'),renderer.new(h,'sphere.magma.v1')
check(a.sculpted.entry==b.sculpted.entry,'Shared cached Magma geometry')
M.animate(a.sculpted,CFrame.identity,0,3,true)
local fixed=a.sculpted.parts.LavaHeat0.Color
M.animate(a.sculpted,CFrame.identity,999,3,true)
check(a.sculpted.parts.LavaHeat0.Color==fixed,'Reduced Motion holds heat steady')
M.animate(a.sculpted,CFrame.identity,1,3,false);local prior=a.sculpted.parts.LavaHeat0.Color
M.animate(a.sculpted,CFrame.identity,3,3,false)
check(a.sculpted.parts.LavaHeat0.Color~=prior,'Absolute time irregular heat')
check(a.sculpted.parts.LavaHeat0.MagmaMaterial.Color==a.sculpted.parts.LavaHeat0.Color,'Material heat tint synchronized')
M.animate(a.sculpted,CFrame.identity,4,1,false)
check(a.sculpted.parts.LavaHeat0.Transparency==1 and a.sculpted.parts.LavaHeat1.Transparency==1,'Low removes both optional heat draws')
check(a.sculpted.parts.ToonBodyLow.Transparency==0,'Low keeps baked molten identity')
a:destroy();b:destroy();h:Destroy();return out

