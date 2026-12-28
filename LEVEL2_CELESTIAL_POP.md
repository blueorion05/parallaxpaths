# PP-LV02-VISUAL-001 — The Rising Path, Celestial Pop

**Correction:** [PP-LV02-VISUAL-FIX-001](LEVEL2_CELESTIAL_LIFECYCLE_FIX.md), development version 523, fixes streaming visibility and cache-coordinate defects missed by this version-519 validation. This document remains the historical initial-pass report.

Saved to Roblox as **development version 519**, Team Create, place **127176765363804**, universe **10772215833**. **Unpublished.**

Level 2 now opts into the shared Celestial Pop appearance approved for Level 1 in version 516. The installed Stage2 template was the authoritative reference; it was styled in place rather than rebuilt.

## Visual treatment

Warm ivory architecture, sky-blue floor/wall paths, royal edge masonry, polished gold caps/inlays and the existing banner in soft pink reuse CelestialPopPalette and Style.finish. Material changes pin each collider's original effective physical properties before changing its finish.

The shared mesh helper supplies **eight separately bounded bevel shells**: two ceramic/gold pillar pairs and four half-face floor/wall groups. Tile bounds and top elevations remain unchanged. Existing camera obstruction handling owns each shell independently; no whole-room visibility box was introduced. All eight shells had LocalTransparencyModifier zero at the matched spawn and at the actual wall landing.

Six static hanging sprays use the approved leaves, curved stems, blossoms and narrow vein ridges. Their roots sit outside the wall edges at three elevations. Sixteen closed cloud meshes and four tapered garden islets use the existing shared cached assets, staggered vertically around the room. These additions are client-local, noncolliding, nontouching, nonqueryable and shadowless. No lights, particles, moving decorations or new mechanics were added.

Every installed original part remains in the template. Superseded distant ruins and stick foliage are hidden locally while the new presentation is active, then restored on clear. Missing architectural meshes leave original surfaces visible; scenery retains the shared primitive fallback. Deferred construction waits for Level 2's complete decoration set, cancels stale entries and guards against a destroyed room during mesh mounting.

## Equivalent gameplay views

Fixed identical camera matrix, **75-degree FOV**, **1110 × 734** viewport, original spawn and avatar. Captured at forced **Level21** rendering quality. Sideways and inverted comparisons are camera rolls of 90 and 180 degrees, not claims of supported sideways/ceiling locomotion. The original vertical wall traversal was tested separately through real physics.

| View | Before | After |
| --- | --- | --- |
| Normal | [Before](evidence/PP-LV02-VISUAL-001/before-High-normal.jpg) | [After](evidence/PP-LV02-VISUAL-001/after-High-normal.jpg) |
| Sideways | [Before](evidence/PP-LV02-VISUAL-001/before-High-sideways.jpg) | [After](evidence/PP-LV02-VISUAL-001/after-High-sideways.jpg) |
| Inverted | [Before](evidence/PP-LV02-VISUAL-001/before-High-inverted.jpg) | [After](evidence/PP-LV02-VISUAL-001/after-High-inverted.jpg) |

Timers and transient avatar effects vary. Tutorial and UI are unchanged.

## Rendering costs

SceneAnalysisService runtime queries, matching the captures. Totals exclude the engine shadow pass and include avatar, UI and transient effects. These are counts, not device frame-rate certification.

| View | Non-shadow triangles before → after | Draws before → after |
| --- | ---: | ---: |
| Normal | 21,522 → 71,109 | 78 → 85 |
| Sideways | 26,806 → 87,534 | 161 → 178 |
| Inverted | 21,510 → 71,177 | 78 → 86 |

Normal opaque geometry changes **20,122 → 69,749 triangles**, **37 → 45 draws**. The approved dimensional foliage, bevels and backdrop add rendering work compared with the original sparse level. This pass does not claim a performance improvement.

The live room contains **805 parts**, including all **579 original sources**, plus **226 passive cosmetic parts**: eight shells, 198 foliage parts and 20 scenery meshes. Authored MeshPart triangles total **34,320**; this excludes primitive and SpecialMesh leaf/stem rendering. Shared cloud/garden content is cached, and shell content is reused on reentry.

Raw [render queries](evidence/PP-LV02-VISUAL-001/render.json), [derived counts](evidence/PP-LV02-VISUAL-001/render-summary.json) and [instance audit](evidence/PP-LV02-VISUAL-001/counts.json) are retained.

## Preservation and gameplay verification

- [Installed-template audit](evidence/PP-LV02-VISUAL-001/preservation.json): all **579 original Level 2 parts** retain hierarchy, transforms, dimensions, shape, anchoring, collision/query/touch flags, collision groups, transparency and shadows. Both colliders retain density, friction, elasticity, both weights and acoustic absorption.
- Entire canonical Gateway, including geometry, materials, platform, lights and effects, is unchanged. Start/goal/fall/camera markers, raised path inlays and wall/floor continuity remain exact. Level 2 has no private optical alignment puzzle to retune.
- Level 1 and Levels 3–9 match their pre-task clones, including finishes. Only Level 2's environment entry was changed. Tutorial, camera, controls, gravity, progression and Gateway implementations were not modified.
- [Production-client solution](evidence/PP-LV02-VISUAL-001/gameplay.json): walked from spawn to the wall; used production sphere packets for the original vertical 90-degree turn; measured hold drift **0.000 studs**; landed on the wall alive; physically walked into the portal. Server confirmed completion and advanced to Level 3. No jumps, teleports, staged starting surfaces or moved geometry.
- [Native wall climb](evidence/PP-LV02-VISUAL-001/native.json): a fresh physical approach and original gravity turn followed by **native W for 2.6 seconds** produced server `completed=true`, health **100**. The approach/rotation used the production-client driver; the wall climb used native input.
- [Ten isolated lifecycle cycles](evidence/PP-LV02-VISUAL-001/environment.json): original source visibility, lighting and Sky restoration; eight shells on every entry; no duplicate/leaked craft or scenery; delayed-marker readiness and stale-entry cancellation.
- Simulated missing-mesh checks preserved original architecture visibility and passive primitive scenery. Fresh isolated module instances avoided Studio's older Edit-mode require cache.
- [All 133 mapped sources match Studio](evidence/PP-LV02-VISUAL-001/sources.json). Rojo build and `git diff --check` pass.

## Files and restored state

Changes extend CelestialPopStyle, Scenery and Environment, select the Level 2 layout through LevelRegistry/Presentation, and opt the existing RisingPath builder into shared finishes. New preservation/lifecycle runners are in tests/RisingPathVisual.studio.luau and tests/RisingPathEnvironment.studio.luau. The older environment regression now uses unchanged Level 3 as its comparison destination.

Sources were synchronized through targeted Studio MCP writes. artifacts/level2-celestial-pop.rbxlx is a mapped-code build, not an export of installed Studio-only templates. Existing unrelated working changes were retained.

[Restoration audit](evidence/PP-LV02-VISUAL-001/restoration.json): Manual profile, automatic edit/play rendering quality and original edit camera/FOV restored; test-stage attributes, capture override and all fixtures removed. Ephemeral test progression was discarded on Stop. No production records were modified.

Physical devices, multiplayer, low-quality rendering and production frame-time/GPU performance were not newly certified. **Development version 519 saved; nothing published.**
