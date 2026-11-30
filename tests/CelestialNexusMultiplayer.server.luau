-- Temporary two-client memory-only test. Remove script and RPC before saving.
local T=game:GetService("StudioTestService")
local R=game.ReplicatedStorage.NexusQA
local Q={checks={}};local ready={}
R.OnServerInvoke=function(p,action)
    if action=="ready" then ready[p]=true;return true end
    if action~="sample" then return end
    local c=p.Character;local root=c.HumanoidRootPart
    local up=root:GetAttribute("ParallaxContinuousUp") or Vector3.yAxis
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={workspace.ParallaxRooms};params.RespectCanCollide=true
    local hit=workspace:Raycast(root.Position,-up*8,params)
    return {position=root.Position-Vector3.new(-720,0,0),up=up,
        surface=hit and (hit.Instance:GetAttribute("NexusSurface") or hit.Instance.Name),health=c.Humanoid.Health}
end
local function call(p,a,d)return R:InvokeClient(p,a,d)end
local function state(p)return call(p,"state")end
local function waitFor(name,fn,seconds)
    local deadline=os.clock()+(seconds or 12)
    repeat if fn() then return end;task.wait(.1) until os.clock()>deadline
    error(name.." timed out")
end
local function check(name,ok) table.insert(Q.checks,{name=name,passed=ok==true});assert(ok,name) end
task.delay(150,function()T:EndTest({timeout=true,partial=Q})end)
local ok,issue=xpcall(function()
    waitFor("players",function()return #game.Players:GetPlayers()==2 end,35)
    local a,b=table.unpack(game.Players:GetPlayers())
    for _,p in {a,b} do waitFor("client ready",function()return ready[p] and p:GetAttribute("ParallaxJoinGateReleased") end,40) end
    local x,y=state(a),state(b)
    check("Both initial spawns are Nexus",x.stage==0 and y.stage==0)
    check("Personal fresh Continue labels",x.furthest==1 and y.furthest==1 and x.sign:find("Level 1")~=nil and y.sign:find("Level 1")~=nil)
    local room=workspace.ParallaxRooms.SharedStage0
    check("One shared social room",#workspace.ParallaxRooms:GetChildren()==1 and #room.Lounges:GetChildren()==10)
    check("Avatar collision policy retained",not game.PhysicsService:CollisionGroupsAreCollidable("ParallaxContinuous0","ParallaxContinuous0"))
    call(b,"action",{action="SelectLevel",id=9});task.wait(.8)
    check("Locked Level9 denied",state(b).stage==0)
    call(a,"wall")
    waitFor("wall traversal",function()local s=state(a);if s.result and not s.result.ok then error(s.result.error) end;return s.phase=="wall-ready" end,35)
    local wall,floor=state(a),state(b)
    Q.social={a=wall,b=floor}
    check("Independent social gravity",wall.up:Dot(Vector3.zAxis)>.999 and floor.up:Dot(Vector3.yAxis)>.999)
    check("Independent perspective",(wall.pose.Position-floor.pose.Position).Magnitude>30 and floor.frame==y.frame)
    check("Social traversal grants no IQ",wall.iq==x.iq and floor.iq==y.iq)
    call(b,"control",{action="Watch",id=a.UserId})
    waitFor("Watch",function()local aa,bb=state(a),state(b);return bb.watching==a.UserId and (aa.pose.Position-bb.pose.Position).Magnitude<.4 end)
    check("Watch preserves watcher gravity",state(b).up:Dot(Vector3.yAxis)>.999)
    call(b,"control",{action="Stop"});task.wait(.8)
    check("Watch stop restores independent camera",state(b).watching==nil and (state(a).pose.Position-state(b).pose.Position).Magnitude>30)
    call(a,"control",{action="Request",id=b.UserId});task.wait(.5)
    call(b,"control",{action="Accept",id=a.UserId})
    waitFor("Guide",function()return state(a).role=="Owner" and state(b).role=="Driver" end)
    check("Guide consent works in Nexus",true)
    call(b,"control",{action="Stop"});task.wait(.8)
    check("Guide stop restores roles",state(a).role==nil and state(b).role==nil)
    local char=a.Character;char.Humanoid.Health=0
    waitFor("Respawn",function()return a.Character~=char and a.Character and a.Character:FindFirstChild("ParallaxGravityBody") end,15)
    task.wait(.8)
    check("Lobby respawn resets gravity safely",state(a).stage==0 and state(a).health==100 and state(a).up:Dot(Vector3.yAxis)>.999)
    check("Friend unaffected by respawn",state(b).stage==0 and state(b).health==100 and state(b).iq==y.iq)
    call(a,"continue")
    waitFor("Continue",function()return state(a).stage==1 end,20)
    check("Physical Continue routes fresh player to Level1",true)
    check("Other player remains socializing",state(b).stage==0 and workspace.ParallaxRooms:FindFirstChild("SharedStage0")~=nil)
    Q.final={a=state(a),b=state(b)}
end,debug.traceback)
Q.ok=ok;Q.error=not ok and issue or nil
T:EndTest(Q)
