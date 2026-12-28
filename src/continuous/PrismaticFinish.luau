-- Prismatic-only optical finish. The approved shared Jade recipe/assets stay exact.
local Sculpt=require(script.Parent.SphereSculpt)
local Jewelry=require(script.Parent.OrbitalJewelry)
local Solid=require(script.Parent.SolidSphere)
local P={assetId='rbxassetid://109165295584816'}
local CP=game:GetService('ContentProvider')
local ready,loading,retryAt
function P.ensureAssets()
 if ready then return true end
 if retryAt and os.clock()<retryAt then return false,'Prismatic material retry pending'end
 if not loading then
  loading=true
  task.spawn(function()
   local probe=Instance.new('ImageLabel');probe.Image=P.assetId
   local state;local ok=pcall(CP.PreloadAsync,CP,{probe},function(_,s)state=s end)
   probe:Destroy();ready=ok and state==Enum.AssetFetchStatus.Success
   loading=false;retryAt=not ready and os.clock()+5 or nil
  end)
 end
 local deadline=os.clock()+8;while loading and os.clock()<deadline do task.wait()end
 return ready==true,'Prismatic material image is not ready'
end
local rgb,white,tau=Color3.fromRGB,Color3.new(1,1,1),math.pi*2
local function cell(index,u,v)
 return Vector2.new(.5+((index%4)*128+6+u*116)/1024,(math.floor(index/4)*96+6+v*84)/512)
end
local function neutral(u,v)return Vector2.new(.02+u*.46,.76+v*.22)end
local function jewelryStyle(original)
 local s=table.clone(original)
 s.ringUV=function(a,b)return Vector2.new(.502+.496*((a/tau*2+.35)%1),.754+.24*(b/tau))end
 s.uv=function(p,color)
  for i,c in s.gemColors do
   if color==c or color==c:Lerp(s.frameColors[i],.3)then local index=i-1;return Vector2.new(((index%2)*256+12+math.clamp(.5+p.X/(s.gemX*1.6),0,1)*232)/1024,(math.floor(index/2)*192+12+math.clamp(.5-p.Y/(s.gemY*1.6),0,1)*168)/512)end
  end
  for i,c in s.frameColors do if color==c then return neutral(.4,.08+.18*i)end end
  return neutral(.4,.60)
 end
 return s
end
local function edges(v,f,style,low)
 -- Both finished edges, with the exact approved elliptical orbital profile.
 for _,offset in {0,math.pi}do
  Sculpt.grid(v,f,low and 64 or 96,2,function(u,w)
   local a=style.angle+.14+u*(tau-.28);local b=offset+(w-.5)*.25
   local radial=Vector3.new(math.cos(a),math.sin(a),0)
   local p=style.orbit*(radial*(1.12+.1032*math.cos(b))+Vector3.zAxis*(.0892*math.sin(b)))
   local n=style.orbit:VectorToWorldSpace((radial*(math.cos(b)/.1032)+Vector3.zAxis*(math.sin(b)/.0892)).Unit)
   local tint=offset==0 and rgb(249,237,255)or rgb(210,209,255)
   return p,n,tint,nil,(.32+.42*math.max(0,-math.sin(a)))*(1-math.abs(w-.5))
  end)
 end
end
local function reflection(v,f,low,shoulder)
 local h=Vector3.new(-.44,.62,.65).Unit
 local right=Vector3.new(h.Z,0,-h.X).Unit;local up=h:Cross(right).Unit
 Sculpt.grid(v,f,low and 24 or 40,5,function(u,w)
  local a=u*tau
  local n=(h+right*(math.cos(a)*w*(shoulder and .57 or .32))+up*(math.sin(a)*w*(shoulder and .25 or .135))).Unit
  local alpha=shoulder and (.76*(1-w*w)+.08)or math.min(1,(1-w)*6)
  return n*(shoulder and .982 or .986),n,shoulder and rgb(225,184,255)or white,nil,alpha
 end,true)
end
local function seams(v,f,faces,low)
 local seen={}
 local function key(p)return string.format('%.5f,%.5f,%.5f',math.abs(p.X)<1e-6 and 0 or p.X,math.abs(p.Y)<1e-6 and 0 or p.Y,math.abs(p.Z)<1e-6 and 0 or p.Z)end
 faces(low,function(a,b,c)
  for _,edge in {{a,b},{b,c},{c,a}}do
   local p,q=edge[1],edge[2];local x,y=key(p),key(q);local k=x<y and x..'/'..y or y..'/'..x
   if not seen[k]then
    seen[k]=true;local n=(p+q).Unit;local side=n:Cross((q-p).Unit).Unit*(low and .0028 or .0032)
    p+=n*.003;q+=n*.003
    local function vertex(z)return v(z,n,rgb(240,236,255),nil,.86)end
    f(vertex(p-side),vertex(q-side),vertex(p+side));f(vertex(p+side),vertex(q-side),vertex(q+side))
   end
  end
 end)
end
local function cutJewel(v,f,s,center,mode)
 -- Preserve the outer silhouette; expose more cut crystal inside a slim layered bezel.
 local pose=CFrame.new(center)*CFrame.Angles(0,0,math.rad(s.gemRoll))
 local function loop(scale,z)return {Vector3.new(s.gemX*scale,0,z),Vector3.new(0,s.gemY*scale,z),Vector3.new(-s.gemX*scale,0,z),Vector3.new(0,-s.gemY*scale,z)}end
 local function tri(a,b,c,color)
  local n=(b-a):Cross(c-a).Unit
  f(v(pose*a,pose:VectorToWorldSpace(n),color,s.uv(a,color)),v(pose*b,pose:VectorToWorldSpace(n),color,s.uv(b,color)),v(pose*c,pose:VectorToWorldSpace(n),color,s.uv(c,color)))
 end
 local a,b,c,d=loop(1,0),loop(.93,.045),loop(.84,.045),loop(.80,.075)
 local rear,rb,rs=loop(1,-.09),loop(.92,-.12),loop(.80,-.12)
 local function join(p,q,reverse)
  if mode=='stone'then return end
  for i=1,4 do local j=i%4+1
   if reverse then tri(p[i],q[i],p[j],s.frameColors[i]);tri(q[i],q[j],p[j],s.frameColors[i])
   else tri(p[i],p[j],q[i],s.frameColors[i]);tri(q[i],p[j],q[j],s.frameColors[i])end
  end
 end
 join(a,b);join(b,c);join(c,d);join(a,rear,true);join(rear,rb,true);join(rb,rs,true)
 if mode~='frame'then for i=1,4 do local j=i%4+1
  tri(d[i],d[j],Vector3.new(-.025,.02,.13),s.gemColors[i])
  tri(rs[j],rs[i],Vector3.new(0,0,-.16),s.gemColors[i]:Lerp(s.frameColors[i],.3))
 end end
end
local function jewelDetail(v,f,s,center)
 local pose=CFrame.new(center)*CFrame.Angles(0,0,math.rad(s.gemRoll))
 local function line(a,b,n,width,alpha)
  local side=n:Cross((b-a).Unit).Unit*width
  local function vert(p,opacity)return v(pose*(p+n*.0016),pose:VectorToWorldSpace(n),rgb(246,235,255),nil,opacity)end
  f(vert(a-side,alpha),vert(b-side,alpha),vert(a+side,alpha*.2));f(vert(a+side,alpha*.2),vert(b-side,alpha),vert(b+side,alpha*.2))
 end
 for _,rear in {false,true}do
  local z=rear and -.12 or .075;local scale=.80
  local q={Vector3.new(s.gemX*scale,0,z),Vector3.new(0,s.gemY*scale,z),Vector3.new(-s.gemX*scale,0,z),Vector3.new(0,-s.gemY*scale,z)}
  local peak=rear and Vector3.new(0,0,-.16)or Vector3.new(-.025,.02,.13)
  for i=1,4 do
   local a,b=q[i],q[i%4+1];if rear then a,b=b,a end
   local n=(b-a):Cross(peak-a).Unit
   line(a,b,n,.0021,.64);line(a:Lerp(peak,.06),peak:Lerp(a,.06),n,.0017,.62)
  end
 end
 -- A pale cut on the front and back bezel makes the purple frame read at HUD size.
 for _,back in {false,true}do
  local z=back and -.121 or .046;local n=back and -Vector3.zAxis or Vector3.zAxis
  local q={Vector3.new(s.gemX*.92,0,z),Vector3.new(0,s.gemY*.92,z),Vector3.new(-s.gemX*.92,0,z),Vector3.new(0,-s.gemY*.92,z)}
  for i=1,4 do local a,b=q[i],q[i%4+1];if back then a,b=b,a end;line(a,b,n,.0025,.46)end
 end
end
local function facetLight(v,f,faces,phase,s,center)
 local light=Vector3.new(-.5,.7,.5).Unit
 faces(false,function(a,b,c,n)
  local mid=(a+b+c)/3
  local lobe=math.max(0,math.cos(math.atan2(mid.Y,mid.X)-phase))^4
  local incident=.28+.72*math.max(0,n:Dot(light))
  local alpha=(.12+.50*lobe)*incident
  local p,q,r=a:Lerp(mid,.05)+n*.002,b:Lerp(mid,.05)+n*.002,c:Lerp(mid,.58)+n*.002
  f(v(p,n,rgb(245,237,255),nil,alpha),v(q,n,rgb(229,246,255),nil,alpha*.36),v(r,n,white,nil,0))
 end)
 -- The same traveling light field catches different jewel faces at different times.
 local pose=CFrame.new(center)*CFrame.Angles(0,0,math.rad(s.gemRoll))
 for _,back in {false,true}do
  local z=back and -.12 or .075;local scale=.80
  local q={Vector3.new(s.gemX*scale,0,z),Vector3.new(0,s.gemY*scale,z),Vector3.new(-s.gemX*scale,0,z),Vector3.new(0,-s.gemY*scale,z)}
  local peak=back and Vector3.new(0,0,-.16)or Vector3.new(-.025,.02,.13)
  for i=1,4 do
   local a,b=q[i],q[i%4+1];if back then a,b=b,a end
   local n=(b-a):Cross(peak-a).Unit;local mid=(a+b+peak)/3
   local alpha=.12+.5*math.max(0,math.cos(i*tau/4-phase-.6))^3
   local function vert(p,opacity)return v(pose*(p:Lerp(mid,.08)+n*.0018),pose:VectorToWorldSpace(n),white,nil,opacity)end
   f(vert(a,alpha),vert(b,alpha*.15),vert(peak,0))
  end
 end
end
local function ribbonLight(v,f,s)
 Sculpt.grid(v,f,20,3,function(u,w)
  local a=(u-.5)*.28;local b=.4+w*1.5
  local radial=Vector3.new(math.cos(a),math.sin(a),0)
  local p=s.orbit*(radial*(1.12+.103*math.cos(b))+Vector3.zAxis*(.089*math.sin(b)))
  local n=s.orbit:VectorToWorldSpace((radial*(math.cos(b)/.103)+Vector3.zAxis*(math.sin(b)/.089)).Unit)
  return p,n,rgb(249,244,255),nil,math.sin(u*math.pi)^3*math.sin(w*math.pi)*.64
 end)
end
function P.build(add,factory,faces,original)
 local ready,why=P.ensureAssets();assert(ready,why)
 local s=jewelryStyle(original)
 local center=s.orbit*Vector3.new(math.cos(s.angle)*1.12,math.sin(s.angle)*1.12,0)+Vector3.zAxis*s.forward
 for _,low in {false,true}do
  local function mesh(name,layer,author,transparency,materialName,tint)
   local v,f,finish=factory();local radius=0
   author(function(p,n,c,uv,alpha)radius=math.max(radius,p.Magnitude);return v(p,n,c,uv,alpha)end,f)
   local p,resource=finish(name..(low and 'Low'or ''))
   p:SetAttribute('SphereFrame',layer);p:SetAttribute('SolidTier',low and 'Low'or 'Full')
   p:SetAttribute('VisibleTransparency',transparency or 0);p:SetAttribute('Radius',radius)
   p.Transparency=low and 1 or transparency or 0;p.DoubleSided=false
   if materialName then local m=assert(script:FindFirstChild(materialName),'Missing Prismatic material'):Clone();m.Name='PremiumMaterial';m.Color=tint or white;m.Parent=p end
   add(p,resource)
  end
  mesh('ToonBody','Body',function(v,f)faces(low,function(a,b,c,n,index)f(v(a,n,white,cell(index,.08,.10)),v(b,n,white,cell(index,.92,.15)),v(c,n,white,cell(index,.45,.92)))end)end,0,'CrystalSurface')
  mesh('IconOrbitalJewelry','Body',function(v,f)Jewelry.build(v,f,s,low,true)end,0,'CrystalSurface')
  mesh('OrbitalPolish','Body',function(v,f)edges(v,f,s,low)end,.12)
  mesh('GemBezel','Body',function(v,f)cutJewel(v,f,s,center,'frame')end,0,'CrystalSurface',rgb(143,78,222))
  mesh('GemStone','Body',function(v,f)cutJewel(v,f,s,center,'stone')end,0,'CrystalSurface')
  mesh('GemOptics','Body',function(v,f)jewelDetail(v,f,s,center)end,.16)
  mesh('FacetBoundaries','Body',function(v,f)seams(v,f,faces,low)end,.22)
  mesh('HighlightShoulder','View',function(v,f)reflection(v,f,low,true)end,.09)
  mesh('PolishedViewReflection','View',function(v,f)reflection(v,f,low,false)end,.01)
  if not low then
   for i=1,3 do mesh('FacetOptics'..i,'Body',function(v,f)facetLight(v,f,faces,(i-1)*tau/3,s,center)end,.65)end
   mesh('RibbonTravelLight','Body',function(v,f)ribbonLight(v,f,s)end,.12)
  end
 end
end
function P.animate(sculpt,frame,now,quality,reduced,style)
 Solid.animate(sculpt,frame,now,quality,reduced)
 for i=1,3 do
  local p=sculpt.parts['FacetOptics'..i]
  if p then
   local phase=reduced and .45 or now*.24
   p.Transparency=quality<=1 and 1 or .83-.32*(.5+.5*math.cos(phase-(i-1)*tau/3))
  end
 end
 local ribbon=sculpt.parts.RibbonTravelLight
 if ribbon then
  local angle=reduced and 4.05 or (now*.085+4.05)%tau
  local distance=math.abs(math.atan2(math.sin(angle-style.angle),math.cos(angle-style.angle)))
  local fade=math.clamp((distance-.28)/.15,0,1)
  ribbon.Transparency=quality<=1 and 1 or 1-.64*fade
  ribbon.CFrame=frame*style.orbit*CFrame.Angles(0,0,angle)*style.orbit:Inverse()
 end
end
return P
