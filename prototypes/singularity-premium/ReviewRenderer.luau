-- Unapproved PP-SPHERE-008 variants. Only the separate local review place maps this.
local Asset=game:GetService("AssetService")
local Sculpt=require(script.Parent.Sculpt)
local Motion=require(script.Parent.Motion)
local Renderer={}
Renderer.__index=Renderer
local tau=2*math.pi
local white=Color3.new(1,1,1)
local rgb=Color3.fromRGB
local galaxy="rbxassetid://121617326343886"
local reflection="rbxassetid://124800984439144"
local templates,authoring={},{}
local specs={
 A={title="Clear premium glass",tilt=73,radius=.887,thickness=.038,reflection=.96},
 B={title="Dark cosmic glass",tilt=65,radius=.890,thickness=.075,reflection=.87,dark=true},
 C={title="Crystal / layered light",tilt=61,radius=.895,thickness=.17,reflection=.84,layered=true},
}
Renderer.specs=specs

local function geometry(name,author,uri,transparency,emissive)
 local mesh=assert(Asset:CreateEditableMesh(),"Review mesh budget unavailable")
 local colors,normals={},{}
 local triangles,radius=0,0
 local function vertex(p,n,c,uv,alpha)
  radius=math.max(radius,p.Magnitude)
  local key=tostring(c)..":"..tostring(alpha or 1)
  if not colors[key]then colors[key]=mesh:AddColor(c,alpha or 1)end
  if not normals[n]then normals[n]=mesh:AddNormal(n)end
  return {v=mesh:AddVertex(p),n=normals[n],c=colors[key],uv=mesh:AddUV(uv or Vector2.zero)}
 end
 local function face(a,b,c,reverse)
  if reverse then b,c=c,b end
  local f=mesh:AddTriangle(a.v,b.v,c.v)
  mesh:SetFaceNormals(f,{a.n,b.n,c.n})
  mesh:SetFaceColors(f,{a.c,b.c,c.c})
  mesh:SetFaceUVs(f,{a.uv,b.uv,c.uv})
  triangles+=1
 end
 author(vertex,face)
 local content=Content.fromObject(mesh)
 local ok,result,baked=pcall(Asset.CreateDataModelContentAsync,Asset,content)
 local compact=ok and result==Enum.CreateContentResult.Success
 local part=Asset:CreateMeshPartAsync(compact and baked or content)
 if compact then mesh:Destroy()end
 part.Name=name
 part.Anchored,part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow=true,false,false,false,false
 part.Color,part.Material=white,Enum.Material.SmoothPlastic
 part.Transparency=transparency or 0
 part.DoubleSided=false
 part:SetAttribute("Triangles",triangles)
 part:SetAttribute("AuthoredRadius",radius)
 if uri then
  local appearance=assert(script:FindFirstChild(uri==galaxy and "GalaxySurface"or"ReflectionSurface"),"Texture template missing"):Clone()
  appearance.AlphaMode=Enum.AlphaMode.Transparency
  if emissive then appearance.EmissiveStrength=emissive end
  appearance.Parent=part
 end
 return part,not compact and mesh or nil
end

local function sphere(v,f,center,scale,color)
 Sculpt.grid(v,f,24,12,function(u,w)
  local a,b=u*tau,w*math.pi
  local n=Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
  return center+n*scale,(n/scale).Unit,color:Lerp(white,.42*math.max(0,n.Y))
 end)
end

local function star(v,f,p,r,color)
 local tips={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis,-Vector3.xAxis,-Vector3.yAxis,-Vector3.zAxis}
 local corners={}for i,n in tips do corners[i]=v(p+n*r,n,color)end
 for _,q in {{1,2,3},{3,2,4},{4,2,6},{6,2,1},{3,5,1},{4,5,3},{6,5,4},{1,5,6}}do f(corners[q[1]],corners[q[2]],corners[q[3]])end
end

local function galaxyLens(v,f,radius,thickness,offset,yaw)
 local rotation=CFrame.fromAxisAngle(Vector3.yAxis,yaw or 0)
 -- Closed oblate lens; both sides carry planar UVs. This is an interior volume.
 Sculpt.grid(v,f,64,16,function(u,w)
  local a,b=u*tau,w*math.pi
  local p=Vector3.new(math.cos(a)*math.sin(b)*radius,math.cos(b)*thickness,math.sin(a)*math.sin(b)*radius)
  local n=(p/Vector3.new(radius*radius,thickness*thickness,radius*radius)).Unit
  local uv=Vector2.new(p.X/(radius*2)+.5,p.Z/(radius*2)+.5)
  return rotation*p+Vector3.yAxis*(offset or 0),rotation:VectorToWorldSpace(n),white,uv
 end)
end

local function build(id)
 local spec=specs[id]
 local parts,resources={},{ }
 local function add(name,policy,author,uri,transparency,emissive)
  local p,res=geometry(name,author,uri,transparency,emissive)
  p:SetAttribute("Frame",policy)
  if policy=="Interior"or policy=="InteriorDust"then assert(p:GetAttribute("AuthoredRadius")<.93,"Galaxy escaped vessel")end
  table.insert(parts,p)
  if res then table.insert(resources,res)end
 end
 add("Shell","Body",function(v,f)sphere(v,f,Vector3.zero,Vector3.one*.965,rgb(220,233,255))end,nil,.994)
 if spec.dark then
  add("CosmicRear","View",function(v,f)
   Sculpt.grid(v,f,64,14,function(u,w)
    local a,b=u*tau,w*math.pi/2
    local n=Vector3.new(math.cos(a)*math.sin(b),math.sin(a)*math.sin(b),-math.cos(b))
    return n*.955,-n,rgb(2,3,18),nil,.80+.17*math.sin(b)^5
   end,true)
  end,nil,.06)
 end
 add("GalaxyLens","Interior",function(v,f)galaxyLens(v,f,spec.radius,spec.thickness,0,0)end,galaxy,.02,spec.layered and .10 or nil)
 if spec.layered then
  add("RaisedNebula","Interior",function(v,f)galaxyLens(v,f,.76,.10,.095,.025)end,galaxy,.57,.14)
  add("LowerNebula","InteriorDust",function(v,f)galaxyLens(v,f,.85,.028,-.09,-.04)end,galaxy,.69,.10)
 end
 add("GoldenNucleus","Interior",function(v,f)
  sphere(v,f,Vector3.new(0,spec.thickness+.012,0),Vector3.new(.068,.035,.068),rgb(255,220,129))
 end)
 add("ContainedStarlight","InteriorDust",function(v,f)
  local random=Random.new(8008)
  for i=1,(id=="C"and 16 or 10)do
   local a=i*tau/10+.3
   local radius=.35+.46*(i%4)/4
   local p=Vector3.new(math.cos(a)*radius,random:NextNumber(-.11,.12),math.sin(a)*radius)
   star(v,f,p,i%4==0 and .019 or .012,i%3==0 and rgb(255,214,128)or rgb(192,214,255))
  end
 end)
 add("AuthoredGlassReflections","View",function(v,f)
  Sculpt.grid(v,f,64,18,function(u,w)
   local a,b=u*tau,w*math.pi/2
   local n=Vector3.new(math.cos(a)*math.sin(b),math.sin(a)*math.sin(b),math.cos(b))
   return n*.972,n,white,Vector2.new(n.X*.5+.5,.5-n.Y*.5)
  end,true)
 end,reflection,1-spec.reflection)
 if spec.layered then
  add("CrystalInnerRim","View",function(v,f)
   Sculpt.grid(v,f,80,2,function(u,w)
    local a=u*tau
    local r=.929+.017*w
    return Vector3.new(math.cos(a)*r,math.sin(a)*r,.14),Vector3.zAxis,
     rgb(130,208,255):Lerp(white,.5+.5*math.sin(a*2)),nil,.10+.24*math.max(0,math.cos(a*3))
   end,true)
  end,nil,.15)
 end
 return {parts=parts,resources=resources}
end

function Renderer.new(parent,id)
 while authoring[id]do task.wait()end
 if not templates[id]then
  authoring[id]=true
  local ok,r=pcall(build,id)
  authoring[id]=nil
  assert(ok,r)
  templates[id]=r
 end
 local vp=Instance.new("ViewportFrame")
 vp.BackgroundTransparency,vp.Size=1,UDim2.fromScale(1.16,1.16)
 vp.Position=UDim2.fromScale(-.08,-.08)
 vp.Ambient,vp.LightColor=white,Color3.new(0,0,0)
 vp.Active=false
 vp.Parent=parent
 local camera=Instance.new("Camera")
 camera.CFrame=CFrame.new(0,0,6)
 camera.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(12))*1.16))
 camera.Parent=vp;vp.CurrentCamera=camera
 local layers,parts={},{ }
 for _,template in templates[id].parts do
  local policy=template:GetAttribute("Frame")
  if not layers[policy]then
   local model=Instance.new("Model");model.Name=policy;model.WorldPivot=CFrame.identity;model.Parent=vp;layers[policy]=model
  end
  local p=template:Clone();p.Parent=layers[policy];parts[p.Name]=p
 end
 local natural=CFrame.Angles(math.rad(specs[id].tilt),0,math.rad(-25))
 local motion=Motion.mount(parts,layers,natural)
 return setmetatable({id=id,viewport=vp,parts=parts,layers=layers,motion=motion,quality=3,reduced=false},Renderer)
end

function Renderer:paint(frame,t)
 self.layers.Body:PivotTo(frame)
 Motion.animate(self.motion,frame,t,self.quality,self.reduced)
end
function Renderer:destroy()self.viewport:Destroy()end
function Renderer:counts()
 local r={parts=0,triangles=0,maxInteriorRadius=0}
 for _,p in self.parts do
  r.parts+=1;r.triangles+=p:GetAttribute("Triangles")
  if p:GetAttribute("Frame")=="Interior"or p:GetAttribute("Frame")=="InteriorDust"then r.maxInteriorRadius=math.max(r.maxInteriorRadius,p:GetAttribute("AuthoredRadius"))end
 end
 return r
end
return Renderer
