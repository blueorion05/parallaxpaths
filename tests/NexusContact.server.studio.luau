local Test=game:GetService("StudioTestService")
local probe=game.ServerStorage:WaitForChild("NexusContactProbe",40)
local rpc=game.ReplicatedStorage:WaitForChild("NexusContactQA",40)
local results={checks={},observations={},setup="Two actual network clients; controlled pose/velocity fixtures, production contact detector and jump/selection packets. Six-direction probes use an isolated noncolliding authored region; floor/wall/ceiling probes use actual furniture."}
local function check(name,ok,detail)table.insert(results.checks,{name=name,passed=ok==true,detail=detail});assert(ok,name)end
local function waitFor(fn,seconds)local endAt=os.clock()+(seconds or 5);repeat if fn()then return true end;task.wait(.05)until os.clock()>endAt;return false end
local function command(action,p,args)args=args or {};args.player=p.Name;return probe:Invoke(action,args)end
local function state(p)return command("snapshot",p)end
local function call(p,a,arg)return rpc:InvokeClient(p,a,arg)end
local function clean(v)if typeof(v)=="Vector3"or typeof(v)=="CFrame"or typeof(v)=="Color3"or typeof(v)=="Instance"then return tostring(v)elseif type(v)=="table"then local r={}for k,x in v do r[k]=clean(x)end;return r end;return v end
task.delay(360,function()Test:EndTest(clean({timeout=true,partial=results}))end)
task.spawn(function()
    local ok,err=xpcall(function()
        assert(waitFor(function()return probe:Invoke("ready")end,180),"Two clients ready")
        local a,b=game.Players:FindFirstChild("Player1"),game.Players:FindFirstChild("Player2")
        local initialA,initialB=state(a),state(b)
        check("Normal unnumbered Nexus spawns",initialA.stage==0 and initialB.stage==0)
        local prompts=0;for _,x in workspace.ParallaxRooms.SharedStage0:GetDescendants()do if x:IsA("ProximityPrompt")and x.Name=="SocialSeat"then prompts+=1 end end
        check("No manual seat prompts",prompts==0)
        probe:Invoke("isolated")
        local axes={Vector3.xAxis,-Vector3.xAxis,Vector3.yAxis,-Vector3.yAxis,Vector3.zAxis,-Vector3.zAxis}
        local speeds={16,60,140,240,80,110}
        for i,axis in axes do
            command("setup",a,{face="Isolated",axis=axis,speed=speeds[i],frame=CFrame.Angles(math.pi/2,0,0)})
            check("Contact direction "..i.." at "..speeds[i].." studs/s",waitFor(function()return state(a).seated end))
            task.wait(.8);local s=state(a)
            check("Contact aligns gravity "..i,s.up:Dot(Vector3.yAxis)>.999 and not s.anchored and s.health==100)
            results.observations["direction"..i]=s
            if i==1 then
                command("guard",a);call(a,"jump");task.wait(.35)
                local guarded=state(a)
                check("Jump stands while still in the seating region",not guarded.seated and guarded.collision)
                check("Exit guard remains until region is left",guarded.guard)
                task.wait(.45);command("leaveRegion",a)
                check("Leaving region rearms contact",waitFor(function()return not state(a).guard end))
            else call(a,"jump");check("Jump stands direction "..i,waitFor(function()return not state(a).seated end))end
        end
        command("nearMiss",a);task.wait(.3)
        check("Passing outside the seating region does not sit",not state(a).seated)
        command("setup",a,{face="Floor",axis=Vector3.yAxis,speed=95,frame=CFrame.Angles(0,0,math.pi/2)})
        check("Falling onto actual floor sofa seats",waitFor(function()return state(a).seated end));task.wait(1)
        local peer=call(b,"peer",a.UserId);results.observations.floorPeer=peer
        check("Floor sit animation replicates",peer.seated and peer.weight>.9 and math.abs(peer.legDot)<.4)
        check("Floor contact auto-aligns incoming sideways gravity",state(a).up:Dot(Vector3.yAxis)>.999)
        local aSeat=state(a).anchor
        command("setup",b,{face="Floor",axis=Vector3.yAxis,speed=40})
        task.wait(.6)
        check("Occupied place is not double claimed",not state(b).seated and state(a).anchor==aSeat)
        command("setup",b,{face="Wall1",axis=Vector3.yAxis,speed=85,frame=CFrame.identity})
        check("Wall bench captures floor-gravity arrival",waitFor(function()return state(b).seated end));task.wait(1)
        peer=call(a,"peer",b.UserId);results.observations.wallPeer=peer
        check("Wall sit and orientation replicate",peer.seated and peer.weight>.9 and peer.up:Dot(Vector3.zAxis)>.999)
        check("Friends keep independent gravity",state(a).up:Dot(Vector3.yAxis)>.999 and state(b).up:Dot(Vector3.zAxis)>.999)
        call(b,"jump");check("Sideways jump stands with collision",waitFor(function()local s=state(b);return not s.seated and s.collision end))
        command("setup",b,{face="Ceiling",axis=Vector3.yAxis,speed=110,frame=CFrame.identity})
        check("Ceiling contact captures opposite gravity",waitFor(function()return state(b).seated end));task.wait(1)
        peer=call(a,"peer",b.UserId);results.observations.ceilingPeer=peer
        check("Ceiling sit and orientation replicate",peer.seated and peer.weight>.9 and peer.up:Dot(-Vector3.yAxis)>.999)
        call(b,"jump");check("Ceiling jump stands with ceiling gravity",waitFor(function()local s=state(b);return not s.seated and s.collision and s.up:Dot(-Vector3.yAxis)>.999 end))
        command("setup",b,{face="Ceiling",speed=110})
        assert(waitFor(function()return state(b).seated end));command("die",b)
        check("Seated death clears claim and respawns",waitFor(function()local s=state(b);return not s.seated and s.health==100 and s.collision and s.up:Dot(Vector3.yAxis)>.999 end,12))
        call(a,"select",1)
        check("Level selection cleans up seating",waitFor(function()local s=state(a);return s.stage==1 and not s.seated and s.collision end))
        task.wait(.7);call(a,"return");check("Existing selector returns to Nexus",waitFor(function()return state(a).stage==0 end))
        task.wait(.7);call(a,"select",9);task.wait(.3)
        check("Locked playable access remains denied",state(a).stage==0)
        command("pose",a,{pose=CFrame.new(-720,3,-83)})
        call(a,"move",{direction=-Vector3.zAxis,seconds=1.4})
        check("Physical Continue loads unlocked Level1",waitFor(function()return state(a).stage==1 end))
        check("Social seats grant no IQ",state(a).iq==initialA.iq and state(b).iq==initialB.iq)
        probe:Invoke("cleanup")
    end,debug.traceback)
    results.ok=ok;results.error=not ok and err or nil
    Test:EndTest(clean(results))
end)
