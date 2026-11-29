# PP-AUDIO-003 — Audibility and checkpoint feedback

29 November 2026. Main development place 127176765363804. No publication,
uploads, custom audio, invented IDs or commerce changes.

## Assets and completion behavior

The new universal completion cue is **Checkpoint Game Sound Effect**, creator
**ilyas020509**, Creator Store ID **129517269597888**, decoded duration
**0.897256 seconds**. It plays at pitch 1 with no random pitch variation.
It replaces Chiming Hits 4 for completion only; that asset remains for purchases.

Portal entry replaces Harp Glissando (A) **1840525342** (9.038 seconds) with
**Success_Chime**, creator **LosPalmosLLC**, ID **99465753537158**, decoded duration
**1.8 seconds**, pitch 1. The harp is removed from the active catalogue.

Both new IDs came from free Creator Store Audio search results and loaded and
played in the development client. Usage is based on Roblox's
[Creator Store audio guidance](https://create.roblox.com/docs/audio/assets);
no permission or asset ownership settings were altered. No integrated asset was
inaccessible in this verification. Search candidates were not uploaded or copied.

All successful level IDs use the existing server-confirmed completion handler,
including replay clears. The existing level/attempt camera-reset key still guards
the handler; AudioController also rejects a repeated completion key. Replay
attempts receive a new key. No first-clear-only condition was introduced.

Completion clears currently playing SFX, bypasses the ordinary 12-voice rejection
and reserves its duration plus 0.25 seconds against new competing SFX. A new valid
completion replaces rather than overlaps a currently playing checkpoint. Confirmed
completion packets no longer schedule the extra unlock chime; a previously queued
unlock is also rejected during the reserved window. Brief music ducking targets
35% of the player's music setting for two seconds, then eases back. This does not
restart or stop music. Muted/unavailable audio still fails silently; audio does
not alter completion, rewards or progression.

## Gains and defaults

Fresh SFX default is **75%** (was 45%); Master/Music/Ambience remain 100/40/15.
Existing saved SFX choices, including 0 and 45, remain untouched. The corrected
SFX-zero migration remains intact. These are per-Sound gains before multiplying
by channel/master settings, not promises of equal perceived loudness:

| Cue | Previous gain | New gain |
|---|---:|---:|
| Gravity rotation | .065 | .16 |
| Sphere grab | .045 | .24 |
| Golden object | .07 | .16 |
| Alignment | .12 | .55 |
| Bridge appears | .07 | .42 |
| Bridge disappears | .035 | .20 |
| Collection | .16 | .65 |
| Portal entry (new asset) | .10 | .14 |
| Completion (new asset) | .18 | .48 |
| UI click | .09 | .26 |
| Unlock | .10 | .20 |
| IQ gain | .08 | .16 |
| Invite | .10 | .18 |
| Acceptance | .11 | .20 |
| Hint | .10 | .20 |
| Purchase | .16 | .28 |
| Error | .10 | .18 |

Source loudness differs substantially: the checkpoint is measurably stronger than
the collection chime despite its smaller gain number. Footsteps (.055), landing
(.09), death (.09) and respawn (.09) retain their per-Sound gains; the channel
default increase applies for fresh players. Gravity whoosh remains gravity-only.
All eight piano/acoustic tracks, their individual gains, wind, comfort EQ and
intentionally silent Jump/Disconnect/Resonant cues remain unchanged.

Rotation/sphere/alignment/bridge/collection/entry now briefly duck music to 60%
for 0.5/0.4/1.0/0.6/1.3/0.8 seconds respectively. The existing smoothing avoids
abrupt music cuts. Cooldowns, player-local audio and support-based movement stay.

## Verification and limits

The live-controller test played nine priority cues **while music was advancing**
at Music 40%, SFX 75%. Every cue played; both replacement assets decoded with
nonzero durations. Completion's sampled amplitude proxy was about 143 versus
17 for concurrent music; portal about 42 versus 22. These are sampled Roblox
PlaybackLoudness multiplied by gains, not calibrated SPL, LUFS, masking analysis
or proof of pleasantness. The 34 ms UI click can fall between samples.

The first music-on pass exposed comparatively weak magical chimes, so alignment,
bridge and collection gains were raised further; the stronger portal/checkpoint
assets were reduced from initial candidate gains. Final mixed evidence is in
`evidence/PP-AUDIO-003/mix.json`.

Duplicate completion invocation was rejected, a competing unlock was suppressed,
and a fresh replay key was accepted. Server checks passed for fresh 75%, retained
0/45/75/100 preferences, SFX-only zero, eight unchanged music entries, retained
silent cues and gravity-only whoosh. `tests/AudioCheckpoint.client.studio.luau`
is a temporary live-controller diagnostic, not mapped by Rojo.

Real Level 2 initial and legitimate replay clears both passed: each added exactly
one checkpoint, no unlock, and retained the same advancing music track. Confirmed
attempt keys were 2:1 and 2:3. Both used actual floor/wall movement without jumps
or teleports; hold drift was 0.320 studs. See traversals.json beside mixed evidence.
All four changed Studio sources compile and match repository hashes. Rojo build
and git diff --check pass. Fixture removed; Manual restored. Saved development
version **339**, unpublished; subsequent save reported no unsaved changes.

No physical headphone/speaker/mobile listening audition was
performed. The selected checkpoint is a short checkpoint-labelled Creator Store
candidate; recognizability, cheerfulness and comfort remain subjective listening
checks. Louder transients, portal timbre and high-volume saved settings deserve
human review. No new full multiplayer or receipt suite was run for this local
mixing change; earlier isolation/receipt coverage remains historical.
