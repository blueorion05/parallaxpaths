-- Native gestures are tested separately. These calls exercise production intent.
do
    local remote=ReplicatedStorage:WaitForChild("ParallaxDuo002Client",40)
    if remote then remote.OnClientInvoke=function(action,p)
        if action=="cameraFix"then
            local camera=workspace.CurrentCamera;local pod=duo.reserved and duo.reserved.pod
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            local localPose=pod and pod.CFrame:PointToObjectSpace(camera.CFrame.Position)
            local sign=pod and pod.Parent:FindFirstChild("RoleSign",true)
            local markerCount=0;for _,v in workspace:GetDescendants()do if v.Name=="TeamCue"or v.Name=="NextTeamTarget"then markerCount+=1 end end
            return {pod=pod and pod:GetFullName(),localPose=localPose and {localPose.X,localPose.Y,localPose.Z},pose=camera.CFrame,focus=camera.Focus,
                fov=camera.FieldOfView,viewport=tostring(camera.ViewportSize),root=root and root.Position,up=root and root.CFrame.UpVector,
                mode=duo.uiMode.active,phase=duo.session and duo.session.phase or duo.reserved and duo.reserved.phase,markers=markerCount,
                sphere=gravity.sphere.start~=nil,epoch=gravity.continuous and gravity.continuous.epoch,card=duo.ui.card.Visible,exit=duo.ui.exit.Interactable}
        elseif action=="state" then return {session=duo.session,reserved=duo.reserved,stage=currentStage,pose=workspace.CurrentCamera.CFrame,fov=workspace.CurrentCamera.FieldOfView,
            frame=gravity.sphere.frame,proxy=ContinuousHold.folder~=nil,visible=duo.ui.card.Visible,timer=duo.ui.time.Text,selected=tostring(GuiService.SelectedObject),guide=role,watch=watchingId}
        elseif action=="inspect003" then
            local function rect(o)return {x=o.AbsolutePosition.X,y=o.AbsolutePosition.Y,w=o.AbsoluteSize.X,h=o.AbsoluteSize.Y,visible=o.Visible}end
            local function visible(o)while o do if o:IsA("GuiObject")and not o.Visible or o:IsA("ScreenGui")and not o.Enabled then return false end;o=o.Parent end;return true end
            local hidden={};for _,o in {syncButton,hintButton,skipButton,prevStage,nextStage,levelsButton,currency,hintArea}do hidden[o.Name]={visible=o.Visible,effective=visible(o),interactable=o:IsA("GuiButton")and o.Interactable or false,selectable=o:IsA("GuiButton")and o.Selectable or false}end
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            return {mode=duo.uiMode.active,session=duo.session,reserved=duo.reserved,hidden=hidden,socialSuppressed=syncHUD.suppressed,
                incoming=syncHUD.incoming~=nil,pending=syncHUD.pendingCard~=nil,queue=#syncHUD.queue,card=rect(duo.ui.card),leave=rect(duo.ui.exit),settings=rect(settingsButton),
                sphere=rect(gravity.sphere.button or rotation),viewport=workspace.CurrentCamera.ViewportSize,time=duo.ui.time.Text,checkpoint=duo.ui.checkpoint.Text,partner=duo.ui.names.Text,
                effects=duo.effects.cp,light=duo.effects.light and duo.effects.light.Enabled,quality=presentation.quality,reduceMotion=presentation.reduceMotion,
                capture=root and root.Parent:GetAttribute("ParallaxDuoCapture"),proxy=ContinuousHold.folder~=nil,readySent=duo.readySent,readyPending=duo.readyPending,
                notice=notifications.current and notifications.current.key,noticeQueue=(function()local t={}for _,v in notifications.queue do table.insert(t,v.key)end return t end)()}
        elseif action=="preferences003" then ops:preference("quality",p.quality);ops:preference("reduceMotion",p.reduceMotion)
        elseif action=="socialPopup003" then syncHUD:receive("Invite",{ownerId=p,ownerName="Test outsider",token=999,seconds=10,expiresAt=workspace:GetServerTimeNow()+10})
        elseif action=="settings003" then if p then ops:show("Settings")else ops:close(true)end
        elseif action=="notices003" then notifications:push("Old Solo clear","Transient fixture","success","completion:fixture",20);notifications:push("Stored receipt notification","Visual fixture only","rewards","receipt:fixture",20)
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
