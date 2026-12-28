# PP-SPHERE-017 — Orbital ribbon depth

Saved main development **version 569**, unpublished. Studio is stopped in **Manual** mode with Automatic graphics for inspection.

Both ribbons now use a solid rounded-bevel rectangular cross-section with finished inner/outer walls and restrained edge highlights. Front-to-back depth increased **35%**. Following the additional face-on reference, the centerline diameter increased from **2.23 to 2.46** sphere-model units, and radial width increased from **0.076 to 0.204**, leaving **0.163** clearance beyond the 0.965-radius body at the inner wall. These remain broad ribbons rather than cylinders. Cyan enamel and warm gold retain their individual icon palettes.

Amber retains the diamond's inner gemstone facets and proportions; the surrounding outer gold frame is wider, with a stronger stepped front/rear bezel. Ribbon ends are closed beneath the attachment. The jewel remains part of the rotating ribbon mesh.

Bodies, reflections, optical sparkles, animation and presentation parameters are unchanged. Singularity 562 source remains exact; other skin authoring, ownership, controls, commerce, gameplay and Studio-testing code were not modified. No new assets or draw parts were added.

| Visible material triangles | Full | Low |
| --- | ---: | ---: |
| Starter Blue | 5,568 (+1,024) | 2,824 (+640) |
| Amber | 6,684 (+1,060) | 2,916 (+676) |

Counts exclude the unchanged eight-triangle optical sparkle during a pulse. Full/Low material part counts remain Blue 3/3 and Amber 4/3. Rounded cross-section subdivisions add geometry; Amber also adds 36 end-cap triangles per tier. GPU timing was not measured.

**Verification:** 600 all-axis frames across both skins, 94/84px hosts and Full/Low Effects; closed 56-triangle gemstone without degenerate faces; passive geometry, connected rotation and Reduced Motion; 69 input checks; 25 Studio cosmetic collection equip checks with zero persistence writes; all 145 mapped sources match Studio. Face-on and edge-on single-renderer fixtures in the actual 94px Nexus HUD confirmed separate orbital clearance and substantial thickness. Fixtures were discarded on Stop. No separate place, recordings or comparison board was created. [Results](evidence/PP-SPHERE-017/results.json).

Maximum geometry radii are 1.3364 (Blue) and 1.3901 (Amber). Both pass conservative sphere-projection bounds inside the existing passive 142% viewport at every rotation, so no viewport expansion, interactive hit-region change or reduction in apparent body size was necessary. Shading remains authored rather than physically reflected; physical-device performance is unverified.
