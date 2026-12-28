-- Temporary two-client protocol/physics adapter. Uses normal prompt and remotes.
local P=game.Players.LocalPlayer
local R=game.ReplicatedStorage.ParallaxRemotes
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)[7]
local rpc=game.ReplicatedStorage:WaitForChild("ObjectControlQA")
local sphere,state,object
R.SphereState.OnClientEvent:Connect(function(s) sphere=s end)
R.State.OnClientEvent:Connect(function(s) state=s end)
R.ObjectControl.OnClientEvent:Connect(function(s) object=s end)
R.Action:FireServer("Sync")
local function waitFor(fn,timeout)
    local untilTime=os.clock()+(timeout or 6)
    repeat if fn() then return end task.wait(.03) until os.clock()>untilTime
    error("Timed out")
end
local function model()
    for _,m in workspace.ParallaxObjectInstances:GetChildren() do if m:GetAttribute("ObjectOwnerId")==P.UserId then return m end end
end
local function walk(target)
    local root=P.Character.HumanoidRootPart
    local untilTime=os.clock()+12
    repeat
        local up=sphere.up
        local d=target-root.Position;d-=up*d:Dot(up)
        if d.Magnitude<.5 or state.completed then break end
        local move=d.Unit*math.min(1,d.Magnitude/4)
        local forward=Camera.direction(sphere.frame,level,Vector2.new(0,1),up)
        R.Action:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(up)),0,move:Dot(forward)))
        task.wait(.065)
    until os.clock()>untilTime
    R.Action:FireServer("StopMotion")
    assert((target-root.Position-Vector3.yAxis*(target-root.Position).Y).Magnitude<1.5 or state.completed,"Physical walk failed")
end
local function packet(action,angles)
    R.ObjectControl:FireServer({id="TurningGate",epoch=object.epoch,sequence=object.sequence+100,action=action,angles=angles})
    task.wait(.12)
end
local visual={start=os.clock(),frames=0,maxPositionError=0,maxAngleError=0,refs={}}
game:GetService("RunService"):BindToRenderStep("LV07MultiplayerAlignment",Enum.RenderPriority.Last.Value+1,function()
 local object=model();local craft=object and object:FindFirstChild("CelestialCraft")
 if craft and object:FindFirstChild("PassageFloor")then
  visual.frames+=1
  local basis=object.PassageFloor.CFrame*CFrame.new(0,14,0)
  for _,p in craft:GetDescendants()do if p:IsA("BasePart")then
   local cf=basis:ToObjectSpace(p.CFrame);local ref=visual.refs[p]
   if ref then visual.maxPositionError=math.max(visual.maxPositionError,(cf.Position-ref.Position).Magnitude)
    visual.maxAngleError=math.max(visual.maxAngleError,math.acos(math.clamp((cf.RightVector:Dot(ref.RightVector)+cf.UpVector:Dot(ref.UpVector)+cf.LookVector:Dot(ref.LookVector)-1)/2,-1,1)))
   else visual.refs[p]=cf end
  end end
 end
end)
rpc.OnClientInvoke=function(action,arg)
    waitFor(function() return sphere and state and P.Character and P.Character:FindFirstChild("HumanoidRootPart") end,12)
    if action=="visual"then
        local own=model();local room=workspace.ParallaxRooms:FindFirstChild("SharedStage7");local foreignCraft=0
        for _,m in workspace.ParallaxObjectInstances:GetChildren()do if m~=own and m:FindFirstChild("CelestialCraft")then foreignCraft+=1 end end
        return {elapsed=os.clock()-visual.start,frames=visual.frames,maxPositionError=visual.maxPositionError,maxAngleError=visual.maxAngleError,
            ownCraft=own and own:FindFirstChild("CelestialCraft")~=nil,roomCraft=room and room:FindFirstChild("CelestialCraft")~=nil,foreignCraft=foreignCraft,shadows=game.Lighting.GlobalShadows,
            error=own and own:GetAttribute("CelestialPresentationError")}
    elseif action=="sweep"then
        local function turn(target)
            packet("Begin");local from=model():GetAttribute("ObjectYaw")
            local n=math.max(1,math.ceil(math.abs(target-from)/6))
            for i=1,n do packet("Update",{pitch=0,yaw=from+(target-from)*i/n,roll=0})end
            packet("End",{pitch=0,yaw=target,roll=0});waitFor(function()return math.abs(model():GetAttribute("ObjectYaw")-target)<.2 end)
        end
        turn(-180);turn(180);turn(arg or 0);return true
    elseif action=="state" then
        local hidden,visible,foreignShadow=0,0,nil
        for _,m in workspace.ParallaxObjectInstances:GetChildren() do
            local p=m:FindFirstChild("PassageWest")
            if p then if m:GetAttribute("ObjectOwnerId")==P.UserId then visible=p.LocalTransparencyModifier else hidden=p.LocalTransparencyModifier;foreignShadow=p.CastShadow end end
        end
        return {stage=state.stage,frame=sphere.frame,up=sphere.up,yaw=model() and model():GetAttribute("ObjectYaw"),
            iq=P.leaderstats.IQ.Value,hidden=hidden,visible=visible,foreignShadow=foreignShadow,epoch=object and object.epoch,
            completed=state.progression and state.progression.completed}
    elseif action=="pedestal" then
        local room=workspace.ParallaxRooms.SharedStage7
        local offset=room.StartPad.Position-Vector3.new(6,8.3,-61)
        walk(offset+Vector3.new(-4,11,-59));return true
    elseif action=="open" then
        local room=workspace.ParallaxRooms.SharedStage7
        local prompt=room.CelestialRuins.GoldenObjectSphere.ObjectControlPrompt
        if (P.Character.HumanoidRootPart.Position-prompt.Parent.Position).Magnitude>prompt.MaxActivationDistance-2 then
            walk(room.StartPad.Position-Vector3.new(6,8.3,-61)+Vector3.new(-4,11,-59))
        end
        local deadline=os.clock()+10
        repeat
            prompt:InputHoldBegin();task.wait(.1);prompt:InputHoldEnd();task.wait(.25)
        until (object and object.event~="Close" and P:GetAttribute("ParallaxObjectControlActive")) or os.clock()>deadline
        assert(P:GetAttribute("ParallaxObjectControlActive"),"Golden prompt unavailable: "..tostring(object and object.notice).." at "..tostring(P.Character.HumanoidRootPart.Position))
        return true
    elseif action=="turn" then
        packet("Begin")
        local from=model():GetAttribute("ObjectYaw")
        for i=1,12 do packet("Update",{pitch=0,yaw=from+(arg-from)*i/12,roll=0}) end
        packet("End",{pitch=0,yaw=arg,roll=0})
        local ok=pcall(function() waitFor(function()return math.abs(model():GetAttribute("ObjectYaw")-arg)<.2 end,6) end)
        assert(ok,"Object turn target="..arg.." actual="..tostring(model():GetAttribute("ObjectYaw"))
            .." notice="..tostring(object and object.notice).." event="..tostring(object and object.event)
            .." holding="..tostring(object and object.holding).." position="..tostring(P.Character.HumanoidRootPart.Position))
        return model():GetAttribute("ObjectYaw")
    elseif action=="close" then packet("Close");return true
    elseif action=="stale" then
        local before=model():GetAttribute("ObjectYaw")
        R.ObjectControl:FireServer({id="TurningGate",epoch=arg,sequence=9000,action="Update",angles={pitch=0,yaw=-90,roll=0}})
        task.wait(.3);return model():GetAttribute("ObjectYaw")==before
    elseif action=="finish" then
        local room=workspace.ParallaxRooms.SharedStage7
        local offset=room.StartPad.Position-Vector3.new(6,8.3,-61)
        for _,z in {-44,-28,-12,12,32,52,64,79} do walk(offset+Vector3.new(0,11,z)) end
        waitFor(function()return state.stage==8 end)
        return true
    elseif action=="blueYaw" then
        local function send(kind,frame)
            R.Action:FireServer("Sphere",{action=kind,epoch=sphere.epoch,sequence=sphere.sequence+1,frame=frame});task.wait(.12)
        end
        local from=sphere.frame;local target=CFrame.Angles(0,arg,0)
        send("Begin",from)
        -- Keep this setup gesture below the existing cumulative air-hold limit.
        for i=1,6 do send("Update",from:Lerp(target,i/6):Orthonormalize()) end
        send("End",target);return true
    end
end
