# PP-LV01-VISUAL-002 — Celestial Pop refinement

Completed in development place **127176765363804**, universe **10772215833**.
Saved to Roblox as **development version 509**, Team Create, unpublished.

## Visual changes

Level 1 uses the requested exact finish tokens: warm ivory `#FFF1DC`, sky blue
`#48B7F4`, royal blue `#345DC4` and warm gold `#FFC34D`. Small pink banners remain.
Smooth surfaces retain a toy-like finish; gold uses Metal with restrained 0.025
reflectance. Existing columns now cast directional shadows. Warm ambient fill,
reduced environment reflections and restrained bloom give the architecture depth.

Twelve reusable hanging sprays replace the stick vines, with curved segmented
stems, plump ellipsoid leaves, raised veins and four small pink blossoms. They
remain static under Reduced Motion and low effects. The new client-local backdrop
uses Roblox's built-in cloud sky, soft ellipsoid cloud banks and four distant
garden islets. Clouds surround the level at several elevations for rolled and
pitched views. No third-party model was imported: automatic review rejected the
candidate sky model, and the final result uses built-in assets and authored parts.

The broader background is client-local and exists only in Level 1. Entering another
level restores the original Sky instance, all changed Lighting/effect properties
and horizon visibility, and destroys the local scenery. Delayed camera-marker
replication is handled without blocking the production state handler; context
exit cancels pending work. No other level opts into the new components.

## Matched visual evidence

The final pairs use the same Studio viewport, FOV and Level21 edit quality.
The overview camera is `(-55,38,70)` looking at `(0,0,0)`; the detail camera is
`(-40,9,35)` looking at `(-13,-1,3)`. Lighting changes are part of the comparison.
Edit-time pictures show the authored bridge deck; runtime still owns its private
visibility and collision. Minor editor overlays may appear in the detail views.

| View | Before | After |
| --- | --- | --- |
| Overview | [Before](evidence/PP-LV01-VISUAL-002/before-overview.jpg) | [After](evidence/PP-LV01-VISUAL-002/after-overview.jpg) |
| Material and foliage detail | [Before](evidence/PP-LV01-VISUAL-002/before-detail.jpg) | [After](evidence/PP-LV01-VISUAL-002/after-detail.jpg) |

![Refined Level 1](evidence/PP-LV01-VISUAL-002/after-overview.jpg)

Actual Studio inspections also covered a 90-degree rolled view, an inverted view
from below, runtime alignment and completion, and Level01 graphics. Those
additional captures were displayed in the task conversation; the four matched
images above are the persisted screenshot artifacts.

## Modified files

| File | Purpose |
| --- | --- |
| `src/CelestialPopPalette.luau` | Reusable world palette with the supplied exact colors; lobby/UI palette unchanged. |
| `src/CelestialPopStyle.luau` | Revised finishes and column shadows; Gateway exclusion and physical-property preservation retained. |
| `src/CelestialPopFoliage.luau` | Reusable static hanging foliage and Level 1 placement. |
| `src/CelestialPopScenery.luau` | Reusable cloud clusters/islets, local backdrop composition and retirement of old passive background decoration. |
| `src/CelestialPopEnvironment.luau` | Client-local lighting, sky, scenery lifecycle and delayed replication handling. |
| `src/levels/FirstAlignment.luau` | Opts into foliage and retires old background decoration after existing geometry construction. |
| `src/LevelRegistry.luau` | Adds only Level 1's `environment.celestialPop` presentation flag. |
| `src/Presentation.luau` | Applies/clears the opt-in environment through the existing environment owner. |
| `default.project.json` | Maps the four new reusable modules. |
| `tests/FirstAlignmentRefinement.studio.luau` | Protected-geometry, collision, Gateway, finish and passive-decoration checks. |
| `tests/CelestialPopEnvironment.studio.luau` | Entry/exit restoration and delayed-marker/cancellation checks. |
| `AGENTS.md`, this report and evidence directory | Preservation guidance and task evidence. |

Sources were synchronized with targeted Studio MCP writes following the Rojo
mapping. The installed Stage1 template was styled in place; the live Rojo plugin
was not exercised. The build artifact is `artifacts/level1-celestial-polish.rbxlx`;
it contains mapped code, not the Studio-only installed templates.

## Preservation and gameplay results

- [Ten preservation checks](evidence/PP-LV01-VISUAL-002/preservation.json) passed.
  All **388 retained parts**, their exact transforms/dimensions/shapes, markers,
  collision flags and hierarchy remain. Only **104 explicitly retired passive
  vegetation/cloud/distant-scenery parts** were replaced.
- All **five collision surfaces** retain density, friction, elasticity, both
  weights and acoustic absorption. No movement or physics implementation changed.
- The entire canonical Gateway, its foundation/plinths, activation platform,
  materials, geometry and light remain unchanged. The original cyan Neon
  alignment rails and three-child private AlignmentRoute remain unchanged.
- The template now has **784 parts, 312 meshes, 1,114 descendants, one light,
  zero particle emitters and 119 Neon parts**. The client backdrop is additional
  passive geometry. Across new foliage and backdrop there are 582 decorative
  parts, all anchored, noncolliding, nontouching, nonqueryable and shadowless.
  No decorative scripts, lights, particles or Neon were added. All background
  part bounds are at least **192.14 studs** from the focus, beyond the original
  155-stud movement envelope. Decoration never enters optical evaluation.
- [The existing optical/guard suite](evidence/PP-LV01-VISUAL-002/optics.json) passed:
  the same **24-degree** horizontal solution window and **0.78135597** best score,
  unaligned spawn, stable walking solution and unsupported crossing rejection.
- The existing production-client acceptance suite passed all six result groups:
  yaw-only alignment; supported traversal without jumps/teleports and confirmed
  completion; tutorial dismissal; replay; arbitrary gravity/cancellation;
  misalignment, fall/respawn and private collision masks. It drives production
  input packets rather than physical mouse gestures.
- An additional released -27-degree yaw followed by **native W for 3.4 seconds**
  reached a server-confirmed clear, health 100, at approximately
  `(26.29,3.29,-12.36)`. Tests used Ephemeral memory profiles only.
- [Ten environment entry/exit cycles](evidence/PP-LV01-VISUAL-002/environment.json)
  matched the original Level 2 environment and restored sky, lighting, effects and
  horizon exactly. Subsequent delayed-marker and stale-entry cancellation checks
  passed, followed by **three real Nexus/Level 1 round trips** after the replication
  fix. The server and template contain no large local background.
- Levels 2–9 were compared against pre-change clones and retain geometry,
  materials, collision and hierarchy. Registry comparison found only the Level 1
  presentation opt-in flag; all puzzle, tutorial, camera and gameplay values match.
- **All 132 mapped runtime sources match Studio**, including the final replication
  fix. Rojo build and `git diff --check` passed.

Low/high graphics inspections retained the static visual identity. Short frame
samples varied substantially with Studio activity (including roughly 66 ms runs);
a later sequential geometry-only sample measured 30.91/67.26 ms mean/p95 for the
baseline and 18.94/21.55 ms for the refinement under the same refined lighting.
These noisy samples do not establish a performance improvement. Physical phones,
tablets, gamepads, production performance and multiplayer were not revalidated.

## Saved state

Manual profile, automatic edit/play graphics and original edit camera/FOV restored.
Test-stage attribute removed; no comparison clone or temporary sky remains.
Playtests stopped; memory rewards were discarded. No production data was changed.
The initial save failed because automatic approval review hit a usage limit;
after the user's continuation, `save_place` returned **Saved, version 509**.
**Nothing was published.**
