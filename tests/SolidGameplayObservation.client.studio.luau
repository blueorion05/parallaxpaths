-- Observe naturally scheduled effects on the actual HUD; never forces a pulse.
return function(skin,context)
 local p=game.Players.LocalPlayer
 p:SetAttribute('ParallaxJoinReduceMotion',false);p:SetAttribute('ParallaxSphereEffectsQuality',3)
 task.wait(.8);game.ReplicatedStorage.ParallaxRemotes.Operations:FireServer('EquipSphere',skin)
 local deadline=os.clock()+15
 repeat task.wait(.1)until p:GetAttribute('ParallaxSphereSkin')==skin or os.clock()>deadline
 assert(p:GetAttribute('ParallaxSphereSkin')==skin,'Native equip rejected')
 local h=p.PlayerGui.ParallaxHUD.SafeArea.Gameplay:FindFirstChild('Rotation').WorldSphere
 local s
 repeat task.wait(.1);s=h:FindFirstChild('OpticalSparkle',true)until s or os.clock()>deadline
 assert(s,'Actual gameplay sparkle missing');task.wait(1)
 local maximum,appearances,last=0,0,0
 local start=os.clock()
 while os.clock()-start<11 do
  game.RunService.RenderStepped:Wait()
  s=h:FindFirstChild('OpticalSparkle',true)
  local opacity=s and(1-s.Transparency)or 0;maximum=math.max(maximum,opacity)
  if opacity>.2 and last<=.2 then appearances+=1 end;last=opacity
 end
 assert(maximum>.5 and appearances>0,'Natural gameplay sparkle never became visible')
 return {skin=skin,context=context,peakOpacity=maximum,appearances=appearances,forcedTiming=false,
  hostVisible=h.Visible,viewportVisible=s.Parent.Parent.Visible,size=tostring(h.AbsoluteSize)}
end
