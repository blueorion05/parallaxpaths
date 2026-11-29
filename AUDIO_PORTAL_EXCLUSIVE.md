# PP-AUDIO-006 — Portal-exclusive audio

29 November 2026. Main development place 127176765363804. No new assets,
uploads, physics, progression, commerce or publication changes.

## Cue identity and ownership

**Magic Glows Soft Clusters Of Chiming Hits 6 (SFX)**, ProSoundEffects,
**9116395179**, decoded **3.2295625s**, is reserved for `Portal`. Preferred gain
**.09**, pitch **.8**, existing small pitch variation and EQ are preserved.
Nominal pitched duration is approximately **4.04s**. No new ducking was added.

`Respawn` and generic `Enter` cue definitions are removed. CharacterAdded no
longer requests audio; the existing visual respawn lifecycle remains. The generic
`data.entered` handler no longer requests audio. This handler is used by initial
entry, manual selection, Return to Start and automatic transitions, so it cannot
establish successful portal traversal by itself.

The audit also found ObjectAlign using this asset. To satisfy exclusive portal
ownership while keeping alignment feedback, ObjectAlign now uses the already
verified **Chiming Hits 2, 9116394876**, retaining gain .45, pitch 1 and cooldown
.8. No object-control or alignment mechanics changed. This is the only necessary
non-portal cue remapping; collectible sphere, grab/release/movement and UI audio
are untouched.

## Confirmed traversal timing and deduplication

The existing server-confirmed completion branch now calls `audio:portal` with
the same level/attempt camera-reset key as completion. It is not called from
touch previews, generic entry or character lifecycle events. Server validation
still owns supported goal traversal, completion and the normal successor/waiting
transition. Legitimate replays use a new attempt key and get the same portal cue.

`portal(key)` reserves one request per confirmed attempt and schedules it after
the separate completion priority window plus 50ms. At the current completion
asset/pitch this is approximately **1.064s after confirmation**, before the
existing 1.5s successor transfer. The player therefore hears distinct completion
then portal transition, without overlapping these two cues. At the latest level,
the confirmed clear still plays the portal cue before the existing waiting route.

A repeated key schedules nothing. A newer completed attempt supersedes an older
pending request; controller teardown cancels its effect. The existing two-second
arrival-family cooldown and active portal-voice guard remain. No delayed duplicate
is queued on level spawn. Muted/missing audio remains silent; no reward or
progression behavior depends on audio playing.

The existing death sound is retained. The eight BGM tracks/gains, music and
ambience settings, gravity synchronization, UI, EQ and saved preferences remain
unchanged. No server script or gameplay remote changed.

## Verification

Temporary fixture: `tests/AudioPortalExclusive.client.studio.luau`, not mapped by
Rojo. All tests use an Explore memory-only profile; Manual is restored before save.

- Initial client/character spawn: no Enter, Respawn or Portal cue, with music
  playing. Preferred asset still preloads successfully with its expected length.
- Actual Level 2 floor/wall portal traversal uses existing production movement,
  gravity and completion checks, without jumps or teleports. Initial/replay,
  both passed with 0.320-stud hold drift. Each added exactly one completion and
  one portal cue. Measured portal onset was **1.0658s** and **1.0660s** after
  completion. Repeated attempt keys were rejected.
- Manual level selection added no portal cue. Actual death and respawn retained
  exactly one Death cue and added no Portal/Enter/Respawn cue. BGM stayed on the
  same advancing Slow Peaceful Piano track through all checks.
- Evidence: `evidence/PP-AUDIO-006/results.json`. All three changed Studio scripts
  compile and match repository hashes. Rojo build and git diff --check pass.
  Fixture removed; Manual restored. Saved development **version 347**, unpublished.
  No new multiplayer test was run for this local trigger-only change; PP-AUDIO-004
  isolation coverage remains historical. The latest-level waiting route is covered
  by the shared confirmed-clear call path, not a new physical Level 8 clear here.

Physical headphone/speaker listening and touch/gamepad hardware are not repeated
for this narrow trigger change. Pleasantness follows the user's stated preference;
decoding/playback is technical verification, not a listening-quality judgment.
