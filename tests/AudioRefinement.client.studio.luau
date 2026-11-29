-- Temporary Studio client fixture, not mapped by Rojo.
local Audio=require(game.ReplicatedStorage.ParallaxAudioController)
local a
repeat task.wait(.1);a=Audio.get() until a and a.current and not a.fade
local q=game.ReplicatedStorage:WaitForChild("Audio002QA")
q.OnClientInvoke=function(action,value)
    if action=="volume" then a:applyPreferences(value);return true end
    if action=="context" then a:setContext(value);return true end
    if action=="end" then a.current.sound.TimePosition=a.current.sound.TimeLength-4.1;return true end
    if action=="sphere" then
        a:applyPreferences({volume=45,audioMuted=false});a.cooldowns.Sphere=0
        local s={epoch="QA",frame=CFrame.identity,active={},holding=false}
        a:sphere(s)
        a:sphere({epoch="QA",frame=CFrame.identity,active={},holding=true})
        return a.counts.Sphere==1
    end
    if action=="state" then
        local decks=0
        for _,s in a.folder:GetChildren() do if s:IsA("Sound") and s.Name:match("^Music_") then decks+=1 end end
        return {key=a.current.key,time=a.current.sound.TimePosition,gain=a.current.sound.Volume,
            master=a.master.Volume,volume=a.groups.SFX.Volume,music=a.groups.Music.Volume,
            ambience=a.groups.Ambience.Volume,decks=decks,fade=a.fade~=nil,
            high=a.groups.Music.ComfortEQ.HighGain,counts=table.clone(a.counts)}
    end
end
