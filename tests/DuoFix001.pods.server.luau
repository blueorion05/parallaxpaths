local P=game.Players;local probe=game.ServerStorage.ParallaxDuo003Test;local rpc=game.ReplicatedStorage.ParallaxDuo002Client
local result={cases={},kind="Staged approach orientations, actual production walk-in/capture and live camera"}
local function await(fn,t)local untilAt=os.clock()+(t or 8);repeat if fn()then return true end;task.wait(.1)until os.clock()>untilAt;return false end
local ok,err=xpcall(function()
 for _,who in {{"Player1","Pilot"},{"Player2","Pathfinder"}}do
  local p=P[who[1]]
  for _,entry in {{"floor",CFrame.identity},{"wall",CFrame.Angles(0,0,-math.pi/2)},{"ceiling",CFrame.Angles(math.pi,0,0)},{"diagonal",CFrame.Angles(0,0,math.pi/4)}}do
   local setup=probe:Invoke("approach",{player=p.Name,role=who[2],frame=entry[2],ceiling=entry[1]=="ceiling",offset=entry[1]=="diagonal"and Vector3.new(0,4,-4.4)or nil})
   rpc:InvokeClient(p,"walk",{target=setup.target,seconds=.65})
   assert(await(function()local r=probe:Invoke("state").reservations[p.Name];return r and r.ready end),"Capture did not settle")
   task.wait(1.6)
   local camera=rpc:InvokeClient(p,"cameraFix");local at=camera.localPose
   local r={role=who[2],gravity=entry[1],localCamera=at,fov=camera.fov,viewport=camera.viewport,front=at and math.abs(at[1])<.5 and at[3]<-15 and at[2]>5 and at[2]<9,exit=camera.exit}
   table.insert(result.cases,r);assert(r.front and r.exit,"Camera did not settle in front aperture")
   rpc:InvokeClient(p,"leave");assert(await(function()return not probe:Invoke("state").players[p.Name].capture end))
   task.wait(.8);local restored=rpc:InvokeClient(p,"cameraFix");r.restoredFov=restored.fov;r.restored=not restored.mode and not restored.pod and restored.markers==0 and restored.fov>70
   assert(r.restored,"Pod camera did not release");workspace:SetAttribute("DuoFix001PodProgress",game.HttpService:JSONEncode(result));task.wait(2.6)
  end
 end
end,debug.traceback)
result.passed=ok;result.error=not ok and tostring(err)or nil;workspace:SetAttribute("DuoFix001Pods",game.HttpService:JSONEncode(result))
