-- PP022: two distinct icon identities, sharing cache/material/jewelry foundations.
local Sculpt=require(script.Parent.SphereSculpt)
local Jewelry=require(script.Parent.OrbitalJewelry)
local Solid=require(script.Parent.SolidSphere)
local Sparkle=require(script.Parent.OpticalSparkle)
local G={}
local Prismatic=require(script.Parent.PrismaticFinish)
-- Shared material image; assigned after group-owned asset upload.
G.assetId="rbxassetid://128814062841820"
G.crystalAssetId="rbxassetid://128814062841820"
local ContentProvider=game:GetService('ContentProvider')
local ready,loading,retryAt
function G.ensureAssets()
 if ready then return true end
 if retryAt and os.clock()<retryAt then return false,'Gem texture retry pending'end
 if not loading then
  loading=true;task.spawn(function()
   local probes,states={},{}
   for _,id in {G.assetId,G.crystalAssetId}do local p=Instance.new('ImageLabel');p.Image=id;table.insert(probes,p)end
   local ok=pcall(ContentProvider.PreloadAsync,ContentProvider,probes,function(id,status)states[id]=status end)
   for _,p in probes do p:Destroy()end
   ready=ok
   for _,id in {G.assetId,G.crystalAssetId}do ready=ready and states[id]==Enum.AssetFetchStatus.Success end
   loading=false;retryAt=not ready and os.clock()+5 or nil
  end)
 end
 local deadline=os.clock()+8;while loading and os.clock()<deadline do task.wait()end
 return ready==true,'Gem material image is not ready'
end
local rgb,white,tau=Color3.fromRGB,Color3.new(1,1,1),math.pi*2
G.styles={
 Jade={orbit=CFrame.Angles(0,0,math.rad(-20))*CFrame.Angles(math.rad(-76),0,0),angle=5.25,
  gemX=.235,gemY=.305,gemRoll=-17,forward=.12,
  frameColors={rgb(222,255,182),rgb(183,249,156),rgb(48,158,95),rgb(116,223,139)},
  gemColors={rgb(188,255,126),rgb(235,255,181),rgb(45,204,102),rgb(113,238,99)},
  ring=function(_,b)return rgb(115,222,149):Lerp(rgb(213,255,185),math.abs(math.sin(b))*.65+.12)end},
 Prismatic={orbit=CFrame.Angles(0,0,math.rad(-23))*CFrame.Angles(math.rad(-76),0,0),angle=5.32,
  gemX=.25,gemY=.36,gemRoll=-4,forward=.12,
  frameColors={rgb(164,104,239),rgb(223,186,255),rgb(119,108,215),rgb(180,134,251)},
  gemColors={rgb(104,230,255),rgb(255,245,255),rgb(255,165,219),rgb(255,219,135)},
  ring=function(a,b)return Color3.fromHSV((a/tau+.58)%1,.60,.99):Lerp(white,.08+.22*math.abs(math.sin(b)))end}
}
-- Atlas swatches are authored gradients, never the complete official icon.
local function cellUV(index,u,w)
 local col,row=index%4,math.floor(index/4)
 return Vector2.new(.5+(col*128+6+u*116)/1024,(row*96+6+w*84)/512)
end
local function neutralUV(p)return cellUV(15,.5+p.X*.28,.5-p.Y*.28)end
for id,style in G.styles do
 style.ringUV=function(a,b)
  if id=='Prismatic'then return Vector2.new(.502+.496*((a/tau+.65)%1),.78+.20*(.5+.5*math.sin(b)))end
  return cellUV(15,.16+.68*(.5+.5*math.cos(b)),.12+.76*(.5-.5*math.sin(b)))
 end
 style.uv=function(p,color)
  local cells=id=='Jade'and {9,15,8,9}or {7,15,2,10};local index=15
  for i,c in style.gemColors do if c==color then index=cells[i]end end
  if index==15 then
   for i,c in style.frameColors do if c==color then return cellUV(15,.10+.18*i,.12+.17*i)end end
  end
  return cellUV(index,math.clamp(.5+p.X,0,1),math.clamp(.5-p.Y,0,1))
 end
end
local function jade(_)return white end
local function smooth(v,f,r,around,across,paint)
 Sculpt.grid(v,f,around,across,function(u,w)
  local a,b=u*tau,w*math.pi;local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
  return n*r,n,paint(n),Vector2.new(.25+n.X*.23,.50-n.Y*.46)
 end)
end
local CrystalData=require(script.Parent.IconCrystalData)
local function crystalFaces(low,visit)
 local data=CrystalData[low and 'Low'or 'Full']
 for _,side in {1,-1}do
  local points={}
  for i,q in data.points do
   local x,y=q[1],q[2];points[i]=Vector3.new(x,y,i<=data.boundary and 0 or side*math.sqrt(math.max(0,1-x*x-y*y)))*.965
  end
  for index,t in data.triangles do
   local a,b,c=points[t[1]],points[t[2]],points[t[3]]
   local n=(b-a):Cross(c-a).Unit
   if n:Dot(a)<0 then b,c=c,b;n=-n end
   visit(a,b,c,n,data.cells[index])
  end
 end
end
local function crystal(v,f,low)
 crystalFaces(low,function(a,b,c,n,cell)
  f(v(a,n,white,cellUV(cell,.08,.10)),v(b,n,white,cellUV(cell,.92,.15)),v(c,n,white,cellUV(cell,.45,.92)))
 end)
end
local function facetBoundaries(v,f,low)
 local edges={}
 local function key(p)local function z(x)return math.abs(x)<1e-6 and 0 or x end;return string.format('%.5f,%.5f,%.5f',z(p.X),z(p.Y),z(p.Z))end
 crystalFaces(low,function(a,b,c)
  for _,edge in {{a,b},{b,c},{c,a}}do
   local p,q=edge[1],edge[2];local x,y=key(p),key(q);local k=x<y and x..'/'..y or y..'/'..x
   if not edges[k]then
    edges[k]=true;local n=(p+q).Unit;local tangent=(q-p).Unit;local side=n:Cross(tangent).Unit*(low and .0028 or .0032)
    p+=n*.003;q+=n*.003
    local function vertex(z)return v(z,n,rgb(231,235,255))end
    f(vertex(p-side),vertex(q-side),vertex(p+side));f(vertex(p+side),vertex(q-side),vertex(q+side))
   end
  end
 end)
end
local function leaf(v,f,low,mode)
 local rawV,rawF=v,f
 v=function(p,n,c)return {p=p,vertex=rawV(p,n,c)}end
 f=function(a,b,c,reverse)if (b.p-a.p):Cross(c.p-a.p).Magnitude>1e-10 then rawF(a.vertex,b.vertex,c.vertex,reverse)end end
 local steps=low and 16 or 24
 local function point(t,s,back)
  local a,b,c,d=Vector2.new(-.25,-.24),Vector2.new(-.10,.18),Vector2.new(.47,.10),Vector2.new(.53,.62)
  local q=a*(1-t)^3+b*(3*(1-t)^2*t)+c*(3*(1-t)*t*t)+d*t^3
  local tangent=(b-a)*(3*(1-t)^2)+(c-b)*(6*(1-t)*t)+(d-c)*(3*t*t)
  local side=Vector2.new(-tangent.Y,tangent.X).Unit
  q+=side*(math.sin(math.pi*t)^.85*.235*(1-.2*t)*s)
  local z=math.sqrt(math.max(.05,.965^2-q:Dot(q)))+.016+(back and -.008 or .025*(1-s*s)*math.sin(math.pi*t))
  return Vector3.new(q.X,q.Y,z)
 end
 if mode~="veins"then for _,back in {false,true}do
  Sculpt.grid(v,f,steps,4,function(t,w)
   local p=point(t,w*2-1,back)
   local c=back and rgb(36,162,92)or rgb(74,216,104):Lerp(rgb(174,249,135),.25+.65*w)
   return p,back and -p.Unit or p.Unit,c
  end,back)
 end
 for _,side in {-1,1}do
  Sculpt.grid(v,f,steps,1,function(t,w)local p=point(t,side,w==0);return p,p.Unit,rgb(52,183,99)end,side==-1)
 end
 end
 if mode~='blade'then
 -- Defined veins have their own polished material, independent of the blade.
 Sculpt.grid(v,f,steps,2,function(t,w)
  local p=point(t,(w-.5)*.075,false)+Vector3.zAxis*.003
  return p,p.Unit,rgb(28,143,79):Lerp(rgb(142,233,127),w*.3)
 end)

 end
end
local function gloss(v,f,low,shoulder)
 local h=Vector3.new(-.43,.63,.65).Unit;local right=Vector3.new(h.Z,0,-h.X).Unit;local up=h:Cross(right).Unit
 Sculpt.grid(v,f,low and 20 or 32,4,function(u,w)
  local a=u*tau;local n=(h+right*(math.cos(a)*w*(shoulder and .40 or .22))+up*(math.sin(a)*w*(shoulder and .21 or .09))).Unit
  return n*(shoulder and .980 or .984),n,white,cellUV(15,.02,.02),shoulder and (.78*(1-w*w)+.12)or 1
 end,true)
end
local function jadeRim(v,f,low)
 -- Two restrained curved softbox reflections sit on the view-facing surface.
 for _,arc in {{-.12,1.10},{3.50,4.50}}do
  Sculpt.grid(v,f,low and 20 or 32,3,function(u,w)
   local a=arc[1]+u*(arc[2]-arc[1]);local r=.925+w*.022
   local p=Vector3.new(math.cos(a)*r,math.sin(a)*r,math.sqrt(.971^2-r*r))
   return p,p.Unit,rgb(126,251,173),nil,math.sin(u*math.pi)^2*math.sin(w*math.pi)*.40
  end,true)
 end
end
-- Coplanar optical wedges follow the actual facets, including the rear hemisphere.
-- Three overlapping light lobes change intensity, never body pose or vertex positions.
local function facetOptics(v,f,phase)
 local light=Vector3.new(-.5,.7,.5).Unit
 crystalFaces(false,function(a,b,c,n)
  local center=(a+b+c)/3
  local azimuth=math.atan2(center.Y,center.X)
  local lobe=math.max(0,math.cos(azimuth-phase))^3
  local incidence=.22+.78*math.max(0,n:Dot(light))
  local alpha=(.08+.30*lobe)*incidence
  local inset=.075
  local p=a:Lerp(center,inset)+n*.002
  local q=b:Lerp(center,inset)+n*.002
  local r=c:Lerp(center,.50)+n*.002
  f(v(p,n,rgb(242,234,255),nil,alpha),v(q,n,rgb(241,250,255),nil,alpha*.48),v(r,n,rgb(255,255,255),nil,0))
 end)
end
local function jewelOptics(v,f,style,center)
 local pose=CFrame.new(center)*CFrame.Angles(0,0,math.rad(style.gemRoll))
 for _,rear in {false,true}do
  local s=rear and .68 or .64;local z=rear and -.12 or .068
  local loop={Vector3.new(style.gemX*s,0,z),Vector3.new(0,style.gemY*s,z),Vector3.new(-style.gemX*s,0,z),Vector3.new(0,-style.gemY*s,z)}
  local peak=rear and Vector3.new(0,0,-.16)or Vector3.new(-.025,.02,.12)
  for i=1,4 do
   local a,b,c=loop[i],loop[i%4+1],peak;if rear then a,b=b,a end
   local n=(b-a):Cross(c-a).Unit;local mid=(a+b+c)/3
   a,b,c=a:Lerp(mid,.08)+n*.001,b:Lerp(mid,.08)+n*.001,c:Lerp(mid,.08)+n*.001
   n=pose:VectorToWorldSpace(n)
   f(v(pose*a,n,white,nil,.42),v(pose*b,n,white,nil,.02),v(pose*c,n,white,nil,.12))
  end
 end
end
function G.build(add,factory,id)
 if id=='Prismatic'then return Prismatic.build(add,factory,crystalFaces,G.styles.Prismatic)end
 local ready,why=G.ensureAssets();assert(ready,why)
 local isJade=id=='Jade';local style=G.styles[id]
 for _,low in {false,true}do
  local function mesh(name,layer,author,transparency)
   local v,f,finish=factory();local radius=0
   author(function(p,n,c,uv,alpha)
    radius=math.max(radius,p.Magnitude)
    uv=uv or neutralUV(p)
    return v(p,n,c,uv,alpha)
   end,f)
   local p,resource=finish(name..(low and 'Low'or ''))
   p:SetAttribute('SphereFrame',layer);p:SetAttribute('SolidTier',low and 'Low'or 'Full')
   p:SetAttribute('VisibleTransparency',transparency or 0);p:SetAttribute('Radius',radius)
   p.Transparency=low and 1 or transparency or 0;p.DoubleSided=false
   local colored=not isJade and (name=='ToonBody'or name=='IconOrbitalJewelry'or name=='GemStone')
   local material=assert(script:FindFirstChild(colored and 'CrystalSurface'or 'MaterialSurface'),'Missing authored gem material'):Clone()
   if isJade and name=='DimensionalLeaf'then material.Color=rgb(157,248,124)
   elseif name=='LeafVeins'then material.Color=rgb(45,155,82)
   elseif name=='HighlightShoulder'then material.Color=isJade and rgb(173,255,173)or rgb(231,173,255)
   elseif isJade and name=='IconOrbitalJewelry'then material.Color=rgb(199,255,182)
   elseif name=='GemBezel'then material.Color=isJade and rgb(70,196,105)or rgb(130,65,218)
   elseif name=='GemStone'and isJade then material.Color=rgb(130,255,108)end
   material.Name='PremiumMaterial';if name~='FacetBoundaries'and name~='JadeRimReflection'and name~='GemOptics'and not name:match('^FacetOptics')and name~='OrbitalPolish'then material.Parent=p else material:Destroy()end
   add(p,resource)
  end
  mesh('ToonBody','Body',function(v,f)if isJade then smooth(v,f,.965,low and 32 or 48,low and 16 or 24,jade)else crystal(v,f,low)end end)
  mesh('IconOrbitalJewelry','Body',function(v,f)Jewelry.build(v,f,style,low,true)end)
  mesh('OrbitalPolish','Body',function(v,f)Jewelry.polish(v,f,style,low)end,.18)
  local center=style.orbit*Vector3.new(math.cos(style.angle)*1.12,math.sin(style.angle)*1.12,0)+Vector3.zAxis*(style.forward or .10)
  mesh('GemBezel','Body',function(v,f)Jewelry.gem(v,f,style,center,'frame')end)
  mesh('GemStone','Body',function(v,f)Jewelry.gem(v,f,style,center,'stone')end)
  mesh('GemOptics','Body',function(v,f)jewelOptics(v,f,style,center)end,.18)
  if not isJade then
   mesh('FacetBoundaries','Body',function(v,f)facetBoundaries(v,f,low)end,.24)
   if not low then for i=1,3 do mesh('FacetOptics'..i,'Body',function(v,f)facetOptics(v,f,(i-1)*tau/3)end,.70)end end
  end
  if isJade then mesh('DimensionalLeaf','Body',function(v,f)leaf(v,f,low,'blade')end);mesh('LeafVeins','Body',function(v,f)leaf(v,f,low,'veins')end)end
  if isJade then mesh('JadeRimReflection','View',function(v,f)jadeRim(v,f,low)end,.36)end
  mesh('HighlightShoulder','View',function(v,f)gloss(v,f,low,true)end,.14)
  mesh('PolishedViewReflection','View',function(v,f)gloss(v,f,low,false)end,.01)
 end
end
G.presentation=table.freeze({distance=6,viewportScale=1.42,ambient=rgb(245,245,250),light=rgb(20,20,24),direction=Vector3.new(-1,-1,-2)})
function G.animate(sculpt,frame,now,quality,reduced)
 if sculpt.id=='Prismatic'then return Prismatic.animate(sculpt,frame,now,quality,reduced,G.styles.Prismatic)end
 Solid.animate(sculpt,frame,now,quality,reduced)
 for i=1,3 do
  local optics=sculpt.parts['FacetOptics'..i]
  if optics then
   if quality<=1 then optics.Transparency=1
   else
    local phase=reduced and 0 or now*.32
    local amplitude=.5+.5*math.cos(phase-(i-1)*tau/3)
    optics.Transparency=.84-.24*amplitude
   end
  end
 end
end
function G.mount(parts,independent,id)
 local ok,s=pcall(Sparkle.new,independent,{color=id=='Jade'and rgb(221,255,211)or rgb(255,237,255),size=.18,frequency=1/6,intensity=.9,seed=id=='Jade'and 2201 or 2202})
 if not ok then parts.ToonBody:SetAttribute('OpticalSparkleFallback',tostring(s))end
 return {sparkle=ok and s or nil,viewport=independent.Parent}
end
return G
