-- Temporary live-controller fixture. Not mapped by Rojo; no grants or purchases.
local A=require(game.ReplicatedStorage.ParallaxAudioController)
local C=require(game.ReplicatedStorage.ParallaxAudioCatalogue)
local a
repeat task.wait(.1);a=A.get() until a and a.current and not a.fade
local q=Instance.new("BindableFunction");q.Name="Audio003Probe";q.Parent=game.Players.LocalPlayer.PlayerGui
q.OnInvoke=function(action,value)
    if action=="select" then game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("SelectLevel",value);return end
    if action=="state" then return {counts=table.clone(a.counts),key=a.current.key,time=a.current.sound.TimePosition,last=a.lastCompletion,prefs=a.preferences} end
    if action~="test" then return end
    local report={};local prefs=table.clone(a.preferences)
    a:applyPreferences({volume=75,musicVolume=40,audioMuted=false})
    for _,name in {"Rotate","Sphere","Collect","Align","Bridge","BridgeOff","Enter","Button","Complete"} do
        a.cooldowns[C.cues[name].family or name]=0
        local before=a.current.sound.TimePosition
        local played=a:cue(name)
        local maximum,background=0,0
        local untilTime=os.clock()+1
        repeat
            for _,s in a.folder:GetChildren() do
                if s:IsA("Sound") and s.Name==name then maximum=math.max(maximum,s.PlaybackLoudness*s.Volume*a.groups.SFX.Volume) end
            end
            background=math.max(background,a.current.sound.PlaybackLoudness*a.current.sound.Volume*a.groups.Music.Volume)
            task.wait(.015)
        until os.clock()>untilTime
        report[name]={played=played,musicAdvancing=a.current.sound.TimePosition>before,weightedSFX=maximum,weightedMusic=background}
        task.wait(.2)
    end
    task.wait(.5)
    local first=a:completion("QA:1");local repeated=a:completion("QA:1");local unlock=a:cue("Unlock")
    task.wait(1.3)
    local replay=a:completion("QA:2")
    local checkpoint=a.templates.Checkpoint
    local transition=a.templates.Transition
    local assets={checkpoint={loaded=checkpoint.IsLoaded,duration=checkpoint.TimeLength},transition={loaded=transition.IsLoaded,duration=transition.TimeLength}}
    a:applyPreferences(prefs)
    assert(first and not repeated and not unlock and replay,"completion deduplication")
    for name,r in report do assert(r.played and r.musicAdvancing,"mixed cue failed: "..name) end
    return {mixed=report,first=first,duplicateRejected=not repeated,unlockSuppressed=not unlock,replay=replay,assets=assets}
end
