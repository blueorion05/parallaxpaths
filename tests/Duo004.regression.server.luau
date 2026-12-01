local P=game.Players;local a,b=P.Player1,P.Player2
local probe=game.ServerStorage.ParallaxDuo002Test;local extra=game.ServerStorage.ParallaxDuo003Test;local rpc=game.ReplicatedStorage.ParallaxDuo002Client
local r={checks={}};local function check(n,v)table.insert(r.checks,{name=n,passed=v==true});assert(v,n)end
local function await(fn,seconds)local deadline=os.clock()+(seconds or 8);repeat if fn()then return true end;task.wait(.1)until os.clock()>deadline;return false end
local function state()return extra:Invoke("state")end
local ok,err=xpcall(function()
 check("Leave restores both bodies and independent UI",await(function()local s=state();return next(s.members)==nil and s.focusCount==0 and s.players.Player1.bodyCollision and s.players.Player2.bodyCollision and not rpc:InvokeClient(a,"inspect003").mode and not rpc:InvokeClient(b,"inspect003").mode end))
 rpc:InvokeClient(a,"control",{action="Request",id=b.UserId});task.wait(.3);rpc:InvokeClient(b,"acceptGuide")
 check("Guide consent starts after Duo",await(function()local s=probe:Invoke("snapshot");return s.players.Player1.guide and s.players.Player2.guide end))
 rpc:InvokeClient(a,"control",{action="Stop"})
 check("Guide restores both bodies",await(function()local s=state();return s.players.Player1.bodyCollision and s.players.Player2.bodyCollision and s.players.Player1.motor and s.players.Player2.motor end))
 rpc:InvokeClient(b,"watch",a.UserId)
 check("Watch starts after Duo",await(function()return probe:Invoke("snapshot").players.Player2.watch end))
 task.wait(.7);local ca,cb=rpc:InvokeClient(a,"state"),rpc:InvokeClient(b,"state")
 check("Watch camera remains synchronized",(ca.pose.Position-cb.pose.Position).Magnitude<1)
 rpc:InvokeClient(b,"control",{action="Stop"});check("Watch releases",await(function()return not probe:Invoke("snapshot").players.Player2.watch end))
 check("Solo sphere remains independent",rpc:InvokeClient(a,"rotate",CFrame.Angles(0,0,math.pi/2))==true)
 task.wait(.3);check("Solo gravity accepts rotation",probe:Invoke("snapshot").players.Player1.up:Dot(-Vector3.xAxis)>.95)
 rpc:InvokeClient(a,"rotate",CFrame.identity);task.wait(.5)
 check("Solo floor frame restores",probe:Invoke("snapshot").players.Player1.up:Dot(Vector3.yAxis)>.99)
 task.wait(2.7)
 probe:Invoke("pod",{player="Player1",role="Pilot"});probe:Invoke("pod",{player="Player2",role="Pathfinder"})
 check("Fresh launch after restoration",await(function()local m=probe:Invoke("snapshot").members.Player2;return m and m.phase=="Playing"end,16))
 probe:Invoke("pose",{player="Player2",pose=CFrame.new(7191,62.65,0)})
 check("Unexplained full-course warp revokes attempt",await(function()return next(state().members)==nil end,4))
 check("Warp cannot create verified receipt",next(game.ServerStorage.ParallaxDuo004Test:Invoke("competition").stores.Runs)==nil)
end,debug.traceback)
r.passed=ok;r.error=not ok and tostring(err)or nil;workspace:SetAttribute("Duo004Regression",game.HttpService:JSONEncode(r))
