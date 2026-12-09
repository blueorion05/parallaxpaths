# PP-SPHERE-009 — Singularity identity restoration

**Single local prototype, pending visual approval. Development version 555 is unchanged. No development-place save or game publish was performed.**

Variant B supplies the dark rear glass foundation. Singularity now contains a black hole with violet, magenta and white accretion energy, four large four-point stars at separate depths, a lavender orbital band and an attached circular black-hole ornament. The official icon and the earlier golden-core galaxy assets are unchanged. The golden galaxy is not referenced by this prototype.

[Bright official-icon comparison](evidence/PP-SPHERE-009/bright-front.jpg) · [Dark comparison](evidence/PP-SPHERE-009/dark-front.jpg)

Both boards include enlarged inspection, a **94 × 94 desktop host** and an **84 × 84 mobile host**, beside the official artwork at matching host sizes. These are Roblox engine captures of the local review rig, not generated concept mockups. Host AbsoluteSize was verified. Windows capture scaling is 125%; image pixels should not be mistaken for UI pixels or a physical-phone test. The enlarged host measured 281 UI pixels in this window. Full production gameplay HUD context is not installed in the isolated place.

[Front](evidence/PP-SPHERE-009/bright-front.jpg) · [Side](evidence/PP-SPHERE-009/side.jpg) · [Top](evidence/PP-SPHERE-009/top.jpg) · [Angled](evidence/PP-SPHERE-009/angled.jpg)

[Dark rotation, reversal and recovery — 20 s](evidence/PP-SPHERE-009/dark-rotation-recovery.mp4) · [Bright rotation, reversal and recovery — 20 s](evidence/PP-SPHERE-009/bright-rotation-recovery.mp4) · [Idle swirl and subtle orbit — 10 s](evidence/PP-SPHERE-009/idle-motion.mp4)

The rotation traces perform two complete turns around X, then Y, then Z, rapid mixed-axis reversals, and finally hold the shell rotated while the contents recover upright. All three recordings completed with no capture-drop warnings. Sampled recording frames confirm the ring changes orientation while the interior recovers. Some recorded frames crop the title slightly; the sphere remains visible.

## Rendering and motion

The renderer uses nine passive MeshParts and two authored transparent images. The accretion image maps to a **closed oblate volume inside the glass**, with a separate dark event-horizon ellipsoid. It never maps to the outer shell. Raised four-point stars occupy different interior depths. A front reflection hemisphere, a rear absorption hemisphere and a narrow colored rim provide the curved glass cues without exterior particles, added world lights or bloom.

The existing production **EncapsulatedInterior module is reused unchanged**. Its bounded incremental axis-angle spring follows angular velocity and analytically damps back to its natural orientation. The review renderer never writes gameplay rotation.

- **Shell:** the Body frame copies the supplied input CFrame immediately. Polished highlights remain view-relative.
- **Interior:** damped following and upright recovery stay independent of the shell. The accretion volume swirls at about 0.345 radians/second including the retained natural-axis phase. Stars have only a small ambient displacement.
- **Orbit:** the band, mounting collar, bezel and black pupil share one Orbit frame. This copies shell rotation plus a slow bounded wobble, at most about 2 degrees yaw and 0.86 degrees pitch. The ornament cannot drift away from its mounting frame.

All interior geometry stays inside radius 0.90224 before a maximum 0.006 star displacement, leaving at least **0.0567 units** before the 0.965 glass radius. The outer ornament reaches radius 1.49994 and fits the passive 142% viewport. Camera distance remains 6 with the compensating field of view; the input hosts are not enlarged.

[Reduced Motion](evidence/PP-SPHERE-009/reduced-motion.jpg) · [Low Effects](evidence/PP-SPHERE-009/low-effects.jpg) · [Low Effects at graphics 1](evidence/PP-SPHERE-009/low-effects-graphics1.jpg)

Reduced Motion freezes ambient phases and holds the interior upright while shell and ring retain input response. Low Effects freezes ambient energy, star and orbital phases while retaining the established damped input response. Both retain the static black-hole, ring, node, reflections and stars. Low Effects currently keeps the same geometry and texture fill; it saves cosmetic animation work, not triangle count.

## Assets and readiness

| Asset | Roblox image ID | Source |
| --- | --- | --- |
| Black-hole accretion, native alpha | 126458981980844 | [accretion.png](assets/singularity-identity-review/accretion.png), 1254 × 1254 |
| Rounded glass reflections and rim, native alpha | 84604195115366 | [reflections.png](assets/singularity-identity-review/reflections.png), 1254 × 1254 |
| Unchanged official icon | 92893595575665 | [Singularity.png](assets/sphere-collection/Singularity.png) |

ImageGen created the two new assets using the official icon as reference. Exact prompts, hashes, source sizes and moderation results are in the [asset manifest](assets/singularity-identity-review/manifest.json). Both new images are **Active, Approved, revision 1**, owned by user 3165332375. Uploading these image assets did not publish the game.

Visible ImageLabel readiness probes reported **Success and IsLoaded=true for all three image IDs**. The final console had no new map-load errors. Initial preparation did produce processed texture representation warnings; these were absent in the final run. Raw-image readiness does not certify a SurfaceAppearance texture pack: [ContentProvider preload does not support SurfaceAppearance](https://create.roblox.com/docs/reference/engine/classes/ContentProvider). The actual mapped meshes were inspected separately. User-owned textures loaded in this local owner session; group-universe and non-owning-client rights remain uncertified.

SurfaceAppearance templates are authored in Edit and cloned onto meshes, preserving native alpha. The previous asset-URI limitation in CreateSurfaceAppearanceAsync is avoided. The renderer caches mesh contents and templates across its local instances. The full first board, including image preload, mesh authoring and three instances, took **4.69 seconds**; warm clones measured 0.71–1.61 ms. This is a review implementation. Production installation still needs the established previous-renderer, stale-request and failure/fallback lifecycle.

The new PNGs total **2.49 MB** on disk, with about **12 MiB** of uncompressed RGBA pixels before mipmaps, not a measured GPU allocation. Lower asset resolutions should be evaluated only after visual selection.

## Verification and performance

**11,754 checks passed** across 30, 60 and 144 Hz traces: immediate shell response, shell-relative orbit, attached ornament, bounded all-axis motion, held-shell recovery, input preservation, preference behavior and passive contained geometry. Maximum observed tilt was 0.55696 radians; residual tilt after four seconds of held input was below 2.24e-13 radians.

All **142 mapped main-place sources still match Studio**. No production renderer, gameplay, input region, camera, gravity, ownership key, price or other skin was edited. The shared motion module retains SHA-256 E8F653B62F14D27DC27135B3DD99AC78A602E62C604AE99B4CD4585BF9A033DF.

| Local Studio measurement | Result |
| --- | --- |
| Authored geometry per instance | 9 MeshParts; 8,811 vertices; 15,712 triangles |
| Frame median across paired blocks | 16.50–16.70 ms |
| Frame P95 across paired blocks | 17.53–18.94 ms |
| Cosmetic paint median | 0.063–0.087 ms |
| Largest paint P95 | 0.161 ms |
| Warm instance construction | 0.71–1.61 ms |

Measurements use one visible 84 or 94 UI-pixel renderer, graphics 1 and 21, with two reversed size/quality orders and 90 measured frames per block after warm-up. The comparison board is hidden but its three models continue their normal updates. These host-computer Studio timings are frame-cap limited and **do not establish mobile or production performance**. Draw calls, GPU fill, texture memory, thermal behavior and physical phones were not certified. Geometry is heavier than Variant B's 7,376 triangles, but below rejected PP-SPHERE-007's 16,552. Alpha fill and texture loading remain material costs.

[Validation](evidence/PP-SPHERE-009/validation.json) · [Performance](evidence/PP-SPHERE-009/performance.json) · [Readiness](evidence/PP-SPHERE-009/asset-readiness.json) · [Main-source audit](evidence/PP-SPHERE-009/main-source-audit.json) · [Machine-readable summary](evidence/PP-SPHERE-009/summary.json)

## Limitations and deviations for approval

- ViewportFrame does not provide the concept's optical refraction, caustics, spectral dispersion, environment-matched reflections or post-process bloom. Glass highlights are authored and view-relative.
- The accretion pattern is textured spatial geometry, not volumetric fluid simulation. It becomes thin when viewed edge-on; the front ellipse and swirl are an approximation of the icon's asymmetric energy flow.
- The band is rounder and more evenly lit than the official broad, faceted ribbon. Its raised node uses a short mounting collar, visible from the side. The ring and node can turn away or occlude the black hole during all-axis input.
- The reflection is softer and the rear glass less detailed than the official art. Dark rear absorption can look flatter or less saturated against a bright background, and alpha sorting can expose dark bands behind the contents. There is no order-independent transparency guarantee.
- Four main stars carry the silhouette; micro-stars are deliberately sparse. Some points disappear edge-on. Lowest graphics adds stair-stepping and loses small detail.
- The isolated rig proves size, local rendering and cosmetic state behavior. Full native gameplay gestures, collection lifecycle, production asset rights, multiplayer and physical-device GPU/input behavior have not been rerun for this unapproved prototype.

## Local review files and gate

[Openable local review place](artifacts/singularity-identity-review.rbxlx) · [Rojo project](prototypes/singularity-identity/review.project.json) · [Renderer](prototypes/singularity-identity/Renderer.luau) · [Review harness](prototypes/singularity-identity/Review.client.luau)

Open the **new identity review file** and press Play. B changes the backdrop, M runs the rotation/recovery trace, I returns to idle, R toggles Reduced Motion and L toggles Low Effects. Drag the enlarged sphere for manual review. These bindings belong only to the isolated review harness.

Both Studio sessions were stopped and Automatic graphics restored. The temporary asset server was stopped. The previous PP-SPHERE-008 review file and its golden-core galaxy remain unchanged. No cloud version was created; the development save remains **555**. Visual approval is required before production integration, a new development save, or work on any other skin.
