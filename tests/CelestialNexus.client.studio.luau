-- Ephemeral QA driver. Only production input packets; never writes avatar poses.
local p=game.Players.LocalPlayer
local R=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxCelestialNexus).profile
local Q={checks={},phase="ready"};_G.NexusQA=Q
R.State.OnClientEvent:Connect(function(s) Q.state=s end)
R.SphereState.OnClientEvent:Connect(function(s) Q.sphere=s end)
local rpc=game.ReplicatedStorage:WaitForChild("NexusQA")
local function waitFor(name,fn,seconds)
    local deadline=os.clock()+(seconds or 8)
    repeat if fn() then return end;task.wait(.05) until os.clock()>deadline
    error(name.." timed out")
end
function Q.sample() return rpc:InvokeServer("sample") end
local function check(name,ok,detail)
    table.insert(Q.checks,{name=name,passed=ok==true,detail=detail});assert(ok,name..": "..tostring(detail))
end
function Q.pos() return Q.sample().position end
local function move(delta,up)
    local f=Camera.direction(Q.sphere.frame,level,Vector2.yAxis,up)
    R.Action:FireServer("GravityMove",Vector3.new(delta:Dot(f:Cross(up)),0,delta:Dot(f)))
end
function Q.walk(target,up,tolerance)
    up=up or Q.sphere.up;local initial=p.Character;local deadline=os.clock()+24
    repeat
        assert(p.Character==initial and p.Character.Humanoid.Health>0,"Unexpected respawn")
        local d=target-Q.pos();d-=up*d:Dot(up)
        if d.Magnitude<(tolerance or .65) then break end
        move(d.Unit*math.min(1,d.Magnitude/6),up);task.wait(.08)
    until os.clock()>deadline
    R.Action:FireServer("StopMotion");task.wait(.25)
    local d=target-Q.pos();d-=up*d:Dot(up)
    check("Walk "..tostring(target),d.Magnitude<1.8,tostring(Q.pos()))
end
function Q.rotate(target)
    task.wait(.4)
    local from=Q.sphere.frame;local epoch,seq=Q.sphere.epoch,Q.sphere.sequence
    local function packet(action,frame)
        seq+=1;R.Action:FireServer("Sphere",{action=action,frame=frame,epoch=epoch,sequence=seq})
        waitFor(action,function()return Q.sphere.epoch==epoch and Q.sphere.sequence>=seq end,2)
        task.wait(.05)
    end
    packet("Begin",from)
    for i=1,15 do packet("Update",from:Lerp(target,i/15):Orthonormalize()) end
    packet("End",target)
    waitFor("Gravity rebase",function()return Q.sphere.up:Dot(target.UpVector)>.999 end)
end
function Q.surfaces()
    Q.phase="surfaces"
    Q.walk(Vector3.new(-35,0,35),Vector3.yAxis)
    check("Floor support",Q.sample().surface=="Floor",Q.sample().surface)
    for i=0,7 do
        local a=i*math.pi/4
        local outward=Vector3.new(math.sin(a),0,-math.cos(a))
        local tangent=Vector3.new(math.cos(a),0,math.sin(a))
        local up=-outward
        Q.rotate(CFrame.fromMatrix(Vector3.zero,tangent,up,-Vector3.yAxis))
        task.wait(2)
        -- Stay clear of the Continue volume and the wall's central furniture.
        Q.walk(outward*117.3+Vector3.new(0,65,0)-tangent*25,up)
        Q.walk(outward*117.3+Vector3.new(0,78,0)-tangent*25,up)
        local sample=Q.sample()
        check("Wall"..(i+1).." physical support",sample.surface=="Wall"..(i+1),sample.surface)
    end
    Q.rotate(CFrame.Angles(math.pi,0,0));task.wait(2)
    Q.walk(Vector3.new(-30,197.3,30),-Vector3.yAxis)
    Q.walk(Vector3.new(30,197.3,30),-Vector3.yAxis)
    check("Ceiling support",Q.sample().surface=="Ceiling",Q.sample().surface)
    Q.rotate(CFrame.identity);task.wait(2)
    Q.walk(Vector3.new(30,0,30),Vector3.yAxis)
    check("Return to floor",Q.sample().surface=="Floor",Q.sample().surface)
    Q.phase="surfaces-passed"
end
function Q.continue()
    Q.phase="continue"
    Q.walk(Vector3.new(0,0,-82),Vector3.yAxis)
    local deadline=os.clock()+4
    repeat move(-Vector3.zAxis,Vector3.yAxis);task.wait(.08) until Q.state.stage~=0 or os.clock()>deadline
    R.Action:FireServer("StopMotion")
    check("Physical Continue entry",Q.state.stage~=0,Q.state.stage)
    Q.phase="continued"
end
function Q.recreation()
    -- Reach the ceiling through normal sphere input, then use a clear run-up.
    local up=-Vector3.yAxis
    Q.rotate(CFrame.Angles(math.pi,0,0));task.wait(2)
    Q.walk(Vector3.new(55,197,30),up)
    Q.walk(Vector3.new(55,197,-25),up)
    Q.walk(Vector3.new(20,197,-25),up)
    local function drive()
        local f=Camera.direction(Q.sphere.frame,level,Vector2.yAxis,up)
        R.Action:FireServer("GravityMove",Vector3.new(Vector3.zAxis:Dot(f:Cross(up)),0,Vector3.zAxis:Dot(f)))
    end
    local function runJump(launchZ,landZ)
        local deadline=os.clock()+3
        repeat drive();task.wait(.04) until Q.pos().Z>launchZ or os.clock()>deadline
        R.Action:FireServer("MoveJump");deadline=os.clock()+1
        repeat drive();task.wait(.04) until Q.pos().Z>landZ or os.clock()>deadline
        R.Action:FireServer("StopMotion");task.wait(.7)
    end
    runJump(-18,-10.2)
    check("Ceiling stepping stone jump",Q.sample().surface=="Step1",Q.sample().surface)
    Q.walk(Vector3.new(28,197,-5),up);task.wait(.5)
    runJump(-.5,9)
    Q.walk(Vector3.new(28,195.4,20),up)
    check("Ceiling narrow beam traversal",Q.sample().surface=="BalanceBeam",Q.sample().surface)
    check("Optional recreation is nonlethal",Q.sample().health==100)
    Q.phase="recreation-passed"
end
function Q.furniture()
    for _,v in {Vector3.new(-62,0,65),Vector3.new(-56.7,0,60),Vector3.new(-56.7,0,42),
        Vector3.new(-56.7,0,24),Vector3.new(-67.3,0,24),Vector3.new(-67.3,0,42),Vector3.new(-67.3,0,60)} do
        Q.walk(v,Vector3.yAxis)
    end
    check("Lounge aisles remain walkable",Q.sample().health==100 and Q.sample().surface=="Floor")
    Q.phase="furniture-passed"
end
function Q.run(name)
    Q.result=nil
    task.spawn(function()local ok,err=xpcall(Q[name],debug.traceback);Q.result={ok=ok,error=not ok and err or nil};if not ok then Q.phase="failed" end end)
end
R.Action:FireServer("Sync")
waitFor("Initial state",function()return Q.state and Q.sphere end,25)
Q.phase="ready"

