-- Run in Edit against the task's retained pre-edit installed clones.
assert(_G.LV07Before,"Installed baseline required")
local result={levels={},gatewayParts=0,goldenSphereExact=true}
local function compare(a,b,stage,inGateway)
 assert(a.Name==b.Name and a.ClassName==b.ClassName,"Hierarchy changed")
 inGateway=inGateway or a.Name=="ParallaxGateway"
 if a:IsA("Model")then assert(a:GetPivot()==b:GetPivot(),"Model pivot changed "..a.Name)end
 if a:IsA("BasePart")then
  local row=result.levels[stage];row.parts+=1;if a.CanCollide then row.colliders+=1 end
  for _,key in {"CFrame","Size","Anchored","CanCollide","CanTouch","CanQuery","CastShadow","Shape","CollisionGroup"}do
   local ok,v=pcall(function()return a[key]end);if ok then assert(v==b[key],stage.." geometry "..a.Name.."/"..key)end
  end
  if a.CanCollide then for _,key in {"Density","Friction","Elasticity","FrictionWeight","ElasticityWeight","AcousticAbsorption"}do assert(a.CurrentPhysicalProperties[key]==b.CurrentPhysicalProperties[key],"Effective physics "..a.Name..key)end end
  if stage~="Stage7"or inGateway or a.Name=="GoldenObjectSphere"or a.Name=="MatchingEntranceEdge"then
   for _,key in {"Color","Material","MaterialVariant","Transparency","Reflectance","CustomPhysicalProperties"}do assert(a[key]==b[key],stage.." appearance "..a.Name..key)end
  end
  if stage=="Stage7"and inGateway then result.gatewayParts+=1 end
 elseif a:IsA("Light")then for _,key in {"Brightness","Color","Enabled","Range","Shadows"}do assert(a[key]==b[key],"Light changed")end end
 local ac,bc=a:GetChildren(),b:GetChildren();assert(#ac==#bc,"Descendant count changed "..a.Name)
 for i,c in ac do compare(c,bc[i],stage,inGateway)end
end
for name,baseline in _G.LV07Before.rooms do
 result.levels[name]={parts=0,colliders=0};compare(game.ServerStorage.ParallaxStages[name],baseline,name,false)
end
assert(result.levels.Stage7.parts==722 and result.levels.Stage7.colliders==10)
assert(game.Lighting.GlobalShadows==false)
return result
