-- Temporary real two-client fixture; never retained in the saved place.
local T=game:GetService("StudioTestService")
local RPC=game.ReplicatedStorage.FracturedStairwayQA
local result={checks={}}
local ready={}
local successor=require(game.ReplicatedStorage.ParallaxLevelRegistry)[9] and 9 or 0
RPC.OnServerInvoke=function(player,action) if action=="Ready" then ready[player]=true;return true end end
local function check(name,value)
    table.insert(result.checks,{name=name,passed=value==true});assert(value,name)
end
local function waitFor(name,fn,seconds)
    local deadline=os.clock()+(seconds or 60)
    repeat if fn() then return end;task.wait(.1) until os.clock()>deadline
    error(name.." timed out")
end
task.delay(170,function() T:EndTest({timeout=true,partial=result}) end)
local ok,err=xpcall(function()
    waitFor("two players",function() return #game.Players:GetPlayers()==2 end)
    local a,b=table.unpack(game.Players:GetPlayers())
    waitFor("both client fixtures ready",function() return ready[a] and ready[b] end,35)
    task.wait(1)
    local function state(p) return RPC:InvokeClient(p,"state") end
    local aa,bb=state(a),state(b)
    check("independent initial pitch55",aa.pitch==55 and bb.pitch==55)
    result.initial={a=aa,b=bb}
    waitFor("foreign model rendering ready",function()
        aa,bb=state(a),state(b)
        return aa.hidden==1 and bb.hidden==1 and not aa.shadow and not bb.shadow
    end,10)
    check("foreign stairs hidden",aa.hidden==1 and bb.hidden==1 and not aa.shadow and not bb.shadow)
    RPC:InvokeClient(a,"run")
    waitFor("A aligned",function() local s=state(a);if s.result and not s.result.ok then error(s.result.result) end;return s.pitch and s.pitch<.1 end)
    local afterA,afterB=state(a),state(b)
    check("A actual pitch independent of B",afterA.pitch<.1 and afterB.pitch==55)
    check("personal frames retained",afterA.frame==aa.frame and afterB.frame==bb.frame)
    waitFor("A finish",function() local s=state(a);if s.result and not s.result.ok then error(s.result.result) end;return s.result and s.result.ok end,80)
    check("A physical stairs jumps completion successor",state(a).stage==successor)
    local independent=state(b)
    check("B retains object level and reward",independent.stage==8 and independent.pitch==55 and independent.iq==bb.iq)
    RPC:InvokeClient(b,"run")
    waitFor("B finish",function() local s=state(b);if s.result and not s.result.ok then error(s.result.result) end;return s.result and s.result.ok end,80)
    check("B independently completes and transfers",state(b).stage==successor)
end,debug.traceback)
result.ok=ok;result.error=not ok and err or nil
T:EndTest(result)
