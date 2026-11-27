-- Temporary two-client fixture, not mapped by Rojo. Memory profiles only.
local Players=game:GetService("Players")
local T=game:GetService("StudioTestService")
local R=game.ReplicatedStorage.ParallaxSyncTest
local checks={}
local function call(p,a,d) return R:InvokeClient(p,a,d) end
local function state(p) return call(p,"state") end
local function waitFor(fn,seconds)
    local untilAt=os.clock()+(seconds or 6)
    repeat if fn() then return end task.wait(.1) until os.clock()>untilAt
    error("Condition timed out")
end
local function check(name,ok) assert(ok,name);table.insert(checks,name) end
task.delay(100,function() T:EndTest({timeout=true,checks=checks}) end)
local ok,err=xpcall(function()
    waitFor(function() return #Players:GetPlayers()==2 end,40)
    local a,b=table.unpack(Players:GetPlayers())
    for _,p in {a,b} do waitFor(function() return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end,20) end
    task.wait(2)
    for _,p in {a,b} do waitFor(function() return state(p).epoch~=nil end,15) end
    local before=state(b)
    check("Independent zoom accepted",call(a,"zoom",3))
    task.wait(.8)
    check("Independent POV retained",math.abs(state(b).fov-before.fov)<.01)
    call(b,"control",{action="Watch",id=a.UserId})
    waitFor(function() return state(b).watching==a.UserId and state(b).packets>1 end)
    check("Watcher zoom blocked",call(b,"zoom",2)==false)
    call(a,"zoom",-2);task.wait(.8)
    check("Watch receives zoom lens",math.abs(state(a).fov-state(b).fov)<.1)
    call(b,"control",{action="Stop"});task.wait(.5)
    check("Watch stop restores zoom",state(b).watching==nil and call(b,"zoom",1))
    call(a,"control",{action="Request",id=b.UserId});task.wait(.3)
    call(b,"control",{action="Accept",id=a.UserId})
    waitFor(function() return state(a).role=="Owner" and state(b).role=="Driver" end)
    check("Consent Guide established",true)
    check("Owner zoom blocked",call(a,"zoom",1)==false)
    check("Guide zoom accepted",call(b,"zoom",2))
    task.wait(1)
    check("Guide owner receives zoom lens",math.abs(state(a).fov-state(b).fov)<.1)
    call(b,"control",{action="Stop"});task.wait(.5)
    check("Guide stop restores independent zoom",state(a).role==nil and state(b).role==nil and call(a,"zoom",-1))
    check("Guide preserved gravity",state(a).up:Dot(Vector3.yAxis)>.999 and state(b).up:Dot(Vector3.yAxis)>.999)
end,debug.traceback)
T:EndTest({ok=ok,error=err,checks=checks})
