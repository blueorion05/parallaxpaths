local A=require(game.ReplicatedStorage.ParallaxAudioController)
local Q=game.ReplicatedStorage:WaitForChild("Audio004Net")
local role
game.ReplicatedStorage.ParallaxRemotes.ControlSync.OnClientEvent:Connect(function(event,p)
    if event=="Started" then role=p.role elseif event=="Stopped" then role=nil end
end)
local a
repeat task.wait(.1);a=A.get() until a and a.current and not a.fade
Q.OnClientInvoke=function(action,p)
    if action=="control" then game.ReplicatedStorage.ParallaxRemotes.ControlSync:FireServer(p.action,p.id);return true end
    if action=="spin" then return game.Players.LocalPlayer.PlayerGui.Audio004Blue:Invoke("gesture",{.09,.09,.09,.09,-.1,-.1,-.1,.1,.1}) end
    local motion=a.motionVoices and a.motionVoices.Gravity
    return {role=role,starts=a.counts.Motion_Gravity or 0,playing=motion and motion.sound and motion.sound.IsPlaying,
        subject=a.subject() and a.subject().Parent.Name,music=a.current.key,time=a.current.sound.TimePosition}
end
