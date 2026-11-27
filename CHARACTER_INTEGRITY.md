# PROMPT ID: PP-CHAR-FIX-001

27 November 2026. Main development place 127176765363804, universe 10772215833.
Saved development **version 231**, not published. No old places opened or backups
created. Unrelated existing repository changes were left alone.

## Confirmed cause

Reproduced inside Level5 after production traversal across its optical spans and
up the wall into the existing dome. Native keyboard, wheel and sphere input were
used for the reproduction. At near-camera distance, CameraView temporarily hid
eight accessories. HoldPresentation captured those LocalTransparencyModifier=1
values as its appearance baseline and copied them to its visual proxy. Switching
the camera fade to the proxy restored the physical character, but hold cleanup
then restored the stale hidden values. All eight accessories remained invisible
after release and at 40.696 studs camera distance, with no proxy remaining.

The physical avatar retained all 25 BaseParts, 15 AnimationConstraints and eight
RigidConstraints, and health remained 100. These are the current avatar's modern
rig/accessory connections, rather than Motor6Ds/AccessoryWelds. No physical part
destruction or detachment was reproduced. Body parts use the same faulty
transparency capture path, but persistent body-part disappearance was not
independently reproduced in this gameplay session.

## Focused changes

- ClientMain restores the previous frame's near-camera fade before any hold
  capture/restore, and prepares the hold before changing the displayed camera.
  CameraView's distance, fading thresholds, collision and zoom policies stay intact.
- continuous/HoldPresentation captures the full camera-relative rotation and limb
  offsets. It no longer flattens heading and forces screen-up over 0.10 seconds.
  Regrabs capture the currently displayed return pose. The proposed-down arrow is
  independent; the existing 0.28-second return blend remains.
- continuous/Physics captures the root's actual rotation at Begin and retains that
  constraint target during suspension. Existing release gravity/heading smoothing,
  positional limits, watchdog, air budget, forces and momentum handling remain.
- Added temporary live diagnostics, presentation regressions and two-client
  fixtures under tests/Character* and tests/HoldPresentation.client.studio.luau.

Source synchronization used targeted Source writes to the existing Rojo
default.project.json mapping. Rojo 7.7.1 sourcemap and final installed-source
equality checks passed; no Rojo network listener was found. No geometry, rig,
collision policy, server optical authorization, tutorial or progression changes.

## Actual Studio results

- Post-fix production traversal returned to the dome. Repeated native holds from
  ordinary, sideways wall, inverted ceiling and diagonal gravity retained all
  physical parts/connections and health 100. The original close-camera/hold/
  release/clearance sequence restored all eight accessories; no stale appearance
  baselines were recorded in nine measured live holds.
- Capture orientation error was zero. Maximum camera-relative held rotation
  variation was 0.000977 radians (about 0.056 degrees); cosmetic positional drift
  was zero. Physical constraint settling measured at most 0.001761 radians and
  0.323 studs. Release returned to the selected gravity with existing heading
  transport and no damage. Close-camera fading still intentionally applies.
- Native menu cancellation produced Cancel. A test death while physically held
  removed the proxy; a new character respawned at health 100 with zero hidden
  visible parts. No automatic recovery/respawn feature was added.
- A real Space jump rose from Y=2.650 to 8.547; Begin occurred at Y=8.147.
  Holding beyond the air budget ended suspension and removed the proxy, and the
  avatar fell back to the floor. W/A/S/D each produced observed motion and health
  remained 100; short key pulses were smoke checks, not new movement benchmarks.
- Eight synthetic cases passed R6/R15 limb layouts, Motor6Ds/accessory welds,
  duplicate accessory names, four orientations, full apparent hold rotation,
  quick regrab during release, near-fade restoration and death cleanup.
- Two actual Studio clients passed 15 independent POV, hold/release, zoom,
  Watch, consent Guide, observer/owner input rejection, cancellation cleanup and
  Stop-restoration checks. The initial fixture timed out because the existing
  tutorial social gate correctly blocked Watch; the successful rerun dismissed
  the tutorial through its normal finish/remember flow before assistance tests.
- Full installed Level1 route regression passed: optical alignment, suspension,
  supported crossing and clear, tutorial visibility/dismissal, replay, arbitrary
  gravity/cancel, invalid crossing fall/respawn and private collision masks.
- Continuous SO(3)/protocol, 16 screen-basis cases, installed FirstAlignment,
  SealedObservatory enclosure and tutorial contracts passed. Git whitespace and
  Rojo sourcemap checks passed. The legacy continuous/LevelOptics suite failed on
  an incompatible puzzle shape; it targets retired IDs 2/7/10 and is not counted
  as passing. It was left unchanged; current content suites above passed.

## Remaining limits / handoff

No physical detach/destruction was reproduced, and no claim is made to repair an
unobserved structural failure. Real R6 gameplay, additional accessory packages,
physical touch/gamepad, extended collision stress and a frame-by-frame visual
release review remain useful follow-ups. R6 coverage here is a synthetic layout
and Motor6D/weld regression, not a full R6 gameplay pass. Camera obstruction may
still temporarily fade parts until clearance returns.

Studio is left in Edit, Explore enabled and ParallaxTestStage cleared. Temporary
scripts, hooks, remotes and play-only diagnostics were removed. Installed changed
sources match the repository. Version231 was saved after cleanup, not reopened.
All tests used memory profiles; no publishing or live record access.
