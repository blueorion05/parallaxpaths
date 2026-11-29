# PP-AUDIO-002 — Pleasant audio refinement

29 November 2026. Development place 127176765363804; no publication or uploads.

## Curation and listening limits

All four PP-AUDIO-001 tracks were reviewed against the reported discomfort and removed from active playback: Celestial Aurora (1841460294), Ethereal Drone (1837463526), Floating On Air (1836657116), Quiet Interlude (125032085440264). The drone and synth-oriented set is replaced with one cohesive piano/acoustic pool independent of puzzle difficulty. Removing the whole prior set avoids retaining a suspected source of the reported high pitches; this does not claim that every old track was objectively unpleasant.

These eight free Creator Store candidates were selected by their piano/acoustic descriptions and titles. All are by DistrokidOfficial. Decoded lengths confirm full tracks rather than stings or short edits.

| Track | ID | Duration (seconds) | Sound gain |
|---|---:|---:|---:|
| The Weighted Key | Felt Piano Solo (Soft) | 97530796560291 | 188.24 | 0.36 |
| Slow Peaceful Piano | 126700974286630 | 213.83 | 0.20 |
| Peaceful Piano | 72197885740476 | 149.56 | 0.31 |
| Peaceful Piano Chill Neoclassical Piano BJ | 140509927635162 | 231.25 | 0.32 |
| Dreamy Starlight (Calm Night Piano) | 87216533435532 | 120.00 | 0.23 |
| Cozy Window Spring View | 134071496659126 | 163.48 | 0.22 |
| Rainy Day Work Piano | 136687089974030 | 174.40 | 0.29 |
| Peaceful Day - Warm Acoustic Instrumental | 96717510025217 | 162.12 | 0.36 |

Each ID was returned by Studio Creator Store Audio search and decoded in the actual development client. [Roblox's audio asset guidance](https://create.roblox.com/docs/audio/assets) permits Creator Store audio use in Roblox experiences. There were no asset uploads, custom audio, invented IDs or permission changes. See evidence/PP-AUDIO-002/assets.json for IDs, decoded durations and playback samples.

**Subjective limit:** no full human listening audition was performed by the agent. Metadata suggests the intended instrumental style, but does not prove absence of vocals, percussion, bright passages or discomfort throughout every track. These are provisional curation choices for an extended listening review, not an assertion of pleasantness based on decoding. In particular, the piano upper registers, harp sweep and magical chime tails still need headphone/speaker review.

## Mixing and continuity

New defaults are Master 100%, Music 40%, SFX 45%, Ambience 15%. Existing saved values are preserved, including explicitly saved audioMuted. Legacy volume=0 now mutes SFX only; it no longer synthesizes a global mute. Already saved global mute values remain untouched because there is no provenance to distinguish an explicit choice from a prior migration.

Individual music gains range 0.20–0.36, using conservative samples at 15/45/90 seconds to reduce stronger candidates. This is preliminary level matching, not integrated LUFS or a validated perceptual loudness measurement. No track is boosted above 0.36. Music EQ reduces highs by 12 dB and mids by 2 dB. SFX/ambience highs are reduced by 8 dB; ambience lows by 8 dB to limit wind rumble. SoundGroup volumes continue to multiply these gains; saved channel values are not rewritten.

The existing shuffled bags, prefetch, buffered-start protection, four-second equal-power crossfade, two-deck bound, ducking, missing-asset handling and respawn continuity remain. All context pools share the same tracks, and a current track continues when switching context. Music asset flags replace the old four hardcoded preload exclusions; this avoids eagerly loading eight long songs. No audio networking or gameplay architecture was added.

## Effects retained, replaced and removed

- Gravity alone retains Whoosh **9125648149**, gain 0.065, pitch 0.75, cooldown 1.2 seconds (formerly gain 0.12/cooldown 0.65).
- Sphere grab and golden object movement use a quiet wooden tap: **9126267413**, Wood Hit Giant Wood Beam Dull Thuds Knocks 1 (SFX), ProSoundEffects, **0.626 seconds**. Sphere gain 0.045; object movement 0.07. Sphere grab follows the existing accepted holding snapshot.
- Alignment retains Chiming Hits 1 **9116394545**, gain 0.12/pitch 0.9. Bridge appearance retains Hits 2 **9116394876**, gain 0.07/pitch 0.85; disappearance uses a very quiet wooden tap (0.035/pitch 0.8).
- Collection changes to Chiming Hits 3 **9116394756**, ProSoundEffects, **3.335 seconds**, gain 0.16/pitch 0.9.
- Portal entry changes to **1840525342**, Harp Glissando (A), APMOfficial, **9.038 seconds**, gain 0.10/pitch 0.9. It is separate from gravity and completion.
- Death becomes a subdued low stone thud using retained Step2 **82615619091463**, gain 0.09/pitch 0.6. Respawn changes to Chiming Hits 6 **9116395179**, ProSoundEffects, **3.230 seconds**, gain 0.09/pitch 0.8.
- Completion retains Chiming Hits 4 **9116395089**, gain 0.18/pitch 0.9. All named Chiming Hits are Magic Glows Soft Clusters Of Chiming Hits (SFX).
- Stone footsteps **140594308250996** / **82615619091463** remain with variation: step gain 0.055 (was 0.16), landing 0.09 (was 0.22). UI click **88442833509532** drops from 0.28 to 0.09 and has a 0.12-second cooldown. Other success/social cues are quieter.
- Jump and disconnection cues are deliberately silent. Existing harmless calls return false. This removes repeated whooshes without changing movement or consent.
- Desk Bell **9125485591**, its periodic cue and scheduling are removed. Architectural rumble **9118747853** is removed. Neither asset is loaded anymore.
- Desert Wind **9114057104** is retained at gain 0.035 outdoors / 0.012 in Level 5, down from 0.11 / 0.035, plus reduced ambience defaults and EQ. Its whistling character remains a subjective review item; it can be silenced with Ambience=0.

All remaining retained assets and original measured durations are catalogued in AUDIO.md. No gameplay geometry, physics, progression, rewards, commerce settings or receipt behavior changed.

## Verification

All 20 current assets decoded in the development client. All eight songs advanced at three sampled offsets. The 34 ms UI click finished between samples; the live-controller cue smoke test accepted it along with all other then-configured cues. No audio authorization failure was observed. Startup/UI image warnings for 203785492 are unrelated to this audio catalogue.

Solo live-controller checks verified retained saved preferences, corrected SFX-only migration, fresh defaults, all 20 configured cues before adding the sphere tap, retirement of the three silent cues, continuity across tutorial/regular/hangout contexts, completed shuffle transition, and music EQ. The sphere tap and final gain values are covered in the separate two-client regression.

Final actual two-client regression: **34/34 checks passed** (evidence/PP-AUDIO-002/multiplayer.json), including reserved whoosh mappings, retired cues, shared eight-track pools, saved preferences, SFX-only mute isolation, accepted-snapshot sphere tap, context continuity, completed bounded crossfade/shuffle, per-track gain and EQ. All four changed Studio scripts compile and match repository hashes. Rojo build and git diff --check pass. Temporary fixtures were removed and Manual mode restored. Saved **development version 337**, unpublished.

Physical listening and mobile performance remain unverified. Production rejoin persistence was not exercised; the existing persistence path is unchanged and Studio tests use ephemeral wallets. PP-AUDIO-001's historical 49-check fixture assumes audible jumps, a bell and the former defaults/migration; use the refinement fixture for those intentionally superseded expectations. This pass did not repeat the prior full physics/receipt suites because those systems were unchanged.
