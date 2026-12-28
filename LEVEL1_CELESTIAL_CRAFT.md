# PP-LV01-VISUAL-003 — Level 1 craftsmanship

Continues from development version 509. Saved to Roblox as **development version
516**, Team Create, unpublished, in place **127176765363804**, universe **10772215833**.

## Findings and final treatment

Actual gameplay comparisons at forced Level01 and Level21 rendering quality showed
that low quality removes most directional shadows. Even at high quality, the old
flat cuboid faces and narrow painted-looking gold strips offered few changes of
surface normal to catch light. The existing Soft lighting style and prioritized
lighting quality were already enabled. The prior environment used diffuse scale
0.25, specular scale 0.35 and strong outdoor ambient fill; increasing bloom would
not solve the missing geometric edge definition.

CelestialPopStyle now mounts closed, bevelled cosmetic shells on existing pillar
segments, caps, feet, terrace tile faces and island strata. Small side-only fascia
bevels sit below the walking plane. Tile tops retain the authored elevation; the
bridge fragments, optical route and landmarks are not covered or changed. Warm
edge tones and softer lower faces give the bevels definition even without shadows.
Gold uses restrained Metal with 0.015 reflectance, a warm shaded bevel and a broad
satin crest. The approved palette remains unchanged.

The shells are **ten separately bounded MeshParts**, grouped by pillar and island
to retain the existing camera obstruction behavior. Matching tall/short pillars
and the two island shells share cached mesh content. An initial whole-room merge
was rejected after a native clear showed the existing visibility owner fading its
large bounds. The final native-clear observation retained all ten shells at
LocalTransparencyModifier zero. No camera or input code was changed.

Clouds are now single continuous closed meshes, with flowing upper pillows, a
shared soft belly, smooth normals and restrained cool underside shading. This
removes intersecting white ellipsoid seams. Four distant garden islets now have
tapered roots, shaped rims, garden mounds, miniature blue/pink pavilions and low
shrubs instead of cylindrical plates with tall trees. They remain remote,
noninteractive scenery, distinct from the playable blue paths.

The existing hanging foliage remains. Leaf, stem and blossom transforms, shapes
and finishes are retained. Only the **144 tiny vein ellipsoid SpecialMeshes** are
replaced with simple narrow ridges using the same part bounds and finishes.

Ambient fill is modestly cooler/darker, shadow softness increases from 0.32 to
0.55, diffuse scale becomes 0.35 and specular scale 0.42. Existing restrained bloom
and sun-ray settings remain; no realistic textures, new lights or particles were
added. All environment changes remain local to Level 1 and restore on exit.

## Matched gameplay evidence

Same gameplay camera matrix, 30.32943-degree FOV, 1110 × 734 capture viewport,
spawn position and avatar. The QA fixture reapplied the camera matrix after the
production camera update; it was removed after inspection. Sideways/inverted
comparisons are **90/180-degree camera rolls**, not claims of supported sideways
or ceiling traversal. Separate production-client tests verify arbitrary gravity
release and cancellation. Timers and transient VIP particles vary between frames.
No UI was modified.

| Quality / view | Version 509 | Final refinement |
| --- | --- | --- |
| Low / normal | [Before](evidence/PP-LV01-VISUAL-003/before-Low-normal.jpg) | [After](evidence/PP-LV01-VISUAL-003/after-Low-normal.jpg) |
| Low / sideways | [Before](evidence/PP-LV01-VISUAL-003/before-Low-sideways.jpg) | [After](evidence/PP-LV01-VISUAL-003/after-Low-sideways.jpg) |
| Low / inverted | [Before](evidence/PP-LV01-VISUAL-003/before-Low-inverted.jpg) | [After](evidence/PP-LV01-VISUAL-003/after-Low-inverted.jpg) |
| High / normal | [Before](evidence/PP-LV01-VISUAL-003/before-High-normal.jpg) | [After](evidence/PP-LV01-VISUAL-003/after-High-normal.jpg) |
| High / sideways | [Before](evidence/PP-LV01-VISUAL-003/before-High-sideways.jpg) | [After](evidence/PP-LV01-VISUAL-003/after-High-sideways.jpg) |
| High / inverted | [Before](evidence/PP-LV01-VISUAL-003/before-High-inverted.jpg) | [After](evidence/PP-LV01-VISUAL-003/after-High-inverted.jpg) |

![High-quality final gameplay](evidence/PP-LV01-VISUAL-003/after-High-normal.jpg)

[Native W completion](evidence/PP-LV01-VISUAL-003/native-clear.jpg) also inspects the
close follow-camera view at the unchanged Gateway.

## Rendering costs

SceneAnalysisService runtime queries, matched views. Totals below exclude the
engine shadow pass and include avatar, HUD and transient effects. These are
rendering counts, not physical-device frame-rate or GPU-memory certification.
Raw results and the derived table are in
[render-summary.json](evidence/PP-LV01-VISUAL-003/render-summary.json).

| Quality / view | Triangles before → after | Draws before → after |
| --- | ---: | ---: |
| Low / normal | 115,094 → 83,082 | 129 → 136 |
| Low / sideways | 76,290 → 62,370 | 134 → 135 |
| Low / inverted | 115,102 → 83,126 | 130 → 139 |
| High / normal | 115,340 → 83,358 | 133 → 140 |
| High / sideways | 76,438 → 62,598 | 134 → 141 |
| High / inverted | 115,418 → 83,364 | 135 → 142 |

Normal high-quality opaque geometry drops **112,746 → 80,730 triangles** (about
28%), while opaque draws rise **21 → 28**. Separate shell bounds preserve camera
behavior at a modest batching cost; this is not a claim that every rendering
metric improves. The final world has **828 parts versus 970**, including original
hidden cosmetic sources; background parts drop **186 → 34** and SpecialMeshes
**478 → 168**. There are 44 live cosmetic MeshParts: 34 background parts and ten
architectural shells. Their authored triangle count totals 29,856. Eight cached
content templates supply matching clouds, garden variants and architecture.

Mesh construction attempts compact DataModel-scoped content and retains a live
EditableMesh fallback if compact conversion is unavailable. Creation is deferred
from the production state handler. Incomplete replicated architecture is never
cached: construction waits for the known complete Level 1 decoration set, while
original geometry remains visible. Context changes cancel stale work. Simulated
mesh unavailability keeps the original architecture and a passive simple backdrop.

## Preservation and verification

- [Installed-template comparison](evidence/PP-LV01-VISUAL-003/preservation.json)
  passed for **all 784 original parts**, exact transforms/dimensions/shapes,
  collision/query/touch flags, palette, finishes and shadows. Only the 144 vein
  SpecialMeshes and root visual revision differ. All five collision surfaces
  retain density, friction, elasticity, both weights and acoustic absorption.
- Entire canonical Gateway geometry, plinths/platform, materials, lights and
  effect sources are unchanged. Optical landmarks, the three-child private route,
  tutorial, camera settings and all gameplay/controller sources remain unchanged.
- [Existing optical/guard suite](evidence/PP-LV01-VISUAL-003/optics.json) passed:
  the same **24-degree** horizontal window and **0.78135597** best score, unaligned
  spawn, walking-stable alignment and unsupported/inverted/hold/inactive rejection.
- [Production-client acceptance](evidence/PP-LV01-VISUAL-003/client.json) passed
  all six result groups: yaw-only alignment, supported no-jump/no-teleport clear,
  tutorial dismissal, replay, arbitrary gravity/cancellation, misalignment,
  fall/respawn and private collision masks. A screenshot-session attempt first
  failed because the tutorial had been skipped; the fresh tutorial-enabled run
  passed without weakening the suite.
- [Native traversal](evidence/PP-LV01-VISUAL-003/native.json): released original
  -27-degree yaw, native W for 3.4 seconds, server `completed=true`, health 100.
  The final split-shell close-camera check retained all ten shell fade values at
  zero. Any displayed IQ/rewards were Ephemeral memory only and discarded on Stop.
- [Three actual Nexus/Level 1 round trips](evidence/PP-LV01-VISUAL-003/lifecycle.json)
  restored sky and removed the old room, then recreated exactly ten shells and
  34 background models without duplication or mesh fallback.
- [Ten isolated environment cycles](evidence/PP-LV01-VISUAL-003/environment.json)
  restored the original sky, lighting, effects and horizon, retained the original
  Level 2 environment and passed delayed-marker/stale-entry cancellation checks.
  The regression runner now waits for asynchronous craft/scenery construction.
- [Simulated missing-mesh checks](evidence/PP-LV01-VISUAL-003/fallback.json)
  retained original architecture visibility and passive background collision policy.
- Levels 2–9 templates match pre-task clones. All **133 mapped runtime sources**
  match Studio. Rojo build and `git diff --check` pass.

## Modified files and saved state

| File | Change in this task |
| --- | --- |
| `src/CelestialPopMesh.luau` | New closed mesh authoring, smooth normals, bevels, vertex tones, content cache and passive placement helper. |
| `src/CelestialPopStyle.luau` | Cached, separately bounded architectural shells; original-visibility restoration and replication readiness. |
| `src/CelestialPopScenery.luau` | Continuous cloud meshes and sculpted garden islets; shared content and functional fallback. |
| `src/CelestialPopFoliage.luau` | Simplifies tiny vein geometry; other foliage unchanged. |
| `src/CelestialPopEnvironment.luau` | Softer lighting balance; deferred, cancellable craft/scenery lifecycle and restoration. |
| `default.project.json` | Maps the mesh helper. |
| `tests/FirstAlignmentCraft.studio.luau` | Exact version-509 template/foliage preservation audit. |
| `tests/CelestialPopEnvironment.studio.luau` | Waits for asynchronous craft/scenery in existing lifecycle regression. |
| `AGENTS.md`, this report and evidence | Updated preservation rules, matched captures and audit results. |

Sources were synchronized by targeted Studio MCP writes following the Rojo map.
The live Rojo plugin was not exercised. `artifacts/level1-celestial-craft.rbxlx`
is the successful mapped-code build, not an export of Studio-only installed templates.

Manual profile, automatic edit/play rendering quality and original edit camera/FOV
are restored. The test-stage attribute, camera override, visible QA fixtures and
temporary sky are removed. Test players were not changed. No production records,
UI, other levels, controls, physics or commerce settings were modified. Physical
devices, multiplayer, production performance and supported sideways/ceiling
locomotion were not newly certified by this visual pass.

**Saved development version 516. Nothing was published.**
