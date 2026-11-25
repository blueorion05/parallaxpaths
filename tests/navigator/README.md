# Phase 4A Gravity Navigator

The Navigator is a separate Studio lab. Its Rojo project includes the existing server-owned gravity motor, stock animation adapter, camera profile and HUD icons. The lab contains one six-sided practice chamber with a ledge on each face and a recovery chute in the floor. It has no level registry, goals, economy, or player saves.

## Controls

| Input | Action |
| --- | --- |
| WASD, native move stick, thumbstick | Move relative to the current camera and surface. |
| Space, native Jump, gamepad A outside the picker | Jump along local up. |
| Q / E, LB / RB, view arrows | Cycle the four orbit views. |
| X / Y / Z, axis buttons, sphere labels | Preview a fixed world axis. The large axis buttons are the primary touch targets. |
| R / F, LT / RT, turn buttons | Request a positive or negative quarter-turn around that axis. |
| Gamepad Y, D-pad Left / Right, A | Open the picker, move focus horizontally, and choose an axis. |
| Reset | Respawn on the floor in the default frame. |

The positive turn is counterclockwise when looking from the positive end of the selected axis toward the chamber. Each button previews the next down direction or **Heading only**. The projected gizmo shows the current down, up and navigation heading, plus one highlighted preview. Selecting an axis or moving between preview targets is local. The Motion setting can snap the camera to its new orientation.

## Frame and authority model

The 24 states are the six signed cardinal up vectors paired with four perpendicular forward vectors. Right is the cross product of forward and up. The lab precomputes the six signed quarter-turn destinations per frame by permuting signed components. Four turns about the same fixed axis return the exact original state. Walking can turn the avatar toward its movement direction. At rest it settles toward the selected navigation frame's heading.

The server owns the avatar assembly and accepts a bounded input vector or one signed quarter-turn. Each packet is tied to the current actor epoch and target frame revision. Drive requires an unexpired invitation and explicit acceptance. Either participant can end it, and the next session receives new epochs. The helper's frame stays private. Watch changes the spectator camera while the spectator's physics frame stays independent.

The lab keeps the 0.30-second turn cooldown and four-turn airborne allowance. A heading-only turn uses that allowance without dropping support state or changing the gravity force. Down-changing turns keep world momentum and reuse the existing planar force limits and local-up jump. The camera uses one render binding, interpolates between exact frames, and shrinks its orbit ray at the chamber boundary. Movement relays pause briefly while the new camera basis settles.

## Rebuild and test

1. Run `rojo build tests/navigator/navigator.project.json --output ParallaxGravityNavigator.rbxl` from the repository root.
2. Open the build in Studio. In its Edit DataModel run `BuildChamber.studio.luau` through Studio MCP.
3. Run `Orientation.studio.luau` in Edit. Start solo Play and run `Physics.studio.luau` in the Client DataModel. Read the `NavigatorPhysicsResult` attribute in that client.
4. Return to Edit and run `Multiplayer.studio.luau`. Read `NavigatorMultiplayerResult` when the two-client session ends. Clear the result attribute before saving.

The Studio physics run visited all 24 frame states, walked and reversed on all six gravity surfaces, and jumped in each local up direction. It exercised four airborne turns and rejection of a fifth, invalid inputs, reset during a turn, single-assembly cleanup, and chute recovery. The stock avatar produced idle, walk, run, jump and fall. The landing branch uses the avatar's landing clip when available.

In the two-client Studio run, one player landed on the ceiling while the other stayed on the floor. The test verified avatar pass-through, explicit Drive consent, virtual X/R input from the helper, and rejection of a stale Drive session token. The helper's frame stayed on the floor. The Watch client followed the moving owner and saw playing tracks while the owner was in the run state. The lab camera's focus moved 4.33 studs in that sample. An earlier sample reached the server before the spectator's replica caught up.

In a separate Phase 3 copy, the early-optics, chapter-optics, illusion, progression, in-memory operations and legacy gravity prototype suites passed. That copy retained its native Level stat in Level 13, its fixed-plane turns and its Phase 3 horizon. All 21 production source files matched the Phase 3 checkpoint.

Desktop keyboard and mouse passed in Studio. The iPhone 7 simulator executed an axis turn and native touch jump. The panel cleared the native Jump button in both orientations on iPhone 7, iPhone 13 and iPad presets. Virtual gamepad focus, axis selection, turns and viewpoint controls passed. Roblox reserves Back for CoreGui, which blocked that automated key test. Check Back, thumbstick movement and touch movement on physical devices.

## Local measurements

Eight alternating R/F trials each used the existing Level 13 room and the lab's fixed-Z selection. The median from key injection to the committed orientation was 71.3 ms in Phase 3 and 69.8 ms in the lab. The first measured camera roll was 71.3 ms and 101.3 ms respectively. The lab uses a short eased roll. Both runs use local Studio timing and different chamber geometry.

| Lab HUD | Median render interval | Reported GPU time | UI draw calls |
| --- | ---: | ---: | ---: |
| Hidden | 16.66 ms | 6.56 ms | 10 |
| Collapsed | 15.75 ms | 9.41 ms | 39 |
| Expanded | 15.91 ms | 8.01 ms | 61 |
| Turning while expanded | 15.86 ms | 9.24 ms | 61 |

These 20-sample medians are from the same reopened desktop lab. The earlier pass reported 5.18–5.31 ms GPU time across all four modes. The variation between passes limits what can be attributed to the HUD, while the draw counts show the additional UI work directly. Recheck on physical devices and with network latency before considering a release.

## Migration boundary

Keep Levels 13–16 on their existing per-level cycles until their authored support surfaces, private bridges and goal evidence can be verified against a transition graph. A future migration can first expose the existing allowed turns through this UI. Second-axis movement can be evaluated in a dedicated chamber before any current level opts in.

A direct six-direction selector would make destination choice easier, but each destination still has four possible headings. If it is added later, show the arrival heading and resolve the route through the permitted quarter-turns, cooldown and airborne budget. The lab keeps the two signed turns and a separate Reset action so those rules are visible during testing.
