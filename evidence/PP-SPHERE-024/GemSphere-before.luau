-- PP022: two distinct icon identities, sharing cache/material/jewelry foundations.
local Sculpt=require(script.Parent.SphereSculpt)
local Jewelry=require(script.Parent.OrbitalJewelry)
local Solid=require(script.Parent.SolidSphere)
local Sparkle=require(script.Parent.OpticalSparkle)
local G={}
-- Shared material image; assigned after group-owned asset upload.
G.assetId="rbxassetid://113160993703273"
G.crystalAssetId="rbxassetid://82435104119803"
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
 Jade={orbit=CFrame.Angles(0,0,math.rad(-20))*CFrame.Angles(math.rad(-68),0,0),angle=5.25,
  gemX=.235,gemY=.305,gemRoll=-17,forward=.12,
  frameColors={rgb(222,255,182),rgb(183,249,156),rgb(48,158,95),rgb(116,223,139)},
  gemColors={rgb(188,255,126),rgb(235,255,181),rgb(45,204,102),rgb(113,238,99)},
  ring=function(_,b)return rgb(115,222,149):Lerp(rgb(213,255,185),math.abs(math.sin(b))*.65+.12)end},
 Prismatic={orbit=CFrame.Angles(0,0,math.rad(-23))*CFrame.Angles(math.rad(-68),0,0),angle=5.32,
  gemX=.25,gemY=.36,gemRoll=-4,forward=.12,
  frameColors={rgb(164,104,239),rgb(223,186,255),rgb(119,108,215),rgb(180,134,251)},
  gemColors={rgb(104,230,255),rgb(255,245,255),rgb(255,165,219),rgb(255,219,135)},
  ring=function(a,b)return Color3.fromHSV((a/tau+.58)%1,.60,.99):Lerp(white,.08+.22*math.abs(math.sin(b)))end}
}
local function jade(n)
 local depth=math.clamp(.55+n.Y*.30-n.X*.16+n.Z*.08,0,1)
 local cloud=.5+.5*math.sin(n.X*6+n.Y*4+math.sin(n.Z*5))
 local vein=math.sin(n.X*10+n.Y*7+n.Z*4+math.sin(n.Y*6))
 local c=rgb(9,120,79):Lerp(rgb(52,210,107),math.clamp(depth*.82+cloud*.22,0,1))
 return c:Lerp(rgb(144,231,144),math.exp(-vein*vein*18)*.10):Lerp(white,.88)
end
local function spectralMix(a,b,w)
 local ah,as,av=a:ToHSV();local bh,bs,bv=b:ToHSV()
 local turn=(bh-ah+.5)%1-.5
 return Color3.fromHSV((ah+turn*w)%1,as+(bs-as)*w,av+(bv-av)*w)
end
local function rainbow(n)
 local c=Color3.fromHSV((.66+.15*math.max(0,n.Y)-.05*n.X)%1,.68,.98)
 local front=math.clamp(n.Z*.7+.4,0,1)
 local function spot(x,y,k)return math.exp(-((n.X-x)^2+(n.Y-y)^2)*k)*front end
 c=spectralMix(c,rgb(255,205,70),spot(.05,.27,7)*.94)
 c=spectralMix(c,rgb(52,240,169),spot(.57,.12,8)*.88)
 c=spectralMix(c,rgb(255,179,64),spot(-.57,-.59,12)*.94)
 return c
end
local function smooth(v,f,r,around,across,paint)
 Sculpt.grid(v,f,around,across,function(u,w)
  local a,b=u*tau,w*math.pi;local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
  return n*r,n,paint(n),Vector2.new(.25+n.X*.23,.50-n.Y*.46)
 end)
end
local ico=(1+math.sqrt(5))/2
local base={{-1,ico,0},{1,ico,0},{-1,-ico,0},{1,-ico,0},{0,-1,ico},{0,1,ico},{0,-1,-ico},{0,1,-ico},{ico,0,-1},{ico,0,1},{-ico,0,-1},{-ico,0,1}}
local faces={{1,12,6},{1,6,2},{1,2,8},{1,8,11},{1,11,12},{2,6,10},{6,12,5},{12,11,3},{11,8,7},{8,2,9},{4,10,5},{4,5,3},{4,3,7},{4,7,9},{4,9,10},{5,10,6},{3,5,12},{7,3,11},{9,7,8},{10,9,2}}
local function crystal(v,f,low)
 local function tri(a,b,c,level,panel)
  if level==1 and not low then panel=rainbow((a+b+c).Unit)end
  if level>0 then local ab,bc,ca=(a+b).Unit,(b+c).Unit,(c+a).Unit
   tri(a,ab,ca,level-1,panel);tri(ab,b,bc,level-1,panel);tri(ca,bc,c,level-1,panel);tri(ab,bc,ca,level-1,panel);return
  end
  a,b,c=a*.965,b*.965,c*.965
  local n=(b-a):Cross(c-a).Unit
  if n:Dot(a)<0 then b,c=c,b;n=-n end
  local fill=.84+.16*math.max(0,n:Dot(Vector3.new(-.4,.6,.8).Unit))
  local shine=math.max(0,n:Dot(Vector3.new(-.45,.62,.72).Unit))^42*.32
  local faceColor=panel or rainbow(n)
  local function vertex(p)return v(p,n,faceColor:Lerp(rainbow(p.Unit),.32):Lerp(Color3.new(0,0,0),1-fill):Lerp(white,shine),Vector2.new(.75+p.X*.23,.50-p.Y*.46))end
  f(vertex(a),vertex(b),vertex(c))
 end
 for _,t in faces do local function p(i)local a=base[i];return Vector3.new(a[1],a[2],a[3]).Unit end
  tri(p(t[1]),p(t[2]),p(t[3]),low and 1 or 2)
 end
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
 for _,t0 in (low and {.34,.60}or {.25,.44,.63})do for _,side in {-1,1}do
  Sculpt.grid(v,f,low and 4 or 6,2,function(u,w)
   local p=point(t0+u*.13,side*u*.78+(w-.5)*.045,false)+Vector3.zAxis*.005
   return p,p.Unit,rgb(171,245,148):Lerp(white,.18)
  end)
 end end
 end
end
local function gloss(v,f,low,jadeBody)
 local h=Vector3.new(-.43,.63,.65).Unit;local right=Vector3.new(h.Z,0,-h.X).Unit;local up=h:Cross(right).Unit
 Sculpt.grid(v,f,low and 20 or 32,4,function(u,w)
  local a=u*tau;local n=(h+right*(math.cos(a)*w*.30)+up*(math.sin(a)*w*.13)).Unit
  return n*.982,n,jadeBody and rgb(226,255,227)or rgb(255,239,255),nil,.83*(1-w^6)
 end,true)
end
function G.build(add,factory,id)
 local ready,why=G.ensureAssets();assert(ready,why)
 local isJade=id=='Jade';local style=G.styles[id]
 for _,low in {false,true}do
  local function mesh(name,layer,author,transparency)
   local v,f,finish=factory();local radius=0
   author(function(p,n,c,uv,alpha)
    radius=math.max(radius,p.Magnitude)
    uv=uv or Vector2.new(.75+.22*math.sin(p.X*2+p.Z),.5-.44*math.sin(p.Y*2+p.Z))
    return v(p,n,c,uv,alpha)
   end,f)
   local p,resource=finish(name..(low and 'Low'or ''))
   p:SetAttribute('SphereFrame',layer);p:SetAttribute('SolidTier',low and 'Low'or 'Full')
   p:SetAttribute('VisibleTransparency',transparency or 0);p:SetAttribute('Radius',radius)
   p.Transparency=low and 1 or transparency or 0;p.DoubleSided=false
   local colored=not isJade and (name=='ToonBody'or name=='IconOrbitalJewelry'or name=='GemStone')
   local material=assert(script:FindFirstChild(colored and 'CrystalSurface'or 'MaterialSurface'),'Missing authored gem material'):Clone()
   if isJade and name=='DimensionalLeaf'then material.Color=rgb(111,243,129)
   elseif name=='LeafVeins'then material.Color=rgb(205,255,173)
   elseif isJade and name=='IconOrbitalJewelry'then material.Color=rgb(170,255,178)
   elseif name=='GemBezel'then material.Color=isJade and rgb(115,233,147)or rgb(161,105,240)
   elseif name=='GemStone'and isJade then material.Color=rgb(130,255,108)end
   material.Name='PremiumMaterial';material.Parent=p
   add(p,resource)
  end
  mesh('ToonBody','Body',function(v,f)if isJade then smooth(v,f,.965,low and 32 or 48,low and 16 or 24,jade)else crystal(v,f,low)end end)
  mesh('IconOrbitalJewelry','Body',function(v,f)Jewelry.build(v,f,style,low,true)end)
  local center=style.orbit*Vector3.new(math.cos(style.angle)*1.12,math.sin(style.angle)*1.12,0)+Vector3.zAxis*(style.forward or .10)
  mesh('GemBezel','Body',function(v,f)Jewelry.gem(v,f,style,center,'frame')end)
  mesh('GemStone','Body',function(v,f)Jewelry.gem(v,f,style,center,'stone')end)
  if isJade then mesh('DimensionalLeaf','Body',function(v,f)leaf(v,f,low,'blade')end);mesh('LeafVeins','Body',function(v,f)leaf(v,f,low,'veins')end)end
  mesh('PolishedViewReflection','View',function(v,f)gloss(v,f,low,isJade)end,.06)
 end
end
G.presentation=table.freeze({distance=6,viewportScale=1.42,ambient=rgb(205,208,215),light=rgb(80,80,86),direction=Vector3.new(-1,-1,-2)})
G.animate=Solid.animate
function G.mount(parts,independent,id)
 local ok,s=pcall(Sparkle.new,independent,{color=id=='Jade'and rgb(221,255,211)or rgb(255,237,255),size=.18,frequency=1/6,intensity=.9,seed=id=='Jade'and 2201 or 2202})
 if not ok then parts.ToonBody:SetAttribute('OpticalSparkleFallback',tostring(s))end
 return {sparkle=ok and s or nil,viewport=independent.Parent}
end
return G
