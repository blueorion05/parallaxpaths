# PP-SPHERE-008 — Singularity visual review

**Approval pending. No final variant selected. Development cloud version 555 was not replaced, saved or published during this review.** PP-SPHERE-007's visual result is rejected. Its independent interior motion system is retained unchanged.

The comparison is rendered in a separate local Roblox place, without the production game scripts, profiles, entitlements or remotes. Each board shows A, B and C side by side in enlarged 270 px inspection hosts and the existing 94 px desktop / 84 px touch host sizes. All use the established camera distance 6 and compensating viewport projection. Bright sky/ivory and dark navy contrast environments reveal the shell's transparency. Studio's capture scaling also applies to the screenshots.

[Bright comparison](evidence/PP-SPHERE-008/bright-comparison.jpg) · [Dark comparison](evidence/PP-SPHERE-008/dark-comparison.jpg)

[Bright rotation/recovery recording](evidence/PP-SPHERE-008/bright-rotation-recovery.mp4) · [Dark rotation/recovery recording](evidence/PP-SPHERE-008/dark-rotation-recovery.mp4)

[Side volumes](evidence/PP-SPHERE-008/side-volumes.jpg) · [Angled volumes](evidence/PP-SPHERE-008/angled-volumes.jpg) · [Reduced Motion](evidence/PP-SPHERE-008/reduced-motion.jpg) · [Low Effects / graphics 1](evidence/PP-SPHERE-008/low-effects.jpg)

| Variant | Rendering approach | Visible trade-off | Authored geometry |
| --- | --- | --- | --- |
| A — Clear premium glass | Nearly clear vessel, authored curved window reflection and rim, one closed textured galaxy lens, raised golden nucleus and contained spatial stars | Background remains visible through most of the glass; the galaxy supplies its own saturated dust-lane contrast | 5 MeshParts / 5,584 triangles |
| B — Dark cosmic glass | Same clear front and authored reflections, thicker galaxy lens and a deep navy translucent rear hemisphere | Stronger contrast over bright scenery, with substantially more rear absorption | 6 MeshParts / 7,376 triangles |
| C — Crystal / layered light | Clear vessel, inner crystal rim, thicker central lens plus raised and lower textured nebula volumes | More parallax and luminous layering; more transparent overdraw and some softening from overlapping alpha | 8 MeshParts / 10,048 triangles |

The shared galaxy is a transparent image mapped onto **closed oblate interior geometry**, with front and rear surfaces, spatial thickness, a separate golden bulge and interior star geometry. C adds two further displaced nebula layers. The galaxy is not mapped to the outer sphere. Its interior and dust frames use the exact existing `EncapsulatedInterior` module, including bounded axis-angle following, the analytical damped return, all-axis input support and independent ambient phases. Reduced Motion freezes the upright contents. Low Effects stops ambient motion while retaining damped input response. All contained geometry remains within radius 0.895, leaving at least 0.070 units before the 0.965 shell.

## Assets and rendering

Built-in ImageGen produced the two native-alpha PNGs. The original files and exact prompts are retained in [the asset manifest](assets/singularity-premium-review/manifest.json). No chroma key or generated comparison mockup is used: the comparison boards and recordings are Roblox engine captures.

| Asset | Roblox image ID | Source |
| --- | --- | --- |
| Violet/blue galaxy with warm golden core | 121617326343886 | [galaxy.png](assets/singularity-premium-review/galaxy.png), 1254 × 1254, 2.23 MB |
| Clear-center curved reflections and glass rim | 124800984439144 | [reflections.png](assets/singularity-premium-review/reflections.png), 1254 × 1254, 0.78 MB |

Both assets were verified as approved Image assets owned by user 3165332375. They are shared across all three studies. Fresh non-owning-player / group-universe access has not been validated; verify the development universe's loading rights before installing the approved variant. Asset uploads do not replace the development place.

The review uses authored SurfaceAppearance templates cloned onto UV-mapped meshes. `CreateSurfaceAppearanceAsync` rejected asset-URI content in the tested environment, so the templates are prepared in Edit and included in the local Rojo review project. Initial cold preload callbacks reported failure while Roblox generated SurfaceAppearance representations; visible map rendering was verified, and a later raw-URI probe returned Success. Production integration still needs explicit texture readiness and the existing previous-renderer/fallback behavior. The review is not a production loading implementation.

Full ambient viewport fill preserves the authored albedo's saturation instead of washing it through the old gray-purple shell. Curved highlights and the rim come from the transparent reflection image on the front hemisphere. The crystal variant's layered alpha supplies perceived luminosity. No exterior particles, world lights or post-processing effects are added.

[ViewportFrame](https://create.roblox.com/docs/reference/engine/classes/ViewportFrame) still cannot supply true optical refraction, environment-matched ray-traced reflections, caustics or post-process bloom. The reflections are authored, view-relative cues. The galaxy's photographic detail is baked into its albedo; depth comes from its contained geometry and layers. Alpha sorting and overlapping texture surfaces can soften C. The side and angled captures expose those limits rather than concealing the geometry edge-on.

## Verification and performance

All **7,517** prototype checks passed: immediate shell orientation, bounded mixed-axis following, upright recovery while the shell remains rotated, Reduced Motion, Low Effects, passive part properties, preserved texture alpha and containment. The source motion module remains unchanged. All **142 main-place mapped sources** still match Studio; the production renderer, controls, gravity, camera, entitlements and the other 17 skins were not edited or replaced.

The following measurements use one visible 84 px study in the separate local place, with the comparison board hidden. Two reversed A/B/C orderings at graphics 1 and 10 each collect 90 frames per block after warm-up. Hidden board renderers still receive their normal cosmetic updates. These are host-computer Studio measurements, not mobile hardware or production-game timings.

| Variant | Frame median range | Frame P95 range | Largest paint P95 |
| --- | --- | --- | --- |
| A | 16.58–16.80 ms | 17.89–19.83 ms | 0.120 ms |
| B | 16.63–16.70 ms | 17.73–17.97 ms | 0.096 ms |
| C | 16.58–16.73 ms | 17.44–18.58 ms | 0.201 ms |

Warm construction measured 0.53–0.89 ms. The measured cold B/C template builds took about 400 ms each; preparing the complete nine-view comparison board took about five seconds including initial asset work. All studies have fewer authored triangles than PP-SPHERE-007's 16,552, while adding texture bandwidth and alpha fill. C has three galaxy surfaces/layers to blend and is the most expensive geometry/overdraw option. Actual draw calls and physical-phone GPU/thermal performance were not certified. The two original images total about 3.01 MB on disk; uncompressed RGBA storage would be about 12 MiB before mipmaps, not a measured GPU allocation. An approved production asset set can be evaluated at lower texture resolutions after selection.

## Review files and next gate

[Local review place](artifacts/singularity-premium-review.rbxlx) · [Rojo review project](prototypes/singularity-premium/review.project.json) · [Variant renderer](prototypes/singularity-premium/ReviewRenderer.luau) · [Validation data](evidence/PP-SPHERE-008/validation.json) · [Performance data](evidence/PP-SPHERE-008/performance.json)

Open the local place and press Play to view all three. B switches backdrops, M runs the rotation/recovery trace, R toggles Reduced Motion and L toggles Low Effects. Drag an enlarged study to inspect the independent interior response. These are review-harness controls; production input is untouched.

Approval of A, B or C is required before integrating a final rendering into Singularity or saving a new development version. No expansion to another skin is authorized.
