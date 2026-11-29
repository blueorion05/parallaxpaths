-- PP-AUDIO-001. Creator Store assets only; names/provenance and load evidence in AUDIO.md.
local Catalogue = {}
Catalogue.defaults = table.freeze({ masterVolume = 100, musicVolume = 35, volume = 80,
    ambienceVolume = 45, audioMuted = false }) -- volume preserves the saved SFX key.
Catalogue.assets = table.freeze({
    Aurora = { id = 1841460294, name = "Celestial Aurora", creator = "APMOfficial" },
    Ethereal = { id = 1837463526, name = "Ethereal Drone", creator = "APMOfficial" },
    Floating = { id = 1836657116, name = "Floating On Air", creator = "APMOfficial" },
    Interlude = { id = 125032085440264, name = "Quiet Interlude", creator = "DistrokidOfficial" },
    Wind = { id = 9114057104, name = "Desert Wind Whistley Light Gusts 1 (SFX)", creator = "ProSoundEffects" },
    Resonance = { id = 9118747853, name = "Rumble Ambience Interior Wind Turbo Shaft 5 (SFX)", creator = "ProSoundEffects" },
    Chime1 = { id = 9116394545, name = "Magic Glows Soft Clusters Of Chiming Hits 1 (SFX)", creator = "ProSoundEffects" },
    Chime2 = { id = 9116394876, name = "Magic Glows Soft Clusters Of Chiming Hits 2 (SFX)", creator = "ProSoundEffects" },
    Chime4 = { id = 9116395089, name = "Magic Glows Soft Clusters Of Chiming Hits 4 (SFX)", creator = "ProSoundEffects" },
    Whoosh = { id = 9125648149, name = "Magic Zoom Up Sharp Tubular Whoosh Fast Hiss (SFX)", creator = "ProSoundEffects" },
    Step1 = { id = 140594308250996, name = "Stone Footstep 5 (SFX)", creator = "YuvoNet" },
    Step2 = { id = 82615619091463, name = "Stone Footstep 6 (SFX)", creator = "YuvoNet" },
    Click = { id = 88442833509532, name = "ui-simple-button-click", creator = "AmbientSorcery" },
    Bell = { id = 9125485591, name = "Desk Bell Counter Service Single Ringing Din (SFX)", creator = "ProSoundEffects" },
})
Catalogue.themes = table.freeze({
    Tutorial = { "Interlude", "Floating" },
    Regular = { "Aurora", "Ethereal" },
    Hangout = { "Floating", "Interlude", "Aurora" },
})
-- Gain, pitch and cooldown are deliberately restrained. Shared families coalesce repeated events.
Catalogue.cues = table.freeze({
    Rotate = { assets = { "Whoosh" }, gain = .12, pitch = .75, cooldown = .65, family = "rotation" },
    Tower = { assets = { "Whoosh" }, gain = .13, pitch = .6, cooldown = .65, family = "rotation" },
    Align = { assets = { "Chime1", "Chime2" }, gain = .23, cooldown = 1.2, family = "alignment" },
    Bridge = { assets = { "Chime2" }, gain = .12, cooldown = .65, family = "alignment" },
    BridgeOff = { assets = { "Whoosh" }, gain = .07, pitch = .55, cooldown = .65, family = "bridge" },
    Step = { assets = { "Step1", "Step2" }, gain = .16, cooldown = .2, variation = .08 },
    Jump = { assets = { "Whoosh" }, gain = .08, pitch = 1.15, cooldown = .22 },
    Land = { assets = { "Step1", "Step2" }, gain = .22, pitch = .85, cooldown = .3 },
    Collect = { assets = { "Chime4" }, gain = .25, cooldown = 1.5, duck = true },
    Enter = { assets = { "Whoosh" }, gain = .16, pitch = .65, cooldown = 1.5 },
    Death = { assets = { "Whoosh" }, gain = .12, pitch = .45, cooldown = 2 },
    Respawn = { assets = { "Chime1" }, gain = .12, pitch = .85, cooldown = 2 },
    Complete = { assets = { "Chime4" }, gain = .32, cooldown = 2, duck = true },
    Unlock = { assets = { "Chime2" }, gain = .2, pitch = 1.12, cooldown = 2 },
    Gleams = { assets = { "Chime1" }, gain = .16, pitch = 1.2, cooldown = 1.5 },
    Button = { assets = { "Click" }, gain = .28, cooldown = .065, variation = .03 },
    Invite = { assets = { "Chime1" }, gain = .2, cooldown = 1 },
    Accept = { assets = { "Chime2" }, gain = .22, cooldown = 1 },
    Disconnect = { assets = { "Whoosh" }, gain = .1, pitch = .6, cooldown = 1 },
    Hint = { assets = { "Chime1" }, gain = .18, pitch = .95, cooldown = 1 },
    Purchase = { assets = { "Chime4" }, gain = .27, cooldown = 2, duck = true },
    Error = { assets = { "Click" }, gain = .3, pitch = .55, cooldown = 1 },
    Resonant = { assets = { "Bell" }, group = "Ambience", gain = .055, pitch = .55, cooldown = 30 },
})
function Catalogue.validPreference(key, value)
    if key == "audioMuted" then return type(value) == "boolean" end
    return Catalogue.defaults[key] ~= nil and type(value) == "number" and value == value
        and value >= 0 and value <= 100 and value % 5 == 0
end
return table.freeze(Catalogue)
