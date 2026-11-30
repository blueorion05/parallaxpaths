-- Studio ephemeral Stage9 only. Validated production packets and real physics.
local p=game.Players.LocalPlayer
local R=game.ReplicatedStorage:WaitForChild("ParallaxRemotes")
for _,n in {"Action","State","SphereState"} do R:WaitForChild(n) end
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[9]
local Q={jumps={},phase="ready"};_G.ForbiddenCausewayQA=Q
local rpc=game.ReplicatedStorage:FindFirstChild("ForbiddenCausewayQA")
local function checkpoint(name)
    Q.phase=name
    while Q.pauseAt==name do task.wait(.05) end
end
R.SphereState.OnClientEvent:Connect(function(s) Q.sphere=s end)
R.State.OnClientEvent:Connect(function(s) Q.state=s end)
local function waitFor(name,fn,seconds)
    local deadline=os.clock()+(seconds or 6)
    repeat if fn() then return end;task.wait() until os.clock()>deadline
    error(name.." timed out")
end
R.Action:FireServer("Sync")
waitFor("Stage9",function() R.Action:FireServer("Sync");return Q.sphere and Q.sphere.stage==9 and Q.state end,20)
local room=workspace.ParallaxRooms.SharedStage9
local offset=room.StartPad.Position-Vector3.new(0,.3,-73)
local function root() return p.Character.HumanoidRootPart end
function Q.pos()
    if rpc then return rpc:InvokeServer("Position") end
    return root().Position-offset
end
local function move(delta,up)
    local f=Camera.direction(Q.sphere.frame,level,Vector2.new(0,1),up)
    R.Action:FireServer("GravityMove",Vector3.new(delta:Dot(f:Cross(up)),0,delta:Dot(f)))
end
function Q.walk(target,up,tolerance)
    up=up or Vector3.yAxis
    local initial=root();local deadline=os.clock()+15
    repeat
        assert(root()==initial and p.Character.Humanoid.Health>0,"Traversal died")
        local d=target-Q.pos();d-=up*d:Dot(up)
        if d.Magnitude<(tolerance or .65) or Q.state.completed then break end
        move(d.Unit*math.min(1,d.Magnitude/8),up);task.wait(.08)
    until os.clock()>deadline
    R.Action:FireServer("StopMotion");task.wait(.25)
    local d=target-Q.pos();d-=up*d:Dot(up)
    assert(d.Magnitude<1.5 or Q.state.completed,"Walk failed "..tostring(Q.pos()))
end
function Q.rotate(target)
    task.wait(.4)
    local from=Q.sphere.frame
    local epoch,sequence=Q.sphere.epoch,Q.sphere.sequence
    local function packet(action,frame)
        sequence+=1
        R.Action:FireServer("Sphere",{action=action,frame=frame,epoch=epoch,sequence=sequence})
        waitFor(action,function() return Q.sphere.epoch==epoch and Q.sphere.sequence>=sequence end,2)
        task.wait(.08)
    end
    packet("Begin",from)
    for i=1,15 do packet("Update",from:Lerp(target,i/15):Orthonormalize()) end
    packet("End",target)
    waitFor("gravity",function() return root():GetAttribute("ParallaxContinuousUp"):Dot(target.UpVector)>.999 end)
end
function Q.jump(from,to,up)
    local heading=to-from;heading-=up*heading:Dot(up);heading=heading.Unit
    Q.walk(from-heading*7,up);task.wait(.5)
    -- Time the run-up using ordered packets; replicated root position trails
    -- the server-owned body enough to dispatch a late jump at hazard contact.
    local approach=os.clock()
    repeat move(heading,up);task.wait(.06) until os.clock()-approach>(rpc and .49 or .4)
    local initial=root();local start=Q.pos();local rise=0
    Q.jumpTrace={start=tostring(start),samples={}}
    R.Action:FireServer("MoveJump")
    local deadline=os.clock()+3
    repeat
        assert(root()==initial and p.Character.Humanoid.Health>0,"Jump died "..tostring(Q.pos()))
        local d=to-Q.pos();d-=up*d:Dot(up)
        if (Q.pos()-to):Dot(heading)>=-.4 then break end
        move(heading,up)
        rise=math.max(rise,(Q.pos()-start):Dot(up));task.wait(.065)
        table.insert(Q.jumpTrace.samples,{pos=tostring(Q.pos()),rise=rise,velocity=tostring(root().AssemblyLinearVelocity)})
    until os.clock()>deadline
    R.Action:FireServer("StopMotion");task.wait(.45)
    assert(p.Character.Humanoid.Health>0,"Landing died")
    table.insert(Q.jumps,{from=tostring(start),landed=tostring(Q.pos()),rise=rise})
end
function Q.run()
    Q.phase="floor"
    for _,z in {-48,-24,0} do Q.jump(Vector3.new(0,0,z-4),Vector3.new(0,0,z+5),Vector3.yAxis) end
    Q.walk(Vector3.new(0,0,14))
    Q.phase="wall"
    local wallUp=-Vector3.zAxis
    Q.rotate(CFrame.Angles(-math.pi/2,0,0));task.wait(.8)
    Q.jump(Vector3.new(0,18,18),Vector3.new(0,27,18),wallUp)
    checkpoint("sideways-cleared")
    Q.walk(Vector3.new(0,37,18),wallUp)
    Q.phase="crest"
    Q.rotate(CFrame.Angles(-math.pi/4,0,0))
    Q.walk(Vector3.new(0,44.5,19.8),Vector3.new(0,1,-1).Unit)
    Q.rotate(CFrame.identity)
    Q.walk(Vector3.new(0,43,34));task.wait(.5)
    Q.phase="optics"
    Q.rotate(CFrame.Angles(0,math.rad(91),0))
    waitFor("optical bridge",function() return Q.sphere.active[1] end)
    checkpoint("aligned")
    Q.walk(Vector3.new(0,43,46));Q.walk(Vector3.new(8,43,70))
    Q.phase="goal";Q.walk(Vector3.new(12,43,91));Q.walk(Vector3.new(12,43,98))
    waitFor("server clear",function() return Q.state.completed and Q.state.stage==9 end)
    Q.serverClear=true
    waitFor("waiting",function() return Q.state.stage==0 end,8)
    assert(not table.find(Q.state.progression.completed,0))
    Q.waiting=true;Q.phase="passed"
    return {serverClear=true,waiting=true,jumps=Q.jumps}
end
function Q.start(action)
    Q.result=nil
    task.spawn(function()
        local ok,result=xpcall(action or Q.run,debug.traceback)
        R.Action:FireServer("StopMotion");Q.result={ok=ok,result=result}
        if not ok then Q.phase="failed" end
    end)
end
if rpc then
    rpc.OnClientInvoke=function(action)
        if action=="run" then Q.pauseAt="aligned";Q.start();return true end
        if action=="release" then Q.pauseAt=nil;return true end
        if action=="death" then
            Q.start(function() Q.walk(Vector3.new(0,0,-48)) end)
            return true
        end
        local character=p.Character
        return {stage=Q.state.stage,frame=Q.sphere.frame,mask=Q.sphere.mask,phase=Q.phase,result=Q.result,
            position=tostring(Q.pos()),character=tostring(character),health=character.Humanoid.Health,
            spawn=math.abs(Q.pos().X)<4 and math.abs(Q.pos().Z+73)<1 and math.abs(Q.pos().Y-2.65)<1,
            iq=p.leaderstats.IQ.Value}
    end
    rpc:InvokeServer("Ready")
end
return "Forbidden Causeway QA ready"
