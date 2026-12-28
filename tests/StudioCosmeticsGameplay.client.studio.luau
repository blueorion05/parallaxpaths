-- Read-only assertion after a native collection click or /pp command.
-- Inspect the mounted direct viewport, excluding hidden async staging frames.
return function(key)
 local p=game.Players.LocalPlayer
 local h=p.PlayerGui.ParallaxHUD.SafeArea.Gameplay:FindFirstChild('Rotation').WorldSphere
 local tmp=Instance.new('Frame');tmp.Visible=false;tmp.Size=UDim2.fromOffset(94,94);tmp.Parent=p.PlayerGui
 local reference=require(game.ReplicatedStorage.Continuous.Renderer).new(tmp,key)
 assert(reference.sculpted,'Reference assets unavailable')
 local skip={}
 for _,fx in reference.sculpted.fx do skip[fx.Name]=true end
 local function signature(view)
  local rows={}
  for _,part in view:GetDescendants()do if part:IsA('BasePart') and not part:GetAttribute('OpticalEffect') and not skip[part.Name] then
   table.insert(rows,part.Name..':'..tostring(part:GetAttribute('Triangles')))
  end end
  table.sort(rows);return table.concat(rows,'|')
 end
 local expected=signature(reference.viewport)
 local function matches()
  local live=h:FindFirstChildOfClass('ViewportFrame')
  return live and signature(live)==expected
 end
 local deadline=os.clock()+20
 repeat task.wait(.1)until matches()or os.clock()>deadline
 local ok=matches();reference:destroy();tmp:Destroy()
 assert(ok,'Mounted gameplay geometry does not match '..key)
 assert(p:GetAttribute('ParallaxSphereSkin')==key,'Server selection mismatch')
 return {skin=key,mountedGeometryMatched=true,hostVisible=h.Visible}
end
