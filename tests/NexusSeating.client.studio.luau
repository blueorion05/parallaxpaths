-- Append after the production-input CelestialNexus QA helper. Ephemeral only.
local Q=_G.NexusQA
local p=game.Players.LocalPlayer
local RPC=game.ReplicatedStorage.NexusQA
local R=game.ReplicatedStorage.ParallaxRemotes
Q.role,Q.watching=nil,nil
R.ControlSync.OnClientEvent:Connect(function(e,s)
    if e=="Started"then Q.role=s.role elseif e=="Stopped"then Q.role=nil
    elseif e=="WatchStarted"then Q.watching=s.partnerId elseif e=="WatchStopped"then Q.watching=nil end
end)
local function info(face,index)return RPC:InvokeServer("seat",face,index or 1)end
local function floorApproach(index)
    Q.walk(Vector3.new(0,0,15),Vector3.yAxis)
    Q.walk(Vector3.new(-68.2,0,15),Vector3.yAxis)
    local seat=info("Floor",index);Q.walk(seat.exit,Vector3.yAxis);Q.phase="floor-ready"
end
function Q.floor()floorApproach(1)end
function Q.neighbor()floorApproach(2)end
function Q.wall()
    if Q.pos().X < -40 then Q.walk(Vector3.new(Q.pos().X,0,15),Vector3.yAxis)end
    Q.walk(Vector3.new(-30,0,15),Vector3.yAxis)
    Q.rotate(CFrame.Angles(math.pi/2,0,0));task.wait(1.8)
    Q.walk(Vector3.new(-3.2,80,-117.3),Vector3.zAxis)
    Q.walk(info("Wall1").exit,Vector3.zAxis);Q.phase="wall-ready"
end
function Q.ceiling()
    Q.rotate(CFrame.Angles(math.pi,0,0));task.wait(1.8)
    Q.walk(info("Ceiling").exit,-Vector3.yAxis);Q.phase="ceiling-ready"
end
local function inspect(subject)
    local c=subject.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
    local up=root and root:GetAttribute("ParallaxContinuousUp")
    local leg=c and (c:FindFirstChild("LeftUpperLeg")or c:FindFirstChild("Left Leg"))
    local weight=0
    local folder=c and c:FindFirstChild("Animate")and c.Animate:FindFirstChild("sit")
    local clip=folder and folder:FindFirstChildWhichIsA("Animation",true)
    if c and c:FindFirstChild("Humanoid")and c.Humanoid:FindFirstChild("Animator")then
        for _,track in c.Humanoid.Animator:GetPlayingAnimationTracks()do
            if clip and track.Animation and track.Animation.AnimationId:match("(%d+)%D*$")==clip.AnimationId:match("(%d+)%D*$")then weight=math.max(weight,track.WeightCurrent)end
        end
    end
    local fade=0;local ref=c and c:FindFirstChild("ParallaxSeatFurniture")
    if ref and ref.Value then for _,part in ref.Value:GetDescendants()do if part:IsA("BasePart")then fade=math.max(fade,part.LocalTransparencyModifier)end end end
    return {up=up,seated=c and c:GetAttribute("ParallaxSeated"),phase=c and c:GetAttribute("ParallaxSeatPhase"),
        legDot=leg and up and leg.CFrame.UpVector:Dot(up),sitWeight=weight,furnitureFade=fade,
        health=c and c.Humanoid.Health,position=root and root.Position,anchored=root and root.Anchored}
end
RPC.OnClientInvoke=function(action,value)
    if action=="start"then Q.run(value);return true
    elseif action=="control"then R.ControlSync:FireServer(value.action,value.id);return true
    elseif action=="action"then R.Action:FireServer(value.action,value.id);return true
    elseif action=="other"then return inspect(game.Players:GetPlayerByUserId(value))
    elseif action=="state"then
        local s=inspect(p);s.phaseQA=Q.phase;s.result=Q.result;s.stage=p.leaderstats.Level.Value
        s.iq=p.leaderstats.IQ.Value;s.frame=Q.sphere and Q.sphere.frame;s.role=Q.role;s.watching=Q.watching
        s.pose=workspace.CurrentCamera.CFrame;return s
    end
end
RPC:InvokeServer("ready")
