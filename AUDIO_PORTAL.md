# PP-AUDIO-005 — Portal arrival refinement

29 November 2026. Development place 127176765363804. No publication, uploads,
new asset sourcing, gameplay, progression, physics or commerce changes.

## Preferred sound and timing

The pleasant existing character-spawn sound is `Respawn`: **Magic Glows Soft
Clusters Of Chiming Hits 6 (SFX)**, ProSoundEffects, **9116395179**. Its decoded
duration is **3.2295625 seconds**. The existing pitch is **0.8**, gain **0.09**,
with the unchanged small pitch variation. Nominal playback lasts about **4.04s**.
The measured test instance used pitch 0.8151 and gain 0.09. No pitch increase,
new filtering, extra layering or music ducking was added to this preferred sound.

`Enter` now uses exactly that asset/gain/pitch. It is emitted by the existing
`data.entered` level-state handler after the server confirms entry/transition;
there is no new speculative GoalPad touch sound. `Respawn` remains attached to
the local player's CharacterAdded lifecycle. Thus actual portal traversal keeps
the distinct completion sound first; the preferred arrival chime accompanies the
existing successor entry timing rather than firing at the same instant as goal
completion.

Success_Chime **99465753537158** was used only by Enter and has been removed from
the active catalogue. It is no longer preloaded. The preferred reused asset was
already Creator Store verified; this pass also confirmed it decoded and played
in the actual client. No asset permissions were modified.

## Duplicate prevention

Enter and Respawn share the `arrival` cooldown family (two seconds). A single
tracked arrival voice also prevents either cue starting while the other is still
playing, including the pitched tail after the cooldown expires. The first valid
cue wins; there is no queued late duplicate. Later transitions/respawns can play
again after the voice and cooldown finish. Missing assets/mute remain silent.

The existing completion priority window is unchanged. Completion retains
**135165335432475**, its attempt-key deduplication and replay behavior. Only the
two arrival cue definitions, removal of the retired asset, and a three-line mixer
guard changed. BGM definitions/gains, defaults, gravity synchronization, sphere
feedback, UI cues, EQ and saved preference handling remain unchanged.

## Verification

- Live mixer with BGM: Enter played the reused asset; immediate Respawn was
  suppressed. Respawn was also suppressed at 2.2s while the arrival tail was
  still active. ID, decoded duration, gain and pitch were inspected.
- Actual Level 2 floor/wall traversal passed through the real portal using the
  existing production remotes and server physics, without teleports or jumps.
  Hold drift was 0.320 studs. Distinct completion played once and successor entry
  added exactly one arrival chime. BGM continued on the same track.
- Actual legitimate Level 2 replay also passed: completion count increased by
  exactly one; successor entry count increased by exactly one; Respawn did not
  also fire. Actual death/respawn increased total arrival count by one, using
  Respawn only, without adding a completion cue. The same Neoclassical track
  continued advancing throughout all three checks.
- Both changed Studio scripts compile and match repository source hashes. Rojo
  build and git diff --check pass. Retired ID has no remaining active catalogue
  or controller references. Priority completion, gravity, sphere, UI and all
  eight BGM definitions/gains were compared with the previous revision unchanged.
- Evidence: `evidence/PP-AUDIO-005/results.json`. Fixture removed; Manual mode
  restored. Saved development **version 345**, unpublished. No new multiplayer
  suite was needed for this listener-local arrival-only change; prior isolation
  coverage remains historical.

This narrow pass uses ephemeral Studio wallets/progression, not production data.
The diagnostic in `tests/AudioPortal.client.studio.luau` is not mapped by Rojo and
is removed before saving. Physical headphone/speaker listening and touch/gamepad
hardware were not repeated. The timbre choice follows the user's actual listening
preference; playback verification is not an independent pleasantness judgment.
