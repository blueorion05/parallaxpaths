-- TEMPORARY Studio-only extension appended to the production client by the test installer.
do
    local trace={}
    for _,v in {notifications.root,arrival.root,attemptTimer}do
        for _,property in {'Position','Parent'}do v:GetPropertyChangedSignal(property):Connect(function()
            if #trace<1500 then table.insert(trace,{name=v.Name,property=property,p=v.AbsolutePosition,parent=v.Parent.Name,t=os.clock()})end
        end)end
    end
    ReplicatedStorage.PPHUDFixProbe.OnClientInvoke=function(a,p)
        if a=='trace' then
            table.clear(trace);notifications:push('Layout trace','Existing exit transition','information','trace:'..os.clock(),.28)
            task.wait(.24);for _=1,5 do updateSizes();task.wait(.04)end;task.wait(.2);return trace
        elseif a=='entry' then arrival:show(levelsById[p or currentStage])
        elseif a=='notice' then notifications:push('IQ earned','Compact queued feedback','rewards','fixture:'..os.clock(),4)
        elseif a=='panel' then if p then ops:show('Shop')else ops:close()end
        elseif a=='control' then controlRemote:FireServer(p.action,p.id)
        elseif a=='select' then actionRemote:FireServer('SelectLevel',p)
        elseif a=='return' then actionRemote:FireServer('ReturnToStart')
        elseif a=='tutorial' then tutorial:start(currentStage,true)
        elseif a=='dismissTutorial' then tutorial:finish(true)
        elseif a=='state' then
            local function rect(v)return {p=v.AbsolutePosition,s=v.AbsoluteSize,visible=v.Visible,parent=v.Parent.Name}end
            return {timer=rect(attemptTimer),arrival=rect(arrival.root),notice=rect(notifications.root),modal=scrim.Enabled,
                queued=#notifications.queue,backpack=StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack),
                stage=currentStage,role=role,watching=watchingId,iq=ops.state.gleams}
        end
        return true
    end
end
