# PP-AUDIO-004 — Identity and synchronization

29 November 2026. Main development place 127176765363804. Saved development
version **343**, unpublished. Manual restored; test appendices/remotes removed.
No uploads, invented IDs, gameplay/physics/progression/commerce changes.

## Selected assets and gains

| Role | Creator Store asset | ID | Decoded duration | Gain / pitch |
|---|---|---:|---:|---|
| Universal success | Success Correct Sound — 0FFZ3TI | 135165335432475 | 0.6875s | .55 / .90, fixed |
| UI click | Click - Soft UI — tDaymon | 17582213219 | 1.4099s | .48 / .90 |
| Object movement | Magic Glow Short Pulsing Bursts 9 (SFX) — ProSoundEffects | 9116393976 | 1.6923s | up to .35 / .85–1.05 |
| Gravity movement, retained | Magic Zoom Up Sharp Tubular Whoosh Fast Hiss (SFX) — ProSoundEffects | 9125648149 | 0.7233s | up to .18 / .72–.92 |

The success sound replaces checkpoint 129517269597888. Its slightly lowered pitch
and existing comfort EQ aim for a warmer melodic confirmation; effective playback
is approximately **0.764s**. Universal confirmed-completion/replay handling,
deduplication, exclusivity and completion ducking are preserved.

The UI asset replaces 88442833509532 (34ms); button gain increases from .26 to .48.
One GUI activation binds one cue, with the existing 120ms cooldown. The blue and
gold sphere grips are now excluded from generic click binding so release does not
add a second menu-click sound to their dedicated interaction feedback.

Object grab uses retained Chiming Hits 2 **9116394876**, gain .42/pitch .90.
Release uses Wood **9126267413**, .24/1.20. Confirmed geometric alignment uses
Chiming Hits 6 **9116395179**, .45/1.00. These are separate from collectible-sphere
Chiming Hits 3 **9116394756**. Neither object movement nor these interaction cues
duck music. Personal blue-sphere grab retains its separate wooden feedback.

All three new assets were found as free Creator Store Audio listings, loaded and
decoded in the development place and client. No integrated authorization failure
was observed. Usage follows Roblox's
[Creator Store audio guidance](https://create.roblox.com/docs/audio/assets).
No asset permissions, ownership, uploads or sale settings were changed.

## Lifecycle audit and synchronization

Previously, gravity compared accumulated snapshot angles and retriggered a
one-shot after a cooldown, while object movement compared acknowledgment angles.
That could sound late, repeat independently of visible rotation, and miss small
golden-sphere movements.

The existing AudioController now keeps **one reusable motion voice per local
Gravity/Object channel**. There is no new server audio protocol or physics system.

- Blue Navigator supplies the actual smoothed frame it paints after its tick,
  gated by the existing accepted session/holding state. Unaccepted or rejected
  capture is silent. Shared Guide/Watch presentation supplies the validated,
  interpolated frame actually rendered on that listener. Snapshot callbacks no
  longer trigger gravity one-shots; the two legacy state-handler Rotate calls
  were also removed during final source reconciliation.
- Angular speed uses relative rotations rather than Euler direction, supporting
  CW/CCW and reversals. Volume follows square-root intensity above a small jitter
  threshold, with speed-sensitive pitch. A 120ms activity window bridges normal
  replication gaps; exponential fades handle settling. There is no repeating
  attack timer or stacked whoosh. Missing/stale render samples fade to silence.
- Context changes reset the reference frame. Hard rebases and long frame gaps
  are ignored rather than converted into delayed bursts. Cancelled blue gestures
  suppress correction whooshes until the next accepted grab/context.
- Gold movement samples the **actual owned private model pivot**, not predicted
  target angles or receipt of state packets. Grab/release follow accepted holding
  transitions. Alignment follows the model's replicated ObjectConnected change,
  so visual state and the cue agree. No new physical snapping mechanic was added.
  Closing/interruption stops the motion channel; idle holding does not hum.
- The controller's existing 20Hz update smooths and mixes these two bounded
  voices. Mute/zero preferences, teardown, completion priority and stale sampling
  stop them. Playback never authorizes movement, grants completion or changes a
  player's private geometry. One listener cannot emit this audio to others.

Frequent rotation and sphere feedback no longer ducks music. All eight BGM asset
definitions, gains, theme pools, soundtrack settings and defaults were compared
against PP-AUDIO-003 and remain identical. Ambience, EQ and saved preferences are
unchanged. Completion still has its own stronger ducking treatment.

## Actual tests

Evidence: `evidence/PP-AUDIO-004/solo.json`, `adapters.json`, `multiplayer.json`.
Fixtures in `tests/AudioIdentity.*` are not mapped by Rojo and were removed from
the saved place.

- Actual server-backed blue Navigator grab/drag/end, reversal and cancellation:
  one voice through the moving gesture, stopped at idle, no additional late
  cancellation-correction start. Full rim CW then CCW turns also used one voice.
- Native mouse drags exercised the real blue and golden sphere GUI bindings.
  Final golden mouse drag changed accepted yaw to about **10.40 degrees**, with
  one added grab, movement voice and release; movement was silent after settling.
- Actual golden Navigator reversal and alignment: each gesture used one movement
  voice. Accepted yaw reached approximately **0 degrees**, ObjectConnected
  produced one alignment cue, and idle/released voices stopped.
- Existing real TurningGate test passed: actual pedestal prompt, private physical
  geometry rotation, independent personal frame, server-confirmed Level 7 clear
  and Level 8 successor. New completion played once. BGM Rainy Day Work Piano
  continued from approximately 24.47s to 39.53s.
- Actual two-client test: **9/9 checks passed**, including private rotation
  isolation, normal Guide consent roles, one shared motion voice per listener,
  common controlled subject, silence after settling, continuous music and STOP
  restoring independent roles.
- Native injected Button Y/B focus/exit worked. A live stick adapter test drove
  the real Navigator tick and protocol in both directions, using one voice and
  stopping at neutral/release. This is **not** a physical gamepad analog test.
- Native Settings click produced exactly **one** playing Button voice using the
  new ID at gain .48, while music remained at .40. Sphere grips no longer receive
  that generic click binding. Frequent motion did not duck the soundtrack.
- New success played with advancing BGM; sampled gain-weighted PlaybackLoudness
  proxy was about **102** versus **29** for music. Duplicate completion rejected.
  This is engine mix evidence, not calibrated loudness or a listening verdict.
- Existing ObjectSphereParity client suite passed: shared geometry, center/rim
  gain, smoothing, horizontal projection, blocked reconciliation and axis limits.
  No changed-script runtime errors were observed. Existing plugin/image warnings
  include unrelated 203785492. Rojo build and git diff --check pass; all five
  changed Studio sources compile and match repository hashes.

## Remaining listening and device concerns

No full human headphone/speaker audition was performed. Asset labels, decoding
and amplitude measurements do not prove warmth, melodic fit, comfort or perceived
audibility. Review the new success timbre, soft-click tail, and repeated-loop seams
during unusually long rotations, especially at loud saved SFX settings.

Physical touch, phone/tablet audio performance and physical gamepad testing remain
outstanding. Touch shares the existing pointer capture/drag/end navigator path,
but no native touch injection or hardware touch sequence was available in this
pass. Device simulation alone would not establish touch-input or listening QA.
Watch uses the same validated shared render adapter as Guide; a fresh Watch
session was not separately repeated in this pass. Production rejoin persistence
and real purchases were not exercised.
