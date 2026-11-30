-- Ephemeral Stage8 only. Real prompt, validated object packets and actual physics.
local p=game.Players.LocalPlayer
local R=game.ReplicatedStorage:WaitForChild("ParallaxRemotes")
for _,name in {"Action","State","SphereState","ObjectControl"} do R:WaitForChild(name) end
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[8]
local Q={jumps={}}
_G.FracturedStairwayQA=Q
R.SphereState.OnClientEvent:Connect(function(s) Q.sphere=s end)
R.State.OnClientEvent:Connect(function(s) Q.state=s end)
R.ObjectControl.OnClientEvent:Connect(function(s) Q.object=s end)
local function waitFor(name,fn,seconds)
    local deadline=os.clock()+(seconds or 5)
    repeat if fn() then return end;task.wait() until os.clock()>deadline
    error(name.." timed out")
end
R.Action:FireServer("Sync")
waitFor("Stage8",function()
    if Q.sphere and Q.sphere.stage==8 and Q.state then return true end
    R.Action:FireServer("Sync")
end,20)
local room=workspace.ParallaxRooms.SharedStage8
local offset=room.StartPad.Position-Vector3.new(4,8.3,-48)
local root=p.Character.HumanoidRootPart
local function pos() return root.Position-offset end
local function move(delta)
    local f=Camera.direction(Q.sphere.frame,level,Vector2.new(0,1),Vector3.yAxis)
    R.Action:FireServer("GravityMove",Vector3.new(delta:Dot(f:Cross(Vector3.yAxis)),0,delta:Dot(f)))
end
local function walk(x,z)
    local deadline=os.clock()+12
    repeat
        assert(root==p.Character.HumanoidRootPart and p.Character.Humanoid.Health>0,"Respawned")
        local delta=Vector3.new(x-pos().X,0,z-pos().Z)
        if delta.Magnitude<1 or Q.state.completed then break end
        move(delta.Unit*math.min(1,delta.Magnitude/4));task.wait(.065)
    until os.clock()>deadline
    R.Action:FireServer("StopMotion")
    assert((Vector3.new(x,0,z)-Vector3.new(pos().X,0,pos().Z)).Magnitude<1.5 or Q.state.completed,"Walk failed "..tostring(pos()))
end
local function jump(fromZ,toZ,top)
    walk(2,fromZ);task.wait(.2)
    local start=pos();local maxY=start.Y;local deadline=os.clock()+3
    R.Action:FireServer("MoveJump")
    repeat
        assert(root==p.Character.HumanoidRootPart,"Jump respawned")
        local delta=Vector3.new(2-pos().X,0,toZ-pos().Z)
        move(delta.Magnitude>.4 and delta.Unit or Vector3.zero)
        maxY=math.max(maxY,pos().Y);task.wait(.02)
        if pos().Z>=toZ-.35 then break end
    until os.clock()>deadline
    R.Action:FireServer("StopMotion");task.wait(.45)
    assert(pos().Y>top+1 and pos().Y<top+4 and pos().Z>=toZ-1,"Missed landing "..tostring(pos()))
    table.insert(Q.jumps,{from=tostring(start),landed=tostring(pos()),rise=maxY-start.Y})
end
function Q.run()
    local before=Q.sphere.frame
    walk(-6,-43)
    local prompt=room.CelestialRuins.GoldenObjectSphere.ObjectControlPrompt
    prompt:InputHoldBegin();task.wait(.1);prompt:InputHoldEnd()
    waitFor("gold control",function() return p:GetAttribute("ParallaxObjectControlActive") and Q.object end)
    local function packet(action,pitch)
        R.ObjectControl:FireServer({action=action,id=Q.object.id,epoch=Q.object.epoch,sequence=Q.object.sequence+100,angles={pitch=pitch or 0,yaw=0,roll=0}})
        task.wait(.12)
    end
    local initial=Q.object.angles.pitch
    packet("Begin",initial)
    for i=1,15 do packet("Update",initial*(1-i/15)) end
    packet("End",0)
    waitFor("aligned staircase",function() return math.abs(Q.object.angles.pitch)<.1 end)
    packet("Close")
    assert(Q.sphere.frame==before,"Personal sphere changed")
    Q.phase="stairs"
    walk(0,-30);walk(0,33)
    assert(pos().Y>26,"Did not ascend stairs")
    Q.phase="jumps"
    jump(39,45.5,26)
    jump(59.5,66.5,28)
    jump(80.5,87.5,30)
    jump(101.5,109,32)
    Q.phase="portal";walk(16,116);walk(16,126)
    waitFor("server completion",function() return Q.state.completed and Q.state.stage==8 end)
    Q.serverClear=true
    local successor=require(game.ReplicatedStorage.ParallaxLevelRegistry)[9] and 9 or 0
    waitFor("successor transfer",function() return Q.state.stage==successor end,7)
    assert(not table.find(Q.state.progression.completed,0))
    Q.waiting=successor==0;Q.phase="passed"
    return {serverClear=true,waiting=Q.waiting,successor=successor,jumps=Q.jumps,personalFramePreserved=true}
end
local function runAsync()
task.spawn(function()
    local ok,result=xpcall(Q.run,debug.traceback)
    R.Action:FireServer("StopMotion")
    Q.result={ok=ok,result=result};if not ok then Q.phase="failed" end
end)
end
local rpc=game.ReplicatedStorage:FindFirstChild("FracturedStairwayQA")
if rpc then
    rpc.OnClientInvoke=function(action)
        if action=="run" then runAsync();return true end
        local own,hidden,shadow
        for _,m in workspace.ParallaxObjectInstances:GetChildren() do
            if m:GetAttribute("ObjectOwnerId")==p.UserId then own=m
            else local part=m:FindFirstChild("StairTread0");if part then hidden=part.LocalTransparencyModifier;shadow=part.CastShadow end end
        end
        return {stage=Q.state.stage,pitch=own and own:GetAttribute("ObjectPitch"),frame=Q.sphere.frame,
            hidden=hidden,shadow=shadow,iq=p.leaderstats.IQ.Value,result=Q.result,phase=Q.phase}
    end
    rpc:InvokeServer("Ready")
else runAsync() end
return "Fractured Stairway physical traversal started"
