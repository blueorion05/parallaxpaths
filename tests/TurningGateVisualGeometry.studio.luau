-- Installed geometry, shared content placement, source envelopes and foliage roots.
local RS=game.ReplicatedStorage
local modules=Instance.new("Folder");modules.Name="LV07GeometryModules";modules.Parent=RS
for _,name in {"ParallaxTurningGateStyle","ParallaxCelestialPopStyle","ParallaxCelestialPopMesh","ParallaxCelestialPopBevel","ParallaxCelestialPopFoliage","ParallaxCelestialPopScenery"}do RS[name]:Clone().Parent=modules end
local palette=Instance.new("ModuleScript");palette.Name="ParallaxCelestialPopPalette";palette.Source="return require(game.ReplicatedStorage.ParallaxCelestialPopPalette)";palette.Parent=modules
local Gate=require(modules.ParallaxTurningGateStyle)
local room=game.ServerStorage.ParallaxStages.Stage7:Clone();room.Name="LV07GeometryFixture";room.Parent=workspace
local handles={};local scenery
local ok,result=xpcall(function()
 local result={shells=0,triangles=0,tiles=0,hiddenSources=0,attachedRoots=0,maxOutwardError=0,uniqueMeshContents=0}
 local contents={}
 local function bounds(parts,origin)
  local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
  for _,p in parts do for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do local at=origin:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2));lo=lo:Min(at);hi=hi:Max(at)end end end end
  return lo,hi
 end
 local function audit(root,isObject)
  local origin=if isObject then Gate.objectFrame(root)else Gate.origin(root)
  local groups=Gate.groups(root,origin,isObject);local refs,covered={},{}
  for _,g in groups do refs[g.name]=g;for _,p in g.parts do assert(not covered[p],"Duplicate source");covered[p]=true;result.hiddenSources+=1 end end
  local craft=Gate.architecture(root,origin,isObject);table.insert(handles,craft)
  assert(next(craft.model:GetAttributes())==nil,"Mesh fallback")
  for _,p in root.CelestialRuins:GetChildren()do if p.Name=="AzureTile"then assert(covered[p],"Uncovered tile");result.tiles+=1 end end
  for p in covered do assert(p.Transparency==1,"Source visible")end
  local reference={}
  for _,m in craft.model:GetChildren()do
   if m:IsA("MeshPart")then
    result.shells+=1;result.triangles+=m:GetAttribute("CelestialPopTriangles");local known=false;for _,content in contents do if content==m.MeshContent then known=true end end;if not known then table.insert(contents,m.MeshContent)end
    local lo,hi=bounds(refs[m.Name].parts,origin);local ml,mh=bounds({m},origin)
    local e=(lo-ml):Max(mh-hi):Max(Vector3.zero).Magnitude;result.maxOutwardError=math.max(result.maxOutwardError,e);assert(e<.004,"Shell outside source "..m.Name..e)
    reference[m.Name]={cf=origin:ToObjectSpace(m.CFrame),size=m.Size}
   elseif m.Name=="HangingSpray"then
    local stem=m:GetChildren()[1];local a=stem.Position+stem.CFrame.RightVector*stem.Size.X/2;local b=stem.Position-stem.CFrame.RightVector*stem.Size.X/2
    local tip=if origin:PointToObjectSpace(a).Y>origin:PointToObjectSpace(b).Y then a else b
    local attached=false
    for _,p in root.CelestialRuins:GetChildren()do if p.Name==(if isObject then "GateCornerLamp"else "IslandGoldOrnament")then local d=p.CFrame:PointToObjectSpace(tip):Abs()-p.Size/2;if math.max(d.X,d.Y,d.Z)<.04 then attached=true end end end
    assert(attached,"Foliage not rooted in retained capital");result.attachedRoots+=1
   end
  end
  for _,p in craft.model:GetDescendants()do if p:IsA("BasePart")then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery and not p.CastShadow,"Active cosmetic")end end
  craft.clear();table.remove(handles)
  -- Reverse descendants and use a different world frame / gate orientation.
  local children=root.CelestialRuins:GetChildren();for _,p in children do p.Parent=nil end;for i=#children,1,-1 do children[i].Parent=root.CelestialRuins end
  local change=CFrame.new(2200,130,-700)*CFrame.Angles(.2,-1.1,.3);root:PivotTo(change*root:GetPivot())
  local moved=if isObject then Gate.objectFrame(root)else Gate.origin(root)
  craft=Gate.architecture(root,moved,isObject);table.insert(handles,craft)
  for _,m in craft.model:GetChildren()do if m:IsA("MeshPart")then local r=reference[m.Name];local cf=moved:ToObjectSpace(m.CFrame);assert((cf.Position-r.cf.Position).Magnitude<.004 and (m.Size-r.size).Magnitude<.004 and cf.UpVector:Dot(r.cf.UpVector)>.99999,"Cache placement/order")end end
  craft.clear();table.remove(handles)
 end
 assert(Gate.ready(room)and Gate.objectReady(room.TurningMonument))
 audit(room,false);audit(room.TurningMonument,true)
 for _ in contents do result.uniqueMeshContents+=1 end
 scenery=Gate.scenery(room);local origin=Gate.origin(room);local boxes={}
 for _,m in scenery:GetChildren()do local parts={};if m:IsA("BasePart")then table.insert(parts,m)else for _,p in m:GetDescendants()do if p:IsA("BasePart")then table.insert(parts,p)end end end;local lo,hi=bounds(parts,origin);table.insert(boxes,{lo=lo,hi=hi})end
 local minimum=math.huge
 for i,a in boxes do for j=i+1,#boxes do local b=boxes[j];local gap=(a.lo-b.hi):Max(b.lo-a.hi):Max(Vector3.zero).Magnitude;minimum=math.min(minimum,gap);assert(gap>30,"Overlapping scenery")end end
 result.sceneryBoundsMinimumGap=minimum
 assert(result.shells==25 and result.triangles==1452 and result.tiles==210 and result.attachedRoots==4)
 return result
end,debug.traceback)
for _,h in handles do h.clear()end;if scenery then scenery:Destroy()end;room:Destroy();modules:Destroy();assert(ok,result);return result
