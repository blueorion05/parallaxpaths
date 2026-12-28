# PP-SPHERE-026 — Prismatic premium finishing

Saved main development **595**, unpublished, from baseline **591**. Studio is stopped in **Manual profile mode**, with Automatic graphics and default viewport restored. No other sphere batch was started.

## Prismatic-only rendering

`PrismaticFinish` is a dedicated recipe and material resource. GemSphere delegates only Prismatic build/animation to it; the approved Jade branch and its original material children remain unchanged. Starter Blue, Amber, Singularity, other skins, renderer/control/gameplay/commerce modules and the original crystal topology data remain unchanged.

The crystal body uses the same authored positions, normals and triangle sequence: **128 Full / 112 Low body triangles**. Its sixteen saturated base swatches retain their palette, with controlled chromatic depth, a narrow incident reflection and thin reflective boundaries. A substantially broader lavender shoulder and defined curved white core reproduce the icon's prominent upper-left reflection. These remain visible at rest and with Reduced Motion.

The orbital ribbon retains the same close fit, default inclination, centerline radius **1.12**, radial half-width **.102** and axial half-depth **.0879**. Its dedicated pastel chart cycles pink, lavender, cyan and warm yellow with shaped face/edge shading. Fine inner and outer edge highlights define the finished ribbon without enlarging the band.

The diamond retains its outer size, pose and connection to the ring. A narrower layered purple bezel exposes crystal out to **80%** of its diamond half-extents, compared with 64% previously, making the multicolored cut more readable without increasing the ornament silhouette. Four front faces and four rear faces sample distinct gradient swatches. Reflective internal boundaries and pale front/rear bezel cuts sharpen the finish. The closed jewel still uses **56 structural triangles** and has sampled minimum body clearance **0.05188**.

Three smooth optical light fields follow the physical body facets and different jewel faces. A separate short softbox reflection moves around the orbital ribbon at **.085 radians/second**, fading near the ornament interruption so no highlight floats across the empty gap. The body field advances at **.24 radians/second**. Both are analytic elapsed-time functions, with absolute transforms rather than accumulated rotations. No lights, particles, bloom or permanent surface-star geometry were added. Shell and attached jewelry continue following gameplay rotation immediately.

Reduced Motion holds a fixed body/jewelry lighting arrangement and disables animated optical sparkles through the existing component. Low Effects hides all three optional facet light fields and the traveling ribbon light; its saturated material, cut jewel, ribbon edges and curved static reflection remain.

## Asset

**109165295584816**, revision 1, **Approved/Active**, owned by development group **33848393**. One new **1024×512 RGB image**, **167,179 source PNG bytes**. [Atlas](assets/gemstone-premium/prismatic-finish-atlas.png), [generator](assets/gemstone-premium/build-prismatic-finish.py).

The chart contains material swatches, pastel ribbon shading and jewel/bezel gradients. No complete official icon or photographic texture is mapped onto the sphere. Approved Jade still uses **128814062841820**, unchanged. Prismatic has its own bounded shared preload/retry state, so missing Prismatic artwork does not block Jade. No permission grants or game publication occurred.

## Geometry and rendering cost

| Visible material geometry | Full Effects, maximum | Low Effects |
|---|---:|---:|
| Prismatic 595 | **7,368 triangles / 13 parts** | **3,624 / 9** |
| Prismatic 591 | 6,512 / 12 | 3,168 / 9 |
| Difference | +856 triangles / +1 part | +456 / same parts |

Full falls to 7,248 triangles/12 parts while the ribbon reflection fades out around the ornament. Add eight triangles/one sprite during a transient optical sparkle. Both tiers remain cached: **10,992 triangles / 22 material parts**. The increase supplies larger curved reflections, both polished ribbon edges and sharp jewelry details; no body facets were added. The additional Full material part and overlay triangles can increase rendering work. Physical-device frame times and GPU memory were not measured.

## Visual inspection and checks

Actual Roblox rendering was compared with the individual official icon before saving: enlarged bright neutral and dark angled views, production collection preview, actual **94px desktop** HUD in the Celestial Nexus and targeted Level 1, and **84px mobile** HUD using the dynamically discovered iPhone 17 Pro landscape preset (viewport 749×381). Game orientation remains LandscapeSensor. Static/Reduced Motion and Low Effects retained readable reflection, pastel ribbon and crystal faces. Native collection selection changed mounted gameplay geometry to the new Prismatic recipe.

The live gameplay jewelry reflection moved **.06495 radians over .7613 seconds**, with facet opacity changing smoothly at the same time. A native gameplay drag with rapid reversal changed the sphere frame by **.52839 radians**. Existing all-axis fixtures passed across HUD sizes and quality tiers.

**16,636 collection/geometry/regression checks**, **676 dedicated finish checks**, **69 input** and **41 policy/commerce checks** passed. The finish test compares authored geometry/material signatures for all **22 cached Jade parts**, confirms unchanged Prismatic body topology, validates closed front/rear/side jewelry and UVs, and verifies time-based jewelry light movement, fixed Reduced Motion lighting and Low removal of optional draw work. All **17 other official skins** match baseline rendering checks. Allocation denial retains the working primitive fallback. Simulated missing Prismatic material leaves Jade independently available and retains the previous gameplay renderer.

Only existing production files changed: GemSphere (Prismatic dispatch) and default.project (new mapped module/material). Added production source: PrismaticFinish. Approved shared jewelry, crystal data, sparkle, SolidSphere, SingularitySphere, Renderer and all gameplay/commerce sources remain exact. All **149 mapped scripts** match Studio. Temporary baseline/fixture objects were removed, cosmetic testing disabled and target level exited. No profile save command, ownership grant, IQ adjustment or purchase occurred. Console contained unrelated avatar audio/plugin messages; no new production Luau error was observed.

## Remaining limitations

Depth and reflections are authored stylized approximations, not physical refraction, dispersion or scene-aware ray tracing. The traveling light is a controlled cosmetic softbox effect; it does not simulate a real moving world lamp. A single painted front reference cannot specify every rear/side appearance. Small edge cuts necessarily become subpixel at HUD size. Raw image readiness cannot certify cold processed SurfaceAppearance packs; the existing potential for a transient material placeholder remains. Physical phones, non-owner production loading and GPU performance remain unverified.

Ready for manual visual review. Do not publish or start another batch without approval.
