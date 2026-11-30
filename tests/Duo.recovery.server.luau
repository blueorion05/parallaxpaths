-- Additional real-client lifecycle checks; use the same ephemeral fixtures.
local Players=game.Players
local Test=game:GetService("StudioTestService")
local probe=game.ServerStorage:WaitForChild("ParallaxDuoTest",30)
local remote=game.ReplicatedStorage:WaitForChild("ParallaxDuoTestClient",30)
local results={kind="two real network clients; scripted lifecycle triggers",checks={}}
local function check(name,ok,detail)
    table.insert(results.checks,{name=name,passed=ok==true,detail=detail})
    print("[PP-DUO-001 recovery]",name,ok,detail)
end
local function state() return probe:Invoke("snapshot") end
local function call(p,action,value) return remote:InvokeClient(p,action,value) end
task.delay(150,function() Test:EndTest({error="Recovery timeout",partial=results}) end)
local ok,issue=xpcall(function()
    repeat task.wait(.2) until #Players:GetPlayers()==2
    local a,b=Players.Player1,Players.Player2
    repeat task.wait(.2) until a:GetAttribute("ParallaxJoinGateReleased") and b:GetAttribute("ParallaxJoinGateReleased")
    local function pair()
        probe:Invoke("setup",{player=a.Name,role="Pilot"});probe:Invoke("setup",{player=b.Name,role="Pathfinder"})
        assert(probe:Invoke("reserve",{player=a.Name,role="Pilot"}));assert(probe:Invoke("reserve",{player=b.Name,role="Pathfinder"}))
        task.wait(3.7);assert(state().members[a.Name],"Pair did not start")
    end
    local function restored()
        local s=state()
        return next(s.members)==nil and s.players[a.Name].stage==0 and s.players[b.Name].stage==0
            and not s.players[a.Name].anchored and not s.players[b.Name].anchored
    end
    pair();call(a,"raw",{action="ReturnToStart"});task.wait(.5)
    check("Return to Start safely ends both grants",restored())
    pair();call(b,"raw",{action="SelectLevel",value=1});task.wait(.5)
    check("replay safely ends both grants",restored())
    pair();local old=b.Character;b:LoadCharacter();task.wait(2)
    check("character replacement restores independent Solo",restored() and b.Character~=old)
    pair();call(a,"begin",Vector2.zero);task.wait(.2)
    call(a,"replaceController");task.wait(5)
    check("disabled controller triggers camera timeout cleanup",restored() and not call(b,"state").proxy)
    task.wait(2)
    local fresh=call(a,"state")
    check("replaced client restores Solo view without proxy",not fresh.session and not fresh.proxy and fresh.subject==a.UserId)
    pair();local count=state().audit.ended or 0
    task.spawn(function()call(a,"leave")end);task.spawn(function()call(b,"leave")end);task.wait(.7)
    check("simultaneous Leave is idempotent",restored() and state().audit.ended==count+1)
    check("post recovery own sphere control restored",call(a,"begin",Vector2.zero)==true)
    call(a,"finish",true);task.wait(.3)
    local start=b.Character.HumanoidRootPart.Position
    call(b,"move",{x=1,z=0,seconds=.4});task.wait(.2)
    check("post recovery own walking restored",(b.Character.HumanoidRootPart.Position-start).Magnitude>2)
end,debug.traceback)
if not ok then results.error=tostring(issue) end
results.passed=ok
for _,entry in results.checks do if not entry.passed then results.passed=false end end
Test:EndTest(results)
