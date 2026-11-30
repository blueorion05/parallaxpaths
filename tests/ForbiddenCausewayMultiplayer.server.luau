-- Temporary two-player memory fixture. Install only for StudioTestService.
local T=game:GetService("StudioTestService")
local RPC=game.ReplicatedStorage.ForbiddenCausewayQA
local Q={checks={}};local ready={}
RPC.OnServerInvoke=function(p,action)
    if action=="Ready" then ready[p]=true;return true end
    if action=="Position" then
        local room=workspace.ParallaxRooms:FindFirstChild("SharedStage9")
        local offset=room and room.StartPad.Position-Vector3.new(0,.3,-73) or Vector3.zero
        return p.Character.HumanoidRootPart.Position-offset
    end
end
local function check(name,condition)
    table.insert(Q.checks,{name=name,passed=condition==true});assert(condition,name)
end
local function waitFor(name,fn,seconds)
    local deadline=os.clock()+(seconds or 85)
    repeat if fn() then return end;task.wait(.15) until os.clock()>deadline
    error(name.." timed out")
end
task.delay(235,function()T:EndTest({timeout=true,partial=Q})end)
local ok,issue=xpcall(function()
    waitFor("players",function()return #game.Players:GetPlayers()==2 end,30)
    local a,b=table.unpack(game.Players:GetPlayers())
    waitFor("both fixtures",function()return ready[a] and ready[b] end,45)
    local function state(p)return RPC:InvokeClient(p,"state")end
    local initialA,initialB=state(a),state(b)
    check("both fresh Stage9; private bridges inactive",initialA.stage==9 and initialB.stage==9 and initialA.mask==0 and initialB.mask==0)
    local firstCharacter=a.Character
    local deathHazard
    local observe=game:GetService("RunService").PostSimulation:Connect(function()
        if firstCharacter.Parent then
            local root=firstCharacter:FindFirstChild("HumanoidRootPart")
            if root and root:GetAttribute("ParallaxLastHazard") then deathHazard=root:GetAttribute("ParallaxLastHazard") end
        end
    end)
    RPC:InvokeClient(a,"death")
    waitFor("A hazard respawn",function()return a.Character~=firstCharacter and a.Character and a.Character:FindFirstChild("ParallaxGravityBody") end,20)
    task.wait(1);observe:Disconnect()
    local afterDeathB=state(b)
    Q.death={hazard=deathHazard,state=state(a),respawned=a.Character~=firstCharacter}
    check("walking hazard kills and respawns A",deathHazard=="CorruptedStrip1" and state(a).spawn)
    check("B survives A death without changed frame or IQ",b.Character.Humanoid.Health==100 and afterDeathB.frame==initialB.frame and afterDeathB.iq==initialB.iq and afterDeathB.stage==9)
    RPC:InvokeClient(a,"run")
    waitFor("A optical alignment",function()
        local s=state(a);if s.result and not s.result.ok and s.phase=="failed" then error(s.result.result) end
        return s.phase=="aligned"
    end)
    local alignedA,unchangedB=state(a),state(b)
    check("A optical collision mask independent from B",alignedA.mask==1 and unchangedB.mask==0 and unchangedB.frame==initialB.frame)
    Q.aligned={a=alignedA,b=unchangedB}
    RPC:InvokeClient(a,"release")
    waitFor("A completion waiting",function()local s=state(a);if s.result and not s.result.ok then error(s.result.result) end;return s.stage==0 and s.result and s.result.ok end,35)
    check("A physical route completion and waiting",state(a).stage==0)
    check("B retains Stage9 and score",state(b).stage==9 and state(b).iq==initialB.iq)
    RPC:InvokeClient(b,"run")
    waitFor("B optical alignment",function()local s=state(b);if s.phase=="failed" then error(s.result.result) end;return s.phase=="aligned" end)
    RPC:InvokeClient(b,"release")
    waitFor("B completion waiting",function()local s=state(b);if s.result and not s.result.ok then error(s.result.result) end;return s.stage==0 and s.result and s.result.ok end,35)
    check("B independent physical route completion and waiting",state(b).stage==0)
    Q.final={a=state(a),b=state(b)}
end,debug.traceback)
Q.ok=ok;Q.error=not ok and issue or nil
T:EndTest(Q)
