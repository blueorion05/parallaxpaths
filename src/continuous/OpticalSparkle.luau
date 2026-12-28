-- Optical bling only: one shared flat mesh, no shell attachment or emitters.
local Asset=game:GetService('AssetService')
local Sparkle={}
local template,resource,building
local function getTemplate()
 while building do task.wait()end
 if template then return template end
 building=true
 local mesh
 local ok,result=pcall(function()
  mesh=assert(Asset:CreateEditableMesh(),'Sparkle mesh budget unavailable')
  local normal=mesh:AddNormal(Vector3.zAxis)
  local center=mesh:AddVertex(Vector3.zero)
  local points={}
  for i=0,7 do local a=i*math.pi/4;local r=i%2==0 and 1 or .19;points[i+1]=mesh:AddVertex(Vector3.new(math.cos(a)*r,math.sin(a)*r,0))end
  for i,p in points do local face=mesh:AddTriangle(center,p,points[i%8+1]);mesh:SetFaceNormals(face,{normal,normal,normal})end
  local raw=Content.fromObject(mesh)
  local compact,status,content=pcall(Asset.CreateDataModelContentAsync,Asset,raw)
  local baked=compact and status==Enum.CreateContentResult.Success
  local p=Asset:CreateMeshPartAsync(baked and content or raw)
  if baked then mesh:Destroy();mesh=nil else resource=mesh end
  p.Name='OpticalSparkle';p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
  p.Material=Enum.Material.SmoothPlastic;p.DoubleSided=true;p.Transparency=1
  p:SetAttribute('Triangles',8);p:SetAttribute('OpticalEffect',true)
  return p
 end)
 building=false
 if not ok then if mesh then mesh:Destroy()end;error(result)end
 template=result;return template
end
function Sparkle.new(parent,config)
 config=config or {}
 local p=getTemplate():Clone();p.Parent=parent
 local s={part=p,color=config.color or Color3.new(1,1,1),radius=config.size or .18,
  frequency=math.clamp(config.frequency or 1/6,.02,1),intensity=math.clamp(config.intensity or .9,0,1),
  placements=config.placements or {Vector2.new(.43,.24),Vector2.new(.32,.47),Vector2.new(.52,.15)},
  duration=config.duration or .85,rng=Random.new(config.seed or 1401),appearances=0}
 assert(#s.placements>0,'Sparkle requires a placement')
 return s
end
local function delay(s,low)return (1/s.frequency)*s.rng:NextNumber(.65,1.45)*(low and 2.4 or 1)end
function Sparkle.step(s,now,quality,reduced,cameraRotation)
 local low=quality<=1
 if reduced then
  s.part.Transparency=1;s.start=nil;s.next=nil;s.mode='reduced';return
 end
 if s.mode~=(low and 'low'or'full')then
  s.mode=low and 'low'or'full';s.start=nil;s.next=now+delay(s,low)
 end
 if not s.start and now>=(s.next or math.huge)then
  s.start=now;s.appearances+=1
  local index=s.rng:NextInteger(1,#s.placements)
  if #s.placements>1 and index==s.lastPlacement then index=index%#s.placements+1 end
  s.lastPlacement=index;s.position=s.placements[index]
 end
 if not s.start then s.part.Transparency=1;return end
 local t=(now-s.start)/s.duration
 if t>=1 then s.start=nil;s.next=now+delay(s,low);s.part.Transparency=1;return end
 -- Smooth zero-slope attack/release. Long quiet gaps dominate the timeline.
 local envelope=math.sin(math.pi*math.clamp(t,0,1))^2
 local radius=s.radius*(.50+.50*envelope)*(low and .84 or 1)
 local pos=s.position
 local z=math.sqrt(math.max(.05,.982^2-pos:Dot(pos)))+.025
 s.part.CFrame=cameraRotation*CFrame.new(pos.X,pos.Y,z)
 s.part.Size=Vector3.new(radius*2,radius*2,.001)
 s.part.Color=s.color:Lerp(Color3.new(1,1,1),envelope*.55)
 s.part.Transparency=1-envelope*s.intensity*(low and .65 or 1)
end
function Sparkle.destroy(s)s.part:Destroy()end
return Sparkle
