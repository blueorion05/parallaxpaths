# PP-LOBBY-VISUAL-001 — Celestial Pop

Celestial Pop is the approved visual identity of the Celestial Nexus, implemented
on 2 December 2026 in development place **127176765363804**. This is a material,
colour and signage treatment of the existing authored lobby. Nothing was published.

The reference image guided the cheerful cream, blue, pink and gold treatment.
Its extra structures, windows, banners, floor relief and room proportions were
not imported. Existing geometry and the canonical Gateway remain authoritative.

## Modified files

| File | Change |
| --- | --- |
| [src/NexusPalette.luau](src/NexusPalette.luau) | New frozen palette derived directly from current UI Theme tokens. |
| [src/CelestialNexus.luau](src/CelestialNexus.luau) | Smooth ivory/cream enclosure, blue paths, gold trim, alternating pink/cyan accents, coloured star lines and restrained cyan glass. |
| [src/NexusInterior.luau](src/NexusInterior.luau) | Ten coordinated lounges, upholstery, botanical forms, crystals, tables and existing recreational surfaces. Existing seating definitions retained. |
| [src/NexusSignage.luau](src/NexusSignage.luau) | Rounded gold/blue SurfaceGui faces, icon badges, Fredoka/Nunito labels. Original physical boards remain in place with invisible legacy molding. |
| [src/DuoPods.luau](src/DuoPods.luau) | Cream shells, gold trim, cyan glass and blue/pink role accents. Forty existing orbit segments use SmoothPlastic instead of Neon. |
| [src/DuoRecordsBoard.luau](src/DuoRecordsBoard.luau) | Smooth cream/gold/blue frame; existing client records presentation unchanged. |
| [default.project.json](default.project.json) | Maps NexusPalette into ReplicatedStorage. |
| [tests/CelestialPop.studio.luau](tests/CelestialPop.studio.luau) | Studio audit comparing baseline and revised builders. |
| [AGENTS.md](AGENTS.md) | Records the approved identity and preservation rules. |

Existing unrelated working changes were retained. UI Theme, UI assets, gameplay
controllers, server authority, seating physics, Gateway and all level builders
were not changed by this task. The build artifact is
[artifacts/celestial-pop.rbxlx](artifacts/celestial-pop.rbxlx).

## Material palette

| Role | Colour | UI source |
| --- | --- | --- |
| Cream | `#FFF8E8` | `cream` |
| Ivory | approximately `#FFFCF4` | Cream blended 50% toward white |
| Warm gold | `#FFD043` | `reward` |
| Royal blue | `#41588D` | `cyan`, the existing semantic accent ink token |
| Bright blue | `#2BAAFF` | `blue` |
| Sky blue | `#64D1FF` | `sky` |
| Cyan | approximately `#8BDDFF` | Sky blended 25% toward white |
| Soft pink | approximately `#FFC0D5` | `pink` blended 60% toward cream |
| Flower pink / lavender | `#FF6DB8` / `#C096F4` | `pink` / `lavender` |
| Foliage | bright green and pale mint | `primary` blended with sky or cream |

Outside the preserved Gateway, solid surfaces use SmoothPlastic with the existing
smooth forms. Glass windows/skylight/crystals have 0.18 transparency, pod glass
retains 0.8, and the occupied containment field retains its existing controller.
No new reflective coatings, textures, lights, particles, meshes or assets were
introduced. Gateway stone/metal/Neon are intentionally retained unchanged.

## Before and after

See [the screenshot index](evidence/PP-LOBBY-VISUAL-001/SCREENSHOTS.md) for full-size
pairs of the arrival, floor, ceiling, eight wall lounges and Duo stations.

| Before | After |
| --- | --- |
| ![Before](evidence/PP-LOBBY-VISUAL-001/before-contact-sheet.jpg) | ![Celestial Pop](evidence/PP-LOBBY-VISUAL-001/after-contact-sheet.jpg) |

Final paired views use the same camera, 75-degree FOV, viewport, avatar and UI
within one ephemeral client session at graphics Level10. The baseline is rebuilt
from the original Studio module copies, alternately hidden/shown with the revised
room. Baseline collision is disabled only in this temporary client-side render
fixture. The avatar's existing transient VIP sparkles vary between frames.
The initial rear-facing lounge sweep was replaced by front-facing views that
show the furnishings and signs together. Lower-graphics arrival images were
captured separately at Level01.

## Preservation checks

[The generated audit](evidence/PP-LOBBY-VISUAL-001/preservation.json) passed ten
checks, comparing both builders with the same dependencies and authored frames:

- Exact part names, sizes, CFrames, shapes, anchoring, collision/query/touch flags,
  collision groups, mesh scales/offsets, attachments, ObjectValue references and
  interaction attributes match. Only the expected cosmetic idle trim colour differs.
- Both versions contain **1,684 parts, 158 colliders, 174 meshes and 24 seats**,
  including the default Duo pods and records frame.
- All **16 enclosure parts**, ten distinct lounges and three recreational courses
  remain. Every walking-up frame, seating region, standing exit, pod occupancy
  anchor and orbit base is retained.
- Gateway geometry, colour, material, MaterialVariant, transparency and reflectance
  match exactly; its builder and effect controllers are unchanged.
- All sign titles, subtitles and direct `Lettering.Text` / `Lettering.Destination`
  paths remain. Runtime Continue displayed **LEVEL 1 / FIRST ALIGNMENT** correctly.
- The light count stays **10** and authored particle count stays **0**. Neon parts
  decrease **162 → 122**. The remaining count includes the unchanged Gateway.

[Native seating observations](evidence/PP-LOBBY-VISUAL-001/native-seating.json)
confirmed real production contact capture, then native Space release from floor,
wall and ceiling furniture. Health remained 100, the body collider stayed enabled,
the root was unanchored, correct gravity axes persisted, and IQ remained zero.
The fixture staged contact approaches; production seating and native input handled
capture and jumping. The appearance audit preserves the existing instant-placement,
normal-jump, suppression and pairwise-collision code without edits.

Automatic Pilot pod capture was also observed, followed by a native **Exit Pod**
click. [The completed exit](evidence/PP-LOBBY-VISUAL-001/duo-exit.json) restored
collision with no busy/capture state, health 100, no anchoring and IQ zero. The
first observation occurred during the existing `Exiting` blend; the final check
waited for that transition to complete. No two-player Duo traversal was repeated.

[Source parity](evidence/PP-LOBBY-VISUAL-001/source-check.json): all **116** mapped
runtime sources match local files after the temporary server probe was removed.
The Rojo project builds successfully. No live player data, purchases, progression
resets, product settings or release-season score rules were changed.

## Rendering observations

Same arrival camera, sequential 120-frame samples before/after, one Studio client.
Values exclude the engine shadow pass. See the raw
[before](evidence/PP-LOBBY-VISUAL-001/before-performance.json) and
[after](evidence/PP-LOBBY-VISUAL-001/after-performance.json) samples.

| Graphics | Metric | Before | After |
| --- | --- | ---: | ---: |
| Level10 | Non-shadow draw calls | 55 | 66 |
| Level10 | Non-shadow triangles | 59,043 | 58,699 |
| Level10 | Mean / p95 frame time | 16.66 / 18.10 ms | 16.67 / 17.97 ms |
| Level01 | Draw calls | 45 | 64 |
| Level01 | Triangles | 50,447 | 50,179 |
| Level01 | Mean / p95 frame time | 16.67 / 17.79 ms | 16.67 / 17.87 ms |

Rounded sign surfaces add **153 passive GUI instances**, taking authored descendants
from 2,176 to 2,329, with no new parts, meshes, lights, particles or update loops.
Their extra UI draws account for the small net draw-call increase; opaque draws
decrease from 34 to 25 at Level10. Material variety decreases from ten to seven
including the preserved Gateway. No extra signage textures need downloading.
The low-graphics check retains blue paths, gold boundaries, static plants/crystals,
legible sign hierarchy and distinct furnishings. These short desktop samples are
observations, not a physical-device or GPU performance certification. Phone,
tablet, gamepad traversal and two-client social regression were not repeated.

## Saved state

Manual Studio persistence, automatic graphics and the original edit camera/FOV are
restored. Test source hooks, clone folders and runtime fixtures are removed. Saved to Roblox as **development version 458**, unpublished. Studio returned
`Saved` in Team Create; see [save-result.json](evidence/PP-LOBBY-VISUAL-001/save-result.json).
**Do not publish.**
