# PP-SPHERE-016 — Icon-accurate orbital jewelry

Saved main development **version 568**, unpublished. Studio is stopped in **Manual** mode with Automatic graphics, ready for inspection.

Starter Blue now has a broad cyan face across the orbit normal, shallow radial thickness, defined edge bevels and restrained polished shading. Amber has its own warm gold palette on a broad beveled ribbon. Its previous thin four-point ornament is replaced by a framed four-corner diamond with stepped gold framing, yellow front facets, a rear pavilion and closed side walls. The ribbon ends terminate within the jewel. The diamond remains physical jewelry; transient optical sparkles remain separate.

Only jewelry authoring in SolidSphere changed. Accepted body geometry/color, reflections, animation and sparkle code are preserved exactly. Singularity 562's source is unchanged; no other skin authoring, ownership, commerce, controls, gameplay or Studio cosmetic-testing code changed. Existing cache, asynchronous loading, fallback and quality switching remain in use. Gameplay and collection share this implementation. No uploaded assets or new asset IDs are required.

| Visible material triangles | Full | Low |
| --- | ---: | ---: |
| Starter Blue | 4,544 (unchanged) | 2,184 (unchanged) |
| Amber | 5,624 (−40) | 2,240 (−40) |

Both retain the existing part counts: Starter Blue 3 visible material parts, Amber 4 Full/3 Low. Sparkle adds one eight-triangle effect during a pulse. The Amber diamond is 56 triangles versus the previous ornament's 96. Full/Low resident material triangles total 6,728 for Blue and 7,864 for Amber; no additional material draw parts were added.

Verification passed: all gemstone edges have exactly two incident faces and no degenerate triangles; 600 all-axis frames across both skins, both HUD sizes and both quality tiers; passive jewelry radius under 1.30; Reduced Motion retains jewelry and hides animated sparkles; 69 input regressions; 25 isolated registered Studio cosmetic equips with zero persistence writes; collection latest-request/close/release lifecycle; 145 mapped sources match Studio. Actual Nexus HUD inspection confirmed both designs at 94px, and Amber's diamond at a temporary 84px HUD host. Testing was disabled and runtime fixtures discarded before saving. [Results](evidence/PP-SPHERE-016/results.json).

Rendering remains an authored approximation of the icons, using vertex shading rather than physically reflected lighting. The 84px check is a Studio UI-host check, not a physical-phone measurement. No GPU frame-time claim is made. No review place, video, comparison board or publish was created.
