# First Alignment — PP-LV01-BUILD-001

Implemented 26 November 2026 in main development place **127176765363804**,
universe **10772215833**. The connected place began at migration version 136.
No publish was performed. Team Create owns cloud autosaving; a new cloud version
was not reopened/verified in this task. The user's prompt and attached artwork
were confirmed as the design reference; no separate PP-DESIGN-001 file was found.
This request supersedes the earlier zero-content restriction for Level 1 only.

## Geometry and optical decisions

- Two anchored islands with 23 × 22 stud terraces at the same Y=0 walking height.
  Centers are about (-23, 0, 9.8) and (23, 0, -9.8): both horizontal axes differ.
- Identical permanent azure fragments: 8 × 2 × 11 studs, top Y=0, matching
  block edges, thin gold edge lines and diamond inlays. All decorative tile,
  banner, vine, portal, cloud and distant-ruin geometry is noncollidable.
- A real, flat 8 × 2 × 12 stud deck fills the gap. Permanent fragments overlap
  the terraces, with no step or jump. Only the gap and its cyan edge lights
  use private optical route visibility. No moving geometry or alignment frame.
- Paired landmarks coincide with the actual end-cap corners. The existing
  `Optics.alignment` projects both pairs, checks depth order, edge direction,
  separation and compatible projected width. No camera angle comparison was added.
  Moving a landmark invalidates the solution in the installed-template test.
- The authored camera orbits a fixed origin, radius 110, height 30, FOV 48°,
  starting azimuth 130°. Pan weight zero keeps the same optical rays while
  walking. A full horizontal sweep finds an entry window about **24° wide**
  (sampled at 0.5°), best score **0.78136** at about -27° yaw relative to spawn.
  Spawn score **1.47071** fails both entry and retain thresholds.
- These are equal-height, equal-width physical edges viewed with perspective:
  their finite-depth separation produces some residual vertical projection error.
  The normalized tolerance 0.085 intentionally accepts a forgiving visual seam;
  it does not claim mathematically exact coincident end caps. Existing 1.35×
  hysteresis reduces flicker. The full physical route remains level.
- Celestial Ruins uses limestone/sandstone blocks, slate azure slabs, golden
  banners and portal trim, diamond insignias, hanging vines, sparse distant ruins
  and twelve mesh cloud lobes. The model has 253 descendants including folders
  and meshes. No downloaded assets, textures, emitters or per-part scripts were added.
  Local daytime/ambient/atmosphere settings restore when leaving this content.

## Integration and modified files

- `src/levels/FirstAlignment.luau`: deterministic edit-time model builder.
- `INSTALL_LEVEL1_FIRST_ALIGNMENT.luau`: validates replacements before installation;
  archives an existing Stage1 in `ServerStorage.ParallaxLevel1Backups`. Fresh module
  clones avoid stale Edit-mode require caches. No historical stages are restored.
- `default.project.json`: maps the builder under `ServerStorage.ParallaxLevelBuilders`.
- `src/LevelRegistry.luau`: registers only redesigned ID 1, optical geometry,
  crossing evidence, tutorial and local environment. No datastore migration.
- `src/ClientMain.client.luau`: progressive guidance, environment application,
  consistent client/server optical camera during suspension. Reuses all sphere
  pointer/touch/gamepad adapters and upright held-avatar presentation.
- `src/MovementGuard.luau`: optional ordered top-of-deck crossing evidence and
  supported goal validation. It accepts valid rounded-edge contacts while rejecting
  underside/inverted, suspended, inactive and unsupported crossings.
- `src/continuous/Runtime.luau`: invalidation clears Level 1 crossing evidence.
- `src/ServerMain.server.luau`: resets evidence per attempt and requires supported
  goal contact. Existing progress, commerce, rewards and consent flows remain.
- `src/Presentation.luau`: applies/restores optional per-player content lighting.
- `tests/FirstAlignment.studio.luau`, `tests/FirstAlignment.client.studio.luau`:
  installed-template/guard regression and real production client acceptance run.
- `AGENTS.md`: records the authorized Level 1 milestone and preserves the mechanics
  migration as historical context. This report records evidence and manual checks.

Build with `rojo build -o build.rbxlx`. The build contains scripts/builder, **not an
automatically installed template**. Sync `default.project.json`, then run the
installer in Edit mode. In this task, sources were synchronized with targeted
Studio MCP Source writes following the Rojo mapping. Rojo plugin synchronization
was not exercised. The main place contains the installed template; rerunning the
installer preserves the previous Stage1 in its archive. Existing recovery `.rbxl`
files were not used as development destinations or overwritten by this task.

## Verified results

All Studio runs used the production `RunService:IsStudio()` memory-profile path,
including the cloud-backed place. No live DataStore/receipt purchases were tested.

- Rojo build and `git diff --check` passed.
- `tests/FirstAlignment.studio.luau` passed against the installed final template:
  horizontal alignment, unaligned spawn, walking-stable evaluation, fixed world
  transforms during SO(3) camera sweeps, landmark perturbation rejection, matching
  width/elevation, level route, ordered support evidence and bypass rejection.
- `tests/continuous/Continuous.studio.luau` passed: SO(3), drift, camera, heading,
  epochs, replay, rate limiting and malformed input.
- `tests/continuous/Optics.studio.luau` passed: paired edges, depth ordering,
  hysteresis, apertures, side/back bypass and solid occlusion.
- `tests/Progression.test.luau` passed in Studio with its filesystem require changed
  only in the executed test text to the installed Progression module.
- The real-client acceptance suite passed: all three tutorial steps; yaw-only
  release; stationary suspension drift about 0.322 studs; full-speed supported
  walking to a **server-confirmed clear without jumps or teleports**; tutorial
  dismissal; replay resetting optics/gravity; arbitrary pitch/yaw/roll gravity
  release and cancellation; misalignment disabling the bridge; unaligned crossing
  falling to death and respawning with gravity/optics/tutorial reset; private mask
  collision and noncolliding avatar-group checks. Rewards showed 15 memory Gleams
  after the first clear in that session.
- Actual mouse sphere input plus W/Space during the hold kept the physical avatar
  upright and stationary (about 0.322 stud drift). The local avatar proxy's up
  vector dotted camera up at 1.00000. On release, physical up matched proposed up
  (0.28875, 0.90697, -0.30666), and the temporary visual proxy disappeared.
- Final visual inspection passed after moving distant ruins beyond the camera
  orbit, correcting diamond shapes, adding portal gold trim and flattening clouds.
  Optional local environment apply/restore was checked in the live client.
- Temporary test probe scripts existed only in Play and were discarded on Stop.
  No trace or fixture attributes are required in the saved edit model.

During testing, a first crossing check was too strict about the spherical collider's
edge normal. The final version uses authored top/bounds and wider sampling zones;
the subsequent full-speed acceptance run passed. Automation that sends sphere
packets directly advances the protocol sequence outside the UI navigator; respawn
after such tests before testing native pointer controls to renew the epoch.

## Remaining manual release checks and risks

- Two real clients: simultaneous independent yaw/gravity; one aligned and one
  unaligned on the shared deck; private visibility/support; avatars passing through;
  Watch; accepted Sync handoff and stop restoring independent POV/control. Collision
  masks were tested, but this task did **not** run a two-client Studio server.
- Physical touch on phone/tablet in both landscape directions and a physical
  gamepad: sphere center/rim, cancel, walking, focus, tutorial and portal.
- HUD resize, chat focus, native Backpack/menu, and gameplay with hints disabled.
  The HUD geometry was reused, not redesigned; the tutorial uses its existing safe area.
- Visual/performance review on a low-end device, plus broader arbitrary-gravity
  exploration around island edges. This is a block-based interpretation of the
  artwork, not a recreation of its cinematic lighting or high-detail foliage.
- Reopen a later Team Create cloud autosave before a release milestone. Do not
  publish until explicitly authorized. Historical Levels 2–16 remain absent and
  unregistered, with their existing save keys/completion maps preserved.
- Studio continued to emit pre-existing plugin-load/Animation Spoofer messages and
  asset-type warning 203785492. No new game-script errors appeared in the final run.
