-- Ephemeral two-client lifecycle checks after an actual complete course.
local P=game.Players;local a,b=P.Player1,P.Player2
local probe=game.ServerStorage.ParallaxDuo002Test;local extra=game.ServerStorage.ParallaxDuo003Test
local rpc=game.ReplicatedStorage.ParallaxDuo002Client
local result={checks={}}
local function check(name,pass)table.insert(result.checks,{name=name,passed=pass==true})end
local function state()return extra:Invoke("state")end
local function await(f,t)local untilAt=os.clock()+(t or 8);repeat if f()then return true end;task.wait(.1)until os.clock()>untilAt;return false end
local ok,err=xpcall(function()
 check("Both leave to Nexus with no run foci",next(state().members)==nil and state().focusCount==0 and state().players.Player1.stage==0 and state().players.Player2.stage==0)
 for _,p in {a,b}do
  local d=state().players[p.Name];local u=rpc:InvokeClient(p,"inspect003")
  check(p.Name.." Solo body restored",d.bodyCollision and d.motor and not d.anchored)
  check(p.Name.." Solo Sync availability restored",not u.mode and u.hidden.Sync.interactable and u.queue==0)
 end
 task.wait(2.7);probe:Invoke("pod",{player=a.Name,role="Pilot"})
 assert(await(function()local r=state().reservations.Player1;return r and r.ready end))
 probe:Invoke("kill",{player=a.Name})
 check("Waiting death immediately releases role and containment",await(function()local s=state();return not s.reservations.Player1 and not s.players.Player1.capture end,2))
 check("Waiting death restores a stable live Solo body",await(function()local s=state().players.Player1;return a.Character and a.Character:FindFirstChildOfClass("Humanoid")and a.Character.Humanoid.Health>0 and s.motor and s.bodyCollision and s.up and s.up:Dot(Vector3.yAxis)>.99 end,8))
 task.wait(2.7);probe:Invoke("pod",{player=a.Name,role="Pilot"});probe:Invoke("pod",{player=b.Name,role="Pathfinder"})
 assert(await(function()local m=state().members.Player2;return m and m.phase=="Playing"end,12))
 check("A new pair starts at zero",state().members.Player2.checkpoint==0)
 local invalid=probe:Invoke("wrongCheckpoint",{index=10})
 check("Ordered checkpoint skip rejected",invalid==false and state().members.Player2.checkpoint==0)
 local before=state().audit
 rpc:InvokeClient(a,"forge",{action="GravityMove",value=Vector3.zero});rpc:InvokeClient(b,"forge",{action="Sphere",value={}})
 probe:Invoke("raw",{player=a.Name,action="Input",packet={id=state().members.Player1.id,epoch="stale",subjectId=b.UserId,character=b.Character,sequence=999,action="GravityMove",value=Vector3.zero}})
 rpc:InvokeClient(a,"control",{action="Request",id=b.UserId});rpc:InvokeClient(b,"watch",a.UserId);task.wait(.4)
 local after=state().audit;local snap=probe:Invoke("snapshot")
 check("Wrong-role inputs rejected",after.roleRejected and after.roleRejected>=(before.roleRejected or 0)+2)
 check("Stale epoch rejected",after.staleRejected and after.staleRejected>(before.staleRejected or 0))
 check("Guide and Watch conflict requests rejected",not snap.players.Player1.guide and not snap.players.Player2.guide and not snap.players.Player1.watch and not snap.players.Player2.watch)
 check("Both active clients hide Solo controls",rpc:InvokeClient(a,"inspect003").mode and rpc:InvokeClient(b,"inspect003").mode)
 rpc:InvokeClient(b,"disconnect")
 check("Disconnect revokes both grants and removes foci",await(function()return b.Parent~=P and next(state().members)==nil and state().focusCount==0 end,8))
 local d=state().players.Player1;local u=rpc:InvokeClient(a,"inspect003")
 check("Remaining Pilot restored to independent Solo physics",d.stage==0 and d.bodyCollision and d.motor and not d.anchored and not d.capture)
 check("Remaining client clears Duo UI and stale popups",not u.mode and u.effects==0 and not u.incoming and u.queue==0 and u.hidden.Sync.interactable)
 check("Duo grants no Solo IQ or progression",d.wallet.gleams==0 and d.wallet.performance.earned==0 and d.progress.highestUnlocked==1 and next(d.progress.completed)==nil)
 check("Personal entitlements retained",d.wallet.equippedSphere=="sphere.blue.v1" and d.wallet.ownedSpheres["sphere.blue.v1"]==true and d.wallet.tickets==0 and d.wallet.skips==0)
end,debug.traceback)
result.passed=ok;result.error=not ok and tostring(err)or nil
for _,c in result.checks do if not c.passed then result.passed=false end end
workspace:SetAttribute("Duo003Lifecycle",game.HttpService:JSONEncode(result))
