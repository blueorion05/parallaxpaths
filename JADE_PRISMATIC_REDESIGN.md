# PP-SPHERE-022 — Jade and Prismatic redesign

Integrated into the main development place and saved as **cloud version 579**, unpublished. Studio is stopped in **Manual** mode with Automatic graphics. Press Play and use `/pp spheres on` to inspect through the normal collection, or `/pp sphere Jade` and `/pp sphere Prismatic`. Await manual approval before another batch.

**Jade:** smooth opaque polished green body, restrained mineral-cloud/vein coloring, curved dimensional leaf blade with a central seam, closely fitted mint elliptical ring and a closed mint-framed green diamond. The front-right jewel and leaf pose follow its official icon. Opaque jade avoids the old coarse triangular body and transparency halo.

**Prismatic:** deliberate triangular crystal panels with a coordinated pink/purple upper region, warm yellow/orange accents, cyan/green right region and blue/violet lower body. Saturation-preserving color transitions avoid gray blending. The closed purple-framed, multicolored tall diamond and pastel iridescent ring have their own proportions and pose. Full and Low retain the same palette regions. Painted surface stars are replaced by the existing transient optical sparkle component.

[GemSphere](src/continuous/GemSphere.luau) uses the production ToonSphere builder/cache, shared presentation/tier animation and OpticalSparkle. [OrbitalJewelry](src/continuous/OrbitalJewelry.luau) supplies configurable smooth elliptical rings, finished end caps and closed front/rear/side gemstone framing. Per-skin profiles, poses and palettes remain explicit. Construction stays asynchronous with existing stale-request handling, previous-renderer behavior, cache eviction and primitive allocation fallback. Collection artwork opens these two previews at their authored pose. No new uploaded assets or IDs are required.

| Visible material cost | Full Effects | Low Effects |
| --- | ---: | ---: |
| Jade | 7,828 triangles / 4 parts | 3,684 / 4 |
| Prismatic | 5,288 triangles / 3 parts | 2,376 / 3 |

The optical sprite adds eight triangles/one part during a pulse. Both tiers stay resident for immediate switching: Jade 11,512 triangles/8 material parts; Prismatic 7,664/6. Low reduces visible geometry approximately 53%/55% and lowers sparkle activity. Reduced Motion hides pulses while preserving materials, ornaments and reflection detail.

**Verified:** 16,492 geometry/regression checks, 69 input checks and 41 ownership-policy checks; all-axis connected rotation at 94/84px, Full/Low and Reduced Motion, closed jewels, passive projection bounds and allocation-denial fallback. Sampled jewel clearances are 0.0639 Jade and 0.0381 Prismatic. Native collection equipping changed the mounted gameplay geometry for both skins; Prismatic's native preview opened upright. Naturally timed sparkles reached approximately 0.90 opacity for both in Level 1 without forcing timing. Actual Nexus/Level 1 HUD and Low/Reduced fixtures were inspected. All 147 mapped sources match Studio. [Results](evidence/PP-SPHERE-022/results.json).

All 16 other official skins match the pre-task rendering checks. Approved SolidSphere, SingularitySphere and OpticalSparkle sources remain byte-identical to the version-574 baseline. Official icons, prices, ownership, controls and gameplay were not changed. Testing access stayed session-only; test copies and fixtures were removed before saving.

**Limitations:** jade depth/minerals and reflections are authored vertex shading, without physical subsurface scattering. Prismatic uses physical facet panels rather than every painted white seam in the icon; ring iridescence is an authored color gradient, not spectral interference. Low has a simpler crystal silhouette. Physical phones, non-owner production clients and GPU/frame-time performance were not measured. No recordings, comparison boards, separate review places or publishing.
