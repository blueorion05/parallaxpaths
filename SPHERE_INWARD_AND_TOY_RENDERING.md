# Sphere inward capture and toy rendering refinement

Historical PP-SPHERE-002 rendering record. The rendering architecture and asset
bake instructions below are superseded by [PP-SPHERE-003](SPHERE_COLLECTION.md).
The interaction measurements remain relevant; shine and transient sparkles must
now remain independent from the rotating body.

Saved to development place **127176765363804**, **cloud version 441**, unpublished. Manual profile, default viewport and Edit mode restored. Comparison fixtures and input observers existed only in Play. Existing unrelated seating/recovery edits remain excluded from this checkpoint.

## Corrected selection and measured dimensions

The shared GravityNavigator classifier now uses exactly the requested starting values:

| Input | Center | Circular | Outer rejection |
|---|---|---|---|
| Mouse | r < .52R | .52R–1.22R | r > 1.22R |
| Touch | r < .50R | .50R–1.38R | r > 1.38R |

R remains half the existing control width. A negligible 1e−6 numerical tolerance handles Vector2 float rounding at exact boundaries. Existing tutorial constraints and gamepad selection remain unchanged. The orbit plays no role in hit testing. All skins use the same classifier, and the selected mode is still fixed at Begin until release/cancel.

An isolated 94px body capture measured **37.6px visible radius** including the integral indigo silhouette. Raster/JPEG uncertainty is about **±.8px**. Geometry/camera projection independently predicts **37.376px** from body radius 1, camera distance 6 and 24° FOV. [Raw measurement](evidence/PP-SPHERE-002/measurements.json), [isolated body](evidence/PP-SPHERE-002/body-sample.png).

| Desktop measurement | Mouse | Touch |
|---|---:|---:|
| Control radius R | 47px | 47px |
| Center interaction radius | **24.44px** | **23.50px** |
| Inward circular tolerance from visible edge | **13.16px** | **14.10px** |
| Outermost capture radius | **57.34px** | **64.86px** |
| Outward tolerance beyond visible edge | **19.74px** | **27.26px** |

This replaces the previous ~3.76px inward tolerance. The visible body and control placement/size are unchanged. On the tested 84px phone/tablet control, center radii are **21.84px mouse / 21px touch**, with outer radii **51.24px / 57.96px**. Projected body radius there is about 33.4px.

## Rendering approach

The official Starter Blue Sphere is the primary reference: saturated blue, dark indigo ink, curved pale-blue highlights, a small four-point surface star and a broad cyan orbit.

`continuous/ToonSphere.luau` authors four native MeshParts through EditableMesh:

1. **ToonBody:** a smooth UV sphere with authored blue vertex shading. A subdivided curved highlight cap and star detail are geometry within this same mesh. They conform to the surface, participate in depth and rotate with the sphere. The old white UI pearl overlay is removed.
2. **IndigoSilhouette:** an inward-facing hull, giving the body a defined dark indigo contour without increasing its original radius.
3. **CyanOrbit:** a shaded thick torus. Its front crosses the lower hemisphere, closer to the official artwork. Real depth testing supplies front/rear occlusion.
4. **OrbitInk:** a restrained indigo hull around the torus.

The body ink radius remains 1 unit; the colored body radius is .965. Orbit centerline radius is 1.14, cyan tube radius .095 and ink tube radius .12. Its outer envelope is 1.26 versus the previous 1.2575, a difference below .2%. This gives substantial thickness within essentially the existing visual envelope. The four meshes total **13,824 triangles** and are built once per client, then shared through cached templates. No mesh generation runs per frame. Other skins' geometry, colors, materials and idle lighting are unchanged.

Controlled ViewportFrame lighting supplements the authored colors. No level lighting, environment materials or world geometry changed. The renderer remains a genuine rotating 3D control, with the existing model pivot driven by the unchanged rotation frame.

For the default blue sphere, circular hover/drag emphasizes the existing 3D silhouette in cyan. There is no detached UI helper circle; idle uses only the object's indigo ink. Center hover subtly increases body illumination. Active circular feedback remains until release even when the pointer enters the center. Pointer captions remain removed; essential existing gamepad guidance remains.

## Verification

- **Eight native mouse captures inside the visible body:** cardinal and diagonal points around .60R, approximately 28.2px from center and **9.4px inside the visible edge**. All selected Rim and received server holding acknowledgements with advancing sequences and no rejection. Coordinates/results are recorded in the raw evidence.
- **Native horizontal, vertical and inward circular drags:** Center/Center/Rim respectively, accepted by the server with changing rotation frames. Circular selection remained Rim after moving to the center.
- **55 controlled assertions:** updated mouse/touch boundaries; six actual Navigator Begin/drag paths; circular starts at .60R; center/rim mode locking while crossing regions; unchanged Camera.drag output; Begin/End packet lifecycle; removed pointer captions; common classifier checks against all 13 catalogue entries. Touch paths set the production touch flag; these are simulated, not physical touch events.
- **Gamepad:** native Y selected the sphere and retained the existing right-stick/Back guidance. Native B exited focus. Analog rate/deadzone/input code is unchanged; physical stick feel was not tested.
- **Native UI priority:** with the actual Roblox menu open, clicking the sphere region left server holding false. The same check with Shop open left holding false. The outward listener still rejects processed input, text focus and disabled/hidden controls.
- **Mobile clearance:** both phone landscapes and tablet retain the 84px responsive control. Phone touch outer radius is 57.96px; nearest jump-button edge is 107.03px from center. Tablet jump clearance is 383.53px from center. Joystick regions are clear as well. The enlarged inward region adds no new overlap.
- **Visual review:** [94px and enlarged 188px comparison](evidence/PP-SPHERE-002/comparison.jpg), [gameplay idle](evidence/PP-SPHERE-002/idle-gameplay.jpg), [center hover](evidence/PP-SPHERE-002/hover-center.jpg), [inward circular hover](evidence/PP-SPHERE-002/hover-inward.jpg), [active circular after moving inward](evidence/PP-SPHERE-002/active-inward.jpg), [phone left](evidence/PP-SPHERE-002/phone-left.jpg), [phone right](evidence/PP-SPHERE-002/phone-right.jpg), [tablet](evidence/PP-SPHERE-002/tablet.jpg). The comparison uses the actual old/new renderer factories, not static artwork substituted for the control.
- Runtime mesh creation succeeded in Studio without visual fallback. Join remained readiness-gated at ~5.08s in the final rendering session. Rojo build and Git whitespace checks pass. No new production script errors remained; existing plugin/legacy asset warnings persist.

[Raw checks](evidence/PP-SPHERE-002/checks.results.json) · [Screenshot index](evidence/PP-SPHERE-002/SCREENSHOTS.md).

## API dependency and exact optional asset requirements

No new uploaded assets or fabricated IDs are used. The development implementation uses `Content.fromObject(EditableMesh)` and `AssetService:CreateMeshPartAsync`. Roblox documents that published use requires enabling Mesh/Image APIs, and device editable-memory budgets apply. [Roblox EditableMesh documentation](https://create.roblox.com/docs/reference/engine/classes/EditableMesh). This task did **not** change the experience security setting or verify published eligibility.

**Release condition:** confirm Mesh/Image API availability on the intended experience/devices before publishing. If creation fails, gameplay falls back to the prior functional sphere and exposes `SphereMeshFallback` for diagnosis; that fallback does not provide the new visual quality. Physical-device performance and memory budgets remain unverified.

If runtime mesh APIs are unsuitable, the alternative requires **four approved baked mesh assets**, matching the four parts above, with origin-centered pivots, smooth normals, the stated dimensions and reversed winding for the two ink hulls. Bake the authored surface colors/highlights/star into a **1024×1024 opaque body diffuse map**, and torus shading into a **512×512 opaque orbit diffuse map**. Preserve the geometry's UV seams, indigo hull colors and front/rear occlusion. Those assets would need authenticated upload and verified content IDs through the approved workflow. No such IDs are assumed here.

Physical touch/multitouch, physical analog gamepad, low-end GPU behavior and real multiplayer handoffs were not tested in this pass. Rotation equations, sensitivity, gravity, server permissions/protocol, progression, scoring, persistence, tutorials, official image mappings and native controls remain unchanged.
