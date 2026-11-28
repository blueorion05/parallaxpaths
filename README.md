# PARALLAX PATHS — The Impossible Obby

Current development presentation: **Puzzle IQ**, the permanent performance score
formerly called Gleams. The active destination is main place 127176765363804.
See [IQ and timed HUD](IQ_HUD.md) and the latest AGENTS.md direction. Earlier
mechanics, currency and rollout notes below are historical.

## Active development direction — 26 November 2026

Level work and catalogue migration are frozen. Preserve all 16 levels and the
Levels 1–12 continuous integration at `3d3961d`. Develop the core engine in the
local `ParallaxContinuousRuntime.rbxl` using the reusable
[Mechanics Playground](MECHANICS_PLAYGROUND.md). Do not modify or publish the
cloud-backed experience. This direction supersedes historical rollout and
new-place instructions below. Next priority: arbitrary-angle suspension and recovery.


**Working on v1.1 Phase 1?** See [Gravity Shift](GRAVITY_SHIFT.md) for input changes, local timing and verification, the [level guide](LEVELS.md) for the 16-level catalogue, and the [operations runbook](LIVE_OPERATIONS.md) for playtest fixtures and rewards. The prototype instructions below describe the historical v0.1 starter.

A **Roblox Studio vertical-slice prototype** for a perspective-based puzzle obby. This starter includes working gameplay, not a finished commercial experience.

## Fast setup (no API token needed)

1. Open **Roblox Studio** → create a new **Baseplate** place.
2. Save a copy of your place first. The installer removes the *default Baseplate and SpawnLocation* and replaces instances named `ParallaxStages`, `ParallaxRooms`, and `ParallaxRemotes` if you run it again.
3. Open the **Command Bar** (search for “Command Bar” if you don't see it in Studio's toolbars).
4. Open `INSTALL_IN_STUDIO.luau` in a text editor, **copy its entire contents**, paste into the Command Bar, and execute while **NOT** in Play mode.
5. Check **Explorer** for `ServerScriptService/ParallaxServer`, `StarterPlayer/StarterPlayerScripts/ParallaxClient`, `ServerStorage/ParallaxStages`, `ReplicatedStorage/ParallaxRemotes`.
6. Click **Play**. Use **WASD + Space** to move and jump, and **Q / E** or the on-screen buttons to rotate your view.
7. Look for the cyan bridge appearing in **view 2/4**. Cross it and touch the gold tile. In Chamber 2, cross bridge one at view 2/4, move to the middle island, and switch to **view 3/4** for bridge two.
8. Touch the final gold tile to reach the completion area.

## Included

- `INSTALL_IN_STUDIO.luau`: one-time Studio Command Bar script; creates the entire prototype.
- `src/ServerMain.server.luau`: authoritative server-side bridge collision, per-player puzzle rooms, stage progression, DataStore persistence, fall/reset behavior, remote validation.
- `src/ClientMain.client.luau`: fixed isometric camera, keyboard/mobile rotate inputs, HUD, chamber hints.
- `assets/experience_icon.png`: original concept game icon art (upload through Creator Dashboard).
- `GAME_DESIGN.md`: concept, production plan, potential content, systems.
- `STORE_LISTING.md`: draft title, description, promotion assets, and tags.
- `TEST_PLAN.md`: verification checklist before publishing.

## Data saving

Game progress is stored using `DataStoreService` in `ParallaxPaths_Progress_v1`. To test saving **in Studio**:

- Publish the experience under your Roblox account.
- In Studio Game Settings → Security, turn on **Enable Studio Access to API Services** for the test experience (the exact menu wording may vary).
- Test with your own non-production experience first. Studio data-store access can affect actual data.

If loading fails, the prototype intentionally starts at stage 1 and disables saving for that session to avoid overwriting existing player progress. Check Studio **Output** for warnings.

## What this prototype does and does NOT do

**Works now:** Two progressively harder perspective-gated paths, fourth-view camera options, movement/jumping, per-player separate rooms for collision consistency, a completion area, basic persistent stage unlocks, UI for mobile and PC.

**Not yet implemented:** Actual perspective-based *screen-space geometry alignment*, polished impossible staircases, checkpoints within levels, audio, cosmetics, monetization, badges, daily challenges, player analytics, advanced mobile screen-size polish, anti-teleport validations, and multi-server release QA. The initial bridges are controlled by server-authorized view states. Later we can make them physically misaligned in 3D but visually connected from the correct camera angle.

## Working with ChatGPT

Send screenshots of your Studio Explorer, the in-game view, and error logs from Output; I can diagnose issues and generate edited files. Roblox Studio's MCP server can also be connected to a supported coding client (e.g. VS Code or Codex CLI), but this ChatGPT conversation is not automatically connected to the open Studio application.

## Engineering design

- **Client:** Camera/HUD/input only. It cannot directly set the bridge collisions or stage.
- **Server:** Owns puzzle view states and collision, completion triggers, and saved progression.
- **Networking:** `Action` and `State` RemoteEvents. The server validates direction and throttles rotations.
- **Data:** `DataStoreService` persists the highest unlocked chamber.
- **Isolation:** Each joined player gets a chamber copy separated spatially from other players to avoid per-player collision desync.

### Extend this starter safely

Add a template `Stage4` to `ServerStorage/ParallaxStages`, increase `MAX_STAGE` from 3, and change the client's stage display and hints. Production builds should split the large server script into `DataService`, `StageService`, `PuzzleService`, and `CommerceService` ModuleScripts and introduce a test harness.

## Rights and branding

The artwork and branding here are intended as an **original concept**, inspired by the *category* of impossible-architecture puzzles. Avoid duplicating Monument Valley's characters, levels, music, marketing, or trademarked name. Name availability or trademark clearance has **not** been verified.
