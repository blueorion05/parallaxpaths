-- Real physics entry with staged starting poses; no direct role grants.
local P=game.Players;local probe=game.ServerStorage.ParallaxDuo003Test
local old=game.ServerStorage.ParallaxDuo002Test;local remote=game.ReplicatedStorage.ParallaxDuo002Client
local results={kind="Two real clients; staged approach poses plus production movement",checks={},approaches={}}
local function check(name,passed,detail)table.insert(results.checks,{name=name,passed=passed==true,detail=detail});print("[Duo003 pods]",name,passed)end
local function state()return probe:Invoke("state")end
local function call(p,a,v)return remote:InvokeClient(p,a,v)end
local function await(fn,seconds)local untilAt=os.clock()+(seconds or 8);repeat if fn()then return true end;task.wait(.1)until os.clock()>untilAt;return false end
local ok,issue=xpcall(function()
    local a,b=P.Player1,P.Player2
    local frames={{"floor",CFrame.identity},{"wall",CFrame.Angles(0,0,-math.pi/2)},{"ceiling",CFrame.Angles(math.pi,0,0)},{"diagonal",CFrame.Angles(0,0,math.pi/4)}}
    for _,entry in frames do
        local name,frame=entry[1],entry[2]
        assert(await(function()return a.Character and a.Character:FindFirstChild("HumanoidRootPart")and a.Character:FindFirstChildOfClass("Humanoid").Health>0 end))
        local setup=probe:Invoke("approach",{player=a.Name,frame=frame,ceiling=name=="ceiling",offset=name=="diagonal"and Vector3.new(0,4,-4.4)or nil})
        call(a,"walk",{target=setup.target,seconds=.65})
        local acquired=await(function()local s=state();return s.reservations.Player1 and s.reservations.Player1.ready end,7)
        local s=state();local d=s.players.Player1
        check(name.." physical entry reserves role",acquired)
        check(name.." upright constrained waiting pose",acquired and d.up:Dot(Vector3.yAxis)>.995 and d.rootUp:Dot(Vector3.yAxis)>.99 and not d.anchored and not d.bodyCollision and d.capture=="Waiting")
        local ui=call(a,"inspect003");check(name.." Duo UI mode owns hidden Solo controls",ui.mode and ui.socialSuppressed and not ui.hidden.Sync.interactable and not ui.hidden.Hint.interactable and not ui.hidden.QuickSkip.interactable)
        results.approaches[name]={setup=setup,waiting=d,ui=ui}
        call(a,"socialPopup003",b.UserId);task.wait(.15)
        check(name.." incoming invitation discarded",call(a,"inspect003").queue==0 and not call(a,"inspect003").incoming)
        local exitAt=os.clock();call(a,"leave")
        local restored=await(function()local s=state();return not s.reservations.Player1 and not s.players.Player1.capture and s.players.Player1.bodyCollision and s.players.Player1.motor end,8)
        local normal=state().players.Player1
        check(name.." Exit restores upright Solo body",restored and normal.up:Dot(Vector3.yAxis)>.99 and not normal.anchored)
        check(name.." Exit uses the nearby apron without fallback",os.clock()-exitAt<2.5 and (normal.position-setup.pod).Magnitude<14)
        check(name.." normal UI restored without stale invitations",not call(a,"inspect003").mode and call(a,"inspect003").queue==0)
        task.wait(2.6)
    end
    probe:Invoke("approach",{player=a.Name,offset=Vector3.new(0,16,0),velocity=Vector3.zero});task.wait(.7)
    check("passing above the roof never reserves",state().reservations.Player1==nil)
    probe:Invoke("approach",{player=a.Name,offset=Vector3.new(0,3.4,-9),velocity=Vector3.zero});task.wait(.5)
    check("proximity outside the doorway never reserves",state().reservations.Player1==nil)
    local setup=probe:Invoke("approach",{player=a.Name});call(a,"walk",{target=setup.target,seconds=.65});assert(await(function()return state().reservations.Player1~=nil end))
    old:Invoke("pod",{player=b.Name,role="Pilot"});task.wait(.3)
    check("same-pod contention preserves first occupant",state().reservations.Player1~=nil and state().reservations.Player2==nil)
    old:Invoke("pose",{player=b.Name,pose=CFrame.new(-720,4,42),reset=true})
    old:Invoke("pod",{player=b.Name,role="Pathfinder"});assert(await(function()local r=state().reservations.Player2;return r and r.ready end))
    call(b,"leave");task.wait(3.3)
    check("Exit cancels the countdown",next(state().members)==nil and state().reservations.Player1~=nil)
    call(a,"leave");assert(await(function()return not state().players.Player1.capture end));task.wait(2.6)
    local interrupted=probe:Invoke("approach",{player=a.Name,frame=CFrame.Angles(math.pi,0,0),ceiling=true})
    task.spawn(function()call(a,"walk",{target=interrupted.target,seconds=.65})end)
    assert(await(function()return state().reservations.Player1~=nil end,2));old:Invoke("kill",{player=a.Name})
    check("death during entry releases containment",await(function()local s=state();return not s.reservations.Player1 and not s.players.Player1.capture end,5))
    task.wait(2)
end,debug.traceback)
if not ok then results.error=tostring(issue)end;results.passed=ok
for _,v in results.checks do if not v.passed then results.passed=false end end
workspace:SetAttribute("Duo003Pods",game.HttpService:JSONEncode(results))
