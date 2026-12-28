-- PP-LV06-VISUAL-001. Installed landing faces and shortcut enclosure are authority.
local Style=require(script.Parent.ParallaxCelestialPopStyle)
local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
local bevel=require(script.Parent.ParallaxCelestialPopBevel)
local Descent={}
local structural={"StartIsland","StartRearParapet","LandingMonolith","TransferPlatform","DestinationFloor","DestinationRoof","DestinationBack","DestinationWest","DestinationEast","EntranceScreen","EntranceEastJamb","EntranceOverhang","RecessBarrier"}
local expected={AzureTile=549,FloatingStratum=12,SideMasonry=108,FacadeMasonry=66,EntranceArchPier=8,EntranceArchStone=7,MonumentCapital=4,MonolithCapital=1}
function Descent.origin(room)return room.CameraFocus.CFrame*CFrame.new(0,-24,-10)end
function Descent.finish(room)
 local gateway=room:FindFirstChild("ParallaxGateway")
 local structuralNames={};for _,name in structural do structuralNames[name]=true end
 local roles={AzureTile="path",GoldenBorder="gold",DiamondInlay="gold",MonolithPilaster="ivory",MonolithCapital="gold",CapitalGold="gold",MonumentColumn="ivory",MonumentCapital="gold",GoldCornice="gold",AzureRoofPanel="royal",RoofGoldRib="gold",RoofGoldRidge="gold",SideMasonry="ivory",FacadeMasonry="ivory",SideAzureBanner="royal",SideGoldCornice="gold",AzureBanner="royal",EntranceArchPier="ivory",EntranceArchStone="ivory",EntranceArchGold="gold"}
 local origin=Descent.origin(room)
 for _,p in room:GetDescendants()do if p:IsA("BasePart")and not(gateway and p:IsDescendantOf(gateway))then
  local role=roles[p.Name]
  if structuralNames[p.Name]then role="ivory"
  elseif p.Name=="FloatingStratum"then role=if math.round(origin:PointToObjectSpace(p.Position).Y)%2==0 then "royal"else "ivory"
  elseif p.Name=="AzureBanner"and origin:PointToObjectSpace(p.Position).X>30 then role="pink"end
  if role then Style.finish(p,role)end
 end end
 room:SetAttribute("LevelVisualIdentity","Celestial Pop");room:SetAttribute("LevelVisualRevision","PP-LV06-VISUAL-001")
end
function Descent.ready(room)
 if not room:FindFirstChild("CameraFocus")or not room:FindFirstChild("CelestialRuins")then return false end
 for _,name in structural do if not room:FindFirstChild(name)then return false end end
 local counts={};for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")then counts[p.Name]=(counts[p.Name]or 0)+1 end end
 for name,count in expected do if counts[name]~=count then return false end end
 return true
end
function Descent.groups(room)
 local origin=Descent.origin(room);local decor=room.CelestialRuins;local groups={}
 local function add(name,parts,basis,continuous)
  if #parts>0 then table.insert(groups,{name=name,parts=parts,basis=basis or origin,continuous=continuous})end
 end
 -- Every physical boundary remains separately owned by the obstruction camera.
 for _,name in {"StartIsland","StartRearParapet","LandingMonolith","TransferPlatform","DestinationFloor","DestinationRoof"}do add(name,{room[name]})end
 local wall=CFrame.fromMatrix(Vector3.new(-12,34,-18),Vector3.zAxis,-Vector3.xAxis,-Vector3.yAxis)
 local lanes={{"StartLanding",CFrame.new(-46,52,-24),24,24},{"WallLanding",wall,40,80},{"TransferLanding",CFrame.new(0,-8,-4),60,44},{"EntryLanding",CFrame.new(20,-8,36),16,16},{"InnerLanding",CFrame.new(20,-8,54),16,16},{"PortalLanding",CFrame.new(0,-8,55),20,16},{"RoofLanding",CFrame.new(8,18,46),48,32}}
 local assigned={}
 for _,spec in lanes do
  local basis=origin*spec[2];local parts={}
  for _,p in decor:GetChildren()do if p.Name=="AzureTile"and not assigned[p]then
   local at=basis:PointToObjectSpace(p.Position)
   if p.CFrame.UpVector:Dot(basis.UpVector)>.999 and math.abs(at.Y-.06)<.02 and math.abs(at.X)<spec[3]/2 and math.abs(at.Z)<spec[4]/2 then table.insert(parts,p);assigned[p]=true end
  end end
  add(spec[1],parts,basis,true)
 end
 for i,center in {Vector3.new(-46,50,-24),Vector3.new(0,-10,-4),Vector3.new(8,-10,46)}do
  local parts={};for _,p in decor:GetChildren()do if p.Name=="FloatingStratum"then local at=origin:PointToObjectSpace(p.Position);if math.abs(at.X-center.X)<.02 and math.abs(at.Z-center.Z)<.02 then table.insert(parts,p)end end end
  add("Underside"..i,parts)
 end
 for _,side in {-1,1}do
  local parts={};for _,p in decor:GetChildren()do if p.Name=="SideMasonry"and origin:PointToObjectSpace(p.Position).X*side>0 then table.insert(parts,p)end end
  add("SideFacade"..side,parts,origin,true)
 end
 for _,name in {"RearFacade","FrontWest","FrontEast"}do
  local parts={};for _,p in decor:GetChildren()do if p.Name=="FacadeMasonry"then
   local at=origin:PointToObjectSpace(p.Position)
   if (name=="RearFacade"and at.Z>60)or(name=="FrontWest"and at.Z<30 and at.X<8)or(name=="FrontEast"and at.Z<30 and at.X>30)then table.insert(parts,p)end
  end end
  add(name,parts,origin,true)
 end
 for i,p in decor:GetChildren()do if p.Name=="AzureRoofPanel"then add("RoofPanel"..(if origin:PointToObjectSpace(p.Position).Z<46 then "Front"else "Rear"),{p})end end
 for _,side in {-1,1}do
  local parts={};for _,p in decor:GetChildren()do if p.Name=="EntranceArchPier"and (origin:PointToObjectSpace(p.Position).X-20)*side>0 then table.insert(parts,p)end end
  add("EntryPier"..side,parts,origin,true)
 end
 for _,name in {"EntranceArchStone","MonolithCapital"}do local parts={};for _,p in decor:GetChildren()do if p.Name==name then table.insert(parts,p)end end;add(name,parts)end
 return groups
end
function Descent.craft(room,isCurrent)
 assert(Descent.ready(room),"Level 6 architecture has not replicated")
 local origin=Descent.origin(room);local model=Instance.new("Model");model.Name="CelestialCraft";local hidden={}
 for _,group in Descent.groups(room)do
  if isCurrent and not isCurrent()then break end
  local ok,issue=pcall(function()
   local mesh=Mesh.cached("Level6DescentV1"..group.name,function(v,f)
    if group.continuous then
     local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
     for _,p in group.parts do for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
      local at=group.basis:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2));lo=lo:Min(at);hi=hi:Max(at)
     end end end end
     bevel(v,f,origin:ToObjectSpace(group.basis)*CFrame.new((lo+hi)/2),hi-lo,.012,group.parts[1].Color)
    else for _,p in group.parts do bevel(v,f,origin:ToObjectSpace(p.CFrame),p.Size,.18,p.Color)end end
   end)
   if isCurrent and not isCurrent()then mesh:Destroy();return end
   mesh.Name=group.name;Mesh.place(mesh,model,origin);for _,p in group.parts do hidden[p]=true end
  end)
  if not ok then model:SetAttribute(group.name.."Fallback",tostring(issue))end
 end
 local Foliage=require(script.Parent.ParallaxCelestialPopFoliage)
 -- Roots are embedded in retained capitals, outside broad landing faces and recess.
 for i,at in {Vector3.new(-8,80,7.5),Vector3.new(-8,80,-43.5),Vector3.new(-18,15.8,64),Vector3.new(34,15.8,64)}do
  Foliage.hanging(model,origin*CFrame.new(at)*CFrame.Angles(0,if i==2 then math.pi else 0,0),4.5,i*7,i%2==0)
 end
 local release
 local function clear()if release then release();release=nil end;model:Destroy()end
 local mounted=not isCurrent or isCurrent();if mounted then mounted=pcall(function()model.Parent=room end)end
 if mounted then release=Style.hideSources(room,function(p)return hidden[p]==true end)else clear()end
 return {model=model,clear=clear}
end
function Descent.scenery(room,isCurrent)
 local S=require(script.Parent.ParallaxCelestialPopScenery);local model=Instance.new("Model");model.Name="CelestialScenery";local origin=Descent.origin(room)
 -- Small botanical silhouettes at least 140 studs outboard, never between landings.
 for i,at in {Vector3.new(-210,-45,-150),Vector3.new(210,70,100),Vector3.new(0,-55,245)}do
  S.cloud(model,origin*CFrame.new(at)*CFrame.Angles(0,i*.9,0),1.1)
  if i<3 then S.islet(model,origin*CFrame.new(at+Vector3.new(0,60,0)),.75,i==2)end
 end
 if not isCurrent or isCurrent()then model.Parent=room else model:Destroy()end
 return model
end
return table.freeze(Descent)
