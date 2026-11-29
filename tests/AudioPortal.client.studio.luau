-- Temporary diagnostic, not mapped by Rojo. Exercises the actual local mixer.
local A=require(game.ReplicatedStorage.ParallaxAudioController)
local C=require(game.ReplicatedStorage.ParallaxAudioCatalogue)
local a
repeat task.wait(.1);a=A.get() until a and a.current and not a.fade
local q=Instance.new("BindableFunction");q.Name="Audio005QA";q.Parent=game.Players.LocalPlayer.PlayerGui
q.OnInvoke=function(action,arg)
    if action=="select" then game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("SelectLevel",arg);return true end
    if action=="state" then
        local voices=0
        for s in a.voices do if s:IsA("Sound") and s.Parent and (s.Name=="Enter" or s.Name=="Respawn") and s.IsPlaying then voices+=1 end end
        return {counts=table.clone(a.counts),arrivalVoices=voices,key=a.current.key,time=a.current.sound.TimePosition}
    end
    if action=="duplicates" then
        task.wait(5)
        a.cooldowns.arrival=0
        local first=a:cue("Enter")
        local second=a:cue("Respawn")
        task.wait(2.2) -- still within the pitched clip even after the cooldown.
        local tail=a:cue("Respawn")
        assert(first and not second and not tail,"arrival duplication")
        return {first=first,duplicateSuppressed=not second,tailSuppressed=not tail,id=a.arrivalSound.SoundId,
            pitch=a.arrivalSound.PlaybackSpeed,gain=a.arrivalSound.Volume,length=a.arrivalSound.TimeLength}
    end
end
