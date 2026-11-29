-- PP-AUDIO-004. Creator Store assets only; names/provenance and load evidence in AUDIO.md.
local Catalogue = {}
Catalogue.defaults = table.freeze({ masterVolume = 100, musicVolume = 40, volume = 75,
    ambienceVolume = 15, audioMuted = false }) -- volume preserves the saved SFX key.
Catalogue.assets = table.freeze({
    Felt = { id = 97530796560291, name = "The Weighted Key | Felt Piano Solo (Soft)", creator = "DistrokidOfficial", music = true, gain = 0.36 },
    Slow = { id = 126700974286630, name = "Slow Peaceful Piano", creator = "DistrokidOfficial", music = true, gain = 0.2 },
    Peaceful = { id = 72197885740476, name = "Peaceful Piano", creator = "DistrokidOfficial", music = true, gain = 0.31 },
    Neoclassical = { id = 140509927635162, name = "Peaceful Piano Chill Neoclassical Piano BJ", creator = "DistrokidOfficial", music = true, gain = 0.32 },
    Starlight = { id = 87216533435532, name = "Dreamy Starlight (Calm Night Piano)", creator = "DistrokidOfficial", music = true, gain = 0.23 },
    Window = { id = 134071496659126, name = "Cozy Window Spring View", creator = "DistrokidOfficial", music = true, gain = 0.22 },
    Rainy = { id = 136687089974030, name = "Rainy Day Work Piano", creator = "DistrokidOfficial", music = true, gain = 0.29 },
    Acoustic = { id = 96717510025217, name = "Peaceful Day - Warm Acoustic Instrumental", creator = "DistrokidOfficial", music = true, gain = 0.36 },
    Wind = { id = 9114057104, name = "Desert Wind Whistley Light Gusts 1 (SFX)", creator = "ProSoundEffects" },
    Chime1 = { id = 9116394545, name = "Magic Glows Soft Clusters Of Chiming Hits 1 (SFX)", creator = "ProSoundEffects" },
    Chime2 = { id = 9116394876, name = "Magic Glows Soft Clusters Of Chiming Hits 2 (SFX)", creator = "ProSoundEffects" },
    Chime4 = { id = 9116395089, name = "Magic Glows Soft Clusters Of Chiming Hits 4 (SFX)", creator = "ProSoundEffects" },
    Whoosh = { id = 9125648149, name = "Magic Zoom Up Sharp Tubular Whoosh Fast Hiss (SFX)", creator = "ProSoundEffects" },
    Step1 = { id = 140594308250996, name = "Stone Footstep 5 (SFX)", creator = "YuvoNet" },
    Step2 = { id = 82615619091463, name = "Stone Footstep 6 (SFX)", creator = "YuvoNet" },
    Click = { id = 17582213219, name = "Click - Soft UI", creator = "tDaymon" },
    Checkpoint = { id = 135165335432475, name = "Success Correct Sound", creator = "0FFZ3TI" },
    Transition = { id = 99465753537158, name = "Success_Chime", creator = "LosPalmosLLC" },
    ObjectHum = { id = 9116393976, name = "Magic Glow Short Pulsing Bursts 9 (SFX)", creator = "ProSoundEffects" },
    Wood = { id = 9126267413, name = "Wood Hit Giant Wood Beam Dull Thuds Knocks 1 (SFX)", creator = "ProSoundEffects" },
    Chime3 = { id = 9116394756, name = "Magic Glows Soft Clusters Of Chiming Hits 3 (SFX)", creator = "ProSoundEffects" },
    Chime6 = { id = 9116395179, name = "Magic Glows Soft Clusters Of Chiming Hits 6 (SFX)", creator = "ProSoundEffects" },
})
local soundtrack = { "Felt", "Slow", "Peaceful", "Neoclassical", "Starlight", "Window", "Rainy", "Acoustic" }
Catalogue.themes = table.freeze({ Tutorial = soundtrack, Regular = soundtrack, Hangout = soundtrack })
-- Gain, pitch and cooldown are deliberately restrained. Shared families coalesce repeated events.
Catalogue.motion = table.freeze({ Gravity = { asset = "Whoosh", gain = .18, pitch = .72 }, Object = { asset = "ObjectHum", gain = .35, pitch = .85 } })
Catalogue.cues = table.freeze({
    Rotate = { assets = { "Whoosh" }, gain = 0.16, pitch = 0.75, cooldown = 1.2 },
    Sphere = { assets = { "Wood" }, gain = 0.24, pitch = 1.1, cooldown = 1.5 },
    ObjectGrab = { assets = { "Chime2" }, gain = .42, pitch = .9, cooldown = .25 },
    ObjectRelease = { assets = { "Wood" }, gain = .24, pitch = 1.2, cooldown = .25 },
    ObjectAlign = { assets = { "Chime6" }, gain = .45, pitch = 1, cooldown = .8 },
    Tower = { assets = { "Wood" }, gain = 0.16, pitch = 1, cooldown = 1 },
    Align = { assets = { "Chime1" }, gain = 0.55, pitch = 0.9, cooldown = 1.5, family = "alignment", duck = true, duckDuration = 1 },
    Bridge = { assets = { "Chime2" }, gain = 0.42, pitch = 0.85, cooldown = 1, family = "alignment", duck = true, duckDuration = 0.6 },
    BridgeOff = { assets = { "Wood" }, gain = 0.2, pitch = 0.8, cooldown = 1 },
    Step = { assets = { "Step1", "Step2" }, gain = .055, cooldown = .3, variation = .08 },
    Land = { assets = { "Step1", "Step2" }, gain = .09, pitch = .85, cooldown = .3 },
    Collect = { assets = { "Chime3" }, gain = 0.65, pitch = 0.9, cooldown = 1.5, duck = true, duckDuration = 1.3 },
    Enter = { assets = { "Transition" }, gain = 0.14, pitch = 1, cooldown = 2, duck = true, duckDuration = 0.8 },
    Death = { assets = { "Step2" }, gain = 0.09, pitch = 0.6, cooldown = 2 },
    Respawn = { assets = { "Chime6" }, gain = 0.09, pitch = 0.8, cooldown = 2 },
    Complete = { assets = { "Checkpoint" }, gain = 0.55, pitch = .9, variation = 0, cooldown = 0, duck = true, duckDuration = 2, duckLevel = .35 },
    Unlock = { assets = { "Chime2" }, gain = 0.2, pitch = 1.12, cooldown = 2 },
    Gleams = { assets = { "Chime1" }, gain = 0.16, pitch = 1, cooldown = 1.5 },
    Button = { assets = { "Click" }, gain = 0.48, pitch = 0.9, cooldown = 0.12 },
    Invite = { assets = { "Chime1" }, gain = 0.18, cooldown = 1 },
    Accept = { assets = { "Chime2" }, gain = 0.2, cooldown = 1 },
    Hint = { assets = { "Chime1" }, gain = 0.2, pitch = .9, cooldown = 1 },
    Purchase = { assets = { "Chime4" }, gain = 0.28, cooldown = 2, duck = true },
    Error = { assets = { "Click" }, gain = 0.18, pitch = .55, cooldown = 1 },
})
function Catalogue.validPreference(key, value)
    if key == "audioMuted" then return type(value) == "boolean" end
    return Catalogue.defaults[key] ~= nil and type(value) == "number" and value == value
        and value >= 0 and value <= 100 and value % 5 == 0
end
return table.freeze(Catalogue)
