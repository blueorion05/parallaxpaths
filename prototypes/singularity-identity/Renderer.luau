-- PP-SPHERE-009: unapproved, local-review-only Singularity identity restoration.
local Asset=game:GetService("AssetService")
local Sculpt=require(script.Parent.Sculpt)
local Motion=require(script.Parent.Motion)
local Renderer={};Renderer.__index=Renderer
local tau=math.pi*2
local white=Color3.new(1,1,1)
local rgb=Color3.fromRGB
local natural=CFrame.Angles(0,0,math.rad(34))*CFrame.Angles(math.rad(44),0,0)
local ringTilt=CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)
local nodeCenter=ringTilt*Vector3.new(math.cos(5.34)*1.115,math.sin(5.34)*1.115,0)+Vector3.new(0,.025,.24)
local templates,authoring
Renderer.assets={accretion="rbxassetid://126458981980844",reflections="rbxassetid://84604195115366",official="rbxassetid://92893595575665"}
Renderer.natural,Renderer.nodeCenter=natural,nodeCenter

local function geometry(name,policy,author,texture,transparency)
 local mesh=assert(Asset:CreateEditableMesh(),"Editable mesh budget unavailable")
 local normals,colors={},{}
 local triangles,radius,vertices=0,0,0
 local function vertex(p,n,c,uv,alpha)
  vertices+=1;radius=math.max(radius,p.Magnitude)
  local key=tostring(c)..":"..tostring(alpha or 1)
  if not colors[key]then colors[key]=mesh:AddColor(c,alpha or 1)end
  if not normals[n]then normals[n]=mesh:AddNormal(n)end
  return {v=mesh:AddVertex(p),n=normals[n],c=colors[key],uv=mesh:AddUV(uv or Vector2.zero)}
 end
 local function face(a,b,c,reverse)
  if reverse then b,c=c,b end
  local t=mesh:AddTriangle(a.v,b.v,c.v)
  mesh:SetFaceNormals(t,{a.n,b.n,c.n});mesh:SetFaceColors(t,{a.c,b.c,c.c});mesh:SetFaceUVs(t,{a.uv,b.uv,c.uv})
  triangles+=1
 end
 author(vertex,face)
 if policy=="Interior"or policy=="Energy"or policy=="Stars"then assert(radius<.945,"Interior escaped glass")end
 local raw=Content.fromObject(mesh)
 local ok,status,baked=pcall(Asset.CreateDataModelContentAsync,Asset,raw)
 local compact=ok and status==Enum.CreateContentResult.Success
 local part=Asset:CreateMeshPartAsync(compact and baked or raw)
 if compact then mesh:Destroy()end
 part.Name,part.Color,part.Material=name,white,Enum.Material.SmoothPlastic
 part.Anchored,part.CanCollide,part.CanQuery,part.CanTouch,part.CastShadow=true,false,false,false,false
 part.DoubleSided=false;part.Transparency=transparency or 0
 part:SetAttribute("Frame",policy);part:SetAttribute("Triangles",triangles);part:SetAttribute("Vertices",vertices);part:SetAttribute("AuthoredRadius",radius)
 if texture then
  local appearance=assert(script:FindFirstChild(texture),"Missing authored SurfaceAppearance"):Clone()
  appearance.AlphaMode=Enum.AlphaMode.Transparency;appearance.Parent=part
 end
 return part,not compact and mesh or nil
end

local function ellipsoid(v,f,center,scale,color,around,across)
 Sculpt.grid(v,f,around or 32,across or 16,function(u,w)
  local a,b=u*tau,w*math.pi
  local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
  return center+n*scale,(n/scale).Unit,color
 end)
end

local function fourPoint(v,f,center,size,depth)
 local points={}
 for i=0,7 do
  local a=i*tau/8
  local r=i%2==0 and size or size*.26
  points[i+1]=Vector3.new(math.cos(a)*r,math.sin(a)*r,0)
 end
 local function corner(p,c)
  return v(natural:PointToObjectSpace(center+p),natural:VectorToObjectSpace(Vector3.zAxis),c)
 end
 local front=corner(Vector3.zAxis*depth,white)
 local back=corner(-Vector3.zAxis*depth,rgb(192,117,255))
 for i,a in points do
  local b=points[i%8+1]
  local tint=i%2==0 and rgb(247,205,255)or rgb(207,161,255)
  f(front,corner(a,tint),corner(b,tint));f(back,corner(b,tint),corner(a,tint))
 end
end

local function orbit(v,f)
 local ribbon={{.078,-.025},{.078,.025},{.055,.073},{0,.076},{-.055,.073},{-.078,.025},{-.078,-.025},{-.055,-.073},{.055,-.073},{.078,-.025}}
 local hues={rgb(112,83,203),rgb(184,161,255),rgb(214,193,255),rgb(247,238,255),rgb(206,180,255),rgb(137,91,231),rgb(83,45,159),rgb(103,69,185),rgb(147,115,225),rgb(112,83,203)}
 Sculpt.grid(v,f,96,#ribbon-1,function(u,w)
  local a=u*tau
  local index=math.round(w*(#ribbon-1))+1
  local p2=ribbon[index]
  local previous=ribbon[index==1 and #ribbon-1 or index-1]
  local following=ribbon[index==#ribbon and 2 or index+1]
  local radial=Vector3.new(math.cos(a),math.sin(a),0)
  local p=ringTilt*(radial*(1.115+p2[1])+Vector3.zAxis*p2[2])
  local n=ringTilt:VectorToWorldSpace((radial*(following[2]-previous[2])-Vector3.zAxis*(following[1]-previous[1])).Unit)
  return p,n,hues[index]
 end)
 -- A short solid mounting collar keeps the forward bezel physically attached.
 ellipsoid(v,f,nodeCenter-Vector3.new(0,.0125,.12),Vector3.new(.12,.12,.15),rgb(126,74,221),24,8)
 -- Lathed circular node: dark pupil is a second part in this same orbit frame.
 local profile={{.159,0},{.169,.055},{.193,.087},{.232,.084},{.263,.030},{.253,-.029},{.214,-.058},{.159,-.032},{.159,0}}
 local palette={rgb(153,53,248),rgb(249,189,255),white,rgb(195,169,255),rgb(121,91,219),rgb(73,44,146),rgb(157,116,232),rgb(103,34,191),rgb(153,53,248)}
 local rows={}
 for j,p in profile do
  local row={};rows[j]=row
  for i=0,64 do
   local a=i*tau/64;local n=Vector3.new(math.cos(a),math.sin(a),.35).Unit
   row[i]=v(nodeCenter+Vector3.new(math.cos(a)*p[1],math.sin(a)*p[1],p[2]),n,palette[j])
   if j>1 and i>0 then f(rows[j-1][i-1],row[i-1],rows[j-1][i]);f(rows[j-1][i],row[i-1],row[i])end
  end
 end
end

local function build()
 local result={parts={},resources={}}
 local function add(name,policy,author,texture,transparency)
  local p,res=geometry(name,policy,author,texture,transparency)
  table.insert(result.parts,p);if res then table.insert(result.resources,res)end
 end
 add("TranslucentGlassShell","Body",function(v,f)ellipsoid(v,f,Vector3.zero,Vector3.one*.965,rgb(43,12,104),40,24)end,nil,.965)
 add("MidnightRearGlass","View",function(v,f)
  Sculpt.grid(v,f,64,14,function(u,w)
   local a,b=u*tau,w*math.pi/2
   local n=Vector3.new(math.cos(a)*math.sin(b),math.sin(a)*math.sin(b),-math.cos(b))
   return n*.955,-n,rgb(12,2,34),nil,.83+.13*math.sin(b)^6
  end,true)
 end,nil,.035)
 add("EventHorizon","Interior",function(v,f)ellipsoid(v,f,Vector3.zero,Vector3.new(.301,.067,.301),rgb(1,0,5),40,16)end)
 add("AccretionVolume","Energy",function(v,f)
  Sculpt.grid(v,f,72,16,function(u,w)
   local a,b=u*tau,w*math.pi
   local p=Vector3.new(math.cos(a)*math.sin(b)*.81,math.cos(b)*.058,math.sin(a)*math.sin(b)*.81)
   local n=(p/Vector3.new(.81*.81,.058*.058,.81*.81)).Unit
   return p,n,white,Vector2.new(.5+p.X/.81*.44,.5+p.Z/.81*.44)
  end)
 end,"AccretionSurface",.02)
 add("SuspendedFourPointStars","Stars",function(v,f)
  fourPoint(v,f,Vector3.new(.015,.65,.47),.120,.013)
  fourPoint(v,f,Vector3.new(-.64,.15,.47),.115,.014)
  fourPoint(v,f,Vector3.new(.65,.04,.43),.107,.012)
  fourPoint(v,f,Vector3.new(-.26,-.65,.31),.125,.014)
  for i,p in {Vector3.new(.42,.48,-.22),Vector3.new(-.43,-.40,-.34),Vector3.new(-.44,.49,.24),Vector3.new(.39,-.49,.44)}do fourPoint(v,f,p,.020+i*.002,.005)end
 end)
 add("CurvedGlassReflections","View",function(v,f)
  Sculpt.grid(v,f,72,18,function(u,w)
   local a,b=u*tau,w*math.pi/2
   local n=Vector3.new(math.cos(a)*math.sin(b),math.sin(a)*math.sin(b),math.cos(b))
   return n*.973,n,white,Vector2.new(.5+n.X*.44,.5-n.Y*.44)
  end,true)
 end,"ReflectionSurface",.20)
 add("GlassEdgeThickness","View",function(v,f)
  Sculpt.grid(v,f,96,8,function(u,w)
   local a,b=u*tau,w*tau
   local radial=Vector3.new(math.cos(a),math.sin(a),0)
   local n=radial*math.cos(b)+Vector3.zAxis*math.sin(b)
   local hue=rgb(59,30,134):Lerp(rgb(154,111,239),.5+.5*math.sin(a-.5))
   return radial*.957+n*.014,n,hue
  end)
 end,nil,.35)
 add("LavenderOrbitAndBezel","Orbit",orbit)
 add("AttachedBlackHoleOrnament","Orbit",function(v,f)
  ellipsoid(v,f,nodeCenter+Vector3.zAxis*.043,Vector3.new(.162,.162,.034),rgb(8,1,24),32,16)
 end)
 return result
end

function Renderer.new(parent)
 while authoring do task.wait()end
 if not templates then authoring=true;local ok,r=pcall(build);authoring=false;assert(ok,r);templates=r end
 local viewport=Instance.new("ViewportFrame")
 viewport.Name="SingularityIdentity3D";viewport.BackgroundTransparency=1
 viewport.Size=UDim2.fromScale(1.42,1.42);viewport.Position=UDim2.fromScale(-.21,-.21)
 viewport.Ambient,viewport.LightColor=white,Color3.new(0,0,0);viewport.Active=false;viewport.Parent=parent
 local camera=Instance.new("Camera");camera.CFrame=CFrame.new(0,0,6);camera.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(12))*1.42));camera.Parent=viewport;viewport.CurrentCamera=camera
 local layers,parts={},{}
 for _,name in {"Body","View","Interior","Orbit"}do local m=Instance.new("Model");m.Name=name;m.WorldPivot=CFrame.identity;m.Parent=viewport;layers[name]=m end
 for _,name in {"Energy","Stars"}do local m=Instance.new("Model");m.Name=name;m.WorldPivot=CFrame.identity;m.Parent=layers.Interior;layers[name]=m end
 for _,template in templates.parts do local p=template:Clone();p.Parent=layers[p:GetAttribute("Frame")];parts[p.Name]=p end
 local state=Motion.mount(parts,{Interior=layers.Interior},natural)
 return setmetatable({viewport=viewport,layers=layers,parts=parts,motion=state,quality=3,reduced=false,swirlPhase=0,orbitPhase=0,starPhase=0},Renderer)
end

function Renderer:paint(frame,now)
 local dt=self.time and math.max(0,now-self.time)or 0;self.time=now
 self.layers.Body:PivotTo(frame)
 Motion.animate(self.motion,frame,now,self.quality,self.reduced)
 local moving=not self.reduced and self.quality>1
 if moving then
  local step=math.min(dt,.25)
  self.swirlPhase=(self.swirlPhase+step*.27)%tau
  self.orbitPhase=(self.orbitPhase+step*.23)%tau
  self.starPhase=(self.starPhase+step*.37)%tau
 end
 self.layers.Energy:PivotTo(self.motion.frame*CFrame.fromAxisAngle(Vector3.yAxis,self.swirlPhase))
 local base=self.motion.frame*CFrame.fromAxisAngle(Vector3.yAxis,-self.motion.phase)
 self.layers.Stars:PivotTo(base*CFrame.new(0,math.sin(self.starPhase)*.006,0))
 local orbitOffset=CFrame.fromAxisAngle(Vector3.yAxis,math.sin(self.orbitPhase)*.035)*CFrame.fromAxisAngle(Vector3.xAxis,math.sin(self.orbitPhase*.73)*.015)
 self.orbitOffset=orbitOffset
 self.layers.Orbit:PivotTo(frame*orbitOffset)
end
function Renderer:destroy()self.viewport:Destroy()end
function Renderer:counts()
 local r={parts=0,triangles=0,vertices=0,maxInteriorRadius=0,maxOverallRadius=0}
 for _,p in self.parts do
  r.parts+=1;r.triangles+=p:GetAttribute("Triangles");r.vertices+=p:GetAttribute("Vertices")
  r.maxOverallRadius=math.max(r.maxOverallRadius,p:GetAttribute("AuthoredRadius"))
  local policy=p:GetAttribute("Frame")
  if policy=="Interior"or policy=="Energy"or policy=="Stars"then r.maxInteriorRadius=math.max(r.maxInteriorRadius,p:GetAttribute("AuthoredRadius"))end
 end
 return r
end
return Renderer
