# Continuous sphere development report — 26 November 2026

## Status

The overhaul is **not complete**. An isolated end-to-end prototype and two
existing-geometry pilots are implemented and tested. The default game has not
been migrated. Nothing was published or saved to Roblox.

Catalogue rollout is stopped at a correctness gate: the old occlusion rules
admit unintended side/back sightlines under continuous rotation. The new
evaluator therefore refuses occlusion traversal without explicit architectural
aperture and front-to-back depth constraints. Levels 2, 7 and 10 need those
constraints authored and verified before migration. This is not evidence that
their geometry must be rebuilt.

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

`GravityRoutes.studio.luau` **failed** because the canonical backup lacks
`ServerStorage.ParallaxBeforePhase4C`. The installed Stage 14–16 templates have
Phase 4C markers and course parts. An independent check passed all eleven
current course/goal support-normal queries. It does not replace the missing
archive checks or verify unchanged historical FoldBridge/terrace geometry.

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
The new occlusion evaluator fails closed until each aperture/depth constraint is
specified. The full catalogue must not be switched to it in its current state.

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
   `PreparePilots.studio.luau` in Edit mode with `PILOT_LEVEL` 1 or 13. It retains
   and disables the original main scripts. Do not connect the default project
   to the fixture or run both main controllers together.
4. Require `ContinuousCompatibility` in Edit mode to reproduce the catalogue
   audit. Its temporary clones are removed after inspection.
5. Inspect changes with `git diff` and the prototype commit. The default Rojo
   project deliberately does not mount the experimental runtime.

## Unmet acceptance criteria and remaining work

- Criteria 1–8 have isolated prototype/pilot evidence, not acceptance across all
  levels and devices. Cancel, death and timeout paths are implemented, but the
  complete transition/handoff matrix has not been exercised.
- Criteria 9–11 are demonstrated only by Stage 1's alignment pilot. Occlusion
  rooms are blocked at the aperture/depth authoring gate. Seam, Tower dial,
  reflection, legacy RequiredView routes and Stage 14–16 ordered courses still
  need continuous-runtime integration and real completions.
- Criteria 12–13 exist in the fixture. Occlusion restoration across Watch/Drive
  and cosmetic equipment persistence are not integrated into the game.
- Criterion 14 is **unmet**. No new multiplayer Drive/Watch implementation or
  two-client verification was performed. Existing production assistance remains
  unchanged; the isolated pilots do not expose it.
- Criterion 15 has passing baseline progression/operations tests and unchanged
  persistence source, but no integrated continuous-runtime regression.
- Criterion 16 is **unmet**: the original route archive check fails, full-game
  completions and multiplayer remain untested, and the new runtime is not live.
- The old player-facing controls remain in the default game. They were not
  retired before the catalogue gate passed. The new fixture contains no preset
  camera or cardinal-gravity gesture conversion.
- Physical phone/tablet landscape orientations, touch, gamepad hardware, native
  chat/menu/Backpack combinations, and low-quality rendering still require
  verification. Touch/gamepad adapters have implementation but no device pass.

Next work is to author and verify the three occlusion apertures, obtain the
missing historical Phase 4C archive, then integrate all-level authority,
collision masks, progression and consent-based assistance before retiring the
legacy controls. Retain the existing default runtime until those correctness
checks pass. Publishing remains prohibited.
