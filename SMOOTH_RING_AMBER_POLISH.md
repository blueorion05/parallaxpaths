# PP-SPHERE-020 — Smooth ring and Amber material polish

Saved main development **version 572**, unpublished. Studio is stopped in **Manual** mode with Automatic graphics for inspection.

Both rings now use continuous elliptical sampling and analytical smooth normals, with no straight cross-section walls or corner bands. Full uses 96 orbit/24 cross-section segments; Low uses 64/16. Continuous shading replaces discrete profile color bands. Radius 1.23, radial width 0.204, axial thickness 0.18725 Blue/0.1758 Amber and 0.163 body clearance are retained. Those preserved dimensions produce a mildly flattened ellipse; a stronger flattening would require reducing axial thickness. Amber's framed diamond is unchanged.

Amber's shaded body colors now use warm orange instead of dark brown. Its inner layer uses richer honey-orange variation and gentler golden highlights. The former highly transparent shell (0.68 transparency) and 0.105 gap to the inner layer allowed substantial backdrop bleeding around its outline. Shell transparency is now 0.24 and the inner layer radius increased from 0.86 to 0.948, leaving a 0.017 gap. Main-place bright-background inspection showed a warmer outline with less gray halo. Material remains non-emissive SmoothPlastic; this is layered authored resin shading, not physical refraction.

Starter Blue body authoring, both skins' view reflections, optical sparkle/animation code, presentation and Amber gemstone/frame authoring are exact. Other skins and gameplay systems were not modified. Existing asynchronous construction, cache and fallback remain in use; no uploaded assets or additional draw parts.

| Visible material triangles | Full | Low |
| --- | ---: | ---: |
| Starter Blue | 7,872 | 3,432 |
| Amber | 9,000 | 3,520 |

Denser curves increase mesh construction and resident geometry costs. Material part counts remain Blue 3/3 and Amber 4/3 Full/Low. The unchanged optical sparkle adds eight triangles during a pulse. Physical-device/GPU performance was not measured.

Passed 600 all-axis frames across 94/84px hosts and Full/Low Effects, Reduced Motion, passive projection bounds, connected jewelry and closed 56-triangle gemstone checks. Inspected natural, side and face-on views in the main-place HUD; Amber also checked in Low Effects. All 145 mapped sources match Studio. Runtime fixtures were removed and cosmetic testing disabled before saving. [Results](evidence/PP-SPHERE-020/results.json). No recordings, comparison board, review place or publish.
