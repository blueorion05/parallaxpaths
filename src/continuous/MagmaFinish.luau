-- Material-first Magma refinement. Approved Frostbite resources remain independent.
local Jewelry=require(script.Parent.OrbitalJewelry)
local Solid=require(script.Parent.SolidSphere)
local Paths=require(script.Parent.MagmaFlowData)
local M={assetId='rbxassetid://81147070022320'}
local CP=game:GetService('ContentProvider')
local ready,loading,retryAt
function M.ensureAssets()
 if ready then return true end
 if retryAt and os.clock()<retryAt then return false,'Magma material retry pending'end
 if not loading then
  loading=true;task.spawn(function()
   local p=Instance.new('ImageLabel');p.Image=M.assetId;local status
   local ok=pcall(CP.PreloadAsync,CP,{p},function(_,s)status=s end)
   p:Destroy();ready=ok and status==Enum.AssetFetchStatus.Success
   loading=false;retryAt=not ready and os.clock()+5 or nil
  end)
 end
 local deadline=os.clock()+8;while loading and os.clock()<deadline do task.wait()end
 return ready==true,'Magma material image is not ready'
end
local tau,white=math.pi*2,Color3.new(1,1,1)
local rgb=Color3.fromRGB
local function materialStyle(original)
 local s=table.clone(original)
 s.frameColors={rgb(255,195,54),rgb(255,160,15),rgb(210,80,9),rgb(255,222,112)}
 s.gemColors={rgb(155,80,81),rgb(119,57,69),rgb(61,36,54),rgb(94,46,63)}
 -- The open ribbon terminates in the bezel: keep U continuous to avoid a false seam.
 s.ringUV=function(a,b)return Vector2.new(.01+.98*math.clamp((a-(s.angle+.14))/(tau-.28),0,1),.502+.120*(b/tau))end
 return s
end
local function bodyUV(n)
 local a=math.atan2(n.Z,n.X)/tau
 if a<0 then a+=1 end
 return Vector2.new(a,math.acos(math.clamp(n.Y,-1,1))/math.pi*.499)
end
local function sample(path,segment,t)
 local p,q=path[segment],path[segment+1]
 return Vector2.new(p[1]+(q[1]-p[1])*t,p[2]+(q[2]-p[2])*t),(p[3]+(q[3]-p[3])*t)*(1+.07*math.sin(t*math.pi))
end
local function heatMesh(v,f,group,point)
 -- Only the inner molten surface moves in brightness. Rock/edge depth lives in the image.
 for back=0,1 do local pose=CFrame.Angles(0,back*math.pi,0)
  for index,path in Paths do if (index-1)%2~=group then continue end
   for i=1,#path-1 do
    local a,b=sample(path,i,0),sample(path,i,1);local dir=(b-a).Unit
    local side=Vector2.new(-dir.Y,dir.X)
    local steps=math.max(1,math.ceil((b-a).Magnitude/.11))
    for j=0,steps-1 do
     local q,w=sample(path,i,j/steps);local t,z=sample(path,i,(j+1)/steps)
     local function vert(p,across,alpha)
      local position,n=point(p,.968)
      return v(pose*position,pose:VectorToWorldSpace(n),white,Vector2.new(.75,.875+across*.123),alpha)
     end
     local p1,p2,p3,p4=q-side*w*.58,t-side*z*.58,q+side*w*.58,t+side*z*.58
     f(vert(p1,.0,.45),vert(p2,.0,.45),vert(p3,1,.45));f(vert(p3,1,.45),vert(p2,.0,.45),vert(p4,1,.45))
    end
   end
  end
 end
end
function M.build(add,factory,original,body,hex,reflections,point)
 local ready,why=M.ensureAssets();assert(ready,why)
 local s=materialStyle(original)
 local center=s.orbit*Vector3.new(math.cos(s.angle)*1.12,math.sin(s.angle)*1.12,0)+Vector3.zAxis*s.forward
 for _,low in {false,true}do
  local function mesh(name,layer,author,transparency,role)
   local v,f,finish=factory();local radius=0
   author(function(p,n,c,uv,alpha)
    radius=math.max(radius,p.Magnitude)
    if role=='body'then uv=bodyUV(n)
    elseif role=='bezel'then uv=Vector2.new(.15,.880+.105*(.5-.5*n.Y))
    elseif role=='stone'then
     local index=0;for i,col in s.gemColors do if c==col then index=i-1 end end
     uv=Vector2.new((index*256+12+math.clamp(.5+(p.X-center.X)*1.6,0,1)*232)/1024,.634+.236*math.clamp(.5-(p.Y-center.Y)*1.5,0,1))
    end
    return v(p,n,role=='bezel'and white or c,uv,alpha)
   end,f)
   local p,res=finish(name..(low and 'Low'or ''));p:SetAttribute('SphereFrame',layer);p:SetAttribute('SolidTier',low and 'Low'or 'Full')
   p:SetAttribute('VisibleTransparency',transparency or 0);p:SetAttribute('Radius',radius);p.Transparency=low and 1 or transparency or 0;p.DoubleSided=false
   if role then
    local material=assert(script:FindFirstChild('MaterialSurface'),'Missing Magma material'):Clone();material.Name='MagmaMaterial'
    if role=='bezel'then material.Color=rgb(255,173,24)end
    material.Parent=p
   end
   add(p,res)
  end
  mesh('ToonBody','Body',function(v,f)body(v,f,low)end,0,'body')
  mesh('IconOrbitalJewelry','Body',function(v,f)Jewelry.build(v,f,s,low,true)end,0,'ribbon')
  mesh('GemBezel','Body',function(v,f)hex(v,f,s,center,'frame')end,0,'bezel')
  mesh('GemStone','Body',function(v,f)hex(v,f,s,center,'stone')end,0,'stone')
  mesh('HighlightShoulder','View',function(v,f)reflections(v,f,low,false,true)end,.12)
  mesh('PolishedViewReflection','View',function(v,f)reflections(v,f,low,false,false)end,.01)
  if not low then for i=0,1 do mesh('LavaHeat'..i,'Body',function(v,f)heatMesh(v,f,i,point)end,.58,'heat')end end
 end
end
function M.animate(sculpt,frame,now,quality,reduced)
 Solid.animate(sculpt,frame,now,quality,reduced)
 local moving=quality>1 and not reduced
 if sculpt.heatMoving==moving and (not moving or now<(sculpt.nextHeat or 0))then return end
 sculpt.heatMoving=moving;sculpt.nextHeat=now+1/30
 for i=0,1 do
  local p=sculpt.parts['LavaHeat'..i]
  if p then
   local heat=not moving and .84 or .79+.10*math.sin(now*.61+i*1.4)+.06*math.sin(now*.237+i*.8)+.035*math.sin(now*1.13+i*2)
   p.Color=rgb(255,210,40):Lerp(rgb(255,253,100),math.clamp(heat,0,1))
   local material=p:FindFirstChild('MagmaMaterial');if material then material.Color=p.Color end
   p.Transparency=quality<=1 and 1 or .62-.20*heat
  end
 end
end
return M
