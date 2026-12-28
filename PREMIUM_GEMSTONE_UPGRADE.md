# PP-SPHERE-023 — Premium gemstone visual upgrade

Saved main development **version 582**, unpublished. Studio is stopped in **Manual** mode with Automatic graphics, ready for manual inspection. Version 579's plain Jade/Prismatic materials are superseded.

The renderer now uses UV-mapped physical meshes, authored texture atlases, SurfaceAppearance, separate gemstone/frame materials, view-relative reflection detail and local directional viewport shading. Jade has emerald mineral clouds and fine veins, curved leaf surfaces and separately tinted raised secondary veins. Prismatic has authored rainbow refraction/caustic detail across its physical facets, colorful ring finish, crystal ornament and a distinct purple frame. Poses, dimensions, clearance, optical sparkle scheduling and unrestricted rotation are preserved. No new lights, emitters or bloom were added.

SurfaceAppearance replaces vertex colors in this rendering path. The rainbow is therefore authored directly into the crystal atlas; mint leaf/jewelry and purple bezel finishes use separate SurfaceAppearance.Color tints. Pre-authored SurfaceAppearance children are cloned at runtime because ColorMap cannot be assigned by LocalScripts. Two shared, bounded preloads coalesce readiness checks, with five-second retry after failure. Gameplay retains its previous renderer when material readiness or allocation fails. Processed SurfaceAppearance packs can still briefly resolve white after raw-image readiness; raw preloading cannot certify those packs.

| Asset | ID | Source |
| --- | --- | --- |
| Jade mineral / neutral crystal finish atlas | 113160993703273 | [PNG](assets/gemstone-premium/mineral-crystal-atlas.png) |
| Prismatic rainbow crystal atlas | 82435104119803 | [PNG](assets/gemstone-premium/rainbow-crystal-atlas.png) |

Both are **Approved/Active**, revision 1, owned by group **33848393**, which owns development universe 10772215833. Uploads followed the existing Open Cloud workflow after the user approved the upload directory. No additional cross-owner Use grant or game publication was performed. Built-in imagegen created both 1774×887 masters; [prompts](assets/gemstone-premium/prompts.txt). Source PNGs total 4,116,780 bytes; processed download/GPU sizes were not measured.

| Visible material cost | Full Effects | Low Effects |
| --- | ---: | ---: |
| Jade | 7,972 triangles / 7 parts | 3,748 / 7 |
| Prismatic | 5,288 triangles / 5 parts | 2,376 / 5 |

Add the unchanged eight-triangle optical sprite during a pulse. The extra material parts separate frames/stones and leaf veins; they increase rendering work. Both quality tiers remain cached (Jade 11,720 triangles/14 material parts, Prismatic 7,664/10). Low reduces geometry/activity, but still uses the full atlases.

**Validation:** 16,532 geometry/regression checks, 69 input checks, Full/Low/Reduced Motion, 84/94px HUD inspection, complete ornament surfaces, clearance and all-axis rotation. Simulated missing-atlas loading retained Starter Blue instead of replacing it with a broken renderer. All 16 other official skins match their baseline geometry/material checks; approved SolidSphere, SingularitySphere and OpticalSparkle sources are unchanged. All 147 mapped sources match Studio. [Results](evidence/PP-SPHERE-023/results.json). Temporary fixtures and cosmetic testing were cleared before saving.

**Limits:** reflections, jade depth and crystal caustics are authored illusions, not true refraction, subsurface scattering or spectral iridescence. Physical phones, non-owner production clients and GPU/frame-time performance remain unverified. No recordings, comparison boards, separate review place or publishing.
