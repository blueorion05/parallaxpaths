# PP-SPHERE-007 — Living Glass Marble prototype

Singularity alone uses a transparent marble with a miniature three-dimensional spiral galaxy. Other sphere definitions, ownership keys, prices, controls, hit regions, gameplay rotation, gravity and camera policy remain unchanged. This is a visual prototype awaiting approval. Do not publish or expand it to other skins.

`LivingGlassSphere` authors the vessel, curved reflections, rear absorption tint, core, four volumetric spiral dust bands and three spatial star batches. The rear tint preserves contrast against bright game and collection backgrounds while remaining translucent. There are no galaxy decals, exterior particles, new lights or uploaded assets. Procedural mesh contents use the established EditableMesh → compact content workflow and retain the existing cache and mesh-denial fallback. New persistent mesh/image asset IDs: **none**. Existing official collection artwork and game pass **2105735275** remain unchanged.

`EncapsulatedInterior` supplies reusable `Interior` and `InteriorDust` reference frames. It derives world-space angular velocity from incremental CFrame axis-angle differences, drives a bounded rotation-vector target and uses the analytical critically damped spring solution. No Euler decomposition or accumulated shell angle is used. Cosmetic tilt is bounded away from the pi branch cut; holding the shell in any orientation lets the interior recover independently. A separate modulo phase supplies slow natural-axis rotation and differential dust drift. Recovery renders at input cadence; calm idle updates are capped at 30 Hz. Reduced Motion freezes the interior upright while player rotation remains active; Low Effects stops ambient rotation and retains responsive damped following.

`ToonSphere` mounts the interior beside the rotating shell and skips Singularity's old opaque silhouette, orbit and exterior effects. Only Singularity opts into normal sharing for generated vertices. `Renderer` retains its projection, camera, host and input policy, with a transparent contained-core fallback when mesh allocation is denied. `default.project.json` maps the two new modules.

The optimized model authors **16,552 triangles in 10 MeshParts**, compared with **6,992 in 9** previously. It shares star vertices and uses small closed tetrahedra for subpixel stars. Every galaxy point stays within radius **0.820626**, leaving at least **0.144374** units before the 0.965 shell under any orientation. Runtime contents are shared between HUD and preview, with independent per-instance motion state. The existing four-inactive-skin cache, asynchronous replacement, stale preview cancellation and previous-control retention remain in place.

Roblox's [ViewportFrame](https://create.roblox.com/docs/reference/engine/classes/ViewportFrame) renders Glass/Neon at its lowest material quality and lacks post-processing. The result uses authored curved reflection geometry and translucent surfaces, without true optical refraction, ray-traced reflections, caustics or spectral bloom. The concept's photographic glow is simplified. Tiny stars merge at normal HUD size; the translucent rear tint deliberately allows some bright scene color through. Native collection cards retain the original official image, while the interactive preview shows the new marble.

The evidence directory contains the final inspection views, actual HUD and collection captures, motion recordings, deterministic validation, integration/policy/input results, performance samples and source audit. Studio emulation evaluates layouts and host-computer timing; it does not measure a physical phone GPU, thermal throttling, memory pressure or physical touch input.

Verification passed 20,923 deterministic spring/geometry checks, 253 integration checks including exact mesh-property preservation for the other 17 skins and forced allocation denial, 69 current gesture/input checks and 41 server policy checks. Preview lifecycle checks covered close during loading, stale requests and release on close. Generated mesh backing released to zero editable meshes in the isolated integration test.

The deterministic motion trace covers X/Y/Z mixed rotations, rapid reversals, upright recovery while the shell remains held, a long frame, Reduced Motion and 30/60/144 Hz sampling. Native mouse HUD drags exercise horizontal, vertical and two circular turns through the existing control. These checks do not repeat a full Sync/Duo or physical-device traversal.

Performance uses two interleaved orderings at graphics 1 and 10, 120 sampled frames per block after warm-up, one visible 94 px desktop or 84 px touch host and the same fixed Studio lobby camera. The optimized model increased geometry and one MeshPart. Initial dense construction showed a sizeable rendering penalty; vertex sharing and smaller volumetric star geometry reduced 37,808 triangles to 16,552. The first final desktop baseline block had an unexplained 66.68 ms median; it is retained in `desktop-first-run.json`, and the complete desktop pairing was repeated. No speedup claim is made.

| Studio profile / graphics | Old frame median, ms | Marble frame median, ms | Marble P95, ms |
| --- | --- | --- | --- |
| Desktop / 1 | 16.55–16.67 | 16.62–17.99 | 17.82–21.66 |
| Desktop / 10 | 16.66–16.71 | 16.60–16.90 | 17.88–19.20 |
| iPhone 17 Pro emulation / 1 | 16.38–16.70 | 16.68–16.79 | 17.59–17.87 |
| iPhone 17 Pro emulation / 10 | 16.63–16.68 | 16.57–16.69 | 17.88–17.89 |
| Galaxy A06 emulation / 1 | 16.52–16.65 | 16.72–16.73 | 17.69–20.04 |
| Galaxy A06 emulation / 10 | 16.71–16.74 | 16.52–16.73 | 18.01–18.21 |

The largest final desktop paint P95 was 0.126 ms and the largest iPhone-profile paint P95 was 0.078 ms. Warm mounts were approximately one millisecond; a measured cold marble build took about 1.12 seconds and stays behind the existing asynchronous replacement path. These are host-computer measurements, not physical-mobile performance certification.

iPhone 17 Pro emulation reports 749 × 381, with both landscape orientations inspected. Galaxy A06 emulation reports 705 × 338. Touch hosts remain 84 px; desktop remains 94 px. The sphere clears native jump and movement controls, and low graphics retains the glass rim, core and galaxy. StarterGui remains `LandscapeSensor`. Fine star detail is necessarily subpixel at those sizes.

[Front](evidence/PP-SPHERE-007/front.jpg) · [Side](evidence/PP-SPHERE-007/side.jpg) · [Top](evidence/PP-SPHERE-007/top.jpg) · [Angled](evidence/PP-SPHERE-007/angled.jpg) · [HUD](evidence/PP-SPHERE-007/hud.jpg) · [Collection preview](evidence/PP-SPHERE-007/preview.jpg)

[All-axis rotation and recovery](evidence/PP-SPHERE-007/rotation-recovery.mp4) · [Native HUD rotation](evidence/PP-SPHERE-007/native-hud-rotation.mp4) · [Phone HUD](evidence/PP-SPHERE-007/phone-left-hud.jpg) · [Phone low graphics](evidence/PP-SPHERE-007/phone-right-low.jpg) · [Galaxy A06 HUD](evidence/PP-SPHERE-007/a06-hud.jpg)

The main development place **127176765363804** was saved as **cloud version 555**, unpublished. All **142 mapped sources** match Studio after UTF-8 normalization. Play mode is stopped, temporary fixture instances are absent, Manual profile mode and Automatic graphics are restored, and the edit camera was not changed. The camera/input, physics, entitlement and level sources were not changed by this task. Physical-device GPU/touch, multiplayer Sync/Duo and production conditions remain unverified. Await visual approval before expanding beyond Singularity.
