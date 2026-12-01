-- Additional client inspection only; production controls remain the prior fixture.
do
    local remote=ReplicatedStorage:WaitForChild("ParallaxDuo004Client",40)
    remote.OnClientInvoke=function(action,value)
        local g=player.PlayerGui:FindFirstChild("ParallaxTeamRecords")
        local panel=g and g.SafeRoot.Records
        if action=="records"then
            local items={};if panel then for _,row in panel.Teams:GetChildren()do if row:IsA("Frame")then table.insert(items,{name=row.Name,rank=row.Rank.Text,time=row.Best.Text,latest=row.Latest.Text})end end end
            return {visible=panel and panel.Visible,status=panel and panel.Status.Text,coverage=panel and panel.Coverage.Text,rows=items,
                size=panel and tostring(panel.AbsoluteSize),position=panel and tostring(panel.AbsolutePosition),viewport=tostring(workspace.CurrentCamera.ViewportSize),modal=player:GetAttribute("ParallaxRecordsOpen"),
                victory=duo.ui.result.Text,victoryVisible=duo.ui.victory.Visible,resultBounds=tostring(duo.ui.result.TextBounds),resultSize=tostring(duo.ui.result.AbsoluteSize)}
        elseif action=="victoryPreview"then
            local existing=player.PlayerGui:FindFirstChild("Duo004VictoryPreview");if existing then existing:Destroy()end
            local gui=Instance.new("ScreenGui");gui.Name="Duo004VictoryPreview";gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
            gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.DisplayOrder=60;gui.Parent=player.PlayerGui
            local root=Instance.new("Frame");root.Size=UDim2.fromScale(1,1);root.BackgroundTransparency=1;root.Parent=gui
            local state={id="fixture",role="Pilot",pilotName="A_QuiteLongPilotUsername",pathfinderName="A_LongPathfinderName",phase="Complete",finalTime=117.231,deaths=0,
                competition={status="Saved",previousMs=121543,bestMs=117231,improved=true,improvementMs=4312,rewards={[tostring(player.UserId)]={orbitRun="fixture",linkedRun="fixture",perfectRun="fixture"}}}}
            local hud=require(ReplicatedStorage.ParallaxDuoHUD).new(root,function()return state end,function()gui:Destroy()end,function()end)
            gui.Destroying:Once(function()hud:destroy()end)
            task.delay(value or 12,function()gui:Destroy()end);task.wait(.2);return hud.result.Text
        end
    end
end
