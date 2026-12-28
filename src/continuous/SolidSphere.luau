-- Approved PP-SPHERE-013/014 material authoring, production cache owned by ToonSphere.
local Sculpt=require(script.Parent.SphereSculpt)
local Sparkle=require(script.Parent.OpticalSparkle)
local Solid={}
local rgb,white,tau=Color3.fromRGB,Color3.new(1,1,1),math.pi*2
-- Authored local presentation only; player/gravity frames are never modified.
Solid.defaultOrientations=table.freeze({
 StarterBlue=table.freeze({body=CFrame.identity,orbit=CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)}),
 Amber=table.freeze({body=CFrame.Angles(0,math.rad(-10),0),orbit=CFrame.Angles(0,0,math.rad(-18))*CFrame.Angles(math.rad(-68),0,0)})
})
local function sphere(v,f,r,around,across,paint)
 Sculpt.grid(v,f,around,across,function(u,w)
  local a,b=u*tau,w*math.pi;local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
  return n*r,n,paint(n)
 end)
end
-- Icon-specific jewelry: ribbon width lies across the orbit normal, not radially.
local function diamond(v,f,center)
 local frame=CFrame.new(center)*CFrame.Angles(0,0,math.rad(-17))
 local function tri(a,b,c,color)
  a,b,c=frame*a,frame*b,frame*c
  local n=(b-a):Cross(c-a).Unit;f(v(a,n,color),v(b,n,color),v(c,n,color))
 end
 local function loop(x,y,z)
  return {Vector3.new(x,0,z),Vector3.new(0,y,z),Vector3.new(-x,0,z),Vector3.new(0,-y,z)}
 end
 local outer=loop(.263,.312,0)
 local bevel=loop(.238,.282,.052)
 local seat=loop(.158,.194,.045)
 local gem=loop(.143,.175,.069)
 local rear=loop(.263,.312,-.100)
 local rearBevel=loop(.231,.276,-.132)
 local rearSeat=loop(.151,.182,-.120)
 local function join(a,b,colors,reverse)
  for i=1,4 do local j=i%4+1;local c=colors[(i-1)%#colors+1]
   if reverse then tri(a[i],b[i],a[j],c);tri(b[i],b[j],a[j],c)
   else tri(a[i],a[j],b[i],c);tri(b[i],a[j],b[j],c)end
  end
 end
 local gold={rgb(255,241,155),rgb(255,216,94),rgb(195,108,12),rgb(255,194,49)}
 join(outer,bevel,gold);join(bevel,seat,{rgb(255,227,110),rgb(255,248,184),rgb(229,156,26),rgb(255,202,61)})
 join(seat,gem,{rgb(169,85,5),rgb(255,190,29)})
 join(outer,rear,{rgb(191,102,7),rgb(249,186,46)},true)
 join(rear,rearBevel,gold,true);join(rearBevel,rearSeat,gold,true)
 for i=1,4 do local j=i%4+1
  tri(gem[i],gem[j],Vector3.new(-.026,.025,.113),({rgb(255,248,132),rgb(255,255,205),rgb(255,186,15),rgb(255,224,47)})[i])
  tri(rearSeat[j],rearSeat[i],Vector3.new(0,0,-.170),({rgb(227,153,15),rgb(255,217,78),rgb(255,236,123),rgb(187,99,5)})[i])
 end
end
local function ribbon(v,f,amber,segments)
 -- Smooth flattened ellipse with analytical normals; exact PP019 extrema retained.
 local orbitRadius=1.12
 local defaults=Solid.defaultOrientations[amber and "Amber"or "StarterBlue"]
 local tilt=defaults.orbit
 local gemAngle=4.67
 local halfWidth=amber and .0879 or .093625
 local crossSegments=segments>=96 and 24 or 16
 local profile={}
 for i=0,crossSegments do local b=i*tau/crossSegments;profile[i+1]={.102*math.cos(b),halfWidth*math.sin(b)}end
 local light=amber and rgb(255,232,142)or rgb(153,235,255)
 local mid=amber and rgb(246,191,82)or rgb(93,196,238)
 local shade=amber and rgb(222,163,56)or rgb(69,170,216)
 Sculpt.grid(v,f,segments,crossSegments,function(u,w)
  local a=amber and gemAngle+.14+u*(tau-.28)or u*tau
  local b=w*tau;local c,z=math.cos(b),math.sin(b)
  local radial=Vector3.new(math.cos(a),math.sin(a),0)
  local n=(radial*(c/.102)+Vector3.zAxis*(z/halfWidth)).Unit
  local face=math.abs(z)^.8
  local color=mid:Lerp(shade,math.max(0,-c)*.24):Lerp(light,face*.78)
  local polish=math.max(0,math.cos(a-2.15))^8*.16+math.max(0,math.cos(a-5.1))^10*.10
  return tilt*(radial*(orbitRadius+.102*c)+Vector3.zAxis*(halfWidth*z)),tilt:VectorToWorldSpace(n),color:Lerp(white,polish)
 end)
 if amber then
  -- Finished ends remain solid even when an oblique view exposes the attachment.
  for _,side in {-1,1}do
   local a=gemAngle+side*.14;local radial=Vector3.new(math.cos(a),math.sin(a),0)
   local normal=tilt:VectorToWorldSpace(Vector3.new(-math.sin(a),math.cos(a),0)*-side)
   local c=tilt*(radial*orbitRadius)
   for i=1,#profile-1 do
    local p,q=profile[i],profile[i+1]
    local x=tilt*(radial*(orbitRadius+p[1])+Vector3.zAxis*p[2])
    local y=tilt*(radial*(orbitRadius+q[1])+Vector3.zAxis*q[2])
    if (x-c):Cross(y-c):Dot(normal)<0 then x,y=y,x end
    f(v(c,normal,mid),v(x,normal,mid),v(y,normal,mid))
   end
  end
  diamond(v,f,tilt*Vector3.new(math.cos(gemAngle)*orbitRadius,math.sin(gemAngle)*orbitRadius,0)+Vector3.zAxis*.075)
 end
end
local function highlights(v,f,amber,around)
 local function patch(h,width,height,color,opacity)
  h=h.Unit;local right=Vector3.new(h.Z,0,-h.X).Unit;local up=h:Cross(right).Unit
  Sculpt.grid(v,f,around,5,function(u,w)
   local a=u*tau;local n=(h+right*(math.cos(a)*w*width)+up*(math.sin(a)*w*height)).Unit
   return n*.982,n,color,nil,opacity*(1-w^6)
  end,true)
 end
 patch(Vector3.new(-.43,.63,.65),.34,.15,white,.88)
 patch(Vector3.new(.17,.89,.35),.36,.035,amber and rgb(255,224,144)or rgb(135,208,255),.65)
 patch(Vector3.new(.49,-.72,.48),.25,.027,amber and rgb(255,192,51)or rgb(65,162,255),.40)
end
function Solid.build(add,factory,id)
 local amber=id=='Amber'
 local defaults=Solid.defaultOrientations[id]
 for _,low in {false,true}do
 local function mesh(name,layer,author,transparency)
  local v,f,finish=factory();local radius=0
  local cosmetic=(name=='PolishedBody'or name=='HoneyDepth')and defaults.body or CFrame.identity
  author(function(p,n,...)p=cosmetic*p;radius=math.max(radius,p.Magnitude);return v(p,cosmetic:VectorToWorldSpace(n),...)end,f)
  local baseName=name=='PolishedBody'and'ToonBody'or name
  local p,resource=finish(low and baseName..'Low'or baseName)
  p:SetAttribute('SphereFrame',layer);p:SetAttribute('SolidTier',low and'Low'or'Full')
  p:SetAttribute('VisibleTransparency',transparency or 0);p:SetAttribute('Radius',radius)
  p.Transparency=low and 1 or transparency or 0;p.DoubleSided=false;add(p,resource)
 end
 local around,across=low and 28 or 48,low and 14 or 24
 mesh('PolishedBody','Body',function(v,f)
  sphere(v,f,.965,around,across,function(n)
   if not amber then
    local fill=math.clamp(.48+n.Y*.44-n.X*.13+n.Z*.08,0,1)
    local c=rgb(1,8,105):Lerp(rgb(5,101,255),fill^.9)
    return c:Lerp(rgb(1,16,123),.32*(1-math.abs(n.Z))^2)
   end
   local depth=math.clamp(.45+n.Y*.27-n.X*.20+n.Z*.14,0,1)
   local field=.5+.5*math.sin(n.X*7+n.Y*5+math.sin(n.Z*5))
   local honey=rgb(190,77,8):Lerp(rgb(255,177,25),math.clamp(.12+depth*.66+field*.22,0,1))
   local light=math.max(0,n:Dot(Vector3.new(-.5,.2,.7).Unit))^8
   local vein=math.sin(n.X*8+n.Y*5+n.Z*4+.7*math.sin(n.Y*6))
   local gold=math.exp(-vein*vein*12)
   return honey:Lerp(rgb(255,203,68),gold*.13):Lerp(rgb(255,220,84),light*.28)
  end)
 end,amber and not low and .24 or 0)
 if amber and not low then
  mesh('HoneyDepth','Body',function(v,f)
   sphere(v,f,.948,32,16,function(n)
    local band=.5+.5*math.sin(n.X*7+n.Y*4+math.sin(n.Z*5))
    return rgb(180,66,6):Lerp(rgb(255,166,17),.25+.65*band):Lerp(rgb(255,219,92),math.max(0,n.Z)^4*.16)
   end)
  end)
 end
 mesh('CrystalRibbon','Body',function(v,f)ribbon(v,f,amber,low and 64 or 96)end)
 mesh('CurvedReflections','View',function(v,f)highlights(v,f,amber,low and 20 or 32)end,.06)
 end
end
Solid.presentation=table.freeze({distance=6,viewportScale=1.42,ambient=white,light=Color3.new(0,0,0),direction=Vector3.new(-1,-1,-2)})
function Solid.mount(parts,independent,id)
 local ok,s=pcall(Sparkle.new,independent,{color=id=='Amber'and rgb(255,242,191)or rgb(229,245,255),size=id=='Amber'and .20 or .17,frequency=1/6,intensity=.92,seed=id=='Amber'and 1413 or 1401})
 if not ok then parts.ToonBody:SetAttribute('OpticalSparkleFallback',tostring(s))end
 return {sparkle=ok and s or nil,viewport=independent.Parent}
end
function Solid.animate(sculpt,frame,now,quality,reduced)
 local state=sculpt.solid;local low=quality<=1
 if state.low~=low then
  state.low=low
  for _,p in sculpt.parts do p.Transparency=(p:GetAttribute('SolidTier')==(low and'Low'or'Full'))and p:GetAttribute('VisibleTransparency')or 1 end
 end
 if state.sparkle then Sparkle.step(state.sparkle,now,quality,reduced,state.viewport.CurrentCamera.CFrame.Rotation)end
 local core=sculpt.parts.HoneyDepth
 if core and not low then local a=not reduced and(.018+.018*math.sin(now*.31))or .018;core.Color=white:Lerp(rgb(255,196,90),a)end
end
return Solid
