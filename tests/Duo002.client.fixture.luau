-- Native gestures are tested separately. These calls exercise production intent.
do
    local remote=ReplicatedStorage:WaitForChild("ParallaxDuo002Client",40)
    if remote then remote.OnClientInvoke=function(action,p)
        if action=="state" then return {session=duo.session,reserved=duo.reserved,stage=currentStage,pose=workspace.CurrentCamera.CFrame,fov=workspace.CurrentCamera.FieldOfView,
            frame=gravity.sphere.frame,proxy=ContinuousHold.folder~=nil,visible=duo.ui.card.Visible,timer=duo.ui.time.Text,selected=tostring(GuiService.SelectedObject),guide=role,watch=watchingId}
        elseif action=="rotate" then
            if not gravity.sphere:begin(Vector2.zero)then return false end
            local angle=require(ReplicatedStorage.Continuous.Orientation).angle(gravity.sphere.frame,p)
            gravity.sphere.target=p;task.wait(angle/4+.18);gravity.sphere:finish(true)
        elseif action=="begin" then return gravity.sphere:begin(p or Vector2.zero)
        elseif action=="drag" then gravity.sphere:drag(p)
        elseif action=="finish" then gravity.sphere:finish(p)
        elseif action=="jump" then gravity.requestJump()
        elseif action=="walk" then
            local endAt=os.clock()+(p.seconds or 8)
            local body=duo.session and Players:GetPlayerByUserId(duo.session.subjectId) or player
            local jumped=false
            repeat
                if not body.Character or body.Character:FindFirstChildOfClass("Humanoid").Health<=0 then break end
                local root=body.Character.HumanoidRootPart;local up=root:GetAttribute("ParallaxContinuousUp") or Vector3.yAxis
                if p.jumpAt and not jumped and root.Position[p.jumpAxis or "X"]>=p.jumpAt then gravity.requestJump();jumped=true end
                local delta=p.target-root.Position;delta-=up*delta:Dot(up)
                if delta.Magnitude<(p.tolerance or .65)then break end
                local move=delta.Unit*math.min(1,delta.Magnitude/2.5)
                local forward=ContinuousCamera.direction(gravity.continuous.frame,levelsById[currentStage],Vector2.yAxis,up)
                actionRemote:FireServer("GravityMove",Vector3.new(move:Dot(forward:Cross(up)),0,move:Dot(forward)))
                task.wait(.06)
            until os.clock()>=endAt
            actionRemote:FireServer("StopMotion")
        elseif action=="leave" then if duo.session then duo.remote:FireServer("Leave",duo:packet())elseif duo.reserved then duo.remote:FireServer("Cancel")end
        elseif action=="replay" then duo.remote:FireServer("Replay",duo:packet())
        elseif action=="forge" then duo.remote:FireServer("Input",duo:packet(p.action,p.value))
        elseif action=="watch" then controlRemote:FireServer("Watch",p)
        elseif action=="control" then controlRemote:FireServer(p.action,p.id)
        elseif action=="acceptGuide" then local item=syncHUD:first();if item then syncHUD:respond("Accept",item)end
        elseif action=="stopCamera" then RunService:UnbindFromRenderStep("ParallaxCameraBroadcast")
        elseif action=="commerce" then operationsRemote:FireServer(p.action,p.first,p.second)
        elseif action=="disconnect" then task.delay(.1,function()game:GetService("StudioTestService"):LeaveTest()end)
        end
        return true
    end end
end
