-- Temporary two-client memory-profile fixture. No rig/geometry manipulation.
local Players=game:GetService("Players")
local T=game:GetService("StudioTestService")
local R=game.ReplicatedStorage.ParallaxCharacterTest
local checks={}
local function call(p,a,d) return R:InvokeClient(p,a,d) end
local function state(p) return call(p,"state") end
local function waitFor(fn,seconds)
    local deadline=os.clock()+(seconds or 8)
    repeat if fn() then return end task.wait(.1) until os.clock()>deadline
    error("Condition timed out")
end
local function check(name,value) assert(value,name);table.insert(checks,name) end
task.delay(110,function() T:EndTest({timeout=true,checks=checks}) end)
local ok,err=xpcall(function()
    waitFor(function() return #Players:GetPlayers()==2 end,45)
    local a,b=table.unpack(Players:GetPlayers())
    for _,p in {a,b} do waitFor(function() return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end,20);waitFor(function() return state(p).epoch~=nil end,20) end
    for _,p in {a,b} do call(p,"dismissTutorial") end
    task.wait(1)
    check("Native navigator Begin",call(a,"begin"))
    call(a,"drag",Vector2.new(.1,0));task.wait(.4)
    check("Independent client has no proxy",not state(b).proxy)
    check("Independent avatars untouched",state(a).nonSubjectHidden==0 and state(b).nonSubjectHidden==0)
    check("Held full orientation",state(a).holding and state(a).heldError<.002)
    call(a,"finish",true);task.wait(.7)
    check("Release restores visible character",not state(a).proxy and state(a).hidden==0 and state(a).health==100)
    local fov=state(b).fov
    check("Zoom accepted",call(a,"zoom",2));task.wait(.5)
    check("Other POV remains independent",math.abs(state(b).fov-fov)<.01)
    call(b,"control",{action="Watch",id=a.UserId})
    waitFor(function() return state(b).watching==a.UserId and state(b).packets>1 end)
    check("Watcher input blocked",not call(b,"begin") and not call(b,"zoom",1))
    check("Watch target Begin",call(a,"begin"));call(a,"drag",Vector2.new(.07,0));task.wait(.5)
    check("Watch holds shared target pose",state(a).holding and state(b).holding and state(b).heldError<.002)
    check("Watch has one proxy and leaves watcher avatar intact",state(a).models==1 and state(b).models==1 and state(b).nonSubjectHidden==0)
    call(a,"finish",false);task.wait(.7)
    check("Watch cancellation cleans both proxies",not state(a).proxy and not state(b).proxy and state(a).hidden==0 and state(b).hidden==0)
    check("Watch leaves no models",state(a).models==0 and state(b).models==0)
    call(b,"control",{action="Stop"});task.wait(.4)
    call(a,"control",{action="Request",id=b.UserId});task.wait(.3)
    call(b,"control",{action="Accept",id=a.UserId})
    waitFor(function() return state(a).role=="Owner" and state(b).role=="Driver" end)
    check("Guide owner cannot manipulate sphere",not call(a,"begin"))
    check("Guide helper Begin",call(b,"begin"));call(b,"drag",Vector2.new(-.07,0));task.wait(.5)
    check("Guide hold shared only with owner",state(a).holding and state(b).holding and state(a).heldError<.002 and state(b).heldError<.002)
    check("Guide preserves helper avatar",state(a).models==1 and state(b).models==1 and state(b).nonSubjectHidden==0)
    call(b,"finish",true);task.wait(.7)
    check("Guide release restores both views",not state(a).proxy and not state(b).proxy and state(a).hidden==0 and state(b).hidden==0)
    check("Guide leaves no models",state(a).models==0 and state(b).models==0)
    call(b,"control",{action="Stop"});task.wait(.5)
    check("Stop restores independent control",state(a).role==nil and state(b).role==nil and call(a,"begin"))
    call(a,"finish",false);task.wait(.5)
end,debug.traceback)
T:EndTest({ok=ok,error=err,checks=checks})
