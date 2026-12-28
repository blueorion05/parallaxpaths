-- PP-LV06-VISUAL-001: fresh modules; exact source envelopes and root attachment.
local RS=game.ReplicatedStorage
local modules=Instance.new("Folder");modules.Name="LV06BoundsModules";modules.Parent=RS
for _,name in {"ParallaxCelestialDescentStyle","ParallaxCelestialPopBevel","ParallaxCelestialPopStyle","ParallaxCelestialPopMesh","ParallaxCelestialPopFoliage"}do RS[name]:Clone().Parent=modules end
local palette=Instance.new("ModuleScript");palette.Name="ParallaxCelestialPopPalette";palette.Source="return require(game.ReplicatedStorage.ParallaxCelestialPopPalette)";palette.Parent=modules
local room=game.ServerStorage.ParallaxStages.Stage6:Clone();room.Name="LV06BoundsFixture";room.Parent=workspace
local Style=require(modules.ParallaxCelestialDescentStyle)
local craft
local ok,result=xpcall(function()
 craft=Style.craft(room);assert(next(craft.model:GetAttributes())==nil,"Unexpected mesh fallback")
 local origin=Style.origin(room)
 local refs,covered={},{}
 for _,g in Style.groups(room)do refs[g.name]=g;for _,p in g.parts do assert(not covered[p],"Overlapping source groups");covered[p]=true end end
 local function bounds(parts)
  local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
  for _,p in parts do for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
   local at=origin:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2));lo=lo:Min(at);hi=hi:Max(at)
  end end end end
  return lo,hi
 end
 local count,triangles,maximum,roots,hidden,tiles=0,0,0,0,0,0
 for _,p in room.CelestialRuins:GetChildren()do if p.Name=="AzureTile"then assert(covered[p],"Missing lane source");tiles+=1 end end
 for p in covered do assert(p.Transparency==1,"Unhidden source");hidden+=1 end
 for _,m in craft.model:GetChildren()do
  if m:IsA("MeshPart")then
   count+=1;triangles+=m:GetAttribute("CelestialPopTriangles")
   assert(not m.CanCollide and not m.CanTouch and not m.CanQuery and not m.CastShadow,"Active shell")
   local g=assert(refs[m.Name]);local lo,hi=bounds(g.parts);local ml,mh=bounds({m})
   local outward=(lo-ml):Max(mh-hi):Max(Vector3.zero)
   local error=outward.Magnitude;maximum=math.max(maximum,error)
   assert(error<.004,"Displaced/expanded shell "..m.Name.." "..error)
  elseif m.Name=="HangingSpray"then
   local stem=m:GetChildren()[1]
   local a=stem.Position+stem.CFrame.RightVector*stem.Size.X/2
   local b=stem.Position-stem.CFrame.RightVector*stem.Size.X/2
   local tip=if a.Y>b.Y then a else b
   local attached=false
   for _,p in room.CelestialRuins:GetChildren()do if (p.Name=="MonumentCapital"or p.Name=="MonolithCapital")then
    local delta=p.CFrame:PointToObjectSpace(tip):Abs()-p.Size/2
    if math.max(delta.X,delta.Y,delta.Z)<.04 then attached=true end
   end end
   assert(attached,"Detached foliage root");roots+=1
  end
 end
 assert(count==27 and hidden==759 and tiles==549 and roots==4,"Source coverage")
 return {shells=count,triangles=triangles,maxBoundsError=maximum,hiddenSources=hidden,attachedRoots=roots,coveredLaneTiles=tiles}
end,debug.traceback)
if craft then craft.clear()end;room:Destroy();modules:Destroy();assert(ok,result);return result
