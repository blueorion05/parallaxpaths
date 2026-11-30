-- Appended to production client in memory-only Studio verification, then removed.
do
    local test=ReplicatedStorage:WaitForChild("ParallaxDuoTestClient",30)
    if test then test.OnClientInvoke=function(action,p)
        if action=="state" then
            local s=duo.session
            return {session=s,reserved=duo.reserved,pose=workspace.CurrentCamera.CFrame,fov=workspace.CurrentCamera.FieldOfView,
                epoch=gravity.continuous and gravity.continuous.epoch,frame=gravity.sphere.frame,
                holding=gravity.continuous and gravity.continuous.holding,dragging=gravity.sphere.start~=nil,
                subject=controlledSubjectId(),role=role,watch=watchingId,proxy=ContinuousHold.folder~=nil,
                tutorial=tutorial.active,move=gravity.sentMove,sphereEnabled=sphereState(true).enabled,stage=currentStage}
        elseif action=="begin" then return gravity.sphere:begin(p)
        elseif action=="drag" then gravity.sphere:drag(p)
        elseif action=="rotate" then
            if not gravity.sphere:begin(Vector2.zero) then return false end
            gravity.sphere.target=p;task.wait(1.1);gravity.sphere:finish(true)
        elseif action=="walkTo" then
            local untilTime=os.clock()+12
            repeat
                if not duo.session then break end
                local body=Players:GetPlayerByUserId(duo.session.subjectId)
                local root=body.Character.HumanoidRootPart
                local delta=p-root.Position;delta=Vector3.new(delta.X,0,delta.Z)
                if delta.Magnitude<.6 then break end
                local move=delta.Unit*math.min(1,delta.Magnitude/3)
                local forward=ContinuousCamera.direction(gravity.continuous.frame,levelsById[currentStage],Vector2.yAxis,Vector3.yAxis)
                actionRemote:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(Vector3.yAxis)),0,move:Dot(forward)))
                task.wait(.065)
            until os.clock()>=untilTime
            actionRemote:FireServer("StopMotion")
        elseif action=="finish" then gravity.sphere:finish(p)
        elseif action=="leave" then duo.remote:FireServer("Leave",duo:packet())
        elseif action=="cancel" then duo.remote:FireServer("Cancel")
        elseif action=="forge" then local packet=duo:packet(p.action,p.value);duo.remote:FireServer("Input",packet)
        elseif action=="raw" then remoteFolder.Action:FireServer(p.action,p.value)
        elseif action=="jump" then gravity.requestJump()
        elseif action=="move" then
            local untilTime=os.clock()+p.seconds
            repeat actionRemote:FireServer("GravityMove",Vector3.new(p.x,0,p.z));task.wait(.06) until os.clock()>=untilTime
            actionRemote:FireServer("StopMotion")
        elseif action=="pause" then gravity.sphere:cancel();duo.remote:FireServer("Input",duo:packet("Pause"))
        elseif action=="watch" then controlRemote:FireServer("Watch",p)
        elseif action=="control" then controlRemote:FireServer(p.action,p.id,p.token)
        elseif action=="settings" then if p then ops:show("Settings") else ops:close(true) end
        elseif action=="replaceController" then
            local fixture=ReplicatedStorage.ParallaxDuoControllerFixture:Clone()
            fixture.Name="DuoControllerLifecycleFixture"
            fixture.Parent=player.PlayerScripts
        elseif action=="disconnect" then
            local service=game:GetService("StudioTestService")
            if not service:CanLeaveTest() then return false end
            task.delay(.1,function() service:LeaveTest() end)
        elseif action=="commerce" then operationsRemote:FireServer(p.action,p.first,p.second)
        end
        return true
    end end
end
