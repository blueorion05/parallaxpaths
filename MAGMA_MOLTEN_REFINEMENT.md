# Magma molten material refinement — PP-SPHERE-028

Saved main development **604**, unpublished, from baseline **600**. Studio is stopped in **Manual profile mode**, with Automatic graphics and default viewport restored. Aurora and Ocean Heart were not started; await approval.

## Material-first changes

Magma now has a dedicated `MagmaFinish` recipe and image resource, delegated only for Magma by ElementalSphere. Frostbite's original chart, authoring recipe, animation and every one of its 20 cached material parts remain exact.

The volcanic body retains its approved smooth geometry but uses a purpose-authored sphere UV material. Eight icon-derived branch paths per hemisphere have individual width values: the primary river broadens into molten pools at selected turns, while offshoots taper naturally. Channel cross-sections transition from bright yellow cores through orange to red margins. Subtle warm rock-lip shading gives the channels an inset appearance between burgundy/charcoal sections, without black outlines, noisy photographs or exterior bloom. Upper burgundy is richer; the lower charcoal remains colored and readable rather than nearly black.

This material replaces the three-layer projected fissure strips and overlapping circular joins. Two lightweight inner heat meshes retain smooth irregular variation through the existing three slow frequencies and different branch-group phases. Updates remain bounded to 30 Hz and depend on absolute time. Magma does not acquire particles, permanent optical stars, lights or glass layers. The channel shape stays fixed; changing light and heat suggest molten material rather than sliding the complete body texture.

The ribbon has a richer orange-gold material with defined gold edge/face highlights. A continuous U mapping across the open ribbon removes a false highlight seam seen during inspection. The same closed hexagonal bezel and dark stone geometry receive gold and warm burgundy facet gradients. Ring diameter, cross-section, clearance, silhouette, ornament size/placement and default orientation are unchanged. The body, ribbon, bezel and gemstone preserve the exact original structural vertex/normal/face sequence in Full and Low.

Full Effects uses the two lightweight heat overlays. Low hides both, retains the complete baked channel/heat-shading identity and avoids their draw work. Reduced Motion holds the heat tint and opacity steady; static molten color, material polish and reflections remain. Existing shell/input behavior, asynchronous preparation, cache ownership, retries, previous-renderer retention and primitive allocation fallback remain.

## Assets

Final image **81147070022320**, revision 1, **Approved/Active**, owned by group **33848393**. It is **1024×1024 RGB**, **165,790 source PNG bytes**. [Material chart](assets/gemstone-premium/magma-flow-material.png), [authoring script](assets/gemstone-premium/build-magma-flow.py), [flow widths](src/continuous/MagmaFlowData.luau).

The chart supplies a 1024×512 spherical body material, orange-gold ribbon, volcanic jewel/bezel swatches and a small molten heat strip. No complete official icon or photographic texture was sampled. Initial image **75127620456356** is superseded and has no live mapping. Frostbite keeps **120180735862589** unchanged. No asset access-control grants or game publication occurred.

## Rendering costs

| Magma material geometry | Baseline 600 | Version 604 | Reduction |
|---|---:|---:|---:|
| Full Effects | 11,100 triangles / 11 parts | **8,024 / 8** | 27.7% triangles, 3 parts |
| Low Effects | 5,352 / 10 | **3,656 / 6** | 31.7% triangles, 4 parts |
| Both cached tiers | 16,452 / 21 | **11,680 / 14** | 29.0% triangles, 7 parts |

The animated heat surfaces total **272 triangles** in Full; Low has no fissure overlay geometry. The approved body (2,304/1,024 triangles), ribbon (4,656/2,080), closed bezel (60) and stone (12) retain their exact structural geometry. Texture detail replaces most fissure geometry and the separate edge-polish overlays.

The trade-off is a Magma-only 1024-square image in addition to Frostbite's retained resource, increasing texture residency when both skins are viewed. Actual GPU memory was not measured. Four warm-cache mount samples measured **1.57–2.11 ms CPU wall time**. The preceding cache-miss rebuild took **1,158.68 ms**, including mesh authoring/yields; it is not a warm-cache or frame-time measurement. No physical-device FPS/GPU improvement is claimed.

## Verification

Actual Roblox output was inspected against the individual official Magma icon before saving: enlarged bright/front and dark/angled views, normal native collection preview, actual **94px desktop / 84px mobile** gameplay hosts and targeted Level 1 rotation. Mobile used the dynamically discovered iPhone 17 Pro landscape preset (749×381 viewport); game orientation remains LandscapeSensor. Low and Reduced Motion preserved the molten identity and readable orange-gold jewelry.

Native collection equipping switched from Frostbite to Magma and matched the mounted gameplay geometry. A native gameplay drag with rapid reversal changed the shell frame by **.52841 radians**. A live two-second observation confirmed material heat tint variation, with effective mesh opacity changing from **.50432 to .53848**. No texture animation modifies gameplay orientation, gravity or camera state.

**1,558 integration/regression checks**, **167 dedicated material/preservation checks**, **69 input** and **41 policy/commerce checks** passed. Dedicated checks compare all 20 Frostbite authoring/material signatures, assert unchanged Magma structural geometry, verify cached geometry reduction, shared cache entries, static Reduced Motion heat, synchronized material tint and Low removal of both optional draws. Existing all-axis/HUD-size/preference fixtures and primitive allocation failure checks passed. Simulated missing Magma material left Frostbite independently available and retained the previous working gameplay renderer.

All **17 other official skins** matched baseline renderer properties and cardinalities. Existing production changes are only **ElementalSphere** (Magma-only dispatch) and **default.project**. New modules: MagmaFinish and MagmaFlowData. Shared jewelry, IceCrystalData, approved sphere recipes/assets, Renderer, gameplay/input/camera/gravity and commerce sources remain unchanged. All **153 mapped scripts** match Studio.

Temporary baseline copies, UI aliases and test callbacks were removed/discarded. Targeted Level 1 was exited, Studio cosmetic testing disabled and the session stopped. No `/pp save`, profile reset, IQ change, purchase or ownership grant was performed. No new production Luau error was observed in the final session; console included existing avatar/plugin messages and processed-asset generation notices.

## Remaining limitations

Channel depth and heated rock edges are authored material shading, not displaced rock or simulated fluid. Heat changes suggest molten movement; there is no physical lava advection, illumination or refraction. The rear is an authored continuation of the icon's front composition. Very fine bezel cuts remain subpixel at HUD size.

The first uploaded iteration encountered a temporary Roblox texture HTTP 503 and a stale processed-material placeholder; refreshing the template in a fresh session restored rendering. The final image rendered correctly in the inspected previews and gameplay. Raw image readiness still cannot certify every cold SurfaceAppearance pack. Physical-phone GPU/memory performance, non-owner production loading and network conditions remain unverified.

No recordings, comparison boards or separate review places were created. Ready for manual inspection; await approval before Aurora and Ocean Heart.
