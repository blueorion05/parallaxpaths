assert(game:GetService('RunService'):IsStudio())
local Test=game:GetService('StudioTestService')
local Players=game.Players
local R=game.ReplicatedStorage.PPHUDFixProbe
local results={checks={},failures={}}
local function call(p,a,d)return R:InvokeClient(p,a,d)end
local function state(p)return call(p,'state')end
local function waitFor(f,t)local limit=os.clock()+(t or 8)repeat if f()then return true end;task.wait(.1)until os.clock()>limit;return false end
local function check(n,v)table.insert(results.checks,{name=n,passed=v==true});if not v then table.insert(results.failures,n)end end
local ended=false
local function finish()if not ended then ended=true;Test:EndTest(results)end end
task.delay(110,function()results.timeout=true;finish()end)
local ok,issue=xpcall(function()
 assert(waitFor(function()return #Players:GetPlayers()==2 end,75))
 local ps=Players:GetPlayers();local a,b=ps[1],ps[2]
 assert(waitFor(function()return state(a).stage==5 and state(b).stage==5 end,15))
 call(a,'select',3);call(b,'select',3)
 assert(waitFor(function()return state(a).stage==3 and state(b).stage==3 end))
 call(a,'entry',3);call(b,'entry',3)
 check('independent timed HUD',state(a).timer.visible and state(b).timer.visible)
 call(a,'panel',true);call(a,'notice');task.wait(.3)
 check('panel queues feedback without disabling Backpack',state(a).modal and not state(a).notice.visible and state(a).backpack)
 call(a,'panel',false);task.wait(.4)
 check('panel close restores own HUD',not state(a).modal and state(a).timer.visible and state(a).backpack)
 call(a,'control',{action='Request',id=b.UserId});task.wait(.3)
 call(b,'control',{action='Accept',id=a.UserId})
 assert(waitFor(function()return state(a).role=='Owner'and state(b).role=='Driver'end))
 check('Guide owner retains timer',state(a).timer.visible)
 check('Guide helper hides own timed feedback',not state(b).timer.visible and not state(b).arrival.visible)
 check('Guide preserves native Backpack setting',state(a).backpack and state(b).backpack)
 call(b,'control',{action='Stop'});assert(waitFor(function()return not state(a).role and not state(b).role end))
 check('Guide stop restores independent timer',state(a).timer.visible and state(b).timer.visible)
 call(b,'control',{action='Watch',id=a.UserId})
 assert(waitFor(function()return state(b).watching==a.UserId end))
 check('Watch suppresses watcher timed entry',not state(b).timer.visible and not state(b).arrival.visible)
 check('Watch leaves target timer independent',state(a).timer.visible)
 call(b,'control',{action='Stop'});assert(waitFor(function()return not state(b).watching end))
 check('Watch stop restores own timer',state(b).timer.visible)
 results.final={a=state(a),b=state(b)}
end,debug.traceback)
if not ok then results.error=issue end
finish()
