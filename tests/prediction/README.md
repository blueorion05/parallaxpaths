# Parallax Paths v1.1 Phase 1.2

Phase 1.2 is an isolated architecture experiment. The main Rojo project does not map this directory. Its controller, levels, and Workspace authority settings remain at Phase 1.1.

## Run locally

- Build C with `rojo build tests/prediction/authority.project.json --output ParallaxAuthorityLab.rbxlx`. Open it locally in Studio and run Play. The project sets Workspace AuthorityMode to Server and enables streaming. In the tested build, reselecting Server in the lab applied the engine prerequisites. Verify that `Players.LocalPlayer.PlayerScripts.Phase12AuthorityStats:Invoke()` reports `Predicted`. Never apply these settings to the main place as part of the experiment.
- Use WASD, Space and R/F in the standalone chamber. `AuthoritySmoke.luau` uses Studio virtual keyboard input to walk and jump after each of the four turns in both directions. Execute it from the client Command Bar in a fresh playtest. Run off an end of the chamber to verify recovery and the new assembly.
- To reproduce a denied shift in C, set `ServerStorage.LabRejectShift` to true in the local server simulation, press R, and observe the client and server gravity states. Subscribe to `RunService.Rollback` and `RunService.Misprediction` from the Studio diagnostic context. Ordinary LocalScripts lack the required event capability.
- A/B uses a disposable Phase 1.1 copy with the in-memory test fixture and trace enabled. Its local camera adapter uses `PresentationCue.luau` for B when `game.Players.LocalPlayer:SetAttribute("Phase12Cue", true)` is run in the client Command Bar. Set the attribute to false for A. It applies a short, at-most-0.16-stud aim offset. Release, real motion, timeout, Reduce Motion, a locked camera origin, Watch, or Drive ends or disables the cue. The cue does not move the character or indicate support.
- `MotionBenchmark.luau` takes a reset callback that returns the settled trial's root, direction and mode. The exercised runner reset each trial to a fixed supported pose, held W for 650 ms, reversed to S for 500 ms, and observed release for 550 ms. A and B alternated in one session. C repeated the same input sequence and force caps in its own chamber. Its simplified camera and chamber prevent a strict whole-game A/C comparison.

## Results

Times are median / empirical p95 in milliseconds for 30 trials per approach on the floor with zero added delay. The A/B test used the Phase 1.1 controller in the actual Level 13 template. C used the same avatar in a separate lab chamber.

| Client interval from input, reversal, or release | A, current | B, camera cue | C, predicted physics |
| --- | ---: | ---: | ---: |
| Capture to custom RemoteEvent dispatch | 16 / 17 | 16 / 17 | Input Action transport, not separately timed |
| First observed forward assembly velocity ≥0.35 studs/s | 184 / 366 | 175 / 369 | 17 / 19 |
| Observed assembly CFrame displacement ≥0.02 studs | 150 / 218 | 166 / 201 | 17 / 19 |
| Observed assembly CFrame displacement ≥0.18 studs | 242 / 317 | 249 / 332 | 49 / 66 |
| Render displacement ≥0.18 studs | 242 / 317 | 249 / 332 | 49 / 66 |
| Observed forward speed ≥14.4 studs/s | 363 / 418 | 358 / 432 | 67 / 70 |
| First walking animation playback call | 115 / 117 | 115 / 117 | See separate animation smoke test |
| Camera focus displacement ≥0.02 studs | 217 / 300 | 17 / 18 | 17 / 19 |
| Reversal to at least 1 stud/s in the new direction | 343 / 370 | 340 / 372 | 100 / 113 |
| Release to below 1 stud/s | 326 / 366 | 333 / 361 | 83 / 86 |

For A/B, the server trace saw receipt → acceptance in 0.005 / 0.017 ms and acceptance → motor application in 0.24 / 0.59 ms across 71 retained paired trace events. Motor application → first forward velocity was 0.36 / 1.02 ms across 15 retained onset samples. Across 108 floor starts, the server's first post-step sample of the new target → 0.18 studs was 33 / 34 ms. Its target → 90% speed was 50 / 51 ms. These use server time only. Client animation and motion intervals use client time only. No reliable one-way transport split was inferred. The two client transform probes crossed the measured thresholds on the same samples. This does not expose raw physics packet arrival or isolate engine interpolation. The main floor comparison sampled near 60 FPS, and later backgrounded A/B runs had frame gaps of about 67 ms and an approximately 826 ms outlier.

The table below shows median input → rendered 0.18 studs. Each impaired or rotated row has six trials per mode and is exploratory. Preset values were applied with Studio's network settings, including limited packet loss for Wi-Fi/mobile and 0.3% per direction for the custom profile. The custom profile used 35 ms minimum delay and 35 ms jitter per direction. Median echo RTT rose to about 117 ms for Wi-Fi and 150–166 ms for mobile. Fiber and zero-added both measured about 50 ms in this sample. [Roblox Network Simulator](https://create.roblox.com/docs/studio/network-simulator)

| Condition | A | B | C |
| --- | ---: | ---: | ---: |
| Ideal Fiber settings | 283 | 284 | 50 |
| Home Wi-Fi settings | 334 | 316 | 49 |
| Standard Mobile settings | 367 | 334 | 50 |
| Custom higher jitter and limited loss | 333 | 333 | 48 |
| Wall, zero added | 333 | 300 | 50 |
| Ceiling, zero added | 334 | 333 | 50 |

One custom-jitter B onset was unobserved inside the sample window. The largest observed zero-added floor render onset was A 317 ms, B 333 ms and C 67 ms. The historical Phase 1.1 Level 1 stock result was 33 ms median in a different run. The camera cue demonstrated fast visual feedback with no measured gain in physical movement. It can pull focus ahead of the body before decaying.

### Rejection, recovery, and remaining release gates

With 50 ms additional inbound delay, three server-denied R presses each produced a predicted wall shift and a rollback. The first client previews appeared in 20–34 ms and corrected to Ground in 232–246 ms. The observed sideways excursion was 3.07–3.70 studs even though the server stayed in Ground. This is a visible disagreement and blocks adopting speculative shifts as tested. C also passed both rotation cycles with supported walking and local-up jumps and recovered from falling off the chamber with one new gravity attachment. The lab contains no progression, purchases, or puzzle completion routes.

The two-client Studio automation did not pass end to end. In some runs the server received a diagnostic acknowledgment for a synthetic R press but the avatar remained on the floor. Other runs produced different gravity states for the two players but failed the separate movement checks. These results establish a multiplayer test blocker. They do not isolate an engine Input Action defect from Studio virtual-input and focus behavior. Repeat the check with actual input in two clients before enabling a migration.

Server Authority spawned an `Animate` ModuleScript with server/client launchers, which the Phase 1.1 animation adapter skips. The lab's adapter disables those launchers and selects the existing rig's clips from confirmed gait. The client observed the actual idle, run and jump clips. Separate six-trial samples saw the dominant walk/run clip at 196 / 221 ms with zero added delay and 237 / 255 ms under the custom profile. This is a track-weight observation and differs from the playback-call metric reported for A/B. Movement starts sooner than the confirmed animation and the mismatch needs presentation work.

## Architecture decision

Keep A in the game. B is a small presentation-only option if playtesting finds the cue helpful, with camera-only reconciliation and existing Reduce Motion and optical-origin safeguards. C is the promising next isolated architecture for **planar locomotion on the last confirmed gravity frame**. Defer client prediction of gravity shifts or bridge eligibility until the rejection test is visually acceptable. A client-ownership diagnostic adds little given the demonstrated C result and would weaken the trust boundary if used for production movement evidence. [Roblox Server Authority](https://create.roblox.com/docs/projects/server-authority) · [Server Authority techniques](https://create.roblox.com/docs/projects/server-authority/techniques) · [Network ownership](https://create.roblox.com/docs/physics/network-ownership)

### Requirements before adopting C

| Area | Required change or validation |
| --- | --- |
| Workspace and input | Enable Server Authority only in a dedicated migration place first. Verify the engine-required input action, fixed simulation, replication, signal and streaming settings. Replace frame-polled gravity movement remotes with Input Actions under the owning Player. Map keyboard, native gamepad and landscape touch with modal suppression and a common release policy. Regression-test the impact of the Workspace-wide mode on stock Levels 1–12. |
| Gravity physics | Split the Phase 1.1 constructor/lifecycle from its motor step. Bind shared simulation at a fixed frequency, use rewindable `time()` and predicted attributes for cooldowns, contact, buffers, facing, and orientation. Prebuild constraints and ray filters. Keep collision-group authoring, creation, destruction, and rig/tool lifecycle outside replay. Validate queryable support under streaming and all legal frames. |
| Perspective and rewards | Keep the server's level/attempt, approved view, bridge collision group, traversal evidence, and goal/reward decisions as the only durable authorities. Evaluate those from confirmed samples outside replay. Version handoffs when a view, room or avatar changes to discard old input and route evidence. |
| Drive | Validate consent and session on the server. Preserve separate InputContexts and ensure a helper's replayed input cannot affect a second avatar or persist after Stop. Keep Phase 1.1 Drive as the comparison path until prediction routing and ownership handoff are tested. |
| Animation and camera | Replace the adapter's assumption that Animate is a BaseScript. The lab plays existing clips from authoritative gait and follows the local predicted root. For a game migration reconcile animation and camera on denial, avoid replaying sounds and effects, and preserve optical camera origins, accessibility, and Watch. Measure actual visible blend and correction size on hardware. |
| Tools, respawn, and transitions | Roblox documents incomplete Tool support under Server Authority. Exercise actual native Backpack, coil equip and welded assemblies before adoption. Handle asset initialization, streaming, stale predicted state, respawn and room changes outside the simulation callback. |
| Movement validation | Keep validation on authoritative motion and approved support. Adapt the guard to fixed simulation without giving client samples any authority. Exercise legitimate rapid shifts and rejected requests under jitter, including a two-client soak and bad handoffs. |

Callbacks cannot use `os.clock()` for simulation decisions or perform UI, commerce, save, remote, or lifecycle side effects during replay. Removing/reparenting a live instance and equipping Tools are outside the supported simulation surface. The lab exercised planar motor writes, VectorForce, AlignOrientation, support raycasts and impulses inside the callback. Prediction status worked in the client. The rollback diagnostic events required the Studio context. The lab never enabled forced prediction via `SetPredictionMode()`. [Roblox simulation access and Tool restrictions](https://create.roblox.com/docs/projects/server-authority#simulation-access)
