# Parallax Paths levels

## v0.6 update

Studio owns the stage models. Run `INSTALL_LEVELS_V06.luau` through Studio MCP in Edit mode on a place that already has Stages 1–6. It adds missing Stages 7–8, portal trim on Stages 1–6, and a subtle Lighting color grade. Rojo syncs five scripts/modules, including `ReplicatedStorage/ParallaxPresentation`.

- Level 7, Hidden Arches, crosses two straight courtyard gaps in Views 2 then 4.
- Level 8, The Mirrored Path, turns the route ninety degrees at its center platform. Use Views 3 then 1.
- First clears unlock the next available level. The completion panel lets the player continue or replay. Continue in the selector remains available after the panel closes.
- The presentation module ships with empty SFX slots. Populate `soundIds` in `src/Presentation.luau` with approved audio that the experience has permission to play. There is no music system.

### v0.6 Studio checklist

- Check Levels, Settings, the completion panel, and rotation controls in desktop, narrow portrait, and landscape layouts. Verify that the touch controls clear Roblox's movement and jump controls.
- Clear Stage 4 with its original seam camera, then choose Next level. On Levels 5–8, compare bridge reveal and collision after each rotation. Check fall recovery, Replay, Continue, and the all-available-levels message.
- Check Low, Medium, and High effects. In Low, the route still changes instantly and remains readable. In High, clear a level and check that the gold burst and outlines expire. Enable Reduce Motion and verify that camera rotations and panels snap to their destination.
- Test migration, saves, and rejoin in a separate published test experience. Use a three-client Studio session for independent view, collision, and progress, then test Control Sync, Watch, and pings.

## Install Levels 5 and 6 in Roblox Studio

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
2. For a view-dependent path, set the numeric `RequiredView` attribute to an integer from 0 through 3 on each bridge BasePart. These correspond to HUD views 1 through 4. Test the next view from safe ground and leave generous landing areas.
3. Append a unique, increasing ID and template name in the registry. IDs can have gaps. Keep published IDs and their order stable. Specify the existing `Bridge`, `Walk`, or `Seam` mechanic, camera settings, and hint. Use `optionalHint = true` if the hint should start hidden.
4. Ship the model and its enabled registry entry together. Entries with `available = false` are skipped. An enabled entry with missing or invalid geometry blocks subsequent enabled releases and generates a warning. Keep unreleased entries after the playable sequence so enabling them does not insert a puzzle into players' existing progression.
5. Test fresh unlocks and a returning save with the previously last level completed. The latter should gain access to the new successor. Check a second player in a different view in the same room.

Level 5 practices three bridge views from broad terraces. Level 6 uses a static tower and a ledge available in View 3. The camera circles the tower, and each player's bridge visibility and collision follow their own view.

## Save compatibility

The store remains `ParallaxPaths_Progress_v1` with keys `user_<UserId>`. Version 2 retains the compatibility field `stage`, adds `highestUnlocked`, and stores completions by stringified level ID in `completed`. The active level is session-only. A legacy stage N infers completion of the preceding legacy stages through Level 3. A legacy Stage 4 record still requires a validated Level 4 clear.

`UpdateAsync` takes the greater unlock and unions completion flags, preserving unrelated saved fields. A failed load disables writes for that session. An unavailable later level leaves its saved unlock and completion intact. A returning player who cleared the previously last available level can continue to its newly released successor.

When publishing v0.5, retire remaining v0.4.1 servers before players begin writing v0.5 saves. The legacy writer replaces the record with its original fields, so an old server can discard the completion map if it saves after a v0.5 server.
