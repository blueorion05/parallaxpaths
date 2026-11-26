# Continuous sphere development report — 26 November 2026

## PP-MECH-003 — sphere presentation and hold/release

Continued from `b4ecad2` in the same local `ParallaxContinuousRuntime.rbxl`
(place/universe zero). The Rojo plugin was disconnected; only targeted source
writes to that local Studio instance were used. Existing backups were retained;
`Parallax-before-mechanics.rbxl` still hashes to
`150EF75D1C1126CE8D649401A247759C2F7C44E3E5D8C43787399019331A6276`.

Implemented:

- Removed the latitude/longitude grid. The blue body retains lighting/shading
  and a small pearl for visible motion. A faint screen-space ring marks the
  existing center/rim boundary and brightens for rim hover or deliberate roll.
  No instructions, orientation presets or control restrictions were added.
  PP-MECH-002 gain, filtering, smoothing and gesture mapping remain unchanged.
- Added shared `HoldPresentation`, used by the Playground and main client. A
  local visual copy freezes the current avatar pose while the real character
  remains under the existing server suspension. The copy has no scripts, forces,
  collision, touch or queries and never replicates to the server. Original local
  visibility/effects are restored on release, cancellation, context change/death.
- A 0.10-second acquisition blend centers the held avatar and makes it upright
  on screen. Only temporary camera aim changes: authored orbit origins and the
  selected sphere frame are retained. The environment turns around the stationary
  visual; no level geometry is rotated. A subtle local arrow shows proposed down
  (world-down in the preserved normal chapters).
- Release blends presentation and live animation offsets back to the real body
  over 0.28 seconds. Existing physical gravity/AlignOrientation recovery remains
  unchanged; no new velocity assignments, impulses, physical anchoring or motor
  controller were introduced. Optical rooms return smoothly to authored framing.
- Cancel/timeout returns to the last released frame using the existing smooth
  response. A stale preview acknowledgement cannot block Cancel or choose a new
  orientation; server epoch/sequence/matrix/rate validation remains in force.
- `GravityPolicy` now makes continuous physical gravity the default for **all
  future IDs above the preserved 1–16 catalogue**, without a per-stage opt-in.
  It is a compatibility boundary, not a gravity-stage category. No future level
  was registered. All existing chapter gates, geometry and progression remain
  unchanged. Universal catalogue activation is architectural only; the existing
  physical implementation remains active in the Playground fixture.

Studio checks actually performed:

- Real mouse up/down/left/right, diagonal, repeated grabs and deliberate rim
  circles passed. Ordinary 10-pixel Playground drags remained about 3.18 degrees;
  heading-only drags retained their down vector (dot product 1).
- Held presentation stayed stationary and upright through the recorded drags:
  zero world-position drift in the visual and screen-up dot product approximately
  1 after acquisition. Final main-game large-drag sampling measured under 0.15
  pixels from screen center across 150 settled hold frames. The isolated framing
  check measured zero change to camera origin. The server had no cosmetic copy;
  the real root stayed unanchored and retained gravity during manipulation.
- Grounded release returned visibility and removed the visual. An airborne
  fixture placement followed by a real grab/release consumed budget (0.28 seconds
  remaining observed), then landed safely. Menu cancellation retained released
  gravity and returned the camera; main-game cancellation restored the previous
  frame exactly. Death during holds cleaned constraints and presentation; both
  Playground and main-game respawns were healthy and visible.
- The 18 physical and 12 runtime authority/lifecycle checks passed, including
  airborne exhaustion, watchdog, supported movement/jumping/landing, stale-Cancel
  handling, private crossing evidence, single assembly and unchanged chapter gates.
  Existing orientation/protocol assertions passed after the camera refactor.
- Level 1 was cleared by actual horizontal mouse alignment and W traversal after
  the final framing change: private route enabled, goal reached, Level 2 entered.
  It retained world gravity, stock Humanoid movement and no gravity collider.
- Default/mechanics Rojo builds and focused diffs passed; prototype/pilot
  dependency builds also passed. All Play fixtures were removed by Stop.

Visual compromises: the held animation is intentionally frozen, with brief entry
and return blends; apparent avatar size can vary along existing optical orbits.
Already emitted cosmetic particles can linger briefly, but effects are not
duplicated by the visual copy. No unresolved failure remained in tested cases.
Other avatar shapes, physical touch/gamepad devices and universal activation in
future authored content were not tested. Final feel/rim discoverability approval
remains the user's own Studio playtest.

The canonical file is saved locally in normal main-runtime mode, with prototype
scripts disabled. Cloud version 135, production player data and all 16 templates
were untouched; no cloud save, publish, new development place or migration occurred.

## PP-MECH-002 — sphere controls and runtime gravity integration

Continued from `2f0f2d7` in the same local `ParallaxContinuousRuntime.rbxl`.
Verified place/universe zero, all 16 templates, and a disconnected Rojo plugin.
Source synchronization used targeted Studio MCP writes at the existing Rojo
paths. Cloud place `127176765363804`, development version 135, was untouched.

### Controls to evaluate personally

- The camera's inverse orbit was also rendered directly on the ball, making its
  visible markings move against the pointer. The ball now displays the inverse
  of that camera-relative transform; camera and sphere use the same displayed
  frame every render update.
- The old projected arcball varied gain/axis across the ball and introduced
  off-center twist. Camera-up yaw also tilted the horizon because the authored
  camera looks down. Ordinary grabs now yaw about navigation up and pitch about
  camera right. Normal chapters use world up; physical gravity uses its frame up.
  Authored tracking pan preserves the chosen roll without adding horizon tilt.
- Grab the **center** for predictable horizontal/vertical orbit. Grab the
  **outer rim** for free arcball rotation and deliberate roll/circular gestures.
  The mode is chosen at grab start (normalized radius >= 0.7), so crossing the
  rim during an ordinary drag does not unexpectedly switch behavior. There is
  no pole clamp, cardinal orientation, or release snap.
- Standard gain: **0.35 radians per sphere-radius of pointer travel**. The
  existing Camera speed setting scales gain: Slow 0.7x, Standard 1x, Fast 1.5x.
  The 94-pixel main sphere measured about **4.26 degrees per 10 pixels** at
  Standard; the 126-pixel Playground sphere measured about 3.18 degrees, versus
  about 9 degrees before. Gain no longer accelerates near the rim.
- Subpixel input accumulates until 0.004 normalized radius (about 0.19 pixels on
  the main sphere). Set `Orientation.inputFilter=0` to disable this filter.
  Render response uses a 45/s exponential blend (22 ms time constant) and a
  4 rad/s catch-up cap. These are configured values, not input-to-photon timings.
  Release retains the currently displayed pose and discards any trailing target.

### Gravity integration and activation gate

`Runtime` now owns the existing Physics adapter's attach, validated sphere
messages, movement step, cancellation, watchdog, reticket and cleanup. ServerMain
routes physical movement/jump input through it and reuses the same production
assembly for ownership, movement validation, animation and death/recovery.
ClientMain selects movement/jump handling from the server's physical snapshot.
Private crossing evidence requires current authorization and actual support;
suspension cannot count. No second physical body/controller is created.

Activation is deliberately **gated for the entire existing catalogue**. Levels
1–12 retain normal world gravity; 13–16 retain legacy controllers. A trusted
future configuration must explicitly opt into `continuousGravity`, with ID >16.
No such level was registered or created. The Playground's in-memory fixture
calls these same Runtime APIs and is physically active only during its Play
session. The full ServerMain physical branch is wired but has no eligible
catalogue content to activate; its future end-to-end activation needs a focused
test when content is authorized. There is no client-controlled activation flag.

### Verification actually performed

- Actual mouse input: up/down/left/right move visible ball markings consistently;
  small drags are proportional; off-center horizontal rotation is stable.
  Final main-game horizontal sweeps measured camera RightVector.Y = 0, including
  three approximately 90-degree drags. Rim circles produced deliberate roll;
  released orientation drift was zero after one second. Diagonal drags passed.
- Main Level 1: real mouse drags aligned the carvings, enabled private collision,
  and W traversal crossed the bridge, reached the goal, and advanced to Level 2.
  World gravity stayed 196.2, with the stock Humanoid and no physical gravity body.
  W/Space under main-runtime suspension produced zero velocity; menu cancellation
  removed the hold and restored Humanoid state evaluation without anchoring.
- Shared Runtime Playground: actual drags, movement, jumps and landings at
  noncardinal wall/corner/ceiling orientations passed. Local jump speed reached
  about 45.25 studs/s; recorded grounded hold drift was <=0.261 studs. Death during
  suspension removed the old constraints/body; respawn and chamber-boundary
  recovery restored healthy, unanchored world-up avatars.
- The existing physical suite passed all 18 checks. The new runtime physical
  fixture passed 12 checks covering unchanged catalogue gates, one assembly,
  supported movement/jump/landing, cancel, validated release, timeout, reticket,
  private crossing evidence and cleanup. Pointer/horizon/sensitivity, SO(3),
  malformed matrix, epoch/replay and packet/angular budget assertions passed.
- Default, mechanics, prototype and pilot Rojo builds passed. The latter two
  received only the Runtime dependency mapping required by their shared server.

The saved local file is left in **normal main-runtime mode**, with prototype
scripts disabled. Stop Play and use `MechanicsPlayground.configure(true)` to
return to the reusable chamber. No level geometry, level registry, persistence,
production data, cloud save or publishing was changed in this milestone.
Existing backups and unrelated edits were preserved.

Personal feedback is still needed on gain, rim discoverability, smoothing and
large mixed gestures. Direction/stability tests do not establish subjective
intuitiveness. Physical touch/gamepad devices, multiplayer and the future
catalogue physical-activation path were not exercised. Unrelated plugin/asset
warnings remain. Controls checkpoint: `1162eb3`; final checkpoint follows it.

## Arbitrary-angle mechanics refinement — 26 November 2026

Tested only in local `ParallaxContinuousRuntime.rbxl` (place/universe zero),
using the existing Mechanics Playground and production gravity assembly.
The cloud-backed place was left untouched. All 16 templates and unrelated
working-tree edits were preserved. The existing `Parallax-before-mechanics.rbxl`
backup still hashes to `150EF75D1C1126CE8D649401A247759C2F7C44E3E5D8C43787399019331A6276`.

Demonstrated failures and fixes:

- Three-face diagonal corners settled physically but failed the single-normal
  support test, blocking jumping and airborne-budget recovery. The continuous
  support path now combines nearby contact normals when no individual face is
  walkable. Remote surfaces cannot contribute. Legacy ray queries are unchanged.
- Moving along a surface under tilted gravity tripped the gravity-axis velocity
  cutoff and rejected moving jumps. Continuous contact now measures separation
  along the support normal. Physics reuses that same normal for the planar motor.
- Death during suspension did not respawn: disabled Humanoid state evaluation
  suppresses automatic Dead. The Playground now reuses the main runtime's guarded
  HealthChanged recovery, disconnects lifecycle listeners and destroys the old
  constraints before respawning.
- `default.project.json` now includes the existing Physics adapter as a reusable
  module. No runtime gate or level controller was activated or changed.

Verification actually performed:

- Both new support regressions failed before their respective fixes, then passed.
  Updated physical suite: 18 named checks, including slope walk/brake/jump/land,
  tilted-surface moving jumps, two/three-face corners, support-budget restoration,
  unsupported fall, watchdog and exhausted cumulative airborne holds.
- Real mouse sphere drags and W/Space gameplay through noncardinal floor/wall/
  corner/ceiling transitions and repeated rotations passed. Moving jumps reached
  about 45.25 studs/s along local up; grounded hold drift was at most 0.261 studs
  in the recorded repeated-rotation sequence. Avatar stayed unanchored and alive.
- Existing Playground slope: player fixture placement, then actual W/Space
  movement, jump and landing passed. Midair fixture placement followed by a real
  sphere grab/release consumed airborne budget (0.57 seconds remaining observed),
  damped incoming momentum and landed safely. Placement is test setup, not a
  controller teleport or a level completion.
- W/Space during a grounded hold produced zero observed velocity; Roblox menu
  opening released suspension. Death during a hold removed the old body and
  attachment; respawn restored health 100, world-up, no hold and an unanchored
  root. Crossing the Playground recovery boundary also replaced the character.
- Existing protocol/SO(3) assertions passed. The production controller's original
  24-frame physical regression passed on a separate transient rig, including six
  down directions, movement, braking, jumps and landings.
- Default and mechanics-overlay Rojo builds and focused diff checks passed.
  Source synchronization used targeted Studio MCP writes at the overlay paths;
  the Rojo plugin was disconnected. Test rigs/chambers disappeared on Stop.

No unresolved failure remained in the tested scenarios. Desktop Playground
mechanics are verified; **main-runtime activation remains gated**: the integrated
Runtime still uses its existing world-gravity suspension path and needs deliberate
Physics/lifecycle wiring plus focused runtime regression before enabling arbitrary
gravity. No level migration is implied. Physical touch/gamepad devices, focus-loss
input and main-runtime arbitrary-gravity lifecycle behavior were not tested here.

## Authorized cloud development save — 26 November 2026

The user's explicit request authorized this one integration into place
`127176765363804`, universe `10772215833`, superseding the local-only restriction
for this task. Studio saved the verified development result as **version 135**
(`TeamCreate`, `Saved`). Nothing was published. Ongoing core development still
uses the local Mechanics Playground workflow below.

- Inspected HEAD `706bfe3` and checkpoint `3d3961d`; no newer gameplay integration
  commit existed. Preserved unrelated working-tree edits without resetting or
  stashing them. Git snapshot `d60a83845b4421d4b73061507c5aa5e5eba118c9`, tagged
  `checkpoint/before-cloud-integration-20261126`, plus
  `before-cloud-integration-20261126.patch`, preserves the pre-edit state.
- Downloaded the destination's full place before editing:
  `Parallax-before-cloud-integration-20261126.rbxl`, SHA-256
  `38763513C6D62DB8BA1CDE1F7B0264D54983033D9CC61233AB1E4F8ABF991EBC`.
  Existing backups and `ParallaxContinuousRuntime.rbxl` were left untouched.
- The destination already contained almost all of the continuous integration.
  Applied only the missing verified Level 6 slope-evidence fix in
  `ParallaxMovementGuard` and replication retry in `ParallaxClient`, matching
  the existing repository implementation. Preserved the destination's correct
  Unicode UI text instead of copying encoding damage from the local place.
  No new engine implementation or level redesign was needed.
- Compared all 16 destination templates with the local runtime: descendant
  paths/classes, attributes, part transforms, sizes, colors/materials, physical
  flags and collision groups matched. No template or persistence code was edited.
  The destination contains no prototype controllers; the existing per-level gate
  enables the continuous sphere for 1–12 and retains legacy controls for 13–16.
- Rojo default build passed. Targeted Studio suites passed: Continuous,
  Continuous Optics, EarlyOptics, ChapterOptics, Illusions and Progression.
  Progression ran through a temporary ModuleScript with installed-module imports
  and an appended return value; its original script's missing return initially
  produced a harness error after its assertions passed. The corrected harness
  passed. Temporary test modules were removed.
- Fresh Level 1 startup used the existing memory-only fixture with no seeded
  unlocks; it exercised normal entry while avoiding live progression writes.
  Observed the default blue sphere, real mouse rotation and noncardinal frame,
  unanchored suspension under W/Space (zero measured displacement), release and
  retained orientation (zero measured basis drift). World gravity stayed 196.2.
  A temporary obstruction faded to 0.699 and restored to zero after moving away.
  All Level 1–12 runtime route compilations and private collision-mask assertions
  passed. The previously recorded real Level 1–12 clears were reused, not repeated.
- Stopped Play and removed the fixture before saving. Only ParallaxServer,
  ParallaxClient and the existing gravity animation client remain enabled.
  Studio emitted existing plugin warnings and an asset-type warning for
  `203785492`; these did not prevent the checked mechanics or cloud save.

**Still incomplete:** arbitrary-angle physical gravity remains isolated
prototype/pilot work; integrated Levels 1–12 retain world gravity and Levels
13–16 retain legacy controllers. Drive/Watch, physical touch/gamepad devices,
two-client privacy and persistence save/rejoin were not newly verified. This save
does not claim full sixteen-level continuous-gravity acceptance.

## Active development direction — 26 November 2026

Level work and catalogue migration are frozen. Preserve all 16 levels and the
Levels 1–12 continuous integration at `3d3961d`. Develop the core engine in the
local `ParallaxContinuousRuntime.rbxl` using the reusable
[Mechanics Playground](MECHANICS_PLAYGROUND.md). Do not modify or publish the
cloud-backed experience. This direction supersedes historical rollout and
new-place instructions below. Next priority: arbitrary-angle suspension and recovery.


## Status

Levels 1–12 now use the continuous sphere in the actual game runtime and have
all been cleared by real mouse-drag and keyboard gameplay in a local Studio copy.
The full sixteen-level overhaul remains incomplete: Levels 13–16 retain their
existing controllers. Nothing was published or saved to Roblox.

## Integrated Levels 1–12 milestone

- Mounted the existing continuous Orientation, Camera, Session, Optics,
  OpticalCatalogue, Renderer and Skins in `default.project.json`. Added
  `Runtime`, `Navigator` and `Visibility` adapters. Existing ServerMain entry,
  progression, hints, operations, rewards, replay and automatic advancement remain
  the authoritative runtime. The isolated pilot scripts are disabled in the saved copy.
- Server reconstruction uses validated rotation history and trusted room/avatar
  positions. Three route bits select private collision masks independently per
  avatar. Every collidable deck requires supported crossing evidence. Suspension
  cannot count as crossing, seam transfer or goal completion.
- Levels 1–12 retain world gravity and their normal Humanoid controller.
  Bounded server suspension uses constraints, never anchoring or teleporting.
  Release restores the controller and keeps the continuous camera orientation.
  The existing sphere pointer/touch/gamepad bindings now use continuous rotation
  and the blue Renderer; the preset resolver is bypassed for these levels.
  Legacy Rotate requests are rejected for integrated levels. Levels 13–16 keep
  their original path; no geometry was rebuilt.
- Seam transfer validates continuous camera ray alignment and depth. Tower
  alignment evaluates the rotated authored landmarks only after the native dial
  request and its movement interval. The reflection retains its paired-depth rule.
- Client previews evaluate continuously and fade route parts, while only server
  validity enables collision. Obstruction fading shares the single camera update.
  Room landmark compilation retries when descendants are still replicating.
- Fixed a crossing-evidence bug found on Level 6: supported downhill travel can
  legitimately exceed five studs/second vertically. Evidence still requires a
  living Humanoid reporting support, a collidable route hit, and current server
  authorization; vertical speed alone no longer rejects the slope.

Actual clears: Levels **1–12**. The first session cleared 1–4 with automatic
advancement (including the real seam transfer). After Studio was closed, the
documented memory-only fixture resumed at 5, then at 6 for the slope fix; those
seeded prior flags are not counted as clear evidence. Real input cleared 5–12,
including both Level 8 crossings, the Level 11 G dial and every Level 12 deck.
Level 12 advanced to the unchanged Level 13 runtime. Initial Level 6 and 12
movement attempts fell; corrected attempts cleared normally. No avatar placement
or direct completion grants were used to obtain these clears.

Checks passed: real horizontal/diagonal and circular sphere gestures; retained
orientation after release (zero basis change during the measured release check);
normal world gravity; automatic progression; existing SelectLevel action for
replay; grounded suspension under W/Space without anchoring (0.322 studs of settling
in the replay check); native menu cancellation released the hold. Existing
EarlyOptics, ChapterOptics, Illusions, GravityRoutes, Progression, LiveOperations
and InputTrace suites passed. Source syntax and default Rojo build passed.
The catalogue scan found valid geometry for every applicable Level 1–12 route,
including the turned Tower and reflection. The prior adversarial occlusion suites
remain the optical correctness evidence; they were not reimplemented.

Saved development place: `ParallaxContinuousRuntime.rbxl` (local, place ID zero),
with trace/seed attributes removed. Backup: `Parallax-before-runtime-20261126.rbxl`.
Pre-existing uncommitted work was preserved in `before-runtime-20261126.patch`.
Modified integration files: `default.project.json`, `ServerMain.server.luau`,
`ClientMain.client.luau`, `MovementGuard.luau`, continuous `Camera.luau` and
`OpticalCatalogue.luau`; new continuous `Runtime.luau`, `Navigator.luau` and
`Visibility.luau`. This report records the previously uncommitted integration
and tested fixes together; unrelated prior edits remain outside this checkpoint.

No remaining single-player puzzle incompatibility was found in Levels 1–12.
Physical touch/gamepad devices, two-client privacy and Drive/Watch transitions
have not been verified in this integration pass. Their paths are connected but
must not be reported as tested. End-to-end marketplace/save/rejoin tests were
not run; persistence keys and receipt/reward implementations are unchanged.

The sections below preserve earlier prototype and optical milestone history;
their statements about the default runtime being unmigrated describe those checkpoints.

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


## PP-MECH-004R — verified migration candidate, 26 November 2026

**Status:** PP004-migration-candidate.rbxl is saved locally with the production
runtime, universal arbitrary-angle gravity and zero playable levels. Main place
127176765363804 / universe 10772215833 was not edited, cloud-saved or published.
Transfer requires the user's explicit authorization because Team Create autosaves.
No new levels were designed.

### Recovery and source of truth

Recovered the user's personally verified temporary PP003-mechanics.rbxl into
backups/PP003-mechanics-source.rbxl. SHA-256 matched the original. Reopened the copy;
Orientation, Camera, Physics, HoldPresentation, Renderer, Session, GravityController,
Skins and both prototype entry scripts match repository implementation after UTF-8
normalization. Gameplay was integrated into the existing production scripts, not
left on the isolated prototype controllers.

Parallax-before-cloud-integration-20261126.rbxl was reopened and every Stage1–Stage16
model in ParallaxStages and ParallaxStages_PrePhase5 inspected. Both geometry
manifests and the 60-descendant horizon matched the connected main place. Version
History showed save 135 while DataModel.PlaceVersion stayed 132; only the two source
changes recorded for save 135 (ParallaxClient retry and ParallaxMovementGuard slope
fix) differ from that backup. This supports stale loaded-session metadata rather
than an older geometry baseline; a separately downloaded 135 snapshot was not used.
All main source fingerprints remained unchanged during this task.

Before deletion, the integrated candidate was saved in full and copied to
backups/PP004-integrated-before-clean-slate.rbxl. That backup was reopened and all
32 stage models plus the new continuous dependencies verified. File paths, full
SHA-256 values, manifests and test evidence are in backups/PP004-verification.json.
The earlier complete backups and ParallaxContinuousRuntime.rbxl remain intact.

### Candidate changes

- Removed ServerStorage.ParallaxStages.Stage1–Stage16 and
  ServerStorage.ParallaxStages_PrePhase5.Stage1–Stage16, then both empty containers.
  No other Studio-owned assets were deleted. The horizon remains intact.
- LevelRegistry and PuzzleHints now contain no legacy content. OpticalCatalogue
  retains geometry-derived alignment, private dynamic collision masks, occlusion
  and rotor interaction support, with authored XY aperture geometry replacing
  stage-number-specific landmark branches. Optics fails closed without apertures.
- ServerMain and ClientMain boot without templates or a Level 1 assumption.
  Development creates a neutral six-surface test chamber, diagonal and spawn during
  Play. Session context/leaderstats 0 never grants completion, progression or rewards.
  Selector has an explicit empty state; Continue, hints/skips and old selection
  requests are handled without missing-model errors.
- GravityPolicy/Runtime select continuous physics regardless of ID or legacy gravity
  metadata. Future content can begin at any positive registered ID. The legacy
  sphere instance is retired; Navigator reuses its input binding class exactly once.
  No prototype scripts are active and each avatar has one physical assembly.
- LiveOperations handles empty content without automatic release/badge writes.
  Studio always uses in-memory profiles, including main-place testing. Progression,
  rewards, currency, inventory, purchase configuration, DataStore keys and schemas
  were not reset or migrated. default.project.json supplies core containers/remotes
  and the production continuous modules without replacing unknown Studio assets.

### Actual verification

- Rojo build and focused diff checks passed. All 38 production script sources were
  compared with repository source in the candidate. Targeted MCP synchronization
  followed the Rojo mapping; automatic plugin synchronization was not exercised.
- Continuous SO(3)/camera/protocol, geometric Optics, historical Progression and new
  CleanSlate regressions passed. CleanSlate covers retained historical account data,
  zero levels, skip rejection and generic aperture occlusion with a future content ID.
- RuntimePhysical passed 12 authority/lifecycle checks. Physical passed 18 support,
  moving jump/landing, 35-degree slope, diagonal/three-face corner, falling, watchdog
  and cumulative suspension-budget checks. These use real Studio physics fixtures.
- Real mouse center input changed a noncardinal frame. While held under W/Space,
  measured body displacement was 0.0000024314 studs and displayed avatar screen-up
  Y was 1.00000048. A release sampler observed 16 blend frames. Real rim input began
  at normalized radius 0.834 and rotated 0.23586 radians.
- MainRuntime.client.studio.luau drove the real production avatar through validated
  sphere remotes: floor, east wall, ceiling, cancellation retaining released gravity,
  and floor recovery passed. Real W moved 14.0148 studs; Space rose 5.6485 studs and
  landed. Death/respawn reset down and retained one physical body.
- Fresh production boot after deleting all stage containers passed. The empty selector
  hid Continue, old level IDs and discrete shifts were rejected, and only one blue
  sphere existed. Final Edit mode has no transient rooms or test attributes.

Initial harness errors (historical regression relying on the live catalogue,
manual hold measurement after its time limit, and a Rotation child/property name
collision in an inspector) were corrected and affected checks rerun successfully.
Remaining warnings are existing plugin warnings and asset-type mismatch 203785492.
Physical touch/gamepad, two-client Drive/Watch/private bridges, live persistence and
actual cloud-place gameplay after authorized transfer remain untested.

Base Git checkpoint: c79b5b8765bc9a4b3d159ee17d099361db9e65ca, following 8f2579b.
The migration checkpoint includes the candidate, immutable recovered/integrated
backups, verification manifest, focused code changes and regression fixtures.

## PP-MECH-004R-CLOUD — authorized main-place transfer, 26 November 2026

The user explicitly authorized cloud development transfer without publishing.
Studio Version History was refreshed and showed latest version 135 before editing;
destination IDs, script fingerprints, stage geometry and horizon matched the prior
inspection. No unexpected newer cloud changes were found. The old loaded session
reported 132; after saving and reopening the cloud place it reports 136, confirming
the loaded-session metadata was stale.

A refreshed full-place backup, backups/PP004-main-before-cloud-transfer.rbxl, was
exported and reopened before transfer. All 16 templates, 16 archived stage models,
horizon and 34 original script fingerprints matched. After reference files closed,
local backup serialization changed; the refreshed backup was reopened again, all
32 stages and original script fingerprints rechecked, and its final hash recorded.
The earlier integrated backup remains unchanged. The older top-level backup also
has a local binary change; it was left untouched and excluded from this checkpoint.

Transferred the candidate's 38 production sources and six passive test modules
into the confirmed destination. Deleted ServerStorage.ParallaxStages and
ServerStorage.ParallaxStages_PrePhase5 with Stage1–Stage16 in each. Preserved the
other Studio-owned assets and settings. Saved to Team Create as development
version 136, closed the place and reopened the actual cloud experience. All 44
sources match the candidate with Studio line-ending normalization. Main place
127176765363804 / universe 10772215833 is now the sole development destination.

Actual reopened cloud-runtime verification passed:

- Zero registered levels, neutral spawn and level stat 0, empty selector with
  Continue hidden, one sphere and one physical body per avatar.
- Continuous, geometric Optics, Progression and CleanSlate regressions.
- Real center/rim mouse input, coherent noncardinal camera/gravity release,
  zero physical displacement under W/Space while held, settled screen-up Y
  1.000000715 and 16 observed release blend frames. Rim angle 0.235843 radians.
- Real-avatar validated remote transitions to floor, east wall and ceiling,
  cancellation retaining gravity, then recovery to floor.
- All 18 Physical and 12 RuntimePhysical fixture checks, including 35-degree
  diagonal support, moving jumps/landings, falling, watchdog release, cumulative
  suspension limits, reticket validation and cleanup. The transient cloud-Studio
  copies relaxed only the local PlaceId==0 test guard; saved tests are unchanged.
- Real W moved 14.08636 studs; Space rose 5.64982 studs and landed. Death/respawn
  reset gravity and restored exactly one body.
- Rojo build and diff checks. Final Edit mode: version 136, no stage models,
  empty room container, no transient test objects/attributes, three active scripts,
  preserved 60-descendant horizon and unchanged world gravity.

No publish, live DataStore access, purchase or monetization-setting changes occurred.
All Studio play uses in-memory profiles. Physical touch/gamepad and two-client
Drive/Watch/private-bridge checks remain pending. Existing plugin warnings and
asset-type mismatch 203785492 remain. Transient test-guard, strict float-equality,
and line-ending-comparison harness errors were corrected and checks rerun.
Full transfer evidence: backups/PP004-cloud-transfer-verification.json.


## PP-SYNC-001 — Drive and Watch integration, 27 November 2026

Implemented in the existing main cloud-backed place 127176765363804, universe
10772215833. Rojo 7.7.1 was connected to this repository's default.project.json
at localhost:34872. The initial script-only preview was reviewed before acceptance;
the other preview differences were line endings/trailing whitespace. No historical
place was opened, no geometry installer ran, no backup was created and no publish
was performed.

### Causes and focused repairs

- Both the assisted player's and helper's periodic SphereState packets reached
  the helper. Their different epochs repeatedly reset the production navigator.
  ServerMain now suppresses the helper body's independent stream during Drive,
  tags snapshots with their subject, and ClientMain filters the controlled subject.
- The helper's own completed-attempt flag disabled their sphere, and hold
  presentation was restricted to the local avatar. Completed helpers can now
  manipulate the assisted sphere; suspension still uses the existing server
  physics assembly and upright appearance remains a local cosmetic proxy.
- Watch constructed a generic follow camera. SyncCameraServer now authorizes
  same-chamber observation, tracks recipients and forwards the actual rendered
  CFrame, Focus and FOV. Drive forwards the helper's controlled camera to the owner.
  SyncCamera uses a bounded eight-packet buffer and 75 ms interpolation, without
  extrapolation. The unreliable stream runs only with recipients, at at most
  20 Hz; sender, subject, character, stage, epoch, sequence, finite pose, bounds
  and rate are checked. Uploaded camera poses never grant optical support or
  progress. Route appearance can match the target while watcher collision remains
  their own.
- STOP now cancels pending invitations and dismisses the recipient dialog.
  Watch stops for either participant, death/respawn, disconnect, chamber changes,
  90-second expiry or a three-second stalled source. Drive retains its existing
  consent, server movement, hold watchdog and 90-second grant.
- Handoffs clear movement/jump intent and reticket the continuous protocol.
  Stale sphere epochs cannot reject a new controller's hold. Helpers and watchers
  cannot complete their own attempt through a stray touch while assisting.
- Attempt entry refreshes input after closing the completion dialog, fixing the
  replay restoration failure found during an assisted clear.

### Actual Studio verification

The saved scenarios in tests/Sync*.luau use real Studio multiplayer clients and
the existing production navigator/render loop/remotes. A temporary RemoteFunction
and appended client test dispatcher drive the existing methods and collect state;
they do not replace the gravity, camera or Sync controllers. These are scripted
integration tests, not a physical-device or full manual UI certification.

- Four clients: **35/35 checks passed**, including simultaneous independent
  Drive/Watch pairs; movement/jump; center/rim continuous rotation; arbitrary
  gravity release; suspension and upright presentation on both participants;
  rejection of conflicting owner input; stable epochs; independent sphere state;
  private collision groups; STOP from both sides; cancellation; death/respawn;
  and Watch disconnect cleanup.
- Two-client lifecycle: consent decline, cancellation and real 20-second invite
  expiry; exact optical camera position/orientation/Focus/FOV agreement; a
  stalled Watch stream; private bridge raycasts using the two actual character
  collision groups; supported assisted completion; and actual 90-second Drive
  timeout plus helper disconnect restoration passed. The owner received **15
  Gleams and completion**, while the helper retained **0 Gleams and no completion**.
  This run found replay input restoration failing; that failure is retained in
  tests/Sync.results.json rather than hidden.
- Final two-client regression: **13/13 passed** after the replay fix. Repeated
  the assisted clear/reward isolation and verified nonidentity orientation
  handoff, a previously completed helper's center drag, replay input and sphere
  reset, retained earned progress, rim input and cancellation.
- Final clean production Play: FirstAlignment geometry/crossing regressions and
  continuous SO(3)/protocol regressions passed. Exactly one gravity attachment
  and one physical body existed on the avatar. Existing Assistant plugin errors
  and asset-type mismatch 203785492 remain unrelated to this change.
- Rojo build and git diff --check passed. Final Edit inspection: all **42 mapped
  sources match** after line-ending normalization, only the three production
  scripts are enabled, one Stage1 template remains, rooms are empty, and all
  temporary test objects/hooks/fixture attributes are removed. All Studio
  profiles used the existing in-memory store.

Initial test attempts also exposed harness issues: insufficient client startup
time, comparing an uninitialized camera instead of the independent sphere,
a disconnect wait shorter than Studio teardown, and an automated walk continuing
after its Drive grant ended. Those harness problems were corrected and rerun.
No passing result is inferred from those incomplete attempts.

### Remaining checks

- Physical touch/gamepad, phone/tablet safe areas, and prolonged WAN/jitter testing.
- Distinct-level transitions cannot be exercised with only ID 1 registered.
  Completion, replay, death/respawn and session transitions were exercised;
  no additional level was registered for testing.
- Live purchases/persistence were intentionally not exercised in Studio.

Full machine-readable evidence: tests/Sync.results.json. The four-client and
focused replay runs passed independently; the long lifecycle run was not repeated
after its isolated replay refresh fix because the focused final regression covers
that failure.

## PP-UI-FIX-001 — Post-completion gameplay, 27 November 2026

Fixed in main place 127176765363804 / universe 10772215833, based on the
Level 2 repository checkpoint 15f6661. Nothing was published and no level model
or registry entry was changed.

The completed-attempt flag was incorrectly used as a locomotion/input lock.
Closing Release Complete refreshed the GUI but left client movement intent,
jump requests and sphere interaction blocked. Server motion/jump processing and
continuous sphere Begin also rejected a finished attempt.

- ClientMain now permits post-clear movement intent, jumping and continuous
  sphere interaction, with existing modal/menu/chat/Watch/Drive restrictions.
  General Back/Escape dismissal explicitly refreshes controls.
- ServerMain allows movement and jump processing for completed attempts.
- continuous/Runtime allows a completed player's sphere hold through the
  existing epoch, rate, alive, cooldown, suspension and skip-pending checks.
- Completion/progression flags stay intact. completeLevel's finished guard and
  reward journal still prevent duplicate awards; closing is not Replay.

Actual two-client Studio verification completed **Level 2 — The Rising Path**,
the current last registered level, using the production navigator and validated
movement remotes. The memory-only Stage2 fixture seeded access, then the avatar
walked to the wall, rotated vertically, landed and walked to the portal. No
teleport, completion injection or geometry mutation was used.

All **15 checks passed**: actual Release Complete modal, close without Replay,
same character and completed level, movement, wall-relative jump, center/rim
sphere input, camera rotation, gravity release, general Back dismissal, Settings
dismissal and unchanged reward balance (15 Gleams before/after). The observer
received no Level 2 completion or currency. Tests invoke the existing UI handler
functions and navigator/remotes through the temporary scripted dispatcher;
native mouse/touch/gamepad interaction was not manually certified.

Initial tests incorrectly targeted Level 1, which now auto-advances to Level 2;
those popup checks were invalid and are not claimed as passing. The corrected
retention check requires the same completed level/character, rather than frozen
coordinates while input resumes (observed residual motion about 1.6 studs).

Regression: tests/CompletionDismiss.server.luau with tests/Sync.client.luau.
Evidence: tests/CompletionDismiss.results.json. Rojo build and whitespace checks
passed. All **43 mapped sources** matched Studio after line-ending normalization.
Temporary dispatcher, test script/remote and Stage2 fixture attribute were removed;
both Stage1 and Stage2 templates remain intact. Studio profiles stayed in memory.

Remaining manual checklist: native close button and Escape/gamepad Back, physical
touch devices, and input focus while Roblox menus/chat/Backpack are open.
