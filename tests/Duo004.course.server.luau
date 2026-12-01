local probe=game.ServerStorage.ParallaxDuo002Test
local extra=game.ServerStorage.ParallaxDuo003Test
local records=game.ServerStorage.ParallaxDuo004Test
local rpc=game.ReplicatedStorage.ParallaxDuo002Client
local P=game.Players
local results={checks={},sections={},kind="Two actual clients; production input driver; staged pod entry only"}
local function check(name,value)table.insert(results.checks,{name=name,passed=value==true});assert(value,name)end
local function save()workspace:SetAttribute("Duo004Course",game.HttpService:JSONEncode(results))end
local function await(fn,seconds)local untilAt=os.clock()+(seconds or 12);repeat if fn()then return true end;task.wait(.1)until os.clock()>untilAt;return false end
local ok,issue=xpcall(function()
 probe:Invoke("pod",{player="Player1",role="Pilot"})
 check("Pilot pod settles",await(function()local r=extra:Invoke("state").reservations.Player1;return r and r.ready end))
 rpc:InvokeClient(P.Player1,"leave")
 check("Pod cancellation restores body",await(function()local s=extra:Invoke("state");return not s.reservations.Player1 and not s.players.Player1.capture end))
 task.wait(2.7)
 probe:Invoke("pod",{player="Player1",role="Pilot"});probe:Invoke("pod",{player="Player2",role="Pathfinder"})
 check("Both clients acknowledge launch",await(function()local m=probe:Invoke("snapshot").members.Player2;return m and m.phase=="Playing"end,18))
 local initial=probe:Invoke("snapshot");local original=initial.members.Player2.id
 check("Fresh run starts at zero",initial.members.Player2.checkpoint==0)
 check("Checkpoint skip rejected",probe:Invoke("wrongCheckpoint",{index=10})==false)
 rpc:InvokeClient(P.Player1,"forge",{action="MoveJump",value=Vector3.zero})
 rpc:InvokeClient(P.Player2,"forge",{action="Sphere",value={}})
 probe:Invoke("raw",{action="Input",packet={id="foreign",epoch=1},player="Player1"})
 task.wait(.2);local audit=probe:Invoke("snapshot").audit
 check("Wrong-role packets rejected",(audit.roleRejected or 0)>=2)
 check("Forged lifecycle rejected",(audit.staleRejected or 0)>=1)
 rpc:InvokeClient(P.Player1,"commerce",{action="Purchase",first="Hints",second={level=4,tier=1}})
 rpc:InvokeClient(P.Player2,"commerce",{action="Skip",first=-1})
 rpc:InvokeClient(P.Player2,"commerce",{action="EquipCoil",first="Dual"})
 for i=1,10 do
  workspace:SetAttribute("Duo004Step","Section "..i)
  local before=probe:Invoke("snapshot")
  local s=game.ServerStorage.Duo002Driver:Invoke(i)
  table.insert(results.sections,{section=i,checkpoint=s.members.Player2.checkpoint,proof=s.members.Player2.proof[i],deaths=s.members.Player2.deaths})
  check("Ordered physical section "..i,s.members.Player2.checkpoint==i)
  check("Section "..i.." has no false recovery",s.members.Player2.deaths==before.members.Player2.deaths)
  save()
  if i==1 then
   local t=s.members.Player2.elapsed;local character=P.Player2.Character
   probe:Invoke("kill",{player="Player2"})
   check("Checkpoint death recovers",await(function()local m=probe:Invoke("snapshot").members.Player2;return m and m.phase=="Playing"and P.Player2.Character~=character end,15))
   local after=probe:Invoke("snapshot").members.Player2
   check("Recovery preserves pair, proof and running timer",after.id==original and after.checkpoint==1 and after.elapsed>t and after.deaths==1)
  end
 end
 local s=probe:Invoke("snapshot");local c=records:Invoke("competition")
 check("All ten proofs verified",c.verified and c.ms>0 and c.utc>0)
 check("Studio completion explicitly excludes permanent submission",c.result.status=="Studio")
 check("Studio backend stays isolated",c.memory and next(c.stores.Runs)==nil)
 check("Both clients see final milliseconds",rpc:InvokeClient(P.Player1,"state").session.finalTime==c.ms/1000 and rpc:InvokeClient(P.Player2,"state").session.finalTime==c.ms/1000)
 for _,p in P:GetPlayers()do
  local d=s.players[p.Name];check(p.Name.." Solo IQ and commerce isolated",d.wallet.gleams==0 and d.wallet.tickets==0 and d.speed==16 and d.jumpMultiplier==1)
 end
 results.final=s.members.Player2;results.competition=c.result
end,debug.traceback)
results.passed=ok;results.error=not ok and tostring(issue)or nil;save()
workspace:SetAttribute("Duo004Step",ok and "Complete"or "Failed")
