-- Ephemeral real-client observer and production input, no seating remote.
local Players=game:GetService("Players")
local p=Players.LocalPlayer
local R=game.ReplicatedStorage.ParallaxRemotes
local rpc=game.ReplicatedStorage:WaitForChild("NexusContactQA",40)
local snapshot
R.SphereState.OnClientEvent:Connect(function(s)if s.subjectId==p.UserId then snapshot=s end end)
local function inspect(subject)
    local c=subject.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
    local clip=c and c:FindFirstChild("Animate")and c.Animate:FindFirstChild("sit")
    clip=clip and clip:FindFirstChildWhichIsA("Animation",true)
    local weight=0
    if c and c:FindFirstChild("Humanoid")and c.Humanoid:FindFirstChild("Animator")then
        for _,t in c.Humanoid.Animator:GetPlayingAnimationTracks()do
            if clip and t.Animation and t.Animation.AnimationId:match("(%d+)%D*$")==clip.AnimationId:match("(%d+)%D*$")then weight=math.max(weight,t.WeightCurrent)end
        end
    end
    local leg=c and c:FindFirstChild("LeftUpperLeg")
    local up=root and root:GetAttribute("ParallaxContinuousUp")
    local trim
    local f=c and c:FindFirstChild("ParallaxSeatFurniture")
    if f and f.Value then for _,a in f.Value:GetDescendants()do if a:GetAttribute("OccupantUserId")==subject.UserId and a:FindFirstChild("SeatTrim")then trim=a.SeatTrim.Value.Color end end end
    return {seated=c and c:GetAttribute("ParallaxSeated")==true,phase=c and c:GetAttribute("ParallaxSeatPhase"),
        weight=weight,legDot=leg and up and leg.CFrame.UpVector:Dot(up),up=up,trim=trim,
        position=root and root.Position,pose=workspace.CurrentCamera.CFrame,frame=snapshot and snapshot.frame}
end
rpc.OnClientInvoke=function(action,arg)
    if action=="state"then return inspect(p)
    elseif action=="peer"then return inspect(Players:GetPlayerByUserId(arg))
    elseif action=="jump"then R.Action:FireServer("MoveJump")
    elseif action=="select"then R.Action:FireServer("SelectLevel",arg)
    elseif action=="return"then
        -- The fresh fixture may have entered the existing free tutorial.
        -- Match its Skip Tutorial presentation messages before selector return.
        R.Action:FireServer("TutorialDone",1);R.Action:FireServer("TutorialMode",false)
        R.Action:FireServer("ReturnToLobby")
    elseif action=="move"then
        local deadline=os.clock()+arg.seconds
        repeat
            local root=p.Character.HumanoidRootPart
            local up=root:GetAttribute("ParallaxContinuousUp")
            local frame=root:GetAttribute("ParallaxContinuousFrame")
            local profile=require(game.ReplicatedStorage.ParallaxCelestialNexus).profile
            local f=require(game.ReplicatedStorage.Continuous.Camera).direction(frame,profile,Vector2.yAxis,up)
            R.Action:FireServer("GravityMove",Vector3.new(arg.direction:Dot(f:Cross(up)),0,arg.direction:Dot(f)))
            task.wait(.05)
        until os.clock()>deadline
        R.Action:FireServer("StopMotion")
    end
    return true
end
rpc:InvokeServer("ready")
