local T=game:GetService("StudioTestService")
local Q=game.ReplicatedStorage.Audio002QA
local checks={}
local function check(name,v) assert(v,name);table.insert(checks,name) end
task.delay(100,function()T:EndTest({timeout=true,checks=checks})end)
local ok,err=xpcall(function()
    repeat task.wait(.1) until #game.Players:GetPlayers()==2
    task.wait(6)
    local a,b=table.unpack(game.Players:GetPlayers())
    local function call(p,action,value)return Q:InvokeClient(p,action,value)end
    local function state(p)return call(p,"state")end
    local C=require(game.ReplicatedStorage.ParallaxAudioCatalogue)
    local R=require(game.ServerScriptService.ParallaxRewardRules)
    check("eight full-length catalogue entries",#C.themes.Regular==8)
    check("same music pool across all contexts",C.themes.Regular==C.themes.Tutorial and C.themes.Regular==C.themes.Hangout)
    for name,spec in C.cues do if name~="Rotate" then for _,key in spec.assets do check("whoosh reserved: "..name,key~="Whoosh") end end end
    check("unnecessary cues retired",not C.cues.Jump and not C.cues.Resonant and not C.cues.Disconnect and not C.assets.Bell and not C.assets.Resonance)
    local legacy=R.read({preferences={volume=0}}).preferences
    check("SFX mute leaves master and music on",legacy.volume==0 and not legacy.audioMuted and legacy.masterVolume==100 and legacy.musicVolume==40)
    local saved=R.read({preferences={volume=80,musicVolume=35,ambienceVolume=45,masterVolume=65,audioMuted=true}}).preferences
    check("explicit saved preferences retained",saved.volume==80 and saved.musicVolume==35 and saved.ambienceVolume==45 and saved.masterVolume==65 and saved.audioMuted)
    local sa,sb=state(a),state(b)
    check("new mix defaults",math.abs(sa.music-.4)<.001 and math.abs(sa.volume-.45)<.001 and math.abs(sa.ambience-.15)<.001)
    call(a,"volume",{volume=0})
    check("SFX zero isolated per client",state(a).volume==0 and state(a).master==1 and math.abs(state(b).volume-.45)<.001)
    check("sphere uses distinct wood tap",call(a,"sphere"))
    sa=state(a);call(a,"context",4);call(a,"context",0);task.wait(.5)
    check("music continues across contexts",state(a).key==sa.key and state(a).time>sa.time)
    call(a,"end");local maximum=0
    for _=1,70 do maximum=math.max(maximum,state(a).decks);task.wait(.1) end
    local after=state(a)
    check("shuffle and bounded crossfade",after.key~=sa.key and maximum<=2 and after.decks==1 and not after.fade)
    check("per-track target gain applied",math.abs(after.gain-C.assets[after.key].gain)<.001)
    check("comfort EQ active",after.high==-12)
end,debug.traceback)
T:EndTest({ok=ok,error=not ok and err or nil,checks=checks})
