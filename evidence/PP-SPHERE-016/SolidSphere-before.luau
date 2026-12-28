-- Approved PP-SPHERE-013/014 material authoring, production cache owned by ToonSphere.
local Sculpt=require(script.Parent.SphereSculpt)
local Sparkle=require(script.Parent.OpticalSparkle)
local Solid={}
local rgb,white,tau=Color3.fromRGB,Color3.new(1,1,1),math.pi*2
local tilt=CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)
local function sphere(v,f,r,around,across,paint)
 Sculpt.grid(v,f,around,across,function(u,w)
  local a,b=u*tau,w*math.pi;local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
  return n*r,n,paint(n)
 end)
end
local function star(v,f,center,radius,depth,colors,curved)
 local points={}
 for i=0,7 do local a=math.pi/2+i*tau/8;local r=i%2==0 and radius or radius*.27;points[i+1]=Vector3.new(math.cos(a)*r,math.sin(a)*r,0)end
 local function pos(p)
  local q=center+p
  if curved then q=Vector3.new(q.X,q.Y,math.sqrt(math.max(.05,.977^2-q.X*q.X-q.Y*q.Y))+p.Z)end
  return q
 end
 local function tri(a,b,c,color)
  a,b,c=pos(a),pos(b),pos(c);local n=(b-a):Cross(c-a).Unit
  f(v(a,n,color),v(b,n,color),v(c,n,color))
 end
 for i,p in points do
  local q=points[i%8+1];local a,b=p*.78+Vector3.zAxis*depth*.55,q*.78+Vector3.zAxis*depth*.55
  tri(p,q,a,colors[2]);tri(a,q,b,colors[2]);tri(a,b,Vector3.zAxis*depth,colors[i%#colors+1])
  tri(p-Vector3.zAxis*depth*.6,q-Vector3.zAxis*depth*.6,q,colors[3]);tri(p-Vector3.zAxis*depth*.6,q,p,colors[3])
  tri(-Vector3.zAxis*depth,q-Vector3.zAxis*depth*.6,p-Vector3.zAxis*depth*.6,colors[2])
 end
end
local function ribbon(v,f,amber,segments)
 local profile={{.094,-.025},{.094,.025},{.073,.045},{.024,.045},{-.024,.045},{-.073,.045},{-.094,.025},{-.094,-.025},{-.073,-.045},{.073,-.045},{.094,-.025}}
 local light=amber and rgb(255,231,139)or rgb(137,235,255)
 local mid=amber and rgb(242,160,17)or rgb(39,172,239)
 local dark=amber and rgb(157,74,6)or rgb(17,93,176)
 local colors={dark,mid,light,white:Lerp(light,.35),white:Lerp(light,.35),light,mid,dark,mid,light,dark}
 Sculpt.grid(v,f,segments,#profile-1,function(u,w)
  local a=amber and 4.38+.18+u*(tau-.36)or u*tau
  local i=math.round(w*(#profile-1))+1;local p=profile[i]
  local previous=profile[i==1 and #profile-1 or i-1];local nextPoint=profile[i==#profile and 2 or i+1]
  local radial=Vector3.new(math.cos(a),math.sin(a),0)
  local n=(radial*(nextPoint[2]-previous[2])-Vector3.zAxis*(nextPoint[1]-previous[1])).Unit
  return tilt*(radial*(1.115+p[1])+Vector3.zAxis*p[2]),tilt:VectorToWorldSpace(n),colors[i]
 end)
 if amber then
  local center=tilt*Vector3.new(math.cos(4.38)*1.115,math.sin(4.38)*1.115,0)
  star(v,f,center,.255,.09,{rgb(255,240,145),rgb(255,197,49),rgb(161,78,8)},false)
  star(v,f,center+Vector3.zAxis*.074,.188,.045,{rgb(255,254,210),rgb(255,222,75),rgb(218,125,9)},false)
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
 for _,low in {false,true}do
 local function mesh(name,layer,author,transparency)
  local v,f,finish=factory();local radius=0
  author(function(p,...)radius=math.max(radius,p.Magnitude);return v(p,...)end,f)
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
   local honey=rgb(99,21,0):Lerp(rgb(255,167,12),math.clamp(depth*.75+field*.30,0,1))
   local light=math.max(0,n:Dot(Vector3.new(-.5,.2,.7).Unit))^8
   return honey:Lerp(rgb(255,220,84),light*.36)
  end)
 end,amber and not low and .68 or 0)
 if amber and not low then
  mesh('HoneyDepth','Body',function(v,f)
   sphere(v,f,.86,32,16,function(n)
    local band=.5+.5*math.sin(n.X*4+n.Y*5+n.Z*2)
    return rgb(91,16,0):Lerp(rgb(255,156,7),.12+.85*band):Lerp(rgb(255,226,112),math.max(0,n.Z)^4*.20)
   end)
  end)
 end
 mesh('CrystalRibbon','Body',function(v,f)ribbon(v,f,amber,low and 40 or 64)end)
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
