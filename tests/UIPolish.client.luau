-- Temporary test dispatcher appended to ParallaxClient in Studio, never Rojo mapped.
do
    local function test(action,arg)
        if action=="dismiss" then
            tutorial:finish(true);ops:close(true);setSelectorOpen(false);updateControls()
        elseif action=="menu" then
            tutorial:finish(true);ops:show(arg);updateControls()
        elseif action=="category" then ops.category=arg;ops:show("Shop")
        elseif action=="reduced" then presentation.reduceMotion=arg
        elseif action=="notice" then notifications:push(arg.title,arg.detail,arg.kind,arg.key,arg.duration)
        elseif action=="clear" then notifications:clear()
        elseif action=="previewSync" then
            if arg=="Incoming" then syncHUD:receive("Invite",{ownerId=-99,ownerName="Test friend",seconds=20,expiresAt=workspace:GetServerTimeNow()+20,token=-99})
            elseif arg=="Pending" then syncHUD:receive("InviteSent",{driverId=-99,driverName="Test friend",seconds=20,expiresAt=workspace:GetServerTimeNow()+20,token=-99})
            else syncHUD:session(arg,"Test friend",os.clock()+90) end
            syncHUD:update(false,false)
        elseif action=="banners" then
            local meta={id=3,name="The Celestial Ring",world="Celestial Ruins"}
            if arg=="complete" then completionBanner:show(meta,{gleams=25}) else arrival:show(meta) end
        elseif action=="control" then controlRemote:FireServer(arg.action,arg.id,arg.token)
        elseif action=="respond" then local item=syncHUD:first();if item then syncHUD:respond(arg,item) end
        elseif action=="cancelRequest" then syncHUD:cancel()
        elseif action=="move" then
            local untilTime=os.clock()+.3
            repeat actionRemote:FireServer("GravityMove",Vector3.new(1,0,0));task.wait(.06) until os.clock()>untilTime
            actionRemote:FireServer("StopMotion")
        elseif action=="state" then
            local char=player.Character
            local root=char and char:FindFirstChild("HumanoidRootPart")
            local function rect(v)
                if not v then return nil end
                return {x=v.AbsolutePosition.X,y=v.AbsolutePosition.Y,w=v.AbsoluteSize.X,h=v.AbsoluteSize.Y,visible=v.Visible}
            end
            local truncations={}
            for _,v in ops.list:GetDescendants() do
                if (v:IsA("TextLabel") or v:IsA("TextButton")) and v.Visible and v.Text~="" and not v.TextFits then table.insert(truncations,{name=v:GetFullName(),text=v.Text}) end
            end
            local texts={}
            for _,v in player.PlayerGui:GetDescendants() do
                if (v:IsA("TextLabel") or v:IsA("TextButton")) and v.Visible then table.insert(texts,v.Text) end
            end
            return {role=role,watching=watchingId,watchedBy=watchedBy,epoch=gravity.continuous and gravity.continuous.epoch,
                position=root and root.Position,arrival=arrival.root.Visible,completionBanner=completionBanner.root.Visible,sphereEnabled=gravity.sphere.enabled,sphere=rect(rotation),packets=#sharedCamera.packets,
                currency=rect(currency),incoming=rect(syncHUD.incoming and syncHUD.incoming.object),pending=rect(syncHUD.pendingCard),active=rect(syncHUD.active),
                notice=rect(notifications.root),noticeTitle=notifications.title.Text,noticeDetail=notifications.copy.Text,
                queue=#notifications.queue,current=notifications.current~=nil,exiting=notifications.exiting==true,
                noticeOpacity=notifications.root.GroupTransparency,modal=scrim.Enabled,selected=GuiService.SelectedObject and GuiService.SelectedObject:GetFullName(),
                card=rect(ops.modal.card),viewport={x=safeRoot.AbsoluteSize.X,y=safeRoot.AbsoluteSize.Y},truncations=truncations,texts=texts}
        end
        return true
    end
    local localTest=Instance.new("BindableFunction")
    localTest.Name,localTest.OnInvoke,localTest.Parent="ParallaxUIPolishLocal",test,player.PlayerGui
    _G.PPUIPolish=test
    local remote=ReplicatedStorage:FindFirstChild("ParallaxUIPolishTest")
    if remote then remote.OnClientInvoke=test end
end
