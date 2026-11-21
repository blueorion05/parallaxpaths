
# Parallax Paths — Development Instructions

## Project

Parallax Paths is a Roblox perspective-puzzle obby inspired by impossible geometry and optical illusions.

Last fully Studio-verified version: v0.4.1.

v0.7 expands the catalogue through Level 12. See [the level guide and Studio checklist](LEVELS.md) and [the v0.5 regression plan](TEST_PLAN_V05.md).

## Technology

- Roblox Studio
- Luau
- VS Code
- Rojo for script synchronization
- Git for version control
- Roblox DataStoreService for progress

## Game Direction

This is fundamentally a SINGLE-PLAYER puzzle obby.

Players must solve perspective puzzles by changing their
camera angle, revealing bridges, aligning paths, and
manipulating impossible geometry.

All levels must be independently completable.

Multiplayer is an OPTIONAL friend-help feature, NOT
mandatory cooperative gameplay.

## Multiplayer Rules

- Friends may see each other in the same chamber.
- Every player has an independent POV and puzzle state.
- Rotating one player's camera must NEVER rotate another
  player's camera under normal gameplay.
- Bridge visibility and collision must be player-specific.
- Control Sync requires explicit acceptance.
- During accepted Control Sync, the helper temporarily
  controls the requesting player's character.
- Only the two Sync participants share POV.
- Either participant can stop Sync.
- Stopping Sync restores independent control and POV.
- Progression must remain player-specific.

## Current Features

- Levels 1 through 12, with shape alignment, occlusion, a private tower dial, and a painted reflection clue in Levels 9–12
- Level Selector with Continue and completed-level replay
- Perspective camera switching using Q/E
- Perspective-dependent bridges
- Stage 4 optical alignment puzzle
- Saved highest unlock and per-level completion, compatible with v0.4.1 saves
- Multiplayer avatar visibility
- Consent-based Control Sync
- Watch/spectate mode
- Player pings
- Independent POV and collision groups
- Compact gameplay HUD
- Optional three-tier environmental hints in illusion chambers
- Local effects, motion, audio, camera speed and hint settings
- Server-confirmed completion panel with Replay and Next level

## Project Architecture

Main source files:

- src/ServerMain.server.luau
- src/ClientMain.client.luau
- src/LevelRegistry.luau
- src/Progression.luau
- src/Presentation.luau manages local effects, tweens, audio cues and presentation preferences
- src/CameraProfile.luau shares authored orbit endpoints and projection math between client and server
- src/PuzzleRules.luau compiles and validates illusion chamber geometry on the server

Rojo configuration:

- default.project.json

Other level geometry is stored inside Roblox Studio.

Do not overwrite Studio-only level geometry. Use `INSTALL_LEVELS_V05.luau` in Edit mode to install missing Levels 5 and 6 in a copy of the existing place.
Use `INSTALL_LEVELS_V06.luau` through Studio MCP in Edit mode for missing Levels 7–8 and the additive portal trim and color grade. Existing stage models are preserved.
Use `INSTALL_LEVELS_V07.luau` through Studio MCP in Edit mode for missing Levels 9–12. Its architectural kit keeps decorative parts separate from traversable geometry. Keep observation zones on safe ground and avoid signs that name the solution view.
For a DataStore-free Studio session, set the numeric `ServerStorage.ParallaxTestStage` attribute before Play and remove it afterward. Published servers ignore it.

Register future levels in ascending ID order and keep published IDs stable. The server validates templates and owns access decisions. Level selection is session-only.
Illusion solutions and dial state are per attempt and per player. Only a successful server check enables the private route. Control Sync may show the controlled player's puzzle to the helper without granting the helper a solve.

## Development Rules

1. Read and understand existing code before editing.
2. Preserve all working v0.4.1 features.
3. Prefer small, focused changes over complete rewrites.
4. Never introduce shared POV outside Control Sync.
5. Validate movement, progress and remote requests
   on the server.
6. Keep UI responsive and unobtrusive.
7. Support desktop and mobile input.
8. Do not require another player to complete puzzles.
9. Do not change DataStore keys without migration.
10. Explain modified files and provide a test checklist.
11. Never claim Roblox Studio tests passed unless tested.
12. Request approval before destructive changes.

## Workflow

- Inspect existing scripts.
- Explain the proposed change.
- Implement directly in the workspace.
- Review changes using Git diff.
- Synchronize using Rojo.
- Verify behavior in Roblox Studio.
- Commit only after successful testing.

## Current Priority

Improve perspective puzzle mechanics, camera feel,
level design, UI polish and optional friend assistance.

Do not implement mandatory co-op puzzles or party-based
progression.
