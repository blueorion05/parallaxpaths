# PP-SPHERE-011 — Orbital jewelry polish

Saved to the main development place as **version 562**, unpublished.

Only Singularity's orbital ribbon, bezel and gemstone geometry changed. The accepted glass/body, black-hole artwork, contained geometry, texture IDs, animation functions, input regions, ownership and other skin definitions are unchanged.

[Front / official icon and version 560 comparison](evidence/PP-SPHERE-011/front.jpg) · [Rear](evidence/PP-SPHERE-011/rear.jpg) · [Side](evidence/PP-SPHERE-011/side.jpg) · [Top](evidence/PP-SPHERE-011/top.jpg) · [Angled](evidence/PP-SPHERE-011/angled.jpg)

Each comparison includes 220px inspection and actual 94px/84px UI hosts. The inspection board runs in the main development place. [Actual Nexus HUD](evidence/PP-SPHERE-011/gameplay.jpg) · [Low Effects comparison](evidence/PP-SPHERE-011/low-effects.jpg)

[Continuous rotation recording](evidence/PP-SPHERE-011/rotation.mp4): one complete turn around X, then Y, then Z. The board uses the production renderer with Reduced Motion holding the accepted interior upright during inspection. Production orbital animation is unchanged.

The ribbon has defined lavender bevels, a bright central strip on both broad faces and violet side shading. Its ends terminate inside the circular bezel, rather than passing across the gemstone. The protruding mounting cylinder is removed. The ornament is now a closed dark-amethyst cabochon with a violet girdle and restrained authored highlights on front and back. Its silver-violet layered bezel has finished rear surfaces as well as the front lip. Outer diameter remains 0.462 units, matching version 560.

| Geometry | Version 560 | Refined |
| --- | ---: | ---: |
| Full visible triangles / parts | 7,728 / 10 | 8,320 / 10 |
| Low visible triangles / parts | 4,704 / 7 | 5,072 / 7 |
| Resident triangles / parts | 9,328 / 12 | 10,192 / 12 |

Full geometry increases 7.7%; Low increases 7.8%. Both retain the prior quality switching and shared mesh cache. Maximum authored radius decreases from 1.46544 to **1.28680**, remaining inside the established passive viewport boundary.

**1,479 checks passed**: unchanged accepted non-orbit mesh properties, complete three-axis rotations, immediate shell response, shared ribbon/ornament frame, viewport bounds and Full/Low counts. [Validation](evidence/PP-SPHERE-011/validation.json).

A paired 94px main-place Studio sample used 90 frames per block, two reversed old/new orders. Version 560 frame medians were 21.99–23.17 ms; refined medians were 21.95–22.11 ms. Refined paint medians were 0.098–0.113 ms versus 0.099–0.106 ms. Results show no clear regression within this short whole-game sample; they do not establish a GPU improvement or physical-phone performance. [Raw measurements](evidence/PP-SPHERE-011/performance.json).

No new assets were uploaded. Accretion **134187332225528** and reflections **85622929203350** remain unchanged. Reduced Motion, the spring, energy swirl and orbital motion functions were preserved exactly. Only SingularitySphere source was changed in Studio; the temporary version-560 comparison copy and inspection scripts were removed before save. Manual profile, original edit camera and default viewport were restored; Automatic graphics restoration was scheduled after command instrumentation.

Limitations: the center strip and gemstone reflections are authored vertex colors, not emissive illumination or environment ray tracing. Rear jewelry can be occluded by the accepted glass/interior depending on orientation; small highlights diminish at HUD size. Existing transparency sorting and viewport optical limitations remain. No physical-device or multiplayer performance certification was added.

[Save receipt](evidence/PP-SPHERE-011/save.json). No publish or other-skin modification was performed.
