-- Temporary Studio server fixture, not Rojo mapped. Auto-ends within 50 seconds.
if not game:GetService("RunService"):IsStudio() then return end
local service=game:GetService("StudioTestService")
local players=game:GetService("Players")
local remote=Instance.new("RemoteEvent")
remote.Name,remote.Parent="Mon2MultiplayerTest",game.ReplicatedStorage
local reports,rotated,observed,respawned={},{},{},{}
remote.OnServerEvent:Connect(function(player,event,data)
    if event=="Ready" then reports[player]=data
    elseif event=="Rotated" then rotated[player]=data
    elseif event=="Observed" then observed[player]=data
    elseif event=="Respawned" then respawned[player]=data
    elseif event=="Failure" then reports.failure=tostring(data) end
end)
local ended=false
local function finish(data)
    if ended then return end
    ended=true
    service:EndTest(data)
end
task.delay(50,function() finish({ok=false,issue="Multiplayer test watchdog"}) end)
local function waitFor(label,fn,timeout)
    local deadline=os.clock()+(timeout or 10)
    repeat
        if reports.failure then error(reports.failure) end
        if fn() then return end
        task.wait()
    until os.clock()>deadline
    error(label.." timed out")
end
local ok,result=xpcall(function()
    waitFor("two clients",function() return #players:GetPlayers()>=2 end,25)
    local pair=players:GetPlayers();table.sort(pair,function(a,b) return a.UserId<b.UserId end)
    local a,b=pair[1],pair[2]
    a:SetAttribute("Mon2TestCoil","Speed");b:SetAttribute("Mon2TestCoil","Jump")
    waitFor("both coils equipped",function() return reports[a] and reports[b] end,20)
    assert(a.Character.Humanoid.WalkSpeed==24 and a.Character.Humanoid.JumpPower==50)
    assert(b.Character.Humanoid.WalkSpeed==16 and b.Character.Humanoid.JumpPower==60)
    remote:FireClient(a,"Rotate")
    waitFor("independent rotation",function() return rotated[a] end,10)
    assert(a.Character.HumanoidRootPart:GetAttribute("ParallaxContinuousUp"):Dot(-Vector3.xAxis)>.99)
    assert(b.Character.HumanoidRootPart:GetAttribute("ParallaxContinuousUp"):Dot(Vector3.yAxis)>.99)
    remote:FireClient(b,"Observe")
    waitFor("other camera",function() return observed[b] end)
    assert(observed[b].cameraDot>.999,"Other client's POV changed")
    local collision=game:GetService("PhysicsService"):CollisionGroupsAreCollidable(a.Character.HumanoidRootPart.CollisionGroup,b.Character.HumanoidRootPart.CollisionGroup)
    assert(not collision,"Avatars collide")
    a:LoadCharacter()
    task.wait(.8)
    remote:FireClient(a,"Reequip")
    waitFor("respawn coil",function() return respawned[a] end)
    assert(respawned[a].expiry==reports[a].expiry,"Trial reset on respawn")
    assert(a.Character.Humanoid.WalkSpeed==24 and b.Character.Humanoid.WalkSpeed==16)
    assert(b.Character.Humanoid.JumpPower==60 and b.Character:FindFirstChild("Jump Coil"))
    return {ok=true,players=2,speedCoil={speed=24,jump=50},jumpCoil={speed=16,jump=60},
        independentGravity=true,otherCameraDot=observed[b].cameraDot,noncolliding=true,respawnExpiryUnchanged=true,otherCoilUnaffected=true}
end,debug.traceback)
local names={};for _,p in players:GetPlayers() do table.insert(names,{name=p.Name,userId=p.UserId}) end
finish(ok and result or {ok=false,issue=result,connected=names})
