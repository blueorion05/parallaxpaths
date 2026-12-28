-- PP-SPHERE-013 local review only. No gameplay/entitlement dependency.
local Asset=game:GetService('AssetService')
local Sculpt=require(script.Parent.Sculpt)
local Sparkle=require(script.Parent.Sparkle)
local F={};F.__index=F
local rgb,white,tau=Color3.fromRGB,Color3.new(1,1,1),math.pi*2
local cache,building={},{}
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
local function build(id,low,entry)
 local amber=id=='Amber'
 local function mesh(name,layer,author,transparency)
  local m=assert(Asset:CreateEditableMesh(),'Mesh budget unavailable');table.insert(entry.resources,m);local count,radius=0,0;local colors,normals={},{}
  local function v(p,n,c,uv,alpha)
   radius=math.max(radius,p.Magnitude);local key=tostring(c)..':'..tostring(alpha or 1)
   colors[key]=colors[key]or m:AddColor(c,alpha or 1);normals[n]=normals[n]or m:AddNormal(n)
   return {v=m:AddVertex(p),n=normals[n],c=colors[key]}
  end
  local function f(a,b,c,reverse)
   if reverse then b,c=c,b end;local t=m:AddTriangle(a.v,b.v,c.v);m:SetFaceNormals(t,{a.n,b.n,c.n});m:SetFaceColors(t,{a.c,b.c,c.c});count+=1
  end
  author(v,f)
  local raw=Content.fromObject(m);local ok,status,content=pcall(Asset.CreateDataModelContentAsync,Asset,raw)
  local compact=ok and status==Enum.CreateContentResult.Success
  local part=Asset:CreateMeshPartAsync(compact and content or raw)
  if compact then table.remove(entry.resources,table.find(entry.resources,m));m:Destroy()end
  part.Name=name;part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
  part.Material=Enum.Material.SmoothPlastic;part.Color=white;part.Transparency=transparency or 0
  part:SetAttribute('Layer',layer);part:SetAttribute('Triangles',count);part:SetAttribute('Radius',radius);table.insert(entry.parts,part)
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
 return entry
end
function F.new(parent,id,quality)
 assert(id=='StarterBlue'or id=='Amber','Prototype scope')
 local low=quality==1;local key=id..(low and 'Low'or 'Full')
 while building[key]do task.wait()end
 if not cache[key]then
  building[key]=true;local entry={parts={},resources={}};local ok,r=pcall(build,id,low,entry);building[key]=nil
  if not ok then for _,p in entry.parts do p:Destroy()end;for _,m in entry.resources do m:Destroy()end;error(r)end
  cache[key]=r
 end
 local viewport=Instance.new('ViewportFrame');viewport.BackgroundTransparency=1;viewport.Size=UDim2.fromScale(1.42,1.42);viewport.Position=UDim2.fromScale(-.21,-.21);viewport.Active=false
 viewport.Ambient=white;viewport.LightColor=Color3.new(0,0,0);viewport.Parent=parent
 local cam=Instance.new('Camera');cam.CFrame=CFrame.new(0,0,6);cam.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(12))*1.42));cam.Parent=viewport;viewport.CurrentCamera=cam
 local body=Instance.new('Model');body.WorldPivot=CFrame.identity;body.Parent=viewport
 local view=Instance.new('Model');view.WorldPivot=CFrame.identity;view.Parent=viewport
 local parts={};for _,p in cache[key].parts do local q=p:Clone();q.Parent=p:GetAttribute('Layer')=='Body'and body or view;parts[q.Name]=q end
 local sparkle=Sparkle.new(view,{color=id=='Amber'and rgb(255,242,191)or rgb(229,245,255),size=id=='Amber'and .20 or .17,frequency=1/6,intensity=.92,seed=id=='Amber'and 1413 or 1401})
 return setmetatable({viewport=viewport,body=body,view=view,parts=parts,id=id,low=low,sparkle=sparkle},F)
end
function F:paint(frame,now,reduced)
 self.body:PivotTo(frame)
 Sparkle.step(self.sparkle,now,self.low and 1 or 3,reduced,self.viewport.CurrentCamera.CFrame.Rotation)
 local core=self.parts.HoneyDepth
 if core then
  -- Color-only subsurface light drift; no independent orientation or extra FX.
  local a=not reduced and (.018+.018*math.sin(now*.31))or .018
  core.Color=white:Lerp(rgb(255,196,90),a)
 end
end
function F:destroy()self.viewport:Destroy()end
-- Optional integration boundary: async authoring, stale-request cancellation and
-- previous-renderer retention. A failed candidate never destroys its predecessor.
function F.request(host,id,quality,previous,isCurrent,complete)
 task.spawn(function()
  local staging=Instance.new('Frame');staging.Visible=false;staging.Size=UDim2.fromScale(1,1);staging.Parent=host
  local ok,candidate=pcall(F.new,staging,id,quality)
  if ok and host.Parent and isCurrent()then
   candidate.viewport.Parent=host;if previous then previous:destroy()end
   complete(candidate)
  elseif ok then candidate:destroy()
  elseif isCurrent()then complete(nil,tostring(candidate))end
  staging:Destroy()
 end)
end
function F:counts()
 local t={parts=0,triangles=0,radius=0,effectParts=1,effectTriangles=8,effectVisible=self.sparkle.part.Transparency<1}
 for _,p in self.parts do t.parts+=1;t.triangles+=p:GetAttribute('Triangles');t.radius=math.max(t.radius,p:GetAttribute('Radius'))end
 return t
end
return F
