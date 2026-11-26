# Gravity Shift

## Active development direction — 26 November 2026

Level work and catalogue migration are frozen. Preserve all 16 levels and the
Levels 1–12 continuous integration at `3d3961d`. Develop the core engine in the
local `ParallaxContinuousRuntime.rbxl` using the reusable
[Mechanics Playground](MECHANICS_PLAYGROUND.md). Do not modify or publish the
cloud-backed experience. This direction supersedes historical rollout and
new-place instructions below. Next priority: arbitrary-angle suspension and recovery.


Gravity Shift runs in Levels 13–16. Turn around fixed world axes to walk on the room's walls, floor or ceiling. Hold the center of the mid-right sphere to see available roll directions. Drag along a guide to preview the destination, then release to commit. The camera follows the active avatar within the authored chamber framing, and WASD follows the orbit in the new walking plane. Reduce Motion applies the destination orientation immediately.

## Gravity Navigator

### Phase 5 movement verification

On the Level 16 entry floor, an independent position sampler saw all 16 keyboard trials exceed 0.18 studs. The original trace logged all eight sustained presses and zero of eight short presses. Key release replaced the start probe with a stop probe before the start displacement replicated. Client and server traces now keep one probe per start, stop or reversal, with an 850 ms window. The same test recorded all 16 starts after the change. The server saw 16 starts and 16 releases in both runs. The six observations from Phase 4C alone cannot establish which of its two missing trials moved.

The Phase 5 short-press medians from the independent sampler were 249.5 ms and 241 ms before and after the trace fix. The actual press lengths varied with Studio input scheduling. Gravity forces, authority and movement dispatch were the same in both runs. The fix improves measurement coverage.

All eight Level 16 heading turns were acknowledged under each tested Studio profile. Median input-to-authorized-state times were 65.5 ms at approximately 2.6 ms reported ping, 133 ms at 87.5 ms reported ping, and 273 ms at 222.1 ms reported ping. The latter profiles used symmetric 35 ms delay with 15 ms jitter and symmetric 95 ms delay with 30 ms jitter and 0.3% configured loss. These samples cover heading turns and viewpoint changes on the local entry floor.

The [physical frame fixture](tests/GravityFramesPhysical.server.luau) used the production controller in a six-sided chamber, with support, movement, and braking verified in all 24 frames and one jump and landing per down direction. The isolated prototype also passed its momentum, airborne-budget and stock-respawn cases. The [orientation suite](tests/GravityOrientation.studio.luau) covers the stage graphs and camera basis independently.

The 24 frames pair a signed cardinal up vector with one of four perpendicular navigation headings. Forward crossed with up gives right. The shared module uses exact signed-vector permutations to rotate around fixed world axes. The signed turn follows the screen-space tangent of the engraved globe. Grabbing the bronze rim changes the independent camera viewpoint.

`LevelRegistry` defines each chamber's authorized axes, initial frame, recovery and finish requirements. Level 13 keeps the Z cycle Ground → Wall → Ceiling → LeftWall. Levels 14–15 allow X and Z. Level 16's reversible folds link the floor to side walls, side walls to depth walls, and depth walls to the canopy. Turning in place around the current up axis stays available where that axis is enabled. All stages keep the 0.3-second cooldown and four-shift airborne budget. Sustained support restores the budget.

The client sends the selected axis, signed quarter-turn, last authorized frame and the current avatar's shift ticket. The server reissues the ticket on each accepted turn, recovery, respawn, level entry and Drive handoff. Camera and movement read the full frame. A heading-only turn keeps gravity and contact bookkeeping in place. Multi-axis completion checks ordered surface contacts in separate course volumes, using local-up vectors so heading changes preserve the meaning of the evidence.

In Levels 1-12, the entire sphere controls the view. In gravity chambers, use the bronze rim for perspective and the center for gravity. Release past the halfway angle to commit a quarter-turn. Return the pointer to the starting spot to cancel. A stationary hold followed by release takes one legal step toward the default gravity and view. Repeat as needed. On a gamepad, press Y to focus, tilt and release the right stick to turn, hold LT before tilting for a view turn, press X for one step home, and B to leave focus. During Drive the sphere follows the assisted avatar. Watch hides it.

Run [the sphere suite](tests/SphereGesture.studio.luau) to verify every projected turn and return path.

Run [the production orientation suite](tests/GravityOrientation.studio.luau) and [the route geometry suite](tests/GravityRoutes.studio.luau) in Edit mode. They cover the historical cycles, all 144 signed turns, heading-only math, mixed turns, 96 camera poses, reversible stage graphs and actual support normals. The Phase 4A lab remains separate.

### Phase 4C timing sample

Eight Level 16 keyboard heading turns measured 65.7 ms median to authorized state and 67.8 ms to visible camera movement. The trace measures both up and forward changes. At the same desktop viewport, hiding duplicate sphere marker buttons in the pre-refinement picker dropped the expanded sample from 98 to 89 draws and average render CPU from 11.3 to 10.8 ms. Replacing their chrome with labels while preserving the 44 px selectors measured 88 expanded draws and 13.7 ms render CPU. The collapsed sample moved from 73 draws and 10.8 ms to 75 draws and 14.9 ms with the quick axis control. CPU varied across launches, while sample median frame intervals stayed near 16.6–16.8 ms. These 90-frame samples do not establish a cross-launch CPU trend.

Levels 14–16 use `followOnClip` to bring the camera aim toward the avatar when the obstruction cast shortens the arm. The low entry buttresses provide front-facing support and keep the longer entry sightline open. The small-phone simulator confirmed the Level 16 avatar stays in view with the picker open in both landscape orientations.

In a separate Level 16 keyboard sample, six of eight alternating floor starts reached 0.18 studs of client-observed displacement inside the measurement window. Their median was 225.5 ms. The two missing observations and the small sample limit the comparison to earlier benchmarks.

### Phase 4C compatibility checks

Level 14 cleared after both wall courses and the Ground landing. Going straight to the depth wall denied completion. Walking off the landing restored Ground. Level 15 cleared under the canopy after a gravity-relative jump. Level 16 cleared after the private bridge, Ground terrace and all three folds. Crossing the bridge and starting the wall route early denied the finish. The front buttress also supported walking and jumping in Level 14.

In the Level 16 two-client test, independent viewpoint and bridge collision held while the owner crossed. The helper used Y in an accepted Drive session to turn the owner onto the depth wall and recovered their own X selection after stopping. A stale ticket was rejected. Watch entered from Friends, tracked the moving avatar and saw the ceiling turn and replicated animation. The exit check used the production handler through a temporary fixture.

### Phase 4B timing sample

The eight Level 13 keyboard turns measured median key-to-authorized-state time of 65.2 ms and first visible roll at 67.3 ms. The Phase 3 reference sample measured 71.3 ms for both. The Phase 4A lab measured 69.8 ms and 101.3 ms respectively. Production uses the existing state remote and following-camera loop. The lab used a replicated frame attribute and its own camera loop. These small Studio samples leave transport and render scheduling variability unresolved.

At the same desktop viewport, 120-frame samples measured 70 UI draw calls and 5.1 ms average render CPU time with the picker collapsed, and 98 draws and 7.4 ms expanded. Both samples had a median render interval of about 66.6 ms in the local Studio session. The sphere instances are created once and reused. Compare on physical devices and keep the viewport, quality setting and camera position matched when profiling.

### Phase 4B compatibility record

The production playtest cleared Levels 13–16 in rollout order. Level 16 denied completion when the player left the correctly revealed bridge before stepping onto the shift terrace. The Level 12 reflection clear advanced to a fresh Level 13 attempt. A replay sweep confirmed stock locomotion in Levels 1–12, and the Level 11 dial responded to G. The isolated controller fixture passed wall and roof jumps, momentum preservation, the airborne cap and stock respawn.

Two Studio clients verified independent orientation and viewpoint, avatar pass-through, private bridge presentation and collision, Drive consent, both stop paths, and stale-ticket rejection. Watch followed the moving avatar and rolled with its ceiling shift. The observer saw a replicated animation track. Watch entry used the Friends roster and the exit check invoked the production handler through a Studio fixture.

iPhone 7 touch, both small-phone landscape layouts, iPhone 13 landscape right, and iPad 10th-generation landscape left were exercised in Studio. Virtual gamepad focus, Confirm and Back passed. The release checklist covers hardware and native Backpack interaction.

## Controller design

The isolated prototype evaluated Roblox's Character Controller Library, using `ControllerManager.UpDirection`, ground and air controllers, and a manually fed surface sensor. The built-in library is an experience-level opt-in. The verified controller uses stage-scoped constraints so the existing Humanoid controller can resume on entering Levels 1–12. Roblox keeps providing movement and jump input on gravity levels. [Character Controller Library](https://create.roblox.com/docs/characters/character-controller-library)

`GravityController` disables the Humanoid state machine while active and gives the avatar a size-adjusted sphere collider with the existing character collision group. A world-relative `VectorForce` applies `mass * Workspace.Gravity * (worldUp - localUp)`, compensating for world gravity and accelerating toward local down. A force-limited planar `LinearVelocity` drives motion across the active surface, while an `AlignOrientation` constraint turns the avatar. A collision-aware ray verifies support and the jump impulse acts along local up. [VectorForce](https://create.roblox.com/docs/reference/engine/classes/VectorForce) · [Mover constraints](https://create.roblox.com/docs/physics/mover-constraints)

The server owns each gravity assembly and reasserts ownership if avatar assembly changes transfer it. It accepts bounded local input axes and checks each shift against the active player or Drive session and the stage's permitted transitions. A shift preserves world velocity and applies the new gravity direction when down changes. The default cooldown is 0.3 seconds. A full cycle of four shifts fits between periods of sustained support, including the shift that leaves a surface. Sustained contact restores the shift allowance. A shift without a reachable surface can lead to a fall.

The movement guard measures whole-assembly velocity and displacement across orientation changes. A clear requires support in the traversal zone, the authored goal orientation and surface, and any required bridge evidence. In Level 16 that evidence includes support from the revealed bridge in floor gravity and arrival on the middle terrace before traversal of the wall counts. The bridge's visibility and collision still follow each player's viewpoint. [Network ownership](https://create.roblox.com/docs/physics/network-ownership)

### Avatar animation

Gravity physics disables the Humanoid state machine. In Studio the default Animate script kept playing idle while the root moved at about 13 studs per second because its normal locomotion signals had stopped. The server selects idle, walk, run, jump and fall from support, launch and local-plane speed. The owning client suspends Animate and plays the avatar's existing clips through its replicated Animator so other players can see them. It plays a landing clip when the avatar provides one and otherwise blends back into grounded motion. It releases its tracks and restores Animate when gravity play ends. [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)

In Drive, the same server routes movement and shift requests from the accepted helper to the owner. Both clients use the owner's camera state. The helper's avatar retains its own gravity and resumes its own camera when Drive ends. Gravity and crossing evidence reset on recovery or level entry. Progress still uses `ParallaxPaths_Progress_v1`.

## Authoring and installation

- Back up the Studio place and checkpoint the working tree. Run the [gravity installer](INSTALL_LEVELS_V10.luau) in Edit mode and synchronize through Rojo. The installer adds missing models under `ServerStorage.ParallaxStages` and adds the opposite wall, roof, and floor approaches to existing gravity chambers.
- Append the stage to `LevelRegistry.luau` with `mechanic = "Gravity"` and set `gravity.plane` to `"Z"` for the current chamber layout or `"X"` for the perpendicular plane. Use `Ground`, `Wall`, `Ceiling`, and `LeftWall` on Z, or `Ground`, `NorthWall`, `CeilingX`, and `SouthWall` on X. Set the default, recovery, traversal, and goal orientations from that cycle. Name the solid traverse and goal surfaces. Use `cooldown` for a stage-specific shift interval. The shared `GravityShift` module wraps signed quarter-turns and defines how each orientation rotates input and camera.
- For a multi-axis chamber, set `axes`, give each entry in `route` an up vector, solid surface and non-solid observation volume, and set `goalUp` and `goalSurface`. Optional `folds` give the reversible pairs of face normals that can be joined by a quarter-turn. Verify the routes in Studio before replacing templates.
- Author the safe spawn at `StartPad`. Keep `Traverse` noncollidable. Keep useful landings reachable from several directions and leave room for avatar size and jump clearance. `GoalPad` marks the finish volume. Optional hint text and clue names live in `PuzzleHints.luau`.
- Keep a level's templates and registry entry together. Use `RequiredView` for view-dependent bridges and `bridgeLanding` to require a documented bridge crossing followed by contact with a named landing.

## Studio verification

### v1.1 Phase 1.1 grounded response

The grounded planar motor uses a 240 studs/s² mass-scaled force cap, up from 160. The 55 studs/s² airborne cap, walk-speed target, support rules, jump impulse, ownership, and camera smoothing are unchanged. The controller states the magnitude limit explicitly. Studio traces now record receipt, motor application, post-simulation velocity, client-observed speed and distance, braking, and following-camera onset. Compare client and server intervals within each clock.

The local A/B reset the same avatar to a fixed pose before each trial, held forward for 460 ms, reversed for 460 ms, and sampled release for 500 ms. Level 16 used lateral input along the View 2 bridge. Each row has 12 trials per build. Values are milliseconds as median / empirical p95. At this sample size p95 is the largest observation and provides a rough tail indicator.

| Scenario | Input to 0.18 studs before → after | Input to reverse below −1 stud/s before → after | Release to below 1 stud/s before → after | Motor update to 90% speed before → after |
| --- | --- | --- | --- | --- |
| Level 1 floor, stock | 33 / 34 → 33 / 35 | 67 / 68 → 67 / 68 | 66 / 77 → 66 / 67 | Stock |
| Level 13 floor | 342 / 351 → 259 / 334 | 383 / 401 → 350 / 385 | 367 / 401 → 325 / 385 | 84 / 85 → 51 / 68 |
| Level 13 wall | 299 / 351 → 292 / 351 | 383 / 400 → 350 / 368 | 376 / 414 → 358 / 382 | 84 / 100 → 50 / 66 |
| Level 15 ceiling | 334 / 368 → 242 / 352 | 389 / 429 → 349 / 384 | 368 / 409 → 319 / 366 | 83 / 99 → 51 / 68 |
| Level 16 View 2 bridge | 317 / 351 → 324 / 350 | 376 / 400 → 350 / 368 | 367 / 416 → 349 / 384 | 83 / 91 → 50 / 52 |

| Level 13 floor, default network | Before median / p95 | After median / p95 |
| --- | --- | --- |
| Client input capture to dispatch | 16 / 17 | 16 / 16 |
| Server receipt to acceptance | Same callback, uninstrumented | <0.1 / <0.1 |
| Server acceptance to motor update (pooled) | <1 / <1, sampled immediately before update | <1 / <1 |
| Motor update to first forward velocity (pooled) | First sampled physics callback | <1 / <1 |
| Client input to replicated forward velocity ≥0.35 studs/s | 349 / 402 | 350 / 400 |
| Client input to 0.02 studs | 166 / 250 | 149 / 200 |
| Client input to 0.05 studs | 216 / 332 | 180 / 317 |
| Client input to 90% walk speed | 400 / 451 | 400 / 450 |
| Client animation playback call | 82 / 99 | 82 / 99 |
| Client camera focus travels 0.02 studs | 267 / 351 | 217 / 334 |
| Client first slowing after release | 282 / 317 | 229 / 284 |
| Server motor neutral to below 1 stud/s | 83 / 108 | 50 / 52 |

With 35 ms minimum delay and 15 ms jitter configured in each direction, the no-op remote round trip rose from about 50 ms to about 117–135 ms in the local test. Level 13 floor input to 0.18 studs was 358 / 401 ms before and 359 / 416 ms after. The server still reached 90% speed faster, at 50 / 51 ms versus 83 / 84 ms. Two release trials in each build did not reach the stop threshold inside the observation window. These samples support faster grounded acceleration and braking. They leave a substantial delay between authoritative motion and client-observed physics. No individual one-way transport or Roblox interpolation contribution was measured.

### v1.1 Phase 1 input and timing

- Solo gravity and Drive sample movement each client frame and send when quantized axes change, subject to minimum intervals of 40 ms and 50 ms. A held direction sends a 100 ms keepalive. Release sends neutral and retries it once. The server still expires stale movement after 250 ms.
- Jump presses travel separately from movement packets. The server rate-limits requests, buffers one for at most 120 ms, and consumes it only on valid support. Recovery, level entry, and Drive handoff clear pending jumps. Keyboard and gamepad send discrete presses. Native touch supplies `JumpRequest` in solo play, and the custom touch jump button supplies the Drive press.
- Drive uses the left thumbstick with a dead zone and Button A, alongside WASD/Space and the touch controls. The accepted owner remains the only character controlled. Camera and physics acceptance rules remain server-authoritative.
- In an unpublished copy, set `ServerStorage.ParallaxTestStage` to 16 before Play to unlock replay. Set `Workspace.ParallaxTraceInput` to true to enable a 512-entry ring per client and server. On the client, invoke `LocalPlayer.PlayerScripts.ParallaxInputTraceSnapshot:Invoke()`. On the server, invoke `ServerStorage.ParallaxInputTraceSnapshot:Invoke()`. Timestamps are local `os.clock()` values. Compare intervals within each stream. Visible movement signals are displacement thresholds, so start from rest and discard trials with unrelated displacement or resets. Animation signals mark playback calls, including blend onset. Remove both attributes after testing.
- Compare Level 1 stock movement and Level 13 floor/wall movement from rest. Test Level 15 ceiling jump and recovery. Repeat with latency and jitter, and record missed inputs as well as median and p95. Use two clients for Drive handoff and independence, and hardware for landscape, chat, Backpack and simultaneous touch movement/jump.

The initial local keyboard probe used input-to-first-observed 0.18-stud displacement. Level 1 forward motion was about 32 ms median before and 34 ms after (four observations each). Level 13 floor forward motion was about 367 ms before (three observed of four attempts) and 366 ms after (four of four). The sample is too small and variable to infer a latency change or report a reliable p95. One instrumented wall shift took approximately 63 ms to authoritative state on the client, then another 7 ms to visible camera roll. A floor jump request received roughly 68 ms before support launched on support. An earlier airborne request expired. Repeated keyboard jumps also launched on the wall and ceiling of Level 13.

The isolated gravity prototype passed floor, both walls, ceiling, momentum, airborne-limit and stock respawn assertions. Two-client Studio tests passed explicit Drive consent, owner-only shifts, keyboard movement and jumps through the client adapter, virtual Button A jumping, and helper release. The tests did not exercise a physical thumbstick. The iPhone 13, iPhone 7 and iPad 10th-generation presets confirmed landscape orientation and navigation bounds. Physical touch, the full modal and native-overlay matrix, and latency/jitter profiling remain acceptance checks.

Build the isolated place with `rojo build tests/gravity-prototype.project.json --output ParallaxGravityPrototype.rbxl`. Open it in Studio and run Test. The scripted R15 avatar checks both rotation cycles, grounded walking and local jumps on both walls and the ceiling, momentum preservation, rejection of a fifth airborne shift, and stock-controller respawn. Look for the `GravityPrototypePassed` workspace attribute and individual Output lines.

In the v1.0.2 Studio playtest, keyboard R and F each completed a full cycle in Level 13. Walking and jumping worked on both walls and the ceiling with the camera rolled to the current orientation. The isolated physics fixture also passed. The shared gravity camera and Level 16's bridge-to-wall route were exercised in gameplay. In a two-client session, a teammate saw the owner's ceiling gait. Accepted Drive let the helper tilt and move the owner's avatar, and stopping restored independent views.

## Manual release checklist

1. In the backed-up place, set the numeric `ServerStorage.ParallaxTestStage` to 13 before Play. Walk slowly, run, stop, and jump. Roll through a full cycle in each direction using the sphere. Try a shift off the inlay and when airborne. Check the local jump arc and animations on both walls and the ceiling. Follow the inlays to the portal and verify the automatic advance.
2. Clear 14 by visiting the east wall, shelf, cross-wall and Ground landing. On 15, cross both walls, jump away from the canopy and land back on it. On 16, reveal and revoke the bridge with rim drags, then restore the view and touch the terrace before clearing through the Z, Y and X folds. Repeat from the bridge without touching the terrace and confirm the portal denies that attempt.
3. Fall off an edge in both normal and shifted gravity. Verify return to the entry and a single gravity controller. Replay a level from 1–12 and check stock movement, absence of gravity controls, and sphere viewpoint turns.
4. Use two clients. Confirm that one player can tilt while the other keeps their own orientation. Test a rejected Drive request, accepted Drive shifting and movement, either participant stopping, independent progress, and player pass-through.
5. Check the native stick and jump alongside the sphere in both landscape orientations on physical phones and tablets. On a physical gamepad, check thumbstick movement, jumps, sphere focus, right-stick turns, LT view turns, and Back. Open chat, Backpack, and the Roblox menu during Gravity Shift. Turn on Reduce Motion and repeat wall and ceiling shifts.
6. Remove all `ParallaxTest*` attributes in Edit mode. Verify saved progression and monetization in a separate published test experience.

The sphere collider simplifies contact on rotated surfaces and needs generous clearances for larger avatars. Server physics adds input latency under poor network conditions. Animation coverage depends on the clips supplied by the rig's Animate script. Physical touch and gamepad hardware, R6 and other avatar packages, the full legacy level playthrough, live persistence, and paid transactions remain manual release checks.
