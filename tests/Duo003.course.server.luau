-- Two clients, production input; forced deaths probe checkpoint recovery, not balance.
task.spawn(function()
local probe=game.ServerStorage.ParallaxDuo002Test;local extra=game.ServerStorage.ParallaxDuo003Test
local rpc=game.ReplicatedStorage.ParallaxDuo002Client
local results={kind="Final sources; two clients; all ten authored sections; forced recovery after checkpoints 1-9",sections={}}
local function save()workspace:SetAttribute("Duo003CourseProgress",game.HttpService:JSONEncode(results))end
local ok,err=xpcall(function()
 local deadline=os.clock()+15;repeat task.wait(.1)until extra:Invoke("state").members.Player2 and extra:Invoke("state").members.Player2.phase=="Playing"or os.clock()>deadline
 local first=probe:Invoke("snapshot").members.Player2;assert(first and first.phase=="Playing");results.id=first.id
 rpc:InvokeClient(game.Players.Player2,"preferences003",{quality=1,reduceMotion=true});task.wait(.7)
 for i=1,10 do
  workspace:SetAttribute("Duo003Section",i)
  local s=game.ServerStorage.Duo002Driver:Invoke(i);local m=s.members.Player2
  local r={index=i,completed=m.checkpoint==i,member=m,pilotUI=rpc:InvokeClient(game.Players.Player1,"inspect003"),pathUI=rpc:InvokeClient(game.Players.Player2,"inspect003")}
  table.insert(results.sections,r);save()
  if i<10 then
   probe:Invoke("kill",{player="Player2"});r.recoveryTrace={}
   local deadline=os.clock()+15;local nextTrace=0
   repeat
    task.wait(.1);s=probe:Invoke("snapshot");m=s.members.Player2
    if os.clock()>nextTrace then
     nextTrace=os.clock()+1
     table.insert(r.recoveryTrace,{members=extra:Invoke("state").members,pilot=rpc:InvokeClient(game.Players.Player1,"inspect003"),path=rpc:InvokeClient(game.Players.Player2,"inspect003")});save()
    end
   until m and m.phase=="Playing"and m.epoch~=r.member.epoch or os.clock()>deadline
   assert(m and m.phase=="Playing","Recovery did not finish: "..game.HttpService:JSONEncode(extra:Invoke("state").lastEnd))
   r.recovery={sameGUID=m.id==results.id,checkpoint=m.checkpoint,epochChanged=m.epoch~=r.member.epoch,clockContinued=m.elapsed>=r.member.elapsed,position=tostring(s.players.Player2.position),up=tostring(s.players.Player2.up),foci=s.focusCount}
   assert(r.recovery.sameGUID and r.recovery.epochChanged and r.recovery.clockContinued and m.checkpoint==i,"Recovery invariants")
   save()
  end
 end
end,debug.traceback)
results.passed=ok;results.error=not ok and tostring(err)or nil;workspace:SetAttribute("Duo003Course",game.HttpService:JSONEncode(results))
end)
