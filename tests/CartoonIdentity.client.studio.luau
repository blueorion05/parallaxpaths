-- Ephemeral visual review dispatcher. Append only to the Studio client for QA.
-- No grant, checkout, receipt, persistence, geometry or server-proof mutation.
do
    local joinView
    local test=Instance.new("BindableFunction")
    test.Name="ParallaxCartoonReview"
    local function review(action,arg)
        if action=="dismiss" then
            if joinView then joinView:destroy();joinView=nil end
            tutorial:finish(false);ops:close(true);setSelectorOpen(false)
            completionPanel.Visible=false
            syncHUD.queue={};syncHUD.outgoing=nil;syncHUD:session(nil);notifications:clear()
            updateControls()
        elseif action=="menu" then tutorial:finish(false);ops:show(arg);updateControls()
        elseif action=="levels" then tutorial:finish(false);ops:close(true);setSelectorOpen(true)
        elseif action=="skip" then tutorial:finish(false);ops:skip(currentStage);updateControls()
        elseif action=="confirm" then ops:ask("Use a Hint Ticket?","Spend 1 Hint Ticket to reveal this new hint. Reopening it is free.",function()end,"Hints");updateControls()
        elseif action=="category" then ops.category=arg;ops:show("Shop");updateControls()
        elseif action=="notice" then notifications:push("A fresh perspective!","Try a different angle to discover your path.","information","cartoon-review",30)
        elseif action=="sync" then
            local now=workspace:GetServerTimeNow()
            if arg=="Incoming" then syncHUD:receive("Invite",{ownerId=-99,ownerName="Test friend",expiresAt=now+120,seconds=120,token=-99})
            elseif arg=="Pending" then syncHUD:receive("InviteSent",{driverId=-99,driverName="Test friend",expiresAt=now+120,seconds=120,token=-99})
            else syncHUD:session(arg,"Test friend",os.clock()+120) end
            syncHUD:update(false)
        elseif action=="arrival" then arrival:show({id=4,name="The Broken Aqueduct"})
        elseif action=="complete" then
            arrival:cancel()
            notifications:push("Level complete!","A brilliant new perspective!","rewards","completion:cartoon-review",30)
        elseif action=="finale" then
            completionTitle.Text="LATEST LEVEL COMPLETE"
            completionName.Text="You found a new perspective!"
            closeOtherModals(completionPanel)
            revealPanel(completionPanel,completionScale)
            updateControls()
        elseif action=="level" then actionRemote:FireServer("SelectLevel",arg)
        elseif action=="tutorial" then tutorial:start(arg,true)
        elseif action=="reduced" then presentation.reduceMotion=arg;player:SetAttribute("ParallaxJoinReduceMotion",arg)
        elseif action=="join" then
            if joinView then joinView:destroy()end
            joinView=require(game.ReplicatedFirst.ParallaxJoinExperience).mount(player.PlayerGui)
            joinView.cover.GroupTransparency=0
            joinView.splash.Visible=arg=="Splash";joinView.splash.GroupTransparency=0
            joinView.loading.Visible=arg~="Splash";joinView.loading.GroupTransparency=0
            joinView.scenery.GroupTransparency=.18
        elseif action=="state" then
            local function rect(v)
                if not v then return end
                return {x=v.AbsolutePosition.X,y=v.AbsolutePosition.Y,w=v.AbsoluteSize.X,h=v.AbsoluteSize.Y,visible=v.Visible}
            end
            local missing,truncated={},{}
            for _,v in player.PlayerGui:GetDescendants()do
                local shown=true;local p=v
                while p and p~=player.PlayerGui do
                    if p:IsA("GuiObject")and not p.Visible then shown=false;break end
                    if p:IsA("ScreenGui")and not p.Enabled then shown=false;break end
                    if p:IsA("GuiObject")and p.ClipsDescendants and v:IsA("GuiObject")then
                        local a,b=v.AbsolutePosition,v.AbsolutePosition+v.AbsoluteSize
                        local c,d=p.AbsolutePosition,p.AbsolutePosition+p.AbsoluteSize
                        if b.X<=c.X or b.Y<=c.Y or a.X>=d.X or a.Y>=d.Y then shown=false;break end
                    end
                    p=p.Parent
                end
                if shown and v:IsA("ImageLabel")and v.Image:find("rbxassetid://")and not v.IsLoaded then table.insert(missing,v:GetFullName())end
                if shown and (v:IsA("TextLabel")or v:IsA("TextButton"))and v.Text~=""and not v.TextFits then table.insert(truncated,{path=v:GetFullName(),text=v.Text,size=v.TextSize})end
            end
            return {viewport=tostring(workspace.CurrentCamera.ViewportSize),safe=rect(safeRoot),sphere=rect(rotation),iq=rect(currency),card=rect(ops.modal.card),
                notice=rect(notifications.root),incoming=rect(syncHUD.incoming and syncHUD.incoming.object),pending=rect(syncHUD.pendingCard),active=rect(syncHUD.active),
                missing=missing,truncated=truncated,joinDuration=player:GetAttribute("ParallaxJoinDuration"),joinReleased=player:GetAttribute("ParallaxJoinGateReleased"),
                selected=GuiService.SelectedObject and GuiService.SelectedObject:GetFullName()}
        end
        return true
    end
    test.OnInvoke=review
    test.Parent=player.PlayerGui
    player.CharacterAdded:Connect(function()
        task.delay(.3,function()
            if gui.Parent and not player.PlayerGui:FindFirstChild("ParallaxCartoonReview")then
                local replacement=Instance.new("BindableFunction")
                replacement.Name,replacement.OnInvoke,replacement.Parent="ParallaxCartoonReview",review,player.PlayerGui
            end
        end)
    end)
end
