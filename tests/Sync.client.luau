-- Appended to the production client ONLY by the temporary Studio test installer.
-- Exercises the existing navigator, remote protocol and rendered camera.
do
    local test=ReplicatedStorage:WaitForChild("ParallaxSyncTest",30)
    if test then
        test.OnClientInvoke=function(action,p)
            if action=="control" then
                controlRemote:FireServer(p.action,p.id)
                if p.action=="Accept" or p.action=="Decline" then
                    incomingOwnerId=nil;invite.Visible=false;updateControls()
                end
            elseif action=="begin" then return gravity.sphere:begin(Vector2.new(p.x,p.y))
            elseif action=="drag" then gravity.sphere:drag(Vector2.new(p.x,p.y))
            elseif action=="finish" then gravity.sphere:finish(p)
            elseif action=="cancel" then gravity.sphere:cancel()
            elseif action=="move" then
                local untilTime=os.clock()+p.seconds
                repeat
                    if role=="Driver" then controlRemote:FireServer("Drive",p.x,p.z)
                    else actionRemote:FireServer("GravityMove",Vector3.new(p.x,0,p.z)) end
                    task.wait(0.06)
                until os.clock()>=untilTime
                if role=="Driver" then controlRemote:FireServer("Drive",0,0)
                else actionRemote:FireServer("GravityMove",Vector3.zero) end
            elseif action=="jump" then gravity.requestJump()
            elseif action=="dismissCompletion" then hideCompletion();updateControls()
            elseif action=="dismissModal" then dismissModal()
            elseif action=="showCompletion" then completionPanel.Visible=true;updateControls()
            elseif action=="settings" then setSettingsOpen(p)
            elseif action=="wallTurn" then
                if not gravity.sphere:begin(Vector2.zero) then return false end
                gravity.sphere:drag(Vector2.new(0,-math.pi/(0.7*presentation.cameraSpeed)))
                task.wait(1)
                gravity.sphere:finish(true)
            elseif action=="walkPlane" then
                local untilTime=os.clock()+9
                repeat
                    local root=player.Character.HumanoidRootPart
                    local delta=p.target-root.Position
                    delta-=p.up*delta:Dot(p.up)
                    if delta.Magnitude<0.45 or puzzleFinished then break end
                    local direction=delta.Unit*math.min(1,delta.Magnitude/4)
                    local forward=ContinuousCamera.direction(gravity.sphere.frame,levelsById[currentStage],Vector2.yAxis,p.up)
                    actionRemote:FireServer("GravityMove",Vector3.new(direction:Dot(forward:Cross(p.up)),0,direction:Dot(forward)))
                    task.wait(0.065)
                until os.clock()>untilTime
                actionRemote:FireServer("StopMotion")
            elseif action=="select" then actionRemote:FireServer("SelectLevel",p)
            elseif action=="stallCamera" then cameraBroadcast=false
            elseif action=="aimYaw" then
                if not gravity.sphere:begin(Vector2.zero) then return false end
                gravity.sphere:drag(Vector2.new(-p/(0.35*presentation.cameraSpeed),0))
                task.wait(1)
                gravity.sphere:finish(true)
            elseif action=="walkTo" then
                local untilTime=os.clock()+8
                local driving,drivenPartner=role=="Driver",partnerId
                local subject=driving and Players:GetPlayerByUserId(partnerId) or player
                repeat
                    if driving and (role~="Driver" or partnerId~=drivenPartner) then break end
                    local root=subject.Character and subject.Character:FindFirstChild("HumanoidRootPart")
                    if not root then break end
                    local delta=p-root.Position
                    delta=Vector3.new(delta.X,0,delta.Z)
                    if delta.Magnitude<0.7 then break end
                    local f=gravity.sphere.frame
                    local right=ContinuousCamera.direction(f,levelsById[currentStage],Vector2.xAxis,Vector3.yAxis)
                    local forward=ContinuousCamera.direction(f,levelsById[currentStage],Vector2.yAxis,Vector3.yAxis)
                    local direction=delta.Unit*math.min(1,delta.Magnitude/2)
                    if role=="Driver" then controlRemote:FireServer("Drive",direction:Dot(right),direction:Dot(forward))
                    else actionRemote:FireServer("GravityMove",Vector3.new(direction:Dot(right),0,direction:Dot(forward))) end
                    task.wait(0.06)
                until os.clock()>untilTime or puzzleFinished
                actionRemote:FireServer("StopMotion")
            elseif action=="forgeSphere" then
                local s=gravity.continuous
                actionRemote:FireServer("Sphere",{action="Begin",epoch=s.epoch,sequence=s.sequence+1,frame=s.frame})
            elseif action=="leave" then
                task.delay(0.1,function() game:GetService("StudioTestService"):LeaveTest() end)
            elseif action=="state" then
                local s=gravity.continuous
                local char=player.Character
                local root=char and char:FindFirstChild("HumanoidRootPart")
                local camera=workspace.CurrentCamera
                local hold=workspace:FindFirstChild("SphereHoldPresentation")
                return {role=role,partner=partnerId,watching=watchingId,watchedBy=watchedBy,
                    frame=gravity.sphere.frame,epoch=s and s.epoch,holding=s and s.holding,
                    dragging=gravity.sphere.start~=nil,position=root and root.Position,
                    pose=camera.CFrame,focus=camera.Focus,fov=camera.FieldOfView,
                    packets=#sharedCamera.packets,proxy=hold~=nil,enabled=sphereState(true).enabled,
                    rendered=cameraRig.root~=nil,popup=completionPanel.Visible,modal=scrim.Enabled,finished=puzzleFinished,stage=currentStage,
                    stageCompleted=completedLevels[currentStage]==true,up=root and root:GetAttribute("ParallaxContinuousUp"),completed=completedLevels[1]==true,gleams=ops.state.gleams or 0,
                    packet=sharedCamera.packets[#sharedCamera.packets]}
            end
            return true
        end
    end
end
