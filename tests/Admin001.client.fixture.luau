-- TEMPORARY inserted into the AdminPanel construction scope in ClientMain.
local rpc=ReplicatedStorage:WaitForChild("Admin001Client",50)
rpc.OnClientInvoke=function(action,arg)
    if action=="request"then return remoteFolder.AdminControl:InvokeServer(arg.verb,arg.packet)
    elseif action=="open"then
        if not adminPanel.gui then task.wait(5)end
        adminPanel:open();return true
    elseif action=="close"then adminPanel:close();return true
    elseif action=="page"then adminPanel:show(arg);return true
    elseif action=="inspect"then adminPanel:inspect(arg);return true
    elseif action=="form"then adminPanel.form=arg;adminPanel:render();return true
    elseif action=="state"then
        local g=player.PlayerGui:FindFirstChild("ParallaxAdminControl")
        local window=g and g.SafeArea.Window
        return {id=player.UserId,join=player:GetAttribute("ParallaxJoinFinished"),gate=player:GetAttribute("ParallaxJoinGateReleased"),
            admin=g~=nil,panel=window and window.Visible,scrim=scrim.Enabled,role=role,watch=watchingId,
            duo=duo.session and {role=duo.session.role,phase=duo.session.phase,id=duo.session.id},
            size=window and tostring(window.AbsoluteSize),position=window and tostring(window.AbsolutePosition),
            viewport=tostring(workspace.CurrentCamera.ViewportSize),frame=gravity.sphere.frame,
            epoch=gravity.continuous and gravity.continuous.epoch,status=window and window.Status.Text,
            backpack=StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack),rows=window and #window.Content:GetChildren()}
    elseif action=="join"then
        remoteFolder.JoinPresentation:FireServer("Finish")
        local g=player.PlayerGui:FindFirstChild("ParallaxJoin");if g then g.Enabled=false end
        player:SetAttribute("ParallaxJoinFinished",true)
        return true
    elseif action=="control"then controlRemote:FireServer(arg.action,arg.id);return true
    elseif action=="leave"then if duo.session then duo.remote:FireServer("Leave",duo:packet())end;return true
    end
end
