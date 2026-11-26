# Parallax Paths levels

## Active development direction — 26 November 2026

Level work and catalogue migration are frozen. Preserve all 16 levels and the
Levels 1–12 continuous integration at `3d3961d`. Develop the core engine in the
local `ParallaxContinuousRuntime.rbxl` using the reusable
[Mechanics Playground](MECHANICS_PLAYGROUND.md). Do not modify or publish the
cloud-backed experience. This direction supersedes historical rollout and
new-place instructions below. Next priority: arbitrary-angle suspension and recovery.


## Arcball sphere controls

Drag the sphere to rotate the camera live. Release to settle on an authored view or an authorized gravity shift. Level 16 uses a level turn for the bridge view. Add a slight bank when a gravity heading turn overlaps a regular view. Y focuses the sphere on gamepad, the right stick rotates it, and B exits focus.

## Original Phase 6 sphere verification

The main development place reopened at version 123 with all 24 Rojo-managed scripts matching the repository and all 16 stage templates present. The pre-Phase-6 backup is `ParallaxPaths-main-v117-before-sphere.rbxl` in Documents. Git tag `phase6-before-sphere` preserves source checkpoint `76900c0`.

The sphere replaces the perspective, gravity and axis buttons. Optical chambers use its entire surface for viewpoint turns. Gravity chambers use the bronze rim for viewpoints and the center for physical turns. A stationary hold and release takes one legal step home. Gamepad Y focuses the sphere, the right stick previews a turn, releasing commits, LT selects the viewpoint grip, X steps home, and B leaves focus.

Studio verification covered mouse preview and release, jitter rejection, gesture reversal, hold-home, canceled previews, a sphere-driven shift in each of Levels 13–16, a blocked Level 16 fold, and expired-ticket rejection. Emulated touch delivered a Touch event on the 772 × 360 landscape profile. The sphere caption cleared the native jump button after its position adjustment. The controller emulator exercised Y focus, right-stick turning and B exit. A two-client test exercised accepted Drive, a helper's sphere turn affecting the owner, the helper's independent frame, Stop, Watch and Exit Watch.

EarlyOptics, ChapterOptics, Illusions, GravityOrientation, GravityRoutes, InputTrace, LiveOperations and the progression suite passed with the integrated source in the isolated fixture. GravityRoutes used the existing Phase 4C rollback models. The sphere suite passed 1,824 signed snap outcomes and paths home from every reachable frame at each viewpoint. Main-place checks confirmed Level 1 entry, a healthy avatar, removed legacy controls, inactive Q/E/R/F shortcuts, and a mouse preview followed by the server-confirmed viewpoint change. A separate clean local boot started at Level 1 without fixture attributes.

A 100-frame desktop drag sample measured 16.54 ms median and 18.73 ms at the 95th percentile with 158 sphere descendants before and after. This is a short Studio sample. Full route clears using the new controls, physical phone/tablet and gamepad checks, the complete chat/Backpack/menu matrix, and long-session performance checks remain open. The sphere reference image was absent from the attachment, so the visual follows the written curved-guide description.

## Phase 5 release checks

A fresh unpublished Studio profile cleared Levels 1–16 sequentially through normal movement and puzzle requests. The run exercised both early bridges, the Level 4 seam transfer, the ordered Sky Gardens routes, the Tower dial, the Reflection Garden, and the four gravity routes. Levels 1–15 advanced automatically. Level 16 reported release completion. This was a scripted input playthrough without stage overrides or goal placement. Replaying Level 1 kept all 16 completions and the highest unlock and advanced to Level 2. The first replay earned the separate daily challenge. The next replay kept the balance at 165 Gleams. Re-entering Level 16 retained the same records.

On the same Level 16 room, eight heading turns previously triggered eight appearance scans across 80 descendants. The changed client performed zero scans for those turns. View turns still refresh per-player visibility. Brief samples on Levels 1, 5, 9, 12, 13 and 16 showed 63–77 UI draws and 19–27 scene draws. The Studio render interval hovered around 67 ms in that session. Repeated single-player switches between Levels 1 and 16 returned Level 1 to one active room and the same reported instance count.

With two Studio clients, the private bridge followed each player's view. Decline, accepted Drive movement and a Y turn, helper Stop, stale-ticket rejection and release after the owner's death were observed. Watch used the actual Friends controls to follow a moving avatar and a ceiling turn. Before the fix, leaving Watch through the roster required a second click to close it. The retest closed the roster and restored the observer's local camera and gameplay HUD in one click.

The local place retains the three Phase 4C rollback models and their 295 parts under `ServerStorage.ParallaxBeforePhase4C`. The geometry suite compares the Fold Bridge and terrace against that copy. The completion cue remains configurable. The local place contained no Sound instance referencing `203785492`. The engine warning's requester remains unassigned.

A local effect fixture confirmed one goal attachment per repeated celebration call. It observed zero emitters on Low and with Reduce Motion, one on Medium, and two on High. Each attachment expired within the fixture's 1.1-second check. The fresh clear sequence exercised the normal automatic-advance path.

### Physical device checklist

1. On a small phone, a wide phone and a tablet, rotate to both landscape orientations. Open the player list, chat and Backpack in Levels 1, 11 and 16. Confirm the topbar and gameplay controls fit. Type without causing movement, then close each overlay and resume play.
2. In Level 11, use the native dial prompt. On Level 16, turn the sphere to reveal and revoke the bridge. Check that walking and jumping pause during the drag and resume on release. Confirm the sphere and its caption clear the jump button and the avatar stays visible.
3. On a physical gamepad, navigate the level selector and settings, use Back, and confirm control returns. Focus the sphere with Y, tilt the right stick in several directions, release to settle, and leave focus with B.
4. With two players, Watch someone who is moving and shifting. Use the on-screen Exit Watch control and check that the local camera and input resume. Accept a Drive request, move and jump, and use each participant's Stop control in separate sessions. Repeat through death and disconnect.
5. In a separate published test universe, verify save and rejoin, concurrent receipt retry, and entitlement restoration with approved configuration. Set and verify an approved completion sound in that same environment.

## v1.1 Phase 3 · Floating ruins art direction

Warm limestone, sandstone and bronze distinguish surfaces the player can read at a glance. The shared Lighting uses soft afternoon sun, cool ambient fill and a restrained bloom. The backdrop uses the existing sky textures, haze and nine ruined silhouettes far below the playable rooms. Terrain clouds are a client-local High effects option. The horizon pieces cannot cast shadows, receive touches, support players or intercept puzzle rays.

| Level | Material and visual emphasis |
| --- | --- |
| 1 · Hidden Path | Pale carved borders against warmer limestone, with sandstone footings and sage accents. |
| 2 · Two Views | Warm aqueduct and court stone frame the pale arch trim and bronze sockets. |
| 3 · Monument Plaza | The sandstone monument and bronze finish replace the strongest emissive surfaces. |
| 4 · Impossible Seam | Warm obelisk caps and bronze finish set off the two emissive seam markers. |
| 5 · The Broken Mosaic | Slate and warm sandstone tiles alternate beside a warmer twisted limestone sculpture. |
| 6 · The Spiral Cornice | Pale molding caps stand against sandstone cornice bands and dark window recesses. |
| 7 · Layered Silhouettes | Pearly foreground stone frames the darker arch recess and bronze diamond sockets. |
| 8 · The Folded Frieze | Pale reliefs trace the turn past the warm stone corner monument. |

Levels 9–12 use bronze border tiles and matte lintel inlays. The staircase edges, arch probes, dial markers and reflection guide keep their authored positions and cues. Levels 13–16 keep the gravity inlays and portal lintels, with bronze portal piers. The material pass preserves the effective physics of collidable surfaces and disables shadows on thin, noninteractive ornament.

Run [the atmosphere installer](INSTALL_PHASE3_ATMOSPHERE.luau) and then [the materials installer](INSTALL_PHASE3_MATERIALS.luau) in a backed-up local Phase 2B place. Sync the matching source and keep a place and source checkpoint together for each pass. The revised HUD uses consistent-weight icons, press feedback, focus borders and lock marks. Close buttons have 44-pixel targets. The balance keeps its clearance beside the native Level column.

A confirmed goal shows one local amber accent. Low and Reduce Motion retain the static accent. Medium emits eight sparks, and High adds a second layer for a total of 19 particles. The effect expires before the existing 1.5-second level advance. The completion sound slot remains configurable for approved audio. Studio reported `203785492` as the audio asset **Pop Close Sound** and reproduced its asset-type warning with Parallax runtime scripts disabled. The requesting component was not identified.

### Studio performance comparison

The Medium-effects idle samples covered Levels 1, 5, 7, 9, 12, 13 and 16 at the same desktop viewport size. Each range is the minimum and maximum of the seven room medians, with 12 readings per room. These Studio readings include the local editor and avatar rendering costs.

| Metric | Phase 2B | Phase 3 |
| --- | --- | --- |
| Render-step interval | 16.5–17.5 ms | 16.5–17.1 ms |
| Reported GPU render time | 2.04–3.36 ms | 1.64–2.30 ms |
| Scene draw calls | 20–24 | 22–29 |
| UI draw calls | 51–55 | 64–75 |
| Room present after selector request | 53–133 ms | 54–135 ms |

The 16 templates retain their part counts. The shared horizon adds 51 parts. Opening visible Neon drops from 15 parts to 2 seam marks, and 243 thin ornaments stop casting shadows. The intermediate UI pass reached 113–129 draw calls with separate rounded caps on each segment. Overlapping strokes brought that range down to 64–75. Physical-device frame timing remains part of release verification.

With two occupied rooms, scene draw calls for the Level 5 client changed from 33 to 32, and for the Level 16 client from 13 to 15. The clients were throttled differently in the background, so the two-room sample does not establish a frame-rate comparison.

Repeat the optical, progression, operations and gravity suites before release. Check all four orbit viewpoints, wall and ceiling camera roll, and a fresh solo clear through Level 9. Verify touch gameplay, native chat and Backpack, and modal input in both landscape directions on physical phones and tablets. Finish the two-client Watch input and moving-target check.

## v1.1 Phase 2A · The Impossible Beginning

1. **Hidden Path.** The player spawns facing two separated limestone platforms. Brass end marks, pale border lines, and terracotta parapet fragments identify the ends of one walkway. From a deliberately authored lens, both pairs of borders meet. A wide sloped stone span completes the connection and lets the player walk to the portal. The brief HUD prompt introduces the draggable sphere. Three free hints progressively point out the clue, explain the join, and prompt the player to turn.
2. **Two Views.** A broken aqueduct repeats the paired-lip clue once. The center court gives the player safe ground to change view. The second connection opens when both bronze sockets are visible through the gallery recess. Its side wings, roof and rear lintel occlude the sockets from the other viewpoints. The player walks under the gallery lintel to the portal. Both stone decks are required for a genuine clear.

The camera pans toward the active avatar from the authored lens in each turned view. The lens stays fixed while walking in that view, which preserves the alignment and occlusion rays without requiring an activation pad or a stationary character. Both levels remain reversible. Deliberately leaving a valid view removes support immediately, and the standard fall recovery applies.

Each entry's `opticalBridges` names a route folder and paired marks or queryable occluder boxes and socket probes. The server evaluates the four authored camera endpoints before admitting each template and again on the room clone. Each connection needs one geometric match and must use a different view from other connections. The server assigns the derived view group only to the solid deck and sends the corresponding render selection for trim. Goal validation requires observed support on every deck, in addition to the existing goal and movement checks.

Sync the scripts and apply [the Phase 2A installer](INSTALL_LEVELS_PHASE2A.luau) in Edit mode on a local copy. It preserves the original templates under `ServerStorage.ParallaxBeforePhase2A`. For a rollback, use the pre-phase place and corresponding source checkpoint together. Run [the early optics Studio suite](tests/EarlyOptics.studio.luau) before playing with the in-memory fixture.

### Phase 2A verification

- With `ServerStorage.ParallaxTestStage` set to 1, clear both levels by walking. Turn away mid-span in Level 1 and confirm immediate loss of the route and normal recovery. On Level 2 try a running jump at the aqueduct with the route inactive, then clear both connections in order. Confirm automatic advancement and replay.
- In a two-client test, turn only one player into alignment. Confirm that the other player sees the gap and receives no collision. Accept Drive, have the helper turn away and restore the span, then clear Level 1. Confirm that only the owner advances and the helper regains control.
- The Phase 2A checks exercised these solo and two-client cases, the early optics, legacy illusion, progression, and in-memory operations suites, and landscape framing in the iPhone 7, iPhone 13 and iPad presets. The iPhone 13 emulator also activated the on-screen next-view arrow.
- Before release, repeat the input and overlay checks on physical landscape devices, confirm the complete Levels 3–16 runtime sweep, and run the isolated gravity prototype. Clear the Studio fixture attributes after testing.

## v1.1 Phase 2B · Sky Gardens

| Level | Architectural clue | Server validation |
| --- | --- | --- |
| **5 · The Broken Mosaic** | Join the border tiles, the raised parapet, and the checkered ribbon across four courts. A twisted stack of limestone marks the sculpture court. | Two projected feature pairs per join in Views 2, 3 and 4. Three separate decks must be crossed. |
| **6 · The Spiral Cornice** | Follow the projecting molding beside the static split tower. The broken caps meet above a wide stone ledge. | Two projected cap pairs in View 3. One deck leads to the receiving terrace. |
| **7 · Layered Silhouettes** | Look through the foreground arch to see both diamond sockets at the smaller threshold. From the side the wings hide a socket, and from the rear the raised lintel hides the pair. | Both rays must clear the authored arch boxes in View 2. The passage has one flat traversal deck. |
| **8 · The Folded Frieze** | Join matching relief rails, then follow the right-angle turn past the carved corner monument to the second matching band. | Two projected feature pairs per join in Views 2 and 3. Both decks must be crossed. |

The paired features must agree within 0.015 vertical half-screen units. The server derives the view from the authored orbit and geometry. The following camera pans from that same orbit position. Each deck revokes on leaving its valid view, and its decorative trim follows the same visibility rule. Three progressive hints per chamber use the existing free early-level hint policy.

Save an external backup before editing. Sync Rojo and run [the Phase 2B installer](INSTALL_LEVELS_PHASE2B.luau) in Edit mode for 5, 6, 7 and 8 in order by setting `INSTALL_LEVEL`. The installer validates each stage before swapping it into the catalogue. Keep source and Studio templates together for rollback. Run [the Phase 2B optics suite](tests/ChapterOptics.studio.luau) against the installed place.

Start Play without fixture attributes for a fresh local profile. Clear Levels 1–8 and confirm the advance to 9, individual route revocation and replay with the highest unlock intact. Use a second local client to check independent view and collision, Watch and consent-based Drive. Check the Gleams counter beside the native Level column, then test both landscape directions on physical phones and tablets before release.

## v1.0.2 following camera and active Level

One client render binding follows the active avatar horizontally and vertically, eases viewpoint changes, and rolls with gravity. It resets when the camera subject changes, after respawn, or after a server-confirmed teleport. In ordinary chambers the camera checks the avatar's sightline against solid room geometry. It eases upward over small obstructions and pulls in when needed. Reduce Motion applies the current target pose immediately.

Levels 9–12 follow by panning toward the avatar from the authored camera position. Level 4 uses that same constraint until the seam transfer, then resumes a translating follow. Panning preserves the rays that line up the landmarks or pass through the arch. The server checks its authored camera endpoints for the authorized viewpoint, and the existing crossing and goal checks remain in effect.

Set the authored radius, height, yaw, orbit speed and FOV in `LevelRegistry.luau`. The optional `camera` table supplies a follow weight, local-space target offset, smoothing, follow radius and height, roll speed, collision preference and lift, pan limit, and teleport snap distance. `lockOrigin` keeps the authored lens position for a projection puzzle.

The Roblox player list displays `leaderstats.Level` for the current chamber. The HUD uses the same server state. Replaying Level 5 can display 5 with Level 16 still unlocked. Watch follows the selected teammate until they leave the room or respawn. Drive follows the assisted avatar and uses its authorized viewpoint and gravity. The helper retains their own Level value. Rejoining uses the existing progress resolver and the same `ParallaxPaths_Progress_v1` records.

Studio verification covered following in Levels 1 and 2, the Level 4 seam transfer, and reversible routes in Levels 9, 10 and 12. Wall and ceiling following, gravity respawn, Level 5 replay with Level 16 unlocked, automatic advancement, and skip credit redemption also passed. Two-client checks covered Watch tracking and respawn exit, Drive following and independent camera restoration, and separate bridge visibility and collision. The iPhone simulator showed usable framing in portrait and landscape.

## v1.0.2 puzzle refinements

Run [the illusion installer](INSTALL_LEVELS_V07.luau) in Studio Edit mode to add the Tower linkage, then run [the perspective retrofit](REFINE_PERSPECTIVE.luau) after synchronizing Rojo. Existing stages and IDs remain intact.

- The Impossible Seam uses matched surface tracks to show how the two paths join. The Broken Staircase keeps its original aligned stair edges.
- Through the Arch frames the actual amber inlays checked by the server. The sockets and floor trim trace the passage when the sightline is valid.
- The Turning Tower has a per-player **Rotate Tower** prompt within 12 studs of the bronze dial. Use G, Button X, or a touch tap. The linkage rotates onto its receivers before the aligned route becomes traversable. Turning the dial back or leaving the required view immediately revokes the route.
- Reflection Garden pairs the painted ripples with teal court and route guides. The projected emblem remains the discovery condition.

Studio checks covered the original seam transfer, reversible routes in Levels 9–12, and Tower-to-Garden advancement. The native prompt entered Touch mode in the phone simulator, and Roblox's prompt input API activated it. Simulated Button X toggled the Tower. Two-client tests verified private dial motion, collision, gravity, and authorized Drive. Watch followed the other avatar's wall orientation and exited when that avatar respawned. Physical touch and gamepad input are part of the release checklist.

### Camera and leaderboard checklist

- Set `ServerStorage.ParallaxTestStage` to 16 in Studio Edit mode. Replay Levels 5, 1 and 2. Check the Level column against the HUD, confirm Continue still points to 16, and clear Level 1 to verify automatic advancement to 2.
- Rotate in Level 4 and walk toward the aligned markers. Check that the avatar stays in view and the camera follows the seam transfer. In Levels 9, 10 and 12, reveal the correct route, then rotate away and verify the bridge disappears and loses collision.
- Walk and jump in Levels 13 and 15 with wall and ceiling gravity. Check camera roll, respawn, and Reduce Motion. In both landscape orientations, check that the avatar and touch controls remain usable.
- Start two Studio clients. Compare their independent viewpoints, then Watch a moving teammate and test their respawn or level change. Accept Drive, move and tilt the owner's avatar, then stop. Check both players' cameras and Level values.
- With `ParallaxTestStage` set to 5 and `ParallaxTestSkips` set to 1, redeem the credit and confirm the Level value changes to 6 after the transaction. Remove all `ParallaxTest*` attributes after testing. Use a separate published test experience to verify a real rejoin with previously saved progress.

## Folded Ruins

Use the [Phase 4C installer](INSTALL_LEVELS_PHASE4C.luau) on a backed-up local Phase 4B place after synchronizing Rojo. In Edit mode set `INSTALL_LEVEL` to 14, 15 and 16 and run it once per stage. It keeps the Phase 4B originals and copies the existing private bridge and middle terrace into the new Stage 16. The current sphere gestures are documented in [Gravity Shift](GRAVITY_SHIFT.md).

| Level | Axes | Route |
| --- | --- | --- |
| 13 · The Wall Becomes Ground | Z | Tilt when the wall is beside you. Walk the inlaid face to the portal. |
| 14 · Sideways Sanctuary | X, Z | Follow the east wall to the floor shelf. Use X to reach the perpendicular wall and return to Ground over the receiving platform. |
| 15 · The Upside-Down Passage | X, Z | Follow the east and depth-wall inlays. Turn toward the coffered roof and continue along its underside to the portal. |
| 16 · The Folded Passage | X, Y, Z | Reveal the bridge in View 2 and reach the middle terrace on Ground. Z leads onto the east wall. Y turns that wall into the depth-facing route. X brings the canopy down to meet the avatar. |

The server checks support and a marked course volume on each required face in order. The final portal also requires the authored surface and local-up direction. In Level 16, a turn on the floor around Y changes heading. From the east wall, Y changes down and opens the physical route along the perpendicular wall.

Use [the gravity checklist](GRAVITY_SHIFT.md) when editing gravity routes or drafting new chambers.

## v0.9 navigation

Use the center level button to open the selector. The arrow buttons use the immediately adjacent released registry entries. Earlier solved or skipped levels remain replayable. A locked successor can show the Quick Skip dialog when the current level is eligible. The final released chamber shows a future-level message.

## v0.8 gameplay

Stage models continue to live in Studio. Avatars pass through one another while the existing bridge rules remain player-specific. Monument Plaza permits coils and opted-in social effects after it has been solved. The server requires route evidence to validate clears. See the [operations runbook](LIVE_OPERATIONS.md) for hint tickets, skip credit, and genuine release completion.

## v0.7 illusion chambers

Run `INSTALL_LEVELS_V07.luau` through Studio MCP in Edit mode on a place with Stages 1–8. It adds missing templates and retrofits the Tower linkage when needed. The stone arch, tiered foundation, ornamental inlay, and portal builders in the installer are reusable examples.

| Level | Discovery | Server rule |
| --- | --- | --- |
| 9 · The Broken Staircase | Match two broken stair edges. | Both pairs of 3D feature points must coincide in the authored orbit projection. |
| 10 · Through the Arch | Find both amber inlays through the foreground stonework. | Each sightline must clear the authored queryable occluders. |
| 11 · The Turning Tower | Approach the bronze dial and use G, Button X, or the on-screen prompt to rotate the mechanism. Align the sights as the bronze linkage meets the route. | Check the active avatar's distance to the dial and test the quarter-turned markers from the authorized view after the movement completes. |
| 12 · The Reflection Garden | Complete the symbol with its painted reflection. | Project the standing emblem and pool markings into the same camera profile and compare both pairs of points. |

### Author a new illusion

Use `mechanic = "Puzzle"` and a `puzzle` config in the registry. Name the observation zone, route folder, feature points or occlusion probes, and visual hint targets. An alignment tolerance is measured in fractions of the vertical half-screen at the base FOV. This makes the rule independent of screen shape and of portrait framing. For an occlusion puzzle, keep the foreground parts queryable and include them in the named occluder folder. Keep the optional dial rotor anchored and noncollidable with a stable PrimaryPart.

The server derives the camera endpoint from the accepted view and authored focus. The player first discovers the puzzle from its observation area. Levels 9–12 reevaluate alignment on each accepted view change. A player who has observed the route can realign from anywhere in the chamber. Clearing these levels requires both active alignment and server-observed traversal. Level 11 also checks the dial setting and revokes the route if either condition changes. The physics system reuses one active-route character group and one route group across these levels. A helper in accepted Control Sync sees the controlled player's route and dial state while the helper's own collision and progression stay independent.

### v0.7 Studio checklist

- Run [the illusion template checks](tests/Illusions.studio.luau) through MCP in Edit mode. They check all orbit endpoints, the tower's untouched state, and pad framing at landscape and narrow portrait aspect ratios.
- Check Levels 9, 10 and 12 from a DataStore-free fixture. Confirm the correct sightline reveals each route, turning away immediately removes visibility and support, and rotating back restores the route. Repeat while standing on the route and when replaying a cleared level.
- In the tower, try the right viewpoint before turning the dial and try interacting away from the plinth. Approach the dial with a keyboard and a touch device. Use G or tap the prompt, then rotate out of alignment and back. Verify that changing the dial, respawning, and replaying reset the route where appropriate.
- Check all three hint tiers and the visual clue in Low effects and Reduce Motion. Check cleanup after discovery and switching levels. Use device emulation and a touch device to inspect portrait and landscape framing and input clearance.
- In a multi-client session, solve with one avatar while another stays unsolved. Check collision, dial appearance, and saved completion independently. Test both sides stopping accepted Control Sync and verify Watch and Pings.
- In a separate published test experience, rejoin with a completed v0.6 profile, complete new chambers, replay an older chamber, and rejoin. The existing DataStore identity is unchanged.

## v0.6 update

Studio owns the stage models. Run `INSTALL_LEVELS_V06.luau` through Studio MCP in Edit mode on a place that already has Stages 1–6. It adds missing Stages 7–8, portal trim on Stages 1–6, and a subtle Lighting color grade. Rojo syncs five scripts/modules, including `ReplicatedStorage/ParallaxPresentation`.

- v0.6 introduced Levels 7 and 8. Phase 2B replaces those templates with Layered Silhouettes and The Folded Frieze.
- First clears unlock the next available level. The completion panel lets the player continue or replay. Continue in the selector remains available after the panel closes.
- The presentation module ships with empty SFX slots. Populate `soundIds` in `src/Presentation.luau` with approved audio that the experience has permission to play. There is no music system.

### v0.6 Studio checklist

- Check Levels, Settings, the completion panel, and rotation controls in desktop, narrow portrait, and landscape layouts. Verify that the touch controls clear Roblox's movement and jump controls.
- Clear Stage 4 with its original seam camera, then choose Next level. On Levels 5–8, compare bridge reveal and collision after each rotation. Check fall recovery, Replay, Continue, and the all-available-levels message.
- Check Low, Medium, and High effects. In Low, the route still changes instantly and remains readable. In High, clear a level and check that the gold burst and outlines expire. Enable Reduce Motion and verify that camera rotations and panels snap to their destination.
- Test migration, saves, and rejoin in a separate published test experience. Use a three-client Studio session for independent view, collision, and progress, then test Control Sync, Watch, and pings.

## Install the historical v0.5 Levels 5 and 6

1. Open the saved v0.4.1 place in Studio, stop Play mode, and make a local backup. Work in a copy for testing.
2. Open the Command Bar in Edit mode. Paste and run the entire [v0.5 level installer](INSTALL_LEVELS_V05.luau). Use this installer for the v0.5 update. The historical prototype installers replace authored content.
3. Check Output and confirm that `ServerStorage > ParallaxStages` contains `Stage1` through `Stage6`. If either new model already exists, the installer preserves it. Compare customized models against the template requirements before replacing anything manually, and back up the model first.
4. Verify that `Stage3` has the authored `GoalPad` leading to Level 4, and that `Stage4` has its seam parts and goal. Resolve any reported missing dependencies in your copy of the verified place.
5. Run `rojo serve` from this repository and connect using the Studio Rojo plugin. The sync preview should show the two gameplay scripts and the two modules. Save the place and follow the [v0.5 test plan](TEST_PLAN_V05.md) before publishing.

## Registry and room lifecycle

[LevelRegistry.luau](src/LevelRegistry.luau) defines the level ID, name, description, chapter, difficulty, puzzle mechanic, template, availability, hint, and camera settings. Rojo maps it into `ReplicatedStorage/ParallaxLevelRegistry`. The server validates enabled entries against Studio templates and sends clients the IDs available for that session. The selector shows 20 rows per page and uses the shared metadata for their labels.

The server clones a shared room when its first player enters, releases it after its last player leaves, and reuses world slots for rooms above Level 4. All rooms share the same four character and four bridge collision groups. The server applies the player's current group and clients render bridges and seam colors locally.

## Add a future level

1. Author a solo-playable model in `ServerStorage/ParallaxStages` near the template origin. Add direct child BaseParts named `StartPad`, `GoalPad`, `CameraFocus`, and `FallZone`. Set `CanTouch` on the goal and fall zone. For a seam puzzle add `SeamStart`, `SeamEnd`, and a touch-enabled `SeamTrigger`.
2. For a view-dependent architectural path, use `opticalBridges` with actual projected feature pairs or occlusion probes. Add a folder containing the anchored deck and trim. The server derives the view and assigns collision to the deck. Give players safe ground to rotate between connections.
3. Append a unique, increasing ID and template name in the registry. IDs can have gaps. Keep published IDs and their order stable. Specify the `Bridge`, `Walk`, `Seam`, `Puzzle`, or `Gravity` mechanic, camera settings, and hint. Use `optionalHint = true` if the hint should start hidden.
4. Ship the model and its enabled registry entry together. Entries with `available = false` are skipped. An enabled entry with missing or invalid geometry blocks subsequent enabled releases and generates a warning. Keep unreleased entries after the playable sequence so enabling them does not insert a puzzle into players' existing progression.
5. Test fresh unlocks and a returning save with the previously last level completed. The latter should gain access to the new successor. Check a second player in a different view in the same room.

## Save compatibility

The store remains `ParallaxPaths_Progress_v1` with keys `user_<UserId>`. Version 2 retains the compatibility field `stage`, adds `highestUnlocked`, and stores completions by stringified level ID in `completed`. The active level is session-only. A legacy stage N infers completion of the preceding legacy stages through Level 3. A legacy Stage 4 record still requires a validated Level 4 clear.

`UpdateAsync` takes the greater unlock and unions completion flags, preserving unrelated saved fields. A failed load disables writes for that session. An unavailable later level leaves its saved unlock and completion intact. A returning player who cleared the previously last available level can continue to its newly released successor.

When publishing v0.5, retire remaining v0.4.1 servers before players begin writing v0.5 saves. The legacy writer replaces the record with its original fields, so an old server can discard the completion map if it saves after a v0.5 server.
