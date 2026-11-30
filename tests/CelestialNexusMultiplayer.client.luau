-- Append after CelestialNexus.client.studio.luau in an ephemeral LocalScript.
local Q=_G.NexusQA
local p=game.Players.LocalPlayer
local R=game.ReplicatedStorage.ParallaxRemotes
R.ControlSync.OnClientEvent:Connect(function(event,payload)
    if event=="WatchStarted" then Q.watching=payload.partnerId
    elseif event=="WatchStopped" then Q.watching=nil
    elseif event=="Started" then Q.role=payload.role
    elseif event=="Stopped" then Q.role=nil end
end)
function Q.wall()
    Q.walk(Vector3.new(-35,0,35),Vector3.yAxis)
    Q.rotate(CFrame.Angles(math.pi/2,0,0));task.wait(2)
    Q.walk(Vector3.new(-25,65,-117.3),Vector3.zAxis)
    assert(Q.sample().surface=="Wall1");Q.phase="wall-ready"
end
game.ReplicatedStorage.NexusQA.OnClientInvoke=function(action,value)
    if action=="control" then R.ControlSync:FireServer(value.action,value.id);return true end
    if action=="action" then R.Action:FireServer(value.action,value.id);return true end
    if action=="wall" then Q.run("wall");return true end
    if action=="continue" then Q.run("continue");return true end
    if action=="state" then
        local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
        local room=workspace.ParallaxRooms:FindFirstChild("SharedStage0")
        return {stage=p.leaderstats.Level.Value,iq=p.leaderstats.IQ.Value,
            up=root and root:GetAttribute("ParallaxContinuousUp"),
            frame=Q.sphere and Q.sphere.frame,epoch=Q.sphere and Q.sphere.epoch,
            phase=Q.phase,result=Q.result,pose=workspace.CurrentCamera.CFrame,fov=workspace.CurrentCamera.FieldOfView,
            watching=Q.watching,role=Q.role,health=c and c.Humanoid.Health,
            released=p:GetAttribute("ParallaxJoinGateReleased"),
            furthest=Q.state and Q.state.progression and Q.state.progression.furthest,
            sign=room and room.Architecture.ContinueSign.Lettering.Text.Text}
    end
end
game.ReplicatedStorage.NexusQA:InvokeServer("ready")
