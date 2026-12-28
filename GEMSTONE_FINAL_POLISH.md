# PP-SPHERE-025 — Gemstone final polish

Saved main development **591**, unpublished. Baseline: approved implementation sources saved as 588. Studio is stopped in Manual profile mode, default viewport and Automatic graphics. No other batch was started.

## Material refinement

Jade keeps its body topology, dimensional leaf, split vein, ornament placement and orbital dimensions. The new authored atlas supplies richer emerald shading, restrained mineral silhouettes, darker chromatic perimeter absorption and a soft green upper reflection. The curved highlight has a broader tapered shoulder and a defined white core. Two faint curved emerald reflections add polish without a transparent glass shell. The mint ribbon samples a deliberate light-to-shade gradient; its existing narrow polish strip is stronger. The green gemstone gains clearer face gradients, a contrasting green bezel and small front/rear optical accents. This is a material pass, not a new Jade composition.

Prismatic keeps the icon-landmark triangular topology and fitted jewelry pose. Saturated magenta, violet, blue, cyan, emerald and warm yellow swatches replace pale colors. Each face uses a controlled incident-edge highlight and a chromatic shaded edge; the thin reflective boundaries remain. Rainbow ribbon UV phase now places distinguishable cyan, yellow and pink across its visible front instead of concentrating these colors behind the body. The elongated diamond retains its dimensions, with stronger gradients and a deeper purple frame.

The old spherical moving streak is replaced by three authored optical meshes following the actual physical facets, including the rear. Three overlapping azimuthal light lobes vary smoothly with elapsed time, without moving or deforming the body. Their analytic time function is independent of frame rate. Reduced Motion holds a fixed lighting pattern and stops sparkle pulses; it does not flatten the material or remove static highlights. Low Effects hides all three optional facet optical meshes, reduces the underlying geometry and retains the saturated atlas, jewelry and reflections. Existing optical sparkle timing, async preparation, cache ownership, previous-renderer retention, retry and primitive fallback remain.

## Asset changes

Final image **128814062841820**, revision 1, **Approved/Active**, owned by group **33848393**. The 1024×512 RGB atlas is **154,699 source bytes**. It contains only material swatches, sparse mineral silhouettes and a pastel ribbon strip; it contains no complete official icon, photography or random refraction noise. [Generator](assets/gemstone-premium/build-polished-atlas.py), [atlas](assets/gemstone-premium/icon-polished-atlas.png).

The first uploaded iteration **138100854847137** was inspected, then superseded; it has no live mapping. Previous atlas **139933218736906** and its generator remain archived. No access-control grants or game publication were performed.

## Geometry costs

| Visible material geometry | Full Effects | Low Effects | Delta from 588, Full / Low |
|---|---:|---:|---:|
| Jade | 8,860 triangles / 11 parts | 4,348 / 11 | +392 / +248 triangles |
| Prismatic | 6,512 triangles / 12 parts | 3,168 / 9 | +296 / +8 triangles |

Add eight triangles/one optical sprite during a sparkle pulse. Both quality tiers remain cached: Jade **13,208 triangles / 22 material parts**, Prismatic **9,680 / 21**. Jade adds a small reflection mesh and eight-triangle jewel optics per tier. Prismatic replaces the old 96-triangle streak with 384 triangles across three facet reflection meshes in Full, plus eight-triangle jewel optics per tier. Additional material parts can increase draw work. No new lights, emitters, bloom or transparent body shells were added. No physical-device frame-time or GPU-memory improvement is claimed.

## Verification and visual gate

Actual Roblox rendering was inspected against the individual Jade/Prismatic official icons before saving: single enlarged neutral/angled views, bright/dark backdrops, production collection previews, actual **94px desktop** HUDs and **84px mobile** HUDs. Mobile used the dynamically discovered iPhone 17 Pro preset, landscape, viewport 749×381; game orientation remains LandscapeSensor. Full, Low and Reduced Motion maintained readable identities. Native collection clicks equipped both skins and actual gameplay geometry matched the selection. Both appeared in the Celestial Nexus and targeted Level 1. A native gameplay drag with reversal changed the mounted frame by 0.52838 radians; input behavior remained functional.

Checks: **16,608 collection/geometry/regression assertions**, **4,304 polish assertions**, closed crystal body and outward seam checks, **69 input** and **41 policy/commerce checks**. Polish checks cover outward optical geometry, bounded vertex opacity, unchanged jewelry dimensions/default poses, independent cache state, static Reduced Motion lighting, calm time-based reflection changes and Low hiding the extra optical draw work. Existing rotation fixtures exercised all axes and HUD sizes. Injected allocation failure provided a working primitive fallback; simulated missing material retained Starter Blue and exposed the existing load error without replacing the working renderer.

All **16 other official skins** matched baseline rendering checks. Source hash audit changed only **GemSphere.luau** and **default.project.json**; SolidSphere, SingularitySphere, OpticalSparkle, OrbitalJewelry, IconCrystalData, Renderer, controls, gameplay and commerce sources stayed exact. All **148 mapped scripts** match Studio. Temporary baseline/test objects were removed; Studio cosmetic access was disabled, target level exited and session stopped. No profile save command, purchases, receipts or entitlement grants were performed.

## Remaining limits

These are authored stylized optical effects, not physical ray-traced reflections, refraction or spectral dispersion. The crystal's three moving light lobes approximate light traveling between facet regions; they do not track real world lights. The 3D side/rear forms cannot be pixel-identical to the single painted front reference. The first cold SurfaceAppearance representation briefly appeared white while Roblox processed it; warm previews and gameplay rendered correctly. Raw-image readiness cannot certify every processed material pack, and that existing limitation is retained. Physical phones, non-owner production conditions, GPU timings and memory residency were not measured. Studio console also contains unrelated avatar-audio/other asset representation and plugin messages; no new production Luau error was observed.

Ready for manual visual review; no publishing or next batch without approval.
