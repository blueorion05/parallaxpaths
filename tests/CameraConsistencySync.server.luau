-- Two actual clients, production consent/stream and physical Level5 entry.
local Players=game:GetService("Players")
local T=game:GetService("StudioTestService")
local R=game.ReplicatedStorage.ParallaxSyncTest
local checks={}
local observations={}
local function call(p,a,d) return R:InvokeClient(p,a,d) end
local function state(p) return call(p,"state") end
local function waitFor(fn,seconds)
 local deadline=os.clock()+(seconds or 12)
 repeat if fn() then return end task.wait(.1) until os.clock()>deadline
 error("Condition timed out")
end
local function check(name,ok) assert(ok,name);table.insert(checks,name) end
local function shared(a,b)
 local x,y=state(a),state(b)
 return math.abs(x.fov-y.fov)<.1 and (x.pose.Position-y.pose.Position).Magnitude<.15
end
task.delay(200,function() T:EndTest({timeout=true,checks=checks}) end)
local ok,err=xpcall(function()
 waitFor(function() return #Players:GetPlayers()==2 end,45)
 local a,b=table.unpack(Players:GetPlayers())
 for _,p in {a,b} do
  waitFor(function() return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end,25)
  waitFor(function() return state(p).epoch~=nil end,25)
 end
 for _,context in {"Optical","Follow"} do
  if context=="Follow" then
   call(a,"route")
   waitFor(function()
    local s=state(a)
    assert(s.route=="running" or s.route=="ready",s.route)
    return s.route=="ready"
   end,90)
   task.wait(1)
  end
  check(context..": correct subject context",state(a).mode==context)
  call(a,"target",1);call(b,"target",1.17)
  waitFor(function() local x,y=state(a),state(b)
   return math.abs(x.value-x.target)<1e-5 and math.abs(y.value-y.target)<1e-5 end)
  local before=state(b)
  check(context..": zoom accepted",call(a,"zoom",1))
  task.wait(1)
  local independent=state(b)
  table.insert(observations,{context=context,phase="independence",target=independent.target,
   beforeTarget=before.target,fovDelta=independent.fov-before.fov,
   positionDelta=(independent.pose.Position-before.pose.Position).Magnitude})
  check(context..": independent POV and preference",math.abs(independent.fov-before.fov)<.01
   and (independent.pose.Position-before.pose.Position).Magnitude<.01 and math.abs(independent.target-1.17)<1e-5)
  call(b,"control",{action="Watch",id=a.UserId})
  waitFor(function() return state(b).watching==a.UserId and state(b).packets>1 and shared(a,b) end)
  check(context..": Watch shares pose and FOV",true)
  check(context..": watcher zoom blocked",not call(b,"zoom",1))
  call(a,"zoom",-2);task.wait(1)
  check(context..": Watch receives changed zoom",shared(a,b))
  call(b,"control",{action="Stop"});task.wait(1)
  local stopped=state(b)
  check(context..": Watch STOP restores preference and lens",stopped.watching==nil and math.abs(stopped.target-before.target)<1e-5
   and math.abs(stopped.fov-before.fov)<.02)
  local ownerTarget=state(a).target
  call(a,"control",{action="Request",id=b.UserId});task.wait(.4)
  call(b,"control",{action="Accept",id=a.UserId})
  waitFor(function() return state(a).role=="Owner" and state(b).role=="Driver" and shared(a,b) end)
  check(context..": consent Guide shares pose and lens",true)
  check(context..": owner zoom blocked",not call(a,"zoom",1))
  check(context..": Guide zoom accepted",call(b,"zoom",1))
  task.wait(1)
  check(context..": Guide owner receives changed zoom",shared(a,b))
  call(b,"control",{action="Stop"});task.wait(1)
  check(context..": Guide STOP restores roles and owner preference",state(a).role==nil and state(b).role==nil
   and math.abs(state(a).target-ownerTarget)<1e-5)
  check(context..": gravity preserved",state(a).up:Dot(Vector3.yAxis)>.999 and state(b).up:Dot(Vector3.yAxis)>.999)
 end
end,debug.traceback)
T:EndTest({ok=ok,error=err,checks=checks,observations=observations})
