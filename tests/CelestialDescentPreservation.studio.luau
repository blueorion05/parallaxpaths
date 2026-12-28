-- Compare against the pre-edit installed snapshot retained by the task in Edit.
assert(_G.LV06Original,"Capture installed baseline before applying finishes")
local result={levels={},gatewayParts=0}
for name,s in _G.LV06Original do
 local n,c=0,0
 local room=game.ServerStorage.ParallaxStages[name]
 local actual=0;for _,p in room:GetDescendants()do if p:IsA("BasePart")then actual+=1 end end
 for p,v in s do
  assert(p.Parent==v.parent and p.CFrame==v.cf and p.Size==v.size and p.CanCollide==v.collide and p.CanTouch==v.touch and p.CanQuery==v.query and p.CastShadow==v.shadow,name.." geometry/flags "..p.Name)
  -- Only colliding surfaces have effective gameplay physics. Passive trim's
  -- default material properties legitimately follow its visual material.
  if p.CanCollide then
   local a,b=p.CurrentPhysicalProperties,v.physics
   for _,key in {"Density","Friction","Elasticity","FrictionWeight","ElasticityWeight","AcousticAbsorption"}do assert(a[key]==b[key],name.." effective physics "..p.Name..key)end
   c+=1
  end
  local gateway=name=="Stage6"and p:IsDescendantOf(room.ParallaxGateway)
  if name~="Stage6"or gateway then
   assert(p.Color==v.color and p.Material==v.material and p.Transparency==v.transparency and p.Reflectance==v.reflectance,name.." appearance "..p.Name)
  end
  n+=1;if gateway then result.gatewayParts+=1 end
 end
 assert(actual==n,name.." part count changed");result.levels[name]={parts=n,colliders=c}
end
return result
