-- Individually authored Frostbite / Magma. No glass shell or gameplay orientation state.
local Sculpt=require(script.Parent.SphereSculpt)
local Jewelry=require(script.Parent.OrbitalJewelry)
local Solid=require(script.Parent.SolidSphere)
local Sparkle=require(script.Parent.OpticalSparkle)
local Ice=require(script.Parent.IceCrystalData)
local E={assetId='rbxassetid://120180735862589'}
local Magma=require(script.Parent.MagmaFinish)
local CP=game:GetService('ContentProvider')
local ready,loading,retryAt
function E.ensureAssets()
 if ready then return true end
 if retryAt and os.clock()<retryAt then return false,'Elemental material retry pending'end
 if not loading then
  loading=true;task.spawn(function()
   local probe=Instance.new('ImageLabel');probe.Image=E.assetId
   local state;local ok=pcall(CP.PreloadAsync,CP,{probe},function(_,s)state=s end)
   probe:Destroy();ready=ok and state==Enum.AssetFetchStatus.Success
   loading=false;retryAt=not ready and os.clock()+5 or nil
  end)
 end
 local deadline=os.clock()+8;while loading and os.clock()<deadline do task.wait()end
 return ready==true,'Elemental material image is not ready'
end
local rgb,white,tau=Color3.fromRGB,Color3.new(1,1,1),math.pi*2
local v2=Vector2.new
E.styles={
 Frostbite={orbit=CFrame.Angles(0,0,math.rad(-21))*CFrame.Angles(math.rad(-76),0,0),angle=5.30,gemX=.245,gemY=.34,gemRoll=-8,forward=.12,
  frameColors={rgb(45,174,217),rgb(220,255,255),rgb(20,125,177),rgb(114,233,251)},
  gemColors={rgb(66,213,250),rgb(237,255,255),rgb(26,171,239),rgb(151,244,255)},ring=function()return white end},
 Magma={orbit=CFrame.Angles(0,0,math.rad(-20))*CFrame.Angles(math.rad(-76),0,0),angle=5.29,gemX=.235,gemY=.25,gemRoll=0,forward=.12,
  frameColors={rgb(255,192,41),rgb(255,149,12),rgb(194,62,9),rgb(255,211,78)},
  gemColors={rgb(134,60,65),rgb(94,43,57),rgb(49,28,45),rgb(78,39,52)},ring=function()return white end}
}
local function cell(index,u,w)
 return Vector2.new(.5+((index%4)*128+6+u*116)/1024,(math.floor(index/4)*96+6+w*84)/512)
end
for id,s in E.styles do
 s.ringUV=function(a,b)return Vector2.new((id=='Frostbite'and .5 or 0)+.012+.476*((a/tau+.35)%1),.758+.234*(b/tau))end
 s.uv=function(p,c)
  for i,color in s.gemColors do if c==color then return cell(({14,13,0,15})[i],math.clamp(.5+p.X,0,1),math.clamp(.5-p.Y,0,1))end end
  return cell(13,.15,.15)
 end
end
local function iceFaces(low,visit)
 local d=Ice[low and 'Low'or 'Full']
 for _,side in {1,-1}do
  local points={}
  for i,q in d.points do local x,y=q[1],q[2];points[i]=Vector3.new(x,y,i<=d.boundary and 0 or side*math.sqrt(math.max(0,1-x*x-y*y)))*.965 end
  for i,t in d.triangles do
   local a,b,c=points[t[1]],points[t[2]],points[t[3]];local n=(b-a):Cross(c-a).Unit
   if n:Dot(a)<0 then b,c=c,b;n=-n end
   visit(a,b,c,n,d.cells[i])
  end
 end
end
local function frostBody(v,f,low)
 iceFaces(low,function(a,b,c,n,index)
  f(v(a,n,white,cell(index,.10,.10)),v(b,n,white,cell(index,.9,.15)),v(c,n,white,cell(index,.45,.90)))
 end)
end
local function volcanicBody(v,f,low)
 Sculpt.grid(v,f,low and 32 or 48,low and 16 or 24,function(u,w)
  local a,b=u*tau,w*math.pi;local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
  return n*.965,n,white,Vector2.new(.25+n.X*.235,.375-n.Y*.35)
 end)
end
local function point(q,r)
 local k=q.Magnitude>.985 and q.Unit*.985 or q
 local n=Vector3.new(k.X,k.Y,math.sqrt(math.max(.0001,1-k:Dot(k)))).Unit
 return n*r,n
end
local function projectedStrip(v,f,a,b,width,radius,pose,color,low)
 local tangent=(b-a).Unit;local side=Vector2.new(-tangent.Y,tangent.X)*width
 local length=(b-a).Magnitude;local count=math.max(1,math.ceil(length/(low and .085 or .05)))
 for i=0,count-1 do
  local q=a:Lerp(b,i/count);local t=a:Lerp(b,(i+1)/count)
  local function vertex(z)local p,n=point(z,radius);return v(pose*p,pose:VectorToWorldSpace(n),color)end
  f(vertex(q-side),vertex(t-side),vertex(q+side));f(vertex(q+side),vertex(t-side),vertex(t+side))
 end
end
-- Six-dimensional spokes with finished sidewalls, clean split branches, no optical-star geometry.
local function snowflake(v,f,low)
 local center=v2(.33,.38);local roll=math.rad(16)
 local function segment(a,b,width)
  local tangent=(b-a).Unit;local side=v2(-tangent.Y,tangent.X)*width
  local qs={a-side,b-side,b+side,a+side}
  local front,back={},{},{}
  for i,q in qs do
   local p,n=point(q,.988);front[i]={p=p,n=n};local p2,n2=point(q,.969);back[i]={p=p2,n=-n2}
  end
  local function vert(q,c)return v(q.p,q.n,c)end
  f(vert(front[1],white),vert(front[2],white),vert(front[4],white));f(vert(front[4],white),vert(front[2],white),vert(front[3],white))
  f(vert(back[1],rgb(99,216,245)),vert(back[4],rgb(99,216,245)),vert(back[2],rgb(99,216,245)));f(vert(back[4],rgb(99,216,245)),vert(back[3],rgb(99,216,245)),vert(back[2],rgb(99,216,245)))
  for i=1,4 do local j=i%4+1
   local a,b,c,d=front[i].p,front[j].p,back[i].p,back[j].p
   local n=(c-a):Cross(b-a).Unit
   f(v(a,n,rgb(154,235,251)),v(c,n,rgb(154,235,251)),v(b,n,rgb(154,235,251)));f(v(b,n,rgb(154,235,251)),v(c,n,rgb(154,235,251)),v(d,n,rgb(154,235,251)))
  end
 end
 for i=0,5 do
  local a=roll+i*tau/6;local d=v2(math.cos(a),math.sin(a));local side=v2(-d.Y,d.X)
  segment(center+d*.015,center+d*.355,.025)
  for _,t in { .17,.27 }do for _,sign in {-1,1}do
   segment(center+d*t,center+d*(t+.075)+side*(sign*(t==.17 and .087 or .068)),.018)
  end end
 end
end
local fissures={
 {v2(.29,.32),v2(.20,-.02),v2(-.10,-.08),v2(-.21,-.31),v2(-.35,-.57),v2(-.49,-.69),v2(-.33,-.87)},
 {v2(.29,.32),v2(.13,.42),v2(-.03,.40),v2(-.10,.48),v2(-.28,.55),v2(-.39,.61)},
 {v2(.29,.32),v2(.54,.40),v2(.57,.60),v2(.61,.74)},
 {v2(.54,.40),v2(.74,.28),v2(.83,.11),v2(.95,.08)},
 {v2(.83,.11),v2(.80,-.08),v2(.85,-.24)},
 {v2(-.49,-.69),v2(-.66,-.68),v2(-.79,-.54)},
 {v2(-.35,-.57),v2(-.13,-.60),v2(.03,-.76),v2(.21,-.82),v2(.35,-.91)},
 {v2(-.75,.48),v2(-.70,.31),v2(-.77,.13),v2(-.66,-.02),v2(-.64,-.24)},
}
local function lava(v,f,low,layer,group)
 local radius=({.969,.971,.973})[layer]
 local widths=({.039,.025,.014})[layer]
 local colors={rgb(224,52,4),rgb(255,115,0),rgb(255,244,44)}
 for back=0,1 do local pose=CFrame.Angles(0,back*math.pi,0)
  for index,path in fissures do
   if group and (index-1)%2~=group then continue end
   local taper=index==1 and 1 or index<5 and .72 or .58
   for i=1,#path-1 do
    projectedStrip(v,f,path[i],path[i+1],widths*taper,radius,pose,colors[layer],low)
   end
   -- Closed rounded joins prevent chipped-looking gaps at angular branch turns.
   local count=low and 6 or 8
   for i=2,#path-1 do
    local q=path[i];local center,n=point(q,radius)
    local function vertex(z)local p,normal=point(z,radius);return v(pose*p,pose:VectorToWorldSpace(normal),colors[layer])end
    for j=0,count-1 do
     local a,b=j*tau/count,(j+1)*tau/count
     f(v(pose*center,pose:VectorToWorldSpace(n),colors[layer]),vertex(q+v2(math.cos(a),math.sin(a))*widths*taper),vertex(q+v2(math.cos(b),math.sin(b))*widths*taper))
    end
   end
  end
 end
end
local function hexGem(v,f,s,center,mode)
 local pose=CFrame.new(center)
 local function loop(scale,z)local a={};for i=0,5 do local t=i*tau/6;a[i+1]=Vector3.new(math.cos(t)*s.gemX*scale,math.sin(t)*s.gemY*scale,z)end;return a end
 local function tri(a,b,c,color)local n=(b-a):Cross(c-a).Unit;f(v(pose*a,n,color),v(pose*b,n,color),v(pose*c,n,color))end
 local a,b,c=loop(1,0),loop(.92,.04),loop(.65,.04)
 local rear,rb,rs=loop(1,-.09),loop(.91,-.115),loop(.64,-.115)
 local function join(p,q,reverse)
  if mode=='stone'then return end
  for i=1,6 do local j=i%6+1;local color=s.frameColors[(i-1)%4+1]
   if reverse then tri(p[i],q[i],p[j],color);tri(q[i],q[j],p[j],color)
   else tri(p[i],p[j],q[i],color);tri(q[i],p[j],q[j],color)end
  end
 end
 join(a,b);join(b,c);join(a,rear,true);join(rear,rb,true);join(rb,rs,true)
 if mode~='frame'then for i=1,6 do local j=i%6+1
  tri(c[i],c[j],Vector3.new(-.02,.025,.115),s.gemColors[(i-1)%4+1])
  tri(rs[j],rs[i],Vector3.new(0,0,-.15),s.gemColors[(i-1)%4+1])
 end end
end
local function iceJewel(v,f,s,center,mode)
 local pose=CFrame.new(center)*CFrame.Angles(0,0,math.rad(s.gemRoll))
 local function loop(scale,z)return {Vector3.new(s.gemX*scale,0,z),Vector3.new(0,s.gemY*scale,z),Vector3.new(-s.gemX*scale,0,z),Vector3.new(0,-s.gemY*scale,z)}end
 local function tri(a,b,c,color)
  local n=pose:VectorToWorldSpace((b-a):Cross(c-a).Unit)
  f(v(pose*a,n,color,s.uv(a,color)),v(pose*b,n,color,s.uv(b,color)),v(pose*c,n,color,s.uv(c,color)))
 end
 local a,b,c,d=loop(1,0),loop(.92,.042),loop(.77,.042),loop(.70,.068)
 local rear,rb,rs=loop(1,-.09),loop(.90,-.12),loop(.70,-.12)
 local function join(p,q,colors,reverse)
  if mode=='stone'then return end
  for i=1,4 do local j=i%4+1;local col=colors[i]
   if reverse then tri(p[i],q[i],p[j],col);tri(q[i],q[j],p[j],col)
   else tri(p[i],p[j],q[i],col);tri(q[i],p[j],q[j],col)end
  end
 end
 local bright={rgb(184,249,255),white,rgb(47,176,219),rgb(221,255,255)}
 join(a,b,s.frameColors);join(b,c,bright);join(c,d,s.frameColors);join(a,rear,s.frameColors,true);join(rear,rb,s.frameColors,true);join(rb,rs,bright,true)
 if mode~='frame'then for i=1,4 do local j=i%4+1
  tri(d[i],d[j],Vector3.new(-.025,.02,.12),s.gemColors[i])
  tri(rs[j],rs[i],Vector3.new(0,0,-.16),s.gemColors[i])
 end end
end
local function jewelCut(v,f,s,center)
 local pose=CFrame.new(center)*CFrame.Angles(0,0,math.rad(s.gemRoll))
 for _,rear in {false,true}do
  local scale=.70;local z=rear and -.12 or .068
  local q={Vector3.new(s.gemX*scale,0,z),Vector3.new(0,s.gemY*scale,z),Vector3.new(-s.gemX*scale,0,z),Vector3.new(0,-s.gemY*scale,z)}
  local peak=rear and Vector3.new(0,0,-.16)or Vector3.new(-.025,.02,.12)
  for i=1,4 do local a,b=q[i],q[i%4+1];if rear then a,b=b,a end
   local n=(b-a):Cross(peak-a).Unit;local side=n:Cross((peak-a).Unit).Unit*.002
   local function vert(p)return v(pose*(p+n*.002),pose:VectorToWorldSpace(n),white)end
   f(vert(a-side),vert(peak-side),vert(a+side));f(vert(a+side),vert(peak-side),vert(peak+side))
  end
 end
end
local function ringEdges(v,f,s,low,frost)
 for _,offset in {0,math.pi}do
  Sculpt.grid(v,f,low and 64 or 96,2,function(u,w)
   local a=s.angle+.14+u*(tau-.28);local b=offset+(w-.5)*.24
   local radial=Vector3.new(math.cos(a),math.sin(a),0)
   local p=s.orbit*(radial*(1.12+.1032*math.cos(b))+Vector3.zAxis*(.0892*math.sin(b)))
   local n=s.orbit:VectorToWorldSpace((radial*(math.cos(b)/.1032)+Vector3.zAxis*(math.sin(b)/.0892)).Unit)
   return p,n,frost and rgb(225,255,255)or rgb(255,202,54),nil,.62*(1-math.abs(w-.5))
  end)
 end
end
local function reflections(v,f,low,frost,shoulder)
 local h=Vector3.new(-.44,.62,.65).Unit;local right=Vector3.new(h.Z,0,-h.X).Unit;local up=h:Cross(right).Unit
  Sculpt.grid(v,f,low and 24 or 36,5,function(u,w)
   local a=u*tau;local n=(h+right*(math.cos(a)*w*(shoulder and .52 or .27))+up*(math.sin(a)*w*(shoulder and .25 or .12))).Unit
   local c=not shoulder and white or frost and rgb(193,250,255)or rgb(255,157,164)
   return n*(shoulder and .982 or .986),n,c,nil,shoulder and (.68*(1-w*w)+.06)or math.min(1,(1-w)*6)
  end,true)
end
local function frostLight(v,f,phase)
 iceFaces(false,function(a,b,c,n,index)
  local mid=(a+b+c)/3;local light=math.max(0,math.cos(math.atan2(mid.Y,mid.X)-phase))^4
  local alpha=(.10+.38*light)*(.3+.7*math.max(0,n:Dot(Vector3.new(-.5,.7,.5).Unit)))
  f(v(a:Lerp(mid,.06)+n*.002,n,rgb(221,251,255),nil,alpha),v(b:Lerp(mid,.06)+n*.002,n,white,nil,alpha*.3),v(c:Lerp(mid,.55)+n*.002,n,white,nil,0))
 end)
end
function E.build(add,factory,id)
 if id=='Magma'then return Magma.build(add,factory,E.styles.Magma,volcanicBody,hexGem,reflections,point)end
 local ok,why=E.ensureAssets();assert(ok,why)
 local frost=id=='Frostbite';local s=E.styles[id]
 local center=s.orbit*Vector3.new(math.cos(s.angle)*1.12,math.sin(s.angle)*1.12,0)+Vector3.zAxis*s.forward
 for _,low in {false,true}do
  local function mesh(name,layer,author,transparency,material)
   local v,f,finish=factory();local radius=0
   author(function(p,n,c,uv,alpha)radius=math.max(radius,p.Magnitude);return v(p,n,c,uv,alpha)end,f)
   local p,res=finish(name..(low and 'Low'or ''));p:SetAttribute('SphereFrame',layer);p:SetAttribute('SolidTier',low and 'Low'or 'Full')
   p:SetAttribute('VisibleTransparency',transparency or 0);p:SetAttribute('Radius',radius);p.Transparency=low and 1 or transparency or 0;p.DoubleSided=false
   if material then local m=assert(script:FindFirstChild('MaterialSurface'),'Missing elemental material'):Clone();m.Name='ElementalMaterial';m.Parent=p end
   add(p,res)
  end
  mesh('ToonBody','Body',function(v,f)if frost then frostBody(v,f,low)else volcanicBody(v,f,low)end end,0,true)
  mesh('IconOrbitalJewelry','Body',function(v,f)Jewelry.build(v,f,s,low,true)end,0,true)
  mesh('OrbitalPolish','Body',function(v,f)ringEdges(v,f,s,low,frost)end,.12)
  mesh('GemBezel','Body',function(v,f)if frost then iceJewel(v,f,s,center,'frame')else hexGem(v,f,s,center,'frame')end end)
  mesh('GemStone','Body',function(v,f)if frost then iceJewel(v,f,s,center,'stone')else hexGem(v,f,s,center,'stone')end end,0,frost)
  mesh('HighlightShoulder','View',function(v,f)reflections(v,f,low,frost,true)end,.12)
  mesh('PolishedViewReflection','View',function(v,f)reflections(v,f,low,frost,false)end,.01)
  if frost then
   mesh('SnowflakeRelief','Body',function(v,f)snowflake(v,f,low)end)
   mesh('GemReflectiveCuts','Body',function(v,f)jewelCut(v,f,s,center)end,.14)
   if not low then for i=1,2 do mesh('CrystalLight'..i,'Body',function(v,f)frostLight(v,f,(i-1)*math.pi)end,.68)end end
  else
   if not low then mesh('LavaWarmEdge','Body',function(v,f)lava(v,f,low,1)end,.15)end
   mesh('LavaOrange','Body',function(v,f)lava(v,f,low,2)end)
   for i=0,1 do mesh('LavaHeat'..i,'Body',function(v,f)lava(v,f,low,3,i)end,.04)end
  end
 end
end
E.presentation=table.freeze({distance=6,viewportScale=1.42,ambient=rgb(245,245,250),light=rgb(20,20,24),direction=Vector3.new(-1,-1,-2)})
function E.mount(parts,independent,id)
 local sparkle
 if id=='Frostbite'then
  local ok,s=pcall(Sparkle.new,independent,{color=rgb(224,254,255),size=.16,frequency=1/7.5,intensity=.86,seed=2701,
   placements={v2(-.42,-.33),v2(.52,-.23),v2(-.25,.40)}})
  if ok then sparkle=s else parts.ToonBody:SetAttribute('OpticalSparkleFallback',tostring(s))end
 end
 return {sparkle=sparkle,viewport=independent.Parent}
end
function E.animate(sculpt,frame,now,quality,reduced)
 if sculpt.id=='Magma'then return Magma.animate(sculpt,frame,now,quality,reduced)end
 Solid.animate(sculpt,frame,now,quality,reduced)
 if sculpt.id=='Frostbite'then
  for i=1,2 do local p=sculpt.parts['CrystalLight'..i]
   if p then p.Transparency=quality<=1 and 1 or .84-.24*(.5+.5*math.cos((reduced and .4 or now*.22)-(i-1)*math.pi))end
  end
 else
  local moving=quality>1 and not reduced
  if sculpt.heatMoving==moving and (not moving or now<(sculpt.nextHeat or 0))then return end
  sculpt.heatMoving=moving;sculpt.nextHeat=now+1/30
  for i=0,1 do
   local heat=not moving and .84 or .79+.10*math.sin(now*.61+i*1.4)+.06*math.sin(now*.237+i*.8)+.035*math.sin(now*1.13+i*2)
   local color=rgb(255,180,17):Lerp(rgb(255,253,82),math.clamp(heat,0,1))
   for _,suffix in {'','Low'}do local p=sculpt.parts['LavaHeat'..i..suffix]
    if p then p.Color=color;p.Transparency=((quality<=1)==(suffix=='Low'))and (.06+.14*(1-heat))or 1 end
   end
  end
 end
end
return E
