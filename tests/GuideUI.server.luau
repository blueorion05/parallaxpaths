local Players=game:GetService("Players")
local T=game:GetService("StudioTestService")
local R=game.ReplicatedStorage.ParallaxSyncTest
local out={checks={},failures={}}
local function check(n,ok) table.insert(out.checks,{name=n,passed=ok==true});if not ok then table.insert(out.failures,n) end end
local function call(p,a,d) return R:InvokeClient(p,a,d) end
local function state(p) return call(p,"state") end
local function waitFor(fn,t) local deadline=os.clock()+(t or 8) repeat if fn() then return true end task.wait(.1) until os.clock()>deadline return false end
task.delay(160,function() T:EndTest({timeout=true}) end)
local ok,err=xpcall(function()
 assert(waitFor(function()return #Players:GetPlayers()==2 end,100))
 local ps=Players:GetPlayers();local a,b=ps[1],ps[2]
 for _,p in ps do assert(waitFor(function()return state(p).epoch~=nil end,15));call(p,"dismissTutorial") end
 task.wait(.5)
 call(a,"control",{action="Request",id=b.UserId});task.wait(.3)
 check("Guide invitation rendered",waitFor(function()return table.concat(call(b,"labels"),"|"):find("GUIDE REQUEST",1,true)~=nil end))
 call(b,"control",{action="Accept",id=a.UserId})
 check("Guide acceptance retains Driver protocol",waitFor(function()return state(a).role=="Owner" and state(b).role=="Driver" end))
 task.wait(.4)
 local texts=table.concat(call(a,"labels"),"|").."|"..table.concat(call(b,"labels"),"|")
 check("Guiding status rendered",texts:find("Guiding ",1,true)~=nil and texts:find(" is guiding you",1,true)~=nil)
 check("No old displayed terminology",not texts:lower():find("driv"))
 call(b,"control",{action="Stop"});task.wait(.4)
 check("Guide STOP restores participants",state(a).role==nil and state(b).role==nil)
 call(b,"control",{action="Watch",id=a.UserId})
 check("Watch begins",waitFor(function()return state(b).watching==a.UserId end))
 task.wait(.8)
 check("Watch camera stream",state(b).packets>=2)
 call(a,"control",{action="Stop"});task.wait(.4)
 check("Watch target STOP",state(b).watching==nil)
 assert(state(a).stage==4,"Level 4 fixture missing")
 local copy=call(a,"tourCopy")
 check("Level 4 rendered Guide and Watch walkthrough",copy:find("Guide",1,true)~=nil and copy:find("Watch",1,true)~=nil and not copy:lower():find("driv"))
end,debug.traceback)
if not ok then out.error=err end
T:EndTest(out)