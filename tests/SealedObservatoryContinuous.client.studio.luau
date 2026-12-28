-- PP-LV05-VISUAL-001: read-only presentation observer, executed in Client.
local q={entries={},links={},pendingLabel=nil};_G.LV05Visual=q
local R=game.ReplicatedStorage.ParallaxRemotes
function q.observe(label)
 local row={label=label,start=os.clock(),samples={},violations={},reference={},maxDisplacement=0}
 table.insert(q.entries,row);q.observation=row
 local last=-1
 row.link=game:GetService("RunService").Heartbeat:Connect(function()
  if row.done then return end
  local elapsed=os.clock()-row.start
  if q.state and q.state.stage~=5 then row.interrupted=true;row.duration=elapsed;row.done=true;row.link:Disconnect();return end
  if math.floor(elapsed)>last then
   last=math.floor(elapsed)
   local room=workspace.ParallaxRooms:FindFirstChild("SharedStage5")
   local s={t=elapsed,craft=0,scenery=0,obsoleteVisible=0,horizonVisible=0,sourceOverlap=0,shadows=game.Lighting.GlobalShadows}
   local horizon=workspace:FindFirstChild("ParallaxHorizon")
   if horizon then for _,p in horizon:GetDescendants()do if p:IsA("BasePart")and p.Transparency<1 and p.LocalTransparencyModifier<.99 then s.horizonVisible+=1 end end end
   if room then
    for _,m in room:GetChildren()do if m.Name=="CelestialCraft"then s.craft+=1 elseif m.Name=="CelestialScenery"then s.scenery+=1 end end
    s.error=room:GetAttribute("CelestialPresentationError")
    local craft=room:FindFirstChild("CelestialCraft")
    if craft then
     if not row.mountAt then row.mountAt=elapsed end
     local origin=require(game.ReplicatedStorage.ParallaxSealedObservatoryStyle).origin(room)
     for _,m in craft:GetChildren()do if m:IsA("MeshPart")then
      local pose=origin:ToObjectSpace(m.CFrame)
      local old=row.reference[m.Name]
      if not old then row.reference[m.Name]={pose=pose,size=m.Size}
      else
       local d=(old.pose.Position-pose.Position).Magnitude+(old.size-m.Size).Magnitude
       row.maxDisplacement=math.max(row.maxDisplacement,d)
      end
     end end
     if require(game.ReplicatedStorage.ParallaxSealedObservatoryStyle).ready(room)then
      for _,g in require(game.ReplicatedStorage.ParallaxSealedObservatoryStyle).groups(room)do for _,p in g.parts do if p.Transparency<1 then s.sourceOverlap+=1 end end end
     end
    end
    local decor=room:FindFirstChild("CelestialRuins")
    if decor then for _,p in decor:GetChildren()do if p:IsA("BasePart")and p.Transparency<1 and
     (p.Name:sub(1,7)=="Distant"or p.Name=="Cloudbank"or p.Name=="HangingVine"or p.Name=="VineLeaf")then s.obsoleteVisible+=1 end end end
   end
   local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
   if root then s.up=tostring(root:GetAttribute("ParallaxContinuousUp"));s.position=tostring(root.Position)end
   s.zoom=workspace.CurrentCamera:GetAttribute("ParallaxZoomValue")
   s.quality=tostring(settings().Rendering.QualityLevel)
   s.sequence=q.sphere and q.sphere.sequence
   if s.shadows or s.error or s.craft>1 or s.scenery>1 or s.obsoleteVisible>0 or s.horizonVisible>0 or s.sourceOverlap>0 or row.maxDisplacement>.002
      or (elapsed>3 and (s.craft~=1 or s.scenery~=1))then table.insert(row.violations,s)end
   table.insert(row.samples,s)
  end
  if elapsed>=65 then row.done=true;row.duration=elapsed;row.link:Disconnect()end
 end)
 return row
end
table.insert(q.links,R.State.OnClientEvent:Connect(function(s)
 q.state=s
 if s.stage==5 and s.entered then q.observe(q.pendingLabel or "Entry");q.pendingLabel=nil end
end))
table.insert(q.links,R.SphereState.OnClientEvent:Connect(function(s)q.sphere=s end))
function q.rotate(target)
 local from=q.sphere.frame;local sequence,epoch=q.sphere.sequence,q.sphere.epoch
 local function send(action,frame)
  sequence+=1;R.Action:FireServer("Sphere",{action=action,frame=frame,sequence=sequence,epoch=epoch})
  local deadline=os.clock()+2
  repeat task.wait()until q.sphere.sequence>=sequence or os.clock()>deadline
  assert(q.sphere.sequence>=sequence and q.sphere.epoch==epoch and not q.sphere.rejected,"Sphere acknowledgement")
  task.wait(.08)
 end
 send("Begin",from);for i=1,12 do send("Update",from:Lerp(target,i/12):Orthonormalize())end;send("End",target)
end
R.Action:FireServer("Sync")
return "Observer installed"
