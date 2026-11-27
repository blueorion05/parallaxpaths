-- Two real Studio clients; uses existing UI callbacks and server protocols.
local P=game:GetService("Players")
local T=game:GetService("StudioTestService")
local R=game.ReplicatedStorage.ParallaxUIPolishTest
local out={checks={},failures={}}
local function check(n,ok,detail)
 table.insert(out.checks,{name=n,passed=ok==true,detail=detail})
 if not ok then table.insert(out.failures,n) end
end
local function call(p,a,d) return R:InvokeClient(p,a,d) end
local function state(p) return call(p,"state") end
local function waitFor(f,t)
 local deadline=os.clock()+(t or 8)
 repeat if f() then return true end task.wait(.15) until os.clock()>deadline
 return false
end
local function aligned(s,c)
 return c and c.visible and math.abs(c.x+c.w-s.currency.x-s.currency.w)<=4
  and c.y-(s.currency.y+s.currency.h)>=5 and c.y-(s.currency.y+s.currency.h)<=12
end
task.delay(190,function()T:EndTest({timeout=true,partial=out})end)
local ok,err=xpcall(function()
 assert(waitFor(function()return #P:GetPlayers()==2 end,95))
 local ps=P:GetPlayers();local a,b=ps[1],ps[2]
 task.wait(6)
 for _,p in ps do assert(waitFor(function()return state(p).epoch~=nil end,20));call(p,"dismiss") end
 task.wait(1)
 call(a,"control",{action="Request",id=b.UserId})
 check("Incoming and outgoing requests rendered",waitFor(function()return state(b).incoming~=nil and state(a).pending~=nil end))
 local sa,sb=state(a),state(b)
 check("Incoming and pending beneath live Gleams",aligned(sa,sa.pending) and aligned(sb,sb.incoming))
 check("Incoming request stays nonmodal",not sb.modal and sb.role==nil and sb.watching==nil)
 local before=b.Character.HumanoidRootPart.Position
 call(b,"move");task.wait(.3)
 check("Receiver moves while ignoring request",(b.Character.HumanoidRootPart.Position-before).Magnitude>.25)
 call(b,"notice",{title="Path aligned",detail="The path is ready to cross.",kind="success",key="multiplayer-path",duration=2.8})
 task.wait(.35)
 check("Context feedback stays passive during request",not state(b).modal and state(b).current)
 check("20-second invite expires on both clients",waitFor(function()return state(a).pending==nil and state(b).incoming==nil end,23))
 call(a,"control",{action="Request",id=b.UserId})
 assert(waitFor(function()return state(b).incoming~=nil end))
 call(b,"respond","Decline")
 check("Decline resolves both cards",waitFor(function()return state(a).pending==nil and state(b).incoming==nil end))
 call(b,"control",{action="Request",id=a.UserId})
 assert(waitFor(function()return state(a).incoming~=nil end))
 call(b,"cancelRequest")
 check("Cancel resolves both cards",waitFor(function()return state(b).pending==nil and state(a).incoming==nil end))
 task.wait(8.1)
 call(a,"control",{action="Request",id=b.UserId})
 assert(waitFor(function()return state(b).incoming~=nil end))
 call(b,"respond","Accept")
 check("Guide accepted through existing UI callback",waitFor(function()return state(a).role=="Owner" and state(b).role=="Driver" end))
 sa,sb=state(a),state(b)
 check("Both Guide session cards beneath Gleams",aligned(sa,sa.active) and aligned(sb,sb.active))
 call(b,"control",{action="Stop"})
 check("Helper STOP restores both controls",waitFor(function()return state(a).role==nil and state(b).role==nil end))
 call(b,"control",{action="Request",id=a.UserId})
 assert(waitFor(function()return state(a).incoming~=nil end))
 call(a,"respond","Accept")
 assert(waitFor(function()return state(b).role=="Owner" and state(a).role=="Driver" end))
 call(b,"control",{action="Stop"})
 check("Recipient STOP restores both controls",waitFor(function()return state(a).role==nil and state(b).role==nil end))
 call(b,"control",{action="Watch",id=a.UserId})
 check("Watch starts",waitFor(function()return state(b).watching==a.UserId end))
 task.wait(1)
 sa,sb=state(a),state(b)
 check("Watch and audience cards beneath Gleams",aligned(sa,sa.active) and aligned(sb,sb.active))
 check("Watch continues receiving camera packets",sb.packets>=2)
 call(b,"control",{action="Stop"})
 check("Watcher Exit restores own view",waitFor(function()return state(b).watching==nil end))
 task.wait(.3)
 call(a,"control",{action="Watch",id=b.UserId})
 assert(waitFor(function()return state(a).watching==b.UserId end))
 call(b,"control",{action="Stop"})
 check("Watched player STOP ends Watch",waitFor(function()return state(a).watching==nil end))
end,debug.traceback)
if not ok then out.error=err end
T:EndTest(out)
