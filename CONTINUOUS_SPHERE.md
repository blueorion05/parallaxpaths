# Continuous sphere development report — 26 November 2026

## Status

The overhaul is **not complete**. An isolated end-to-end prototype and two
existing-geometry pilots are implemented and tested. The default game has not
been migrated. Nothing was published or saved to Roblox.

The optical blockers in Levels 2, 7 and 10 are now resolved in the isolated
pilots. The full catalogue still needs integration and end-to-end verification.

## Optical milestone after 0be3155

- Added geometry-derived gates in `src/continuous/OpticalCatalogue.luau`:
  Level 2 uses the gallery throat and recessed opening; Level 7 uses both arch
  layers and their solid silhouettes; Level 10 uses the retained crest lamps,
  near arch silhouette and hanging lintels, with explicit near-to-far ordering.
  No level geometry, camera presets or fixed view indices were introduced.
- Aperture scores drive immediate local previews and smoothed bridge fading.
  The server reconstructs the camera, evaluates geometry and selects private
  collision masks. Hysteresis cannot enlarge the actual aperture or pass solid
  masonry. Separate evidence remains required for every collidable route deck.
- Fixed the pilot input check for identical float matrices without allowing
  movement packets to accumulate orientation changes outside a hold. Kept
  camera orientation distinct from per-route authorization in the client.
- Passed 4,860 yaw/pitch/roll samples, additional fine boundary searches, and
  independent aperture/depth assertions. All three rooms have valid alignments,
  graded previews and safe hysteresis bands. Side/rear views, reversed lamp
  ordering and inserted solid occluders were rejected. Avatar movement cannot
  translate the optical camera origin around a clue.
- Passed mouse-drag and keyboard traversals of Levels 2, 7 and 10 in Studio.
  Level 2 required both bridge crossings; Level 10 required all eight route
  decks. Rotating away in Level 7 withdrew collision (`ContinuousMask0`) while
  local preview transparency remained 0.815. The private collision matrix and
  avatar pass-through matrix passed; no two-client test is claimed.
- Targeted baseline suites passed: EarlyOptics, ChapterOptics, Illusions,
  Progression and LiveOperations. Continuous optics and the current gravity
  route regression passed. The pilot Rojo project builds successfully.
- Recovered the original route fixture under `ParallaxStages_PrePhase5` in the
  verified backups. The old test assumed the name `ParallaxBeforePhase4C`.
  The regression accepts the verified archive path and still requires all three
  originals and their pre-Phase-4C markers. It retains course, goal-normal,
  trim and original-part comparisons. Supplemental installer geometry from Git
  blob `b2aba80066cb3e8e63224bab545bc13e6f3d27a6` at `0a7ffdf` strengthens
  orientation, physical flags, metadata and mutation checks. No archive was fabricated.
- Preserved the prior pilot file as
  `ParallaxContinuousPilots-before-optics-20261126.rbxl` before saving this milestone.

**All 16 levels are not ready for migration.** The remaining gates are continuous
Seam/Tower/reflection and other route integration, all-level completions,
progression integration, Drive/Watch, multiplayer and device verification.
The default project and legacy controls are unchanged. This milestone does not
authorize or perform catalogue migration or publishing.

## Preserved state

- Original HEAD: `0a7ffdf`; tag `checkpoint/before-continuous-20261126`.
- Pre-existing tracked working-tree edits: Git snapshot
  `29c460beb9fc4bd80cd919db9c845bf285e25e04`, tagged
  `checkpoint/pre-continuous-working-tree-20261126`. The working tree was not
  stashed or reset. `before-continuous.patch` also preserves those edits.
- First tested prototype commit: `c126a29`.
- Canonical place: place ID `127176765363804`, universe `10772215833`.
  It was inspected, downloaded and left unchanged.
- Fresh canonical backup: `Parallax-before-continuous-20261126.rbxl`, SHA-256
  `9958051084C3F267C9DF161971379897D827FC55C6A64267726AFC56D482AFFA`.
- Local development files: `ParallaxContinuousPrototype.rbxl` and
  `ParallaxContinuousPilots.rbxl`. These are unpublished test places.

The original `Parallax-before-arcball.rbxl` was not modified. No DataStore,
purchase configuration, level IDs, saved progress or rewards were changed.

## Architecture

`src/continuous/Orientation.luau` composes orthonormal rotation matrices on SO(3).
Screen coordinates use X right/Y down; arcball projection uses X right/Y up/Z
toward the observer. Each drag composes an inverse screen-space rotation in the
camera basis. The frame rotates reference down `-Y`, heading `-Z` and the camera
arm together. Heading-only turns retain the down vector. There is no nearest
view/frame lookup or Euler-angle accumulation in the new path.

`Camera.luau` reconstructs the camera from the validated frame, level settings,
authored room focus and server-observed avatar position. Optical rooms retain
their authored orbital origin while aiming toward the avatar. Other rooms
follow the avatar position. Release retains the frame. Camera collision and
local obstruction fading use the same render update in the fixture client.

`Physics.luau` wraps the production gravity assembly. It retains VectorForce,
LinearVelocity, AlignOrientation, server network ownership, ground/air force
caps and gravity-relative jumps. Ground motion uses the actual support normal.
The only production controller change is an optional `probeSupport()` sweep;
existing callers continue using the original ray. The sweep fixes diagonal
corner contacts that a center ray misses.

Suspension reuses the attachment and adds bounded AlignPosition. It disables
the planar motor and cancels world gravity during the hold. It does not anchor
or teleport. Grounded holds have a 12-second limit; airborne holds share a
1.25-second cumulative budget, restored only after sustained support outside a
hold. A 0.6-second update watchdog, cooldown, displacement bound and character
cleanup prevent indefinite or duplicate holds. Release blends physical gravity
to the accepted frame. A local cyan line shows proposed down while dragging.

`Session.luau` validates rotation matrices, epoch, monotonic sequence, packet
budget and angular update history. The client sends at most 20 updates/second,
with local render-rate preview. The server accepts no camera position, force,
gravity strength, alignment score, reward or bridge boolean from the client.

`Optics.luau` checks paired projected features, segment direction/length,
front-to-back depth ordering, visibility and explicit aperture crossings.
Alignment uses separate enter/retain thresholds. The pilot server alone
authorizes character/bridge collision groups and records supported deck
crossings. It never counts suspension as traversal.

`Renderer.luau` and `Skins.luau` isolate the shaded blue sphere and guides from
input. `sphere.blue.v1` is the default cosmetic ID. Ownership/equipment
interfaces currently authorize only that default; there are no purchases.

## Verified behavior

| Check | Observed result |
|---|---|
| SO(3), mixed drags, circular paths, 2,400-step drift | Passed Studio assertions |
| Heading-only rotation, retained released camera | Passed; actual released-frame drift measured as zero |
| Epoch, replay, malformed matrices, rotation/packet limits | Passed Studio assertions |
| Grounded hold under W and jump input | Server held the unanchored avatar; measured displacement zero |
| Roblox menu during hold | Server suspension ended; root remained unanchored |
| Suspension duplicate, watchdog and cumulative airborne exhaustion | Passed physical fixture |
| 35-degree slope, walk, brake, jump, land and unsupported fall | Passed physical fixture |
| Diagonal floor/wall corner and support budget recovery | Passed physical fixture |
| Existing 24 cardinal frames, six down directions, movement/jumps | Original physical frame regression passed |
| Stage 1 Hidden Path | Mouse drags aligned the actual clues; server enabled private collision; W traversal crossed the deck and reached the goal |
| Stage 1 normal gravity | Remained world-down despite camera manipulation |
| Stage 13 The Wall Becomes Ground | Mouse drags produced noncardinal up approximately `(-0.9996, 0.0251, 0.0139)`; W movement crossed WallPath/Traverse and reached the goal |
| Synthetic optics | Paired edges, depth, hysteresis, aperture, blocked, side and rear rejection passed |

The pilot completion flags are fixture assertions; they do not award progress.
The pilots use retained Stage 1 and Stage 13 templates without geometry edits.

The legacy Edit suites passed: `GravityOrientation`, `InputTrace`, `EarlyOptics`,
`ChapterOptics`, `Illusions`, `LiveOperations`, and `Progression`. Progression's
filesystem imports were adapted to the installed Studio ModuleScripts for this
run. Production and prototype Rojo builds passed.

At checkpoint `0be3155`, `GravityRoutes.studio.luau` failed because the canonical backup lacks
`ServerStorage.ParallaxBeforePhase4C`. The installed Stage 14–16 templates have
Phase 4C markers and course parts. An independent check passed all eleven
current course/goal support-normal queries. It does not replace the missing
archive checks. The archive was subsequently located under
`ParallaxStages_PrePhase5`; the current test verifies the retained parts against
both those originals and their immutable installer geometry.

## Compatibility gate

`Compatibility.studio.luau` evaluates the old geometric rules on temporary
template clones over a half-degree continuous orbit. It found:

| Occlusion route | Matching samples out of 720 |
|---|---:|
| Stage 2 ArchConnection | 295 |
| Stage 7 SilhouettePassage | 163 |
| Stage 10 PuzzleRoute | 354 |

These are unions of angular ranges, not single contiguous windows. The four-view
tests still pass, so those tests alone would miss the continuous-camera bypass.
Those counts describe the old evaluator at `0be3155`. The current pilot
catalogue supplies the aperture/depth constraints for these three rooms;
unsupported occlusion configurations continue to fail closed.

## Performance limits

The final physical fixture sampled 314 simulation steps: mean adapter CPU time
0.068 ms, worst 0.499 ms on this desktop session. This excludes the physics solver,
rendering, networking and other game systems.

Input-event to camera-update instrumentation measured about 0.78–0.94 ms during
the two pilot input sequences. It is a same-process timestamp measurement, not
input-to-photon latency. GPU frame time, bandwidth, network jitter and physical
device latency have not been measured.

## Run and review

1. Build the isolated fixture:
   `rojo build tests/continuous/prototype.project.json --output ContinuousPrototype-build.rbxl`.
2. Open the local file, Play, and require `ServerStorage.ContinuousTests`,
   `ContinuousOpticsTests` and `ContinuousPhysicalTests` on the server.
3. For pilots, make an external copy of the canonical place. Sync
   `tests/continuous/pilots.project.json` to that copy, then execute
   `PreparePilots.studio.luau` in Edit mode with `PILOT_LEVEL` 1, 2, 7, 10 or 13. It retains
   and disables the original main scripts. Do not connect the default project
   to the fixture or run both main controllers together.
4. Require `ContinuousCompatibility` in Edit mode to reproduce the catalogue
   audit of the old rules. Its temporary clones are removed after inspection.
   In the pilot Play server, run `ContinuousLevelOpticsTests` for the new
   aperture/adversarial checks and `CurrentGravityRoutesTests` for the recovered
   archive regression.
5. Inspect changes with `git diff` and the prototype commit. The default Rojo
   project deliberately does not mount the experimental runtime.

## Unmet acceptance criteria and remaining work

- Criteria 1–8 have isolated prototype/pilot evidence, not acceptance across all
  levels and devices. Cancel, death and timeout paths are implemented, but the
  complete transition/handoff matrix has not been exercised.
- Criteria 9–11 have alignment and occlusion pilot evidence in Levels 1, 2, 7
  and 10. Seam, Tower dial,
  reflection, legacy RequiredView routes and Stage 14–16 ordered courses still
  need continuous-runtime integration and real completions.
- Criteria 12–13 exist in the fixture. Occlusion restoration across Watch/Drive
  and cosmetic equipment persistence are not integrated into the game.
- Criterion 14 is **unmet**. No new multiplayer Drive/Watch implementation or
  two-client verification was performed. Existing production assistance remains
  unchanged; the isolated pilots do not expose it.
- Criterion 15 has passing baseline progression/operations tests and unchanged
  persistence source, but no integrated continuous-runtime regression.
- Criterion 16 is **unmet**: full-game completions and multiplayer remain
  untested, and the new runtime is not live. The supported route regression now passes.
- The old player-facing controls remain in the default game. They were not
  retired before the catalogue gate passed. The new fixture contains no preset
  camera or cardinal-gravity gesture conversion.
- Physical phone/tablet landscape orientations, touch, gamepad hardware, native
  chat/menu/Backpack combinations, and low-quality rendering still require
  verification. Touch/gamepad adapters have implementation but no device pass.

Next work is to integrate all-level authority,
collision masks, progression and consent-based assistance before retiring the
legacy controls. Retain the existing default runtime until those correctness
checks pass. Publishing remains prohibited.
