-- Real two-client Studio test. Explore memory profiles; no data stores or commerce prompts.
local T=game:GetService("StudioTestService")
local RPC=game.ReplicatedStorage.ParallaxAudioQA
local out={checks={},failures={}}
local function check(name,value)
    table.insert(out.checks,{name=name,passed=value==true})
    if not value then table.insert(out.failures,name) end
end
local function call(p,a,d) return RPC:InvokeClient(p,a,d) end
local function state(p) return call(p,"state") end
local function waitFor(fn,seconds)
    local deadline=os.clock()+(seconds or 8)
    repeat if fn() then return true end;task.wait(.1) until os.clock()>deadline
    return false
end
task.delay(200,function() T:EndTest({timeout=true,partial=out}) end)
local ok,err=xpcall(function()
    assert(waitFor(function()return #game.Players:GetPlayers()==2 end,70),"Two clients missing")
    local a,b=table.unpack(game.Players:GetPlayers())
    task.wait(4)
    for _,p in {a,b} do call(p,"dismiss") end
    assert(waitFor(function() return state(a).epoch~=nil and #state(a).decks>0 end,20))
    local initialA,initialB=state(a),state(b);out.initial={a=initialA,b=initialB}
    check("one client mixer and native character sounds suppressed",initialA.defaults>0 and initialA.unsuppressed==0 and initialB.unsuppressed==0)
    check("requested fresh defaults",initialA.preferences.masterVolume==100 and initialA.preferences.musicVolume==35 and initialA.preferences.volume==80 and initialA.preferences.ambienceVolume==45)
    check("tutorial music plays",initialA.theme=="Tutorial" and initialA.decks[1].playing)
    out.assets=call(a,"assets")
    for key,r in out.assets do check("asset loaded and playback advanced: "..key,r.loaded and r.length>0 and (r.advanced or r.ended)) end
    out.axes=call(a,"axes")
    for _,r in out.axes do check("gravity axes step/jump/land: "..r.up,r.step and r.jump and r.land) end
    call(a,"preference",{key="musicVolume",value=15})
    check("preference server acknowledged",waitFor(function() return state(a).pending.musicVolume==nil end))
    check("per-player music mix isolation",math.abs(state(a).groups.Music-.15)<.01 and state(b).preferences.musicVolume==35)
    call(a,"preference",{key="audioMuted",value=true});task.wait(.5)
    check("master mute and cue suppression",state(a).groups.master==0 and call(a,"cue","Hint")==false)
    check("muting A leaves B audible",state(b).groups.master==1)
    call(a,"reset")
    check("reset persisted through preference acknowledgement",waitFor(function() return next(state(a).pending)==nil and state(a).preferences.musicVolume==35 end))
    check("missing asset drops stale cue",call(a,"missing"))
    task.wait(.5)
    local before=state(a)
    call(a,"walk",{x=0,z=1,seconds=1});task.wait(.2)
    local walking=state(a)
    out.realWalk={distance=(walking.position-before.position).Magnitude,before=before.counts.Step or 0,after=walking.counts.Step or 0}
    check("real gravity movement produces footsteps",(walking.counts.Step or 0)>(before.counts.Step or 0))
    call(a,"jump");task.wait(1.2)
    local jumped=state(a)
    check("real jump and landing cues",(jumped.counts.Jump or 0)>(walking.counts.Jump or 0) and (jumped.counts.Land or 0)>(walking.counts.Land or 0))
    call(a,"control",{action="Request",id=b.UserId});task.wait(.3)
    call(b,"control",{action="Accept",id=a.UserId})
    check("Guide accepted",waitFor(function()return state(a).role=="Owner" and state(b).role=="Driver" end))
    local guideA,guideB=state(a),state(b)
    call(b,"jump");task.wait(1.2)
    local afterA,afterB=state(a),state(b)
    check("Guide one jump per listener",(afterA.counts.Jump or 0)==(guideA.counts.Jump or 0)+1 and (afterB.counts.Jump or 0)==(guideB.counts.Jump or 0)+1)
    check("Guide one movement subject",afterA.subject==afterB.subject)
    check("single acceptance cue per participant",(guideA.counts.Accept or 0)==1 and (guideB.counts.Accept or 0)==1)
    call(b,"control",{action="Stop"});task.wait(.5)
    check("Guide disconnect audio",(state(a).counts.Disconnect or 0)>=1 and (state(b).counts.Disconnect or 0)>=1)
    check("Guide restored independent movement subjects",state(a).subject~=state(b).subject)
    call(b,"control",{action="Watch",id=a.UserId});task.wait(.7)
    check("Watch one subject and independent mixer",state(b).watching==a.UserId and state(b).subject==state(a).subject and state(b).preferences.musicVolume==35)
    call(b,"control",{action="Stop"});task.wait(.4)
    local beforeDeath=state(a)
    local music=beforeDeath.decks[1]
    a.Character:FindFirstChildOfClass("Humanoid").Health=0
    assert(waitFor(function()return a.Character and a.Character:FindFirstChildOfClass("Humanoid") and a.Character.Humanoid.Health>0 end,12))
    local heardRespawn=waitFor(function()
        local s=state(a)
        return (s.counts.Death or 0)>(beforeDeath.counts.Death or 0)
            and (s.counts.Respawn or 0)>(beforeDeath.counts.Respawn or 0)
    end,12)
    local respawn=state(a)
    check("music survives death and respawn",respawn.decks[1].key==music.key and respawn.decks[1].time>music.time)
    check("death and respawn audio",heardRespawn)
    call(a,"theme",4);task.wait(.7)
    local maxDecks=0
    for _=1,55 do maxDecks=math.max(maxDecks,#state(a).decks);task.wait(.12) end
    out.regular=state(a)
    check("smooth theme crossfade bounded to two decks",maxDecks<=2 and state(a).theme=="Regular" and #state(a).decks==1)
    local regular=state(a).decks[1].key
    call(a,"nearEnd");task.wait(4.8)
    check("shuffled next track without repeat",state(a).decks[1].key~=regular and #state(a).decks==1)
    call(a,"theme",0);task.wait(5)
    check("distinct hangout theme",state(a).theme=="Hangout" and #state(a).decks==1)
    local stats=require(game.ServerScriptService.ParallaxRewardRules)
    local normalized=stats.read({preferences={masterVolume=75,musicVolume=25,volume=40,ambienceVolume=10,audioMuted=true}})
    local roundtrip=stats.read(normalized)
    check("preference saved-schema round trip",roundtrip.preferences.masterVolume==75 and roundtrip.preferences.musicVolume==25 and roundtrip.preferences.ambienceVolume==10 and roundtrip.preferences.audioMuted)
    check("legacy SFX and mute preserved",stats.read({preferences={volume=20}}).preferences.volume==20 and stats.read({preferences={volume=0}}).preferences.audioMuted)
    check("invalid preferences rejected",not stats.validPreference("masterVolume",0/0) and not stats.validPreference("musicVolume",101) and not stats.validPreference("audioMuted",1))
    out.final={a=state(a),b=state(b)}
    local serverSounds=0
    for _,d in game.SoundService:GetDescendants() do if d:IsA("Sound") or d:IsA("SoundGroup") then serverSounds+=1 end end
    check("audio never replicated from clients to server",serverSounds==0)
    check("teardown removes mixer",call(a,"cleanup"))
end,debug.traceback)
out.ok=ok and #out.failures==0;out.error=not ok and err or nil
T:EndTest(out)
