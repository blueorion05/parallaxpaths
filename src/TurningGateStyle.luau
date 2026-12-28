-- PP-LV07-VISUAL-001. Cosmetics follow physical private geometry, never input targets.
local Style=require(script.Parent.ParallaxCelestialPopStyle)
local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
local bevel=require(script.Parent.ParallaxCelestialPopBevel)
local Gate={}
local serial=0
local stationary={"StartIsland","ApproachWalkway","DestinationWalkway","DestinationApron","DestinationFloor","ObjectPedestal"}
local moving={"PassageFloor","PassageRoof","PassageWest","PassageEast"}
function Gate.origin(room)return room.CameraFocus.CFrame*CFrame.new(0,-16,-6)end
function Gate.objectFrame(object)return object.PassageFloor.CFrame*CFrame.new(0,14,0)end
function Gate.finish(room)
 local gateway=room:FindFirstChild("ParallaxGateway")
 local roles={AzureTile="path",GoldEdge="gold",DiamondInlay="gold",FloatingStratum="royal",PedestalCapital="gold",IslandGoldOrnament="gold",GatePilaster="gold",GateGoldEdge="gold",GateCornerLamp="gold",GateMasonry="ivory",AzureSidePanel="royal",InteriorBanner="royal"}
 for _,name in stationary do roles[name]="ivory"end
 for _,name in moving do roles[name]="ivory"end
 for _,p in room:GetDescendants()do
  if p:IsA("BasePart")and not(gateway and p:IsDescendantOf(gateway))and roles[p.Name]then Style.finish(p,roles[p.Name])end
 end
 -- GoldenObjectSphere, its lamp and MatchingEntranceEdge feedback remain exact.
 room:SetAttribute("LevelVisualIdentity","Celestial Pop");room:SetAttribute("LevelVisualRevision","PP-LV07-VISUAL-001")
end
function Gate.ready(room)
 if not room:FindFirstChild("CameraFocus")or not room:FindFirstChild("CelestialRuins")then return false end
 for _,name in stationary do if not room:FindFirstChild(name)then return false end end
 local counts={};for _,p in room.CelestialRuins:GetChildren()do counts[p.Name]=(counts[p.Name]or 0)+1 end
 return counts.AzureTile==134 and counts.FloatingStratum==8 and counts.IslandGoldOrnament==4
end
function Gate.objectReady(object)
 for _,name in moving do if not object:FindFirstChild(name)then return false end end
 local decor=object:FindFirstChild("CelestialRuins");if not decor then return false end
 local counts={};for _,p in decor:GetChildren()do counts[p.Name]=(counts[p.Name]or 0)+1 end
 return counts.AzureTile==76 and counts.GateMasonry==36 and counts.GatePilaster==4 and counts.GateCornerLamp==8
end
local function obsolete(p)
 return p.Name:sub(1,7)=="Distant"or p.Name=="Cloudbank"or p.Name=="HangingVine"or p.Name=="VineLeaf"
end
function Gate.groups(root,origin,isObject)
 local groups={};local decor=root.CelestialRuins
 local function add(name,parts,continuous)
  if #parts==0 then return end
  local g={name=name,parts=parts,continuous=continuous,boxes={}}
  -- Freeze source poses before any asynchronous mesh authoring can yield.
  for _,p in parts do table.insert(g.boxes,{cf=origin:ToObjectSpace(p.CFrame),size=p.Size,color=p.Color})end
  table.insert(groups,g)
 end
 for _,name in if isObject then moving else stationary do add(name,{root[name]})end
 if isObject then
  for _,height in {-10,18}do
   local tiles={};for _,p in decor:GetChildren()do if p.Name=="AzureTile"and math.abs(origin:PointToObjectSpace(p.Position).Y-height-.06)<.02 then table.insert(tiles,p)end end
   add("Lane"..height,tiles,true)
  end
  for _,x in {-13,13}do for _,z in {-18.2,18.2}do
   local parts={};for _,p in decor:GetChildren()do local at=origin:PointToObjectSpace(p.Position)
    if p.Name=="GateMasonry"and math.abs(at.X-x)<.02 and math.abs(at.Z-z)<.02 then table.insert(parts,p)end
   end;add("Shoulder"..x.."_"..z,parts,true)
  end end
  for _,p in decor:GetChildren()do if p.Name=="GatePilaster"then local at=origin:PointToObjectSpace(p.Position);add("GoldPillar"..math.round(at.X).."_"..math.round(at.Z),{p})end end
 else
  -- Individual landings stay separate for camera obstruction ownership.
  for i,spec in {{0,-58,28,20},{0,-32,12,28}}do
   local parts={};for _,p in decor:GetChildren()do if p.Name=="AzureTile"then local at=origin:PointToObjectSpace(p.Position)
    if math.abs(at.X-spec[1])<spec[3]/2 and math.abs(at.Z-spec[2])<spec[4]/2 then
     table.insert(parts,p)
    end
   end end;add("Landing"..i,parts,true)
  end
  local destination={};for _,p in decor:GetChildren()do if p.Name=="AzureTile"and origin:PointToObjectSpace(p.Position).Z>0 then table.insert(destination,p)end end
  add("DestinationLanding",destination)
  -- One stepped, closed mosaic removes the original intersecting apron tile runs.
  local g=groups[#groups];g.boxes={}
  for _,s in {{11.92,18.04,36.04},{27.92,36.04,47.96},{15.92,47.96,81.96}}do
   table.insert(g.boxes,{cf=CFrame.new(0,8.06,(s[2]+s[3])/2),size=Vector3.new(s[1],.07,s[3]-s[2]),color=destination[1].Color})
  end
  for _,z in {-58,66}do local parts={};for _,p in decor:GetChildren()do if p.Name=="FloatingStratum"and math.abs(origin:PointToObjectSpace(p.Position).Z-z)<.02 then table.insert(parts,p)end end;add("Underside"..z,parts)end
 end
 return groups
end
function Gate.architecture(root,origin,isObject,current)
 current=current or function()return true end
 local model=Instance.new("Model");model.Name="CelestialCraft";local hidden={}
 local groups=Gate.groups(root,origin,isObject)
 for _,g in groups do
  if not current()then break end
  local ok,issue=pcall(function()
   local boxes=g.boxes;local radius=if g.continuous then .012 else .18
   if g.continuous then
    local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
    for _,box in boxes do for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do local p=box.cf*(box.size*Vector3.new(x,y,z)/2);lo=lo:Min(p);hi=hi:Max(p)end end end end
    boxes={{cf=CFrame.new((lo+hi)/2),size=hi-lo,color=boxes[1].color}}
   end
   local placement=origin
   local key=(if isObject then "Level7GateV2"else "Level7RoomV2")..g.name
   if #boxes==1 then
    local box=boxes[1]
    -- Identical pillars, opposite walls and shoulders share one mesh content.
    -- Sub-millistud normalization removes CFrame floating-point noise only.
    local size=Vector3.new(math.round(box.size.X*10000),math.round(box.size.Y*10000),math.round(box.size.Z*10000))/10000
    key="Level7BoxV2_"..tostring(size).."_"..box.color:ToHex().."_"..radius
    placement=origin*box.cf;boxes={{cf=CFrame.identity,size=size,color=box.color}}
   end
   local mesh=Mesh.cached(key,function(v,f)
    for _,box in boxes do bevel(v,f,box.cf,box.size,radius,box.color)end
   end)
   if not current()then mesh:Destroy();return end
   mesh.Name=g.name
   if g.name:sub(1,10)=="GoldPillar"then mesh.Material=Enum.Material.Metal;mesh.Reflectance=.025 end
   Mesh.place(mesh,model,placement)
   for _,p in g.parts do hidden[p]=true end
  end)
  if not ok then model:SetAttribute(g.name.."Fallback",tostring(issue))end
 end
 local Foliage=require(script.Parent.ParallaxCelestialPopFoliage)
 if isObject then
  -- Roots embedded in retained top gold caps; both sprays rotate with the gate.
  for i,at in {Vector3.new(-17,17,-18),Vector3.new(17,17,18)}do Foliage.hanging(model,origin*CFrame.new(at),4.5,i*9,i==1)end
 else
  for i,at in {Vector3.new(-18,8.5,84),Vector3.new(18,8.5,84)}do Foliage.hanging(model,origin*CFrame.new(at),4.5,i*7,i==2)end
 end
 local follows={}
 if isObject then for _,p in model:GetDescendants()do if p:IsA("BasePart")then follows[p]=origin:ToObjectSpace(p.CFrame)end end end
 local release,old
 local function clear()if release then release();release=nil end;if old then old();old=nil end;model:Destroy()end
 local function follow()
  local frame=Gate.objectFrame(root)
  for p,cf in follows do p.CFrame=frame*cf end
 end
 if current()then
  if isObject then follow()end
  model.Parent=root
  release=Style.hideSources(root,function(p)return hidden[p]==true end)
  if isObject then old=Style.hideSources(root,function(p)return p:IsDescendantOf(root.CelestialRuins)and obsolete(p)end)end
 else clear()end
 return {model=model,clear=clear,follow=follow}
end
function Gate.craft(room,isCurrent)
 assert(Gate.ready(room),"Level7 stationary architecture has not replicated")
 local closed=false
 local function current()return not closed and room.Parent~=nil and(not isCurrent or isCurrent())end
 local craft=Gate.architecture(room,Gate.origin(room),false,current)
 local watch,private,links,revision,building,queued=nil,nil,{},0,false,false
 local function detach()
  revision+=1
  for _,link in links do link:Disconnect()end;table.clear(links)
  if private then private.clear();private=nil end
  watch=nil
 end
 local request
 request=function()
  if queued or building or not watch or not current()then return end
  queued=true
  task.defer(function()
   queued=false;if building or not watch or not current()then return end
   local object=watch;local rev=revision
   local function valid()return current()and watch==object and revision==rev and object.Parent~=nil end
   if not Gate.objectReady(object)then return end
   building=true
   local ok,result=pcall(Gate.architecture,object,Gate.objectFrame(object),true,valid)
   building=false
   if ok then if valid()then private=result else result.clear()end
   elseif valid()then object:SetAttribute("CelestialPresentationError",tostring(result))end
   if current()and revision~=rev then request()end
  end)
 end
 serial+=1;local step="ParallaxTurningGateCraft"..serial
 game:GetService("RunService"):BindToRenderStep(step,Enum.RenderPriority.Camera.Value-1,function()
  if not current()then return end
  local folder=workspace:FindFirstChild("ParallaxObjectInstances")
  local Isolation=require(script.Parent.ParallaxObjectIsolation)
  local owner=Isolation.viewOwner or game.Players.LocalPlayer.UserId
  local object
  if folder then for _,candidate in folder:GetChildren()do if candidate:GetAttribute("ObjectOwnerId")==owner and candidate:GetAttribute("ObjectId")=="TurningGate"then object=candidate;break end end end
  if object~=watch then
   detach();watch=object
   if object then
    local function changed(p)
     if p:IsA("BasePart")and not p:FindFirstAncestor("CelestialCraft")then
      revision+=1;if private then private.clear();private=nil end;request()
     end
    end
    table.insert(links,object.DescendantAdded:Connect(changed));table.insert(links,object.DescendantRemoving:Connect(changed));request()
   end
  end
  if private and watch and watch:FindFirstChild("PassageFloor")then private.follow()end
 end)
 return {model=craft.model,clear=function()if closed then return end;closed=true;game:GetService("RunService"):UnbindFromRenderStep(step);detach();craft.clear()end}
end
function Gate.scenery(room,isCurrent)
 local S=require(script.Parent.ParallaxCelestialPopScenery)
 local model=Instance.new("Model");model.Name="CelestialScenery";local origin=Gate.origin(room)
 for i,at in {Vector3.new(-210,-32,-155),Vector3.new(210,55,125),Vector3.new(-40,-40,260)}do
  S.cloud(model,origin*CFrame.new(at)*CFrame.Angles(0,i*.9,0),1)
  if i<3 then S.islet(model,origin*CFrame.new(at+Vector3.new(0,60,0)),.7,i==2)end
 end
 if not isCurrent or isCurrent()then model.Parent=room else model:Destroy()end
 return model
end
return table.freeze(Gate)
