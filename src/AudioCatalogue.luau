-- PP-AUDIO-002. Creator Store assets only; names/provenance and load evidence in AUDIO.md.
local Catalogue = {}
Catalogue.defaults = table.freeze({ masterVolume = 100, musicVolume = 40, volume = 45,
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
    Click = { id = 88442833509532, name = "ui-simple-button-click", creator = "AmbientSorcery" },
    Harp = { id = 1840525342, name = "Harp Glissando (A)", creator = "APMOfficial" },
    Wood = { id = 9126267413, name = "Wood Hit Giant Wood Beam Dull Thuds Knocks 1 (SFX)", creator = "ProSoundEffects" },
    Chime3 = { id = 9116394756, name = "Magic Glows Soft Clusters Of Chiming Hits 3 (SFX)", creator = "ProSoundEffects" },
    Chime6 = { id = 9116395179, name = "Magic Glows Soft Clusters Of Chiming Hits 6 (SFX)", creator = "ProSoundEffects" },
})
local soundtrack = { "Felt", "Slow", "Peaceful", "Neoclassical", "Starlight", "Window", "Rainy", "Acoustic" }
Catalogue.themes = table.freeze({ Tutorial = soundtrack, Regular = soundtrack, Hangout = soundtrack })
-- Gain, pitch and cooldown are deliberately restrained. Shared families coalesce repeated events.
Catalogue.cues = table.freeze({
    Rotate = { assets = { "Whoosh" }, gain = 0.065, pitch = 0.75, cooldown = 1.2 },
    Sphere = { assets = { "Wood" }, gain = .045, pitch = 1.1, cooldown = 1.5 },
    Tower = { assets = { "Wood" }, gain = 0.07, pitch = 1, cooldown = 1 },
    Align = { assets = { "Chime1" }, gain = 0.12, pitch = 0.9, cooldown = 1.5, family = "alignment" },
    Bridge = { assets = { "Chime2" }, gain = 0.07, pitch = 0.85, cooldown = 1, family = "alignment" },
    BridgeOff = { assets = { "Wood" }, gain = 0.035, pitch = 0.8, cooldown = 1 },
    Step = { assets = { "Step1", "Step2" }, gain = .055, cooldown = .3, variation = .08 },
    Land = { assets = { "Step1", "Step2" }, gain = .09, pitch = .85, cooldown = .3 },
    Collect = { assets = { "Chime3" }, gain = 0.16, pitch = 0.9, cooldown = 1.5, duck = true },
    Enter = { assets = { "Harp" }, gain = 0.1, pitch = 0.9, cooldown = 2 },
    Death = { assets = { "Step2" }, gain = 0.09, pitch = 0.6, cooldown = 2 },
    Respawn = { assets = { "Chime6" }, gain = 0.09, pitch = 0.8, cooldown = 2 },
    Complete = { assets = { "Chime4" }, gain = 0.18, pitch = 0.9, cooldown = 2, duck = true },
    Unlock = { assets = { "Chime2" }, gain = .10, pitch = 1.12, cooldown = 2 },
    Gleams = { assets = { "Chime1" }, gain = .08, pitch = 1, cooldown = 1.5 },
    Button = { assets = { "Click" }, gain = 0.09, pitch = 0.9, cooldown = 0.12 },
    Invite = { assets = { "Chime1" }, gain = .10, cooldown = 1 },
    Accept = { assets = { "Chime2" }, gain = .11, cooldown = 1 },
    Hint = { assets = { "Chime1" }, gain = .10, pitch = .9, cooldown = 1 },
    Purchase = { assets = { "Chime4" }, gain = .16, cooldown = 2, duck = true },
    Error = { assets = { "Click" }, gain = .10, pitch = .55, cooldown = 1 },
})
function Catalogue.validPreference(key, value)
    if key == "audioMuted" then return type(value) == "boolean" end
    return Catalogue.defaults[key] ~= nil and type(value) == "number" and value == value
        and value >= 0 and value <= 100 and value % 5 == 0
end
return table.freeze(Catalogue)
