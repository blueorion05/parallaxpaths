# Frostbite and Magma — PP-SPHERE-027

Saved main development **600**, unpublished, from **595**. Studio is stopped in **Manual profile mode**, with **Automatic graphics and default viewport** restored. No next batch was started.

## Icon-specific construction

**Frostbite:** a closed blue/cyan ice crystal uses individually authored broad facet landmarks, controlled light-to-blue depth gradients and curved white/cyan reflections. The physical white six-spoke snowflake has defined branching edges, extruded sidewalls and a finished rear surface. It is an identity motif, distinct from transient four-point optical sparkle. The closely fitted cyan ribbon uses a smooth elliptical section, separate polished inner/outer edges, and a complete framed elongated ice diamond. The diamond has front/rear facets, layered cyan/white framing and thin reflective cuts. Two low-amplitude crystalline light fields animate on the actual facets; an independent view-relative sparkle appears occasionally, without exterior snow particles.

**Magma:** a rounded opaque volcanic shell uses burgundy upper shading and charcoal lower shading, with a controlled red reflection shoulder and white core. Eight authored branching fissure paths on each hemisphere reproduce the icon's large angular central branch and smaller offshoots. Layered red-orange edges, orange channels and yellow hot cores supply internal heat contrast. Rounded joins close gaps at branch turns. The front composition is authored from the icon; the unseen rear extends the same visual language rather than leaving a blank back. The orange ribbon has a defined warm face, smooth close-fit elliptical section and finished edges. A closed hexagonal orange bezel contains a complete dark burgundy volcanic gemstone, including rear pavilion and sidewalls. No ember particles, external glow, optical surface stars or glass interior were added.

Each skin has its own default cosmetic pose and jewelry dimensions, independent of gameplay orientation. Both use ring centerline radius **1.12**, radial half-width **.102**, axial half-depth **.0879** and the existing passive **142%** viewport. Body projection and interactive hit regions are unchanged. Frostbite's ring roll is −21°, Magma's −20°, with a −76° orbital plane tilt. Ornaments remain front-right and face the viewer at rest. Maximum authored radii are **1.37709** Frostbite and **1.37784** Magma, within the passive camera bounds through the tested rotations.

## Rendering and preferences

`ElementalSphere` and `IceCrystalData` are new production modules. ToonSphere opts in only Frostbite/Magma for construction, mount, animation and presentation, suppressing their old silhouette/particle-like FX recipe. The existing cache, reference counting, asynchronous loading, stale request cancellation, five-second retry and previous-renderer retention remain. Renderer extends its existing degraded-asset classification to these two skins. Allocation failure still yields the functional primitive fallback. A missing elemental image retains the prior working gameplay skin while other approved materials remain available.

Full Effects uses the complete geometry. Low reduces sphere/ribbon/reflection geometry, hides Frostbite's two optional crystal light meshes and Magma's warm-edge overlay, and reduces optical sparkle activity. Magma heat is steady in Low, avoiding per-frame heat writes. Reduced Motion disables Frostbite sparkle pulses, holds ice optical lighting fixed and keeps Magma heat steady. Static polish, motifs, jewelry and rich colors remain visible.

Magma's two heat groups use different phases of three slow, incommensurate sine frequencies (.61, .237 and 1.13 radians/second), with no intensity reset or random stepping. Color/opacity updates are bounded to 30 Hz and use absolute elapsed time. Frostbite's crystalline lighting uses absolute time at .22 radians/second. Neither cosmetic system writes the shell/gameplay frame, camera, gravity or controls.

## Asset readiness

New image **120180735862589**, revision 1, **Approved/Active**, owned by development group **33848393**. It is a **1024×512 RGB material chart**, **96,248 source PNG bytes**. [Atlas](assets/gemstone-premium/elemental-materials.png), [deterministic authoring script](assets/gemstone-premium/build-elemental-materials.py).

The chart contains clean blue ice gradient swatches, burgundy volcanic depth, cyan ribbon and molten-orange ribbon material. It contains no complete official icon, photography or noise texture. Both elemental skins share this one bounded/preloaded image and immutable mesh cache. Approved Jade, Prismatic and Singularity resources are untouched. No permission grants, purchases or game publication occurred.

## Performance costs

| Visible material geometry | Full Effects | Low Effects | Full baseline 595 |
|---|---:|---:|---:|
| Frostbite | **7,032 triangles / 11 parts** | **3,640 / 9** | 3,880 / 6 |
| Magma | **11,100 triangles / 11 parts** | **5,352 / 10** | 6,500 / 6 |

Counts exclude transient old effects in the baseline and the new eight-triangle/one-part Frostbite sparkle. Both tiers remain resident for immediate preference changes: **10,672 triangles / 20 material parts** Frostbite; **16,452 / 21** Magma. Frostbite's closed body is 152 Full/136 Low triangles, its snowflake 360, and the structural diamond 56. Magma's structural closed hexagon is 72 triangles. Most geometry is the smooth ribbon and layered curved fissure surfaces. This increases Full rendering work; it is not a frame-rate optimization claim.

Five warm-cache mount samples in this Studio session measured **2.53–4.42 ms Frostbite** and **2.65–2.99 ms Magma**. These are CPU wall times for cached renderer mounting, not cold loading, frame time, GPU time or physical-device performance. Low cuts visible triangle cost by about 48% Frostbite / 52% Magma. No point lights, emitters or post-processing effects were added.

## Verification

Actual Roblox rendering was inspected against each individual official PNG before saving: enlarged front and angled views, dark/bright backing, normal production collection previews and actual **94px desktop / 84px mobile** gameplay hosts. Mobile used the dynamically discovered **iPhone 17 Pro** landscape preset, viewport **749×381**; game orientation remains **LandscapeSensor**. Both skins remained recognizable under Full, Low and Reduced Motion. Physical phones were not tested.

Native collection preview clicks opened both authored designs. Native collection equip buttons changed the server selection and actual mounted gameplay geometry for both skins; neither check relied only on the equipped indicator. Both rendered in the **Celestial Nexus and targeted Level 1**. Native mouse drags with reversals changed the gameplay frame by **.52839 radians** for each skin; existing all-axis fixtures passed across sizes and preferences. A naturally scheduled Frostbite sparkle was observed once during 13.019 seconds, peak opacity **.85979**, without forcing its schedule. Magma's live heat color/opacity changed smoothly over a two-second observation.

**1,564 integration/regression assertions**, **4,326 material/closure/preference assertions**, **69 input** and **41 policy/commerce checks** passed. Closed ice body and complete ornament edge incidence, unit/outward normals, UV bounds, body clearance, cache sharing, separate sparkle schedules, Reduced Motion, Low rendering reductions, allocation fallback and simulated missing-material retention were verified. Sampled minimum jewel body clearances: **.05956 Frostbite / .05530 Magma**.

All **16 other official skin implementations** matched baseline renderer properties and cardinalities, including approved Starter Blue, Amber, Jade, Prismatic and Singularity. Existing production source changes are limited to **ToonSphere**, **Renderer** and **default.project**. New source modules are ElementalSphere and IceCrystalData. Approved material generators, shaders/recipes, icon files, shared jewelry, optical sparkle component, gameplay/input/camera/gravity, IQ, prices, ownership and commerce sources remain unchanged. All **151 mapped scripts** match Studio.

Test-only source copies, aliases and callbacks were discarded with the play session. Studio cosmetic testing was disabled and targeted level state exited before Stop. No `/pp save`, entitlement grant or profile reset was performed. The final console contained existing avatar audio/plugin messages, an early QA observation assertion while the previous skin was still equipped, and a normal movement correction after test rotation; final native equip/render/observation checks passed. No new production Luau error was observed.

## Limitations

Ice depth/reflections are stylized authored optics, with no true refraction or scene-aware reflection. Lava brightness is controlled material color and opacity rather than a physical light source. Snowflake joints are overlapping closed relief segments; they are not a single boolean-unioned mesh. The rear patterns and side facets are authored extensions of front-only icons, not pixel-identical paintings from every angle. Tiny jewel cuts become subpixel at HUD size. Raw image preloading does not certify every cold processed SurfaceAppearance representation. Physical-device GPU memory/frame time, non-owner production loading and network conditions remain unverified. No recordings, comparison boards or separate places were made.

Ready for manual visual inspection. Do not publish or start another batch without approval.
