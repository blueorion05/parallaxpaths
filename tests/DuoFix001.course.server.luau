-- Real multiplayer, actual production intent plus explicitly staged flight starts.
local P=game.Players;local a,b=P.Player1,P.Player2
local probe=game.ServerStorage.ParallaxDuo002Test;local extra=game.ServerStorage.ParallaxDuo003Test
local rpc=game.ReplicatedStorage.ParallaxDuo002Client
local results={flights={},sections={},checks={}}
local function check(name,p)table.insert(results.checks,{name=name,passed=p==true});assert(p,name)end
local function save()workspace:SetAttribute("DuoFix001Progress",game.HttpService:JSONEncode(results))end
local function fall(name,d,o)
 workspace:SetAttribute("DuoFix001Step",name)
 local r=game.ServerStorage.DuoFix001Flight:Invoke(d,o);r.name=name;table.insert(results.flights,r);save()
end
local ok,err=xpcall(function()
 local deadline=os.clock()+15;repeat task.wait(.1)until probe:Invoke("snapshot").members.Player2 and probe:Invoke("snapshot").members.Player2.phase=="Playing"or os.clock()>deadline
 results.initial=probe:Invoke("snapshot").members.Player2
 assert(results.initial and results.initial.phase=="Playing","Pair did not become ready")
 for _,d in {Vector3.xAxis,-Vector3.xAxis,Vector3.yAxis,-Vector3.yAxis,Vector3.zAxis,-Vector3.zAxis}do fall("Principal "..tostring(d),d)end
 for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do fall("Diagonal "..x.."/"..y.."/"..z,Vector3.new(x,y,z))end end end
 fall("During sphere hold",Vector3.zAxis,{hold=true,impulse=160})
 fall("Immediately after sphere hold",Vector3.zAxis,{afterHold=true,impulse=90})
 fall("Long unsupported in-bounds motion",Vector3.xAxis,{position=Vector3.new(500,16,40)})
 fall("High-speed launch",Vector3.zAxis,{impulse=320})
 local rpc=game.ReplicatedStorage.ParallaxDuo002Client
 rpc:InvokeClient(a,"commerce",{action="Purchase",first="Hints",second={level=4,tier=1}})
 rpc:InvokeClient(b,"commerce",{action="Skip",first=-1})
 rpc:InvokeClient(b,"commerce",{action="EquipCoil",first="Dual"})
 task.wait(.2);local s=probe:Invoke("snapshot")
 check("Duo commerce and paid movement remain isolated",not s.players.Player2.wallet.canSkip and s.players.Player2.speed==16 and s.players.Player2.jumpMultiplier==1 and s.players.Player2.wallet.tickets==0)
 for i=1,10 do
  workspace:SetAttribute("DuoFix001Step","Course section "..i)
  local before=extra:Invoke("state").audit
  local success,s=pcall(function()return game.ServerStorage.Duo002Driver:Invoke(i)end)
  local retried=false
  if not success then
   results.driverRetries=results.driverRetries or {};table.insert(results.driverRetries,{section=i,error=tostring(s)})
   local m=probe:Invoke("snapshot").members.Player2;assert(m and m.checkpoint==i-1,"Unexpected driver failure")
   probe:Invoke("kill",{player="Player2"});local deadline=os.clock()+12
   repeat task.wait(.1)until probe:Invoke("snapshot").members.Player2.phase=="Playing"or os.clock()>deadline
   before=extra:Invoke("state").audit;retried=true
   s=game.ServerStorage.Duo002Driver:Invoke(i)
  end
  local after=extra:Invoke("state").audit
  local r={section=i,checkpoint=s.members.Player2.checkpoint,scriptedRetry=retried,noFalseRecovery=(before.checkpointDeath or 0)==(after.checkpointDeath or 0),proof=s.members.Player2.proof[i]}
  table.insert(results.sections,r);check("Legitimate section "..i.." has no false recovery",r.noFalseRecovery);save()
  if i==1 then fall("After checkpoint 1",Vector3.new(-1,1,0))end
  if i==5 then fall("After checkpoint 5",Vector3.new(0,1,-1))end
 end
 fall("Completed checkpoint 10",Vector3.yAxis,{staged=true,position=Vector3.new(1192,65,0)})
 check("Completed run remains complete after boundary recovery",probe:Invoke("snapshot").members.Player2.phase=="Complete")
 local u=rpc:InvokeClient(a,"inspect003")
 check("Checkpoint and timer remain visible in completion state",u.checkpoint=="10/10"and u.time~="")
 results.final=probe:Invoke("snapshot").members.Player2
end,debug.traceback)
results.passed=ok;results.error=not ok and tostring(err)or nil;workspace:SetAttribute("DuoFix001Course",game.HttpService:JSONEncode(results))
