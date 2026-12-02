-- Actual single-client contact physics, setup fixtures as documented in network suite.
local probe=game.ServerStorage.NexusContactProbe
local rpc=game.ReplicatedStorage.NexusContactQA
local result={checks={},observations={}}
_G.NexusContactSingle=result
local function check(name,ok,detail)table.insert(result.checks,{name=name,passed=ok==true,detail=detail});assert(ok,name)end
local function waitFor(fn,seconds)local t=os.clock()+(seconds or 5);repeat if fn()then return true end;task.wait(.05)until os.clock()>t;return false end
task.spawn(function()
    local ok,err=xpcall(function()
        local p=game.Players:GetPlayers()[1]
        assert(waitFor(function()return p:GetAttribute("ParallaxJoinGateReleased")end,35))
        local function command(a,arg)arg=arg or {};arg.player=p.Name;return probe:Invoke(a,arg)end
        local function state()return command("snapshot")end
        local function call(a,arg)return rpc:InvokeClient(p,a,arg)end
        local initial=state();check("Nexus spawn",initial.stage==0)
        command("isolated")
        local axes={Vector3.xAxis,-Vector3.xAxis,Vector3.yAxis,-Vector3.yAxis,Vector3.zAxis,-Vector3.zAxis}
        local speeds={16,60,140,240,80,110}
        for i,axis in axes do
            command("setup",{face="Isolated",axis=axis,speed=speeds[i],frame=CFrame.Angles(math.pi/2,0,0)})
            check("Contact direction "..i.." speed "..speeds[i],waitFor(function()return state().seated end))
            task.wait(.8);local s=state();result.observations["direction"..i]=s
            check("Gravity alignment "..i,s.up:Dot(Vector3.yAxis)>.999 and s.health==100 and not s.anchored)
            if i==1 then
                command("guard");call("jump");task.wait(.35)
                s=state();check("Jump stands inside region",not s.seated and s.collision)
                check("Guard remains inside region",s.guard)
                task.wait(.45);command("leaveRegion")
                check("Leaving region rearms",waitFor(function()return not state().guard end))
            else call("jump");check("Jump stands "..i,waitFor(function()return not state().seated end))end
        end
        command("nearMiss");task.wait(.3);check("Near miss outside region",not state().seated)
        for _,case in {{"Floor",Vector3.yAxis},{"Wall1",Vector3.zAxis},{"Ceiling",-Vector3.yAxis}}do
            command("setup",{face=case[1],axis=Vector3.yAxis,speed=110,frame=CFrame.Angles(0,0,math.pi/2)})
            check(case[1].." furniture falling contact",waitFor(function()return state().seated end));task.wait(1)
            local s=state();local client=call("state");result.observations[case[1]]={server=s,client=client}
            check(case[1].." aligned actual sit animation",s.up:Dot(case[2])>.999 and client.weight>.9 and math.abs(client.legDot)<.4)
            call("jump");check(case[1].." jump restores collision",waitFor(function()local x=state();return not x.seated and x.collision and x.up:Dot(case[2])>.999 end))
        end
        command("setup",{face="Ceiling",speed=110})
        assert(waitFor(function()return state().seated end));command("die")
        check("Seated death and respawn",waitFor(function()local s=state();return not s.seated and s.health==100 and s.collision and s.up:Dot(Vector3.yAxis)>.999 end,12))
        command("setup",{face="Floor",speed=40});assert(waitFor(function()return state().seated end))
        call("select",1);check("Seated Level1 selection",waitFor(function()local s=state();return s.stage==1 and not s.seated and s.collision end))
        task.wait(.7);call("return");check("Nexus selector return",waitFor(function()return state().stage==0 end))
        task.wait(.7);call("select",9);task.wait(.3);check("Locked level rejected",state().stage==0)
        command("pose",{pose=CFrame.new(-720,3,-83)})
        call("move",{direction=-Vector3.zAxis,seconds=1.4});check("Physical Continue to Level1",waitFor(function()return state().stage==1 end))
        check("No seating IQ grants",state().iq==initial.iq)
        command("cleanup")
    end,debug.traceback)
    result.ok=ok;result.error=not ok and err or nil;result.done=true
end)
return "Single-client integration checks started"
