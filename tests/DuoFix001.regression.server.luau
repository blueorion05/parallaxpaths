-- Run only after the complete Duo course; native input is supplied between phases.
local P=game.Players;local a,b=P.Player1,P.Player2
local probe=game.ServerStorage.ParallaxDuo002Test;local extra=game.ServerStorage.ParallaxDuo003Test
local rpc=game.ReplicatedStorage.ParallaxDuo002Client
local results={checks={}}
local function check(name,p)table.insert(results.checks,{name=name,passed=p==true});assert(p,name)end
local function await(f,t)local untilAt=os.clock()+(t or 8);repeat if f()then return true end;task.wait(.1)until os.clock()>untilAt;return false end
local function call(p,a,v)return rpc:InvokeClient(p,a,v)end
local function rotate(frame)
 local deadline=os.clock()+4;local accepted
 repeat accepted=call(a,"rotate",frame);if not accepted then task.wait(.15)end until accepted or os.clock()>deadline
 return accepted
end
local function save(phase)workspace:SetAttribute("DuoFix001RegressionPhase",phase);workspace:SetAttribute("DuoFix001Regression",game.HttpService:JSONEncode(results))end
local proceed=Instance.new("BindableEvent");proceed.Name="DuoFix001Continue";proceed.Parent=game.ServerStorage
local ok,err=xpcall(function()
 call(a,"leave");check("Intentional Leave returns both to Nexus",await(function()local s=extra:Invoke("state");return next(s.members)==nil and s.players.Player1.stage==0 and s.players.Player2.stage==0 and s.focusCount==0 end))
 for _,p in {a,b}do local d=extra:Invoke("state").players[p.Name];local u=call(p,"inspect003")
  check(p.Name.." restores Solo body and UI",d.motor and d.bodyCollision and not d.anchored and not u.mode and u.hidden.Sync.interactable and u.effects==0)
 end
 task.wait(.3);call(a,"control",{action="Request",id=b.UserId})
 check("Solo Guide invitation arrives",await(function()return call(b,"inspect003").incoming end))
 call(b,"acceptGuide");check("Consented Guide starts",await(function()local s=probe:Invoke("snapshot");return s.players.Player1.guide and s.players.Player2.guide end))
 local before=a.Character.HumanoidRootPart.Position
 save("Guide native movement");proceed.Event:Wait()
 check("Native Guide movement drives the owner",(a.Character.HumanoidRootPart.Position-before).Magnitude>2)
 call(b,"control",{action="Stop"});check("Guide releases both bodies",await(function()local s=probe:Invoke("snapshot");return not s.players.Player1.guide and not s.players.Player2.guide and not s.players.Player2.anchored end))
 task.wait(.5);check("Solo gravity rotation accepts",rotate(CFrame.Angles(0,0,math.pi/2)))
 task.wait(.3);local up=probe:Invoke("snapshot").players.Player1.up
 check("Solo personal gravity changes direction",up:Dot(-Vector3.xAxis)>.95)
 check("Solo gravity restores floor",rotate(CFrame.identity));task.wait(.6)
 check("Solo floor frame restored",probe:Invoke("snapshot").players.Player1.up:Dot(Vector3.yAxis)>.995)
 call(b,"watch",a.UserId);check("Solo Watch starts",await(function()return probe:Invoke("snapshot").players.Player2.watch end))
 task.wait(.8);local ca,cb=call(a,"cameraFix"),call(b,"cameraFix")
 results.watchCameraDifference=(ca.pose.Position-cb.pose.Position).Magnitude
 check("Watch follows the shared camera",results.watchCameraDifference<1)
 call(b,"control",{action="Stop"});check("Watch releases cleanly",await(function()return not probe:Invoke("snapshot").players.Player2.watch end))
 local before=a.Character.HumanoidRootPart.Position
 save("Solo native movement");proceed.Event:Wait()
 check("Native Solo movement restored",(a.Character.HumanoidRootPart.Position-before).Magnitude>2)
 for _,p in {a,b}do local d=extra:Invoke("state").players[p.Name]
  check(p.Name.." Solo IQ and progression remain independent",d.wallet.gleams==0 and d.wallet.performance.earned==0 and next(d.progress.completed)==nil and d.progress.highestUnlocked==1)
  check(p.Name.." entitlements retained",d.wallet.equippedSphere=="sphere.blue.v1" and d.wallet.ownedSpheres["sphere.blue.v1"] and d.wallet.tickets==0 and d.wallet.skips==0)
 end
 save("Native Pod Exit");proceed.Event:Wait()
 local exit=workspace:GetAttribute("DuoFix001NativePodExit")
 check("Native pod Exit restores Solo camera",exit and game.HttpService:JSONDecode(exit).passed)
 task.wait(2.7);probe:Invoke("pod",{player=a.Name,role="Pilot"});probe:Invoke("pod",{player=b.Name,role="Pathfinder"})
 check("Fresh Duo launch after social modes",await(function()local s=extra:Invoke("state").members.Player2;return s and s.phase=="Playing"end,15))
 call(b,"disconnect")
 check("Actual disconnect revokes grants and restores survivor",await(function()local s=extra:Invoke("state");local d=s.players.Player1;return b.Parent~=P and next(s.members)==nil and s.focusCount==0 and d.stage==0 and d.motor and d.bodyCollision and not d.anchored end))
 local u=call(a,"cameraFix");check("Survivor has no pod or guidance camera owner",not u.pod and not u.mode and u.markers==0)
end,debug.traceback)
results.passed=ok;results.error=not ok and tostring(err)or nil;save("Done")
