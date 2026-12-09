# PP-SPHERE-010 — Singularity final polish and integration

**Saved to the main development place as cloud version 560. Not published.** The approved PP-SPHERE-009 black-hole prototype is now integrated into the normal gameplay and collection renderer. Other skins were not redesigned.

[Clean actual Nexus HUD](evidence/PP-SPHERE-010/nexus-clean-startup.jpg) · [Actual collection preview](evidence/PP-SPHERE-010/collection-final.jpg) · [Approved foundation and resolution comparison](evidence/PP-SPHERE-010/texture-comparison.jpg)

## Visual result

The midnight-violet glass has a richer rear tint, a stronger blue-violet rim, a brighter reflection map and a smaller, defined curved white highlight. The orbital band has a broad flat face, thin sides and narrow colored bevels. The circular ornament is **12% smaller**, with a violet inner lip and two distinct bezel edges. Star centers and their inner faces are subtly brighter.

The approved black-hole artwork, energy colors, central proportions and interior locations are retained. The official collection icon, the PP-SPHERE-009 source images and the earlier golden-core galaxy are unchanged.

[Bright Level 1 / 94 UI-pixel host](evidence/PP-SPHERE-010/level1-bright.jpg) · [Level 9 / desktop](evidence/PP-SPHERE-010/level9-desktop.jpg) · [Level 9 / 84 UI-pixel mobile host](evidence/PP-SPHERE-010/level9-mobile.jpg)

[Mobile collection / Low Effects](evidence/PP-SPHERE-010/collection-mobile-low.jpg) · [Reduced Motion / mobile](evidence/PP-SPHERE-010/mobile-reduced.jpg) · [Low Effects / graphics 1 / Nexus](evidence/PP-SPHERE-010/nexus-low-effects-graphics1.jpg)

The actual gameplay hosts measured **94 × 94** on desktop and **84 × 84** in the iPhone 13 landscape simulator. The passive viewport expands to 142% with camera distance 6 and compensating FOV; the sphere projection, host placement and input boundaries stay unchanged. Captures include Studio/Windows scaling, so screenshot pixels are not the same as Roblox UI pixels.

## Actual-game motion recordings

- [Nexus / mobile rotation and reversals](evidence/PP-SPHERE-010/nexus-mobile-rotation.mp4)
- [Bright Level 1 / rotation, reversals and recovery](evidence/PP-SPHERE-010/level1-bright-rotation.mp4)
- [Level 9 / desktop held-shell recovery](evidence/PP-SPHERE-010/level9-desktop-rotation-recovery.mp4)
- [Level 9 / mobile midnight lighting test](evidence/PP-SPHERE-010/level9-midnight-mobile-rotation.mp4)
- [Nexus / idle energy and orbital motion](evidence/PP-SPHERE-010/nexus-idle.mp4)

These use the **actual game navigator's begin/drag/finish path**, normal client/server sphere packets, room/camera response and HUD. The level recordings temporarily anchor the character to prevent falls during held-orientation inspection; the original unanchored state is restored. The Nexus mobile recording uses ordinary character physics. The traces rotate continuously, reverse rapidly after nine seconds, release after thirteen seconds and then allow upright recovery. Deterministic renderer tests additionally cover mixed X/Y/Z rotation at 30, 60 and 144 Hz.

The [two release samples](evidence/PP-SPHERE-010/release-held.json) contain exactly the same held gameplay frame, with zero settled interior tilt while the accretion phase continues. The ornament and ribbon share one orbit frame throughout rotation.

All current registered levels use daytime environment profiles. The dark-condition check uses actual Level 9 with **temporary client ClockTime=0**, rather than adding or saving a night level. Global shadow-free lighting remains enabled as specified, and ClockTime is restored. [Midnight test still](evidence/PP-SPHERE-010/level9-midnight-test.jpg). The sky remains affected by the existing blue atmosphere, so this is a dark-surface/lighting test, not a claim of a shipped black-sky level. All recordings completed without reported capture drops.

## Implementation and loading

[SingularitySphere](src/continuous/SingularitySphere.luau) authors the meshes and coordinates the three frames. The existing **EncapsulatedInterior** module is unchanged, including the critically damped axis-angle following, continuous rotation and upright recovery. Energy swirl, star displacement and bounded orbital wobble preserve the PP-SPHERE-009 behavior.

ToonSphere continues to own mesh authoring, shared templates, allocation cleanup, reference counts and four inactive cached entries. The normal Renderer and Navigator continue to own the gameplay host and asynchronous replacement. Collection previews use the same renderer and their existing generation cancellation and close/release path.

A coalesced, bounded raw-image readiness check runs before authoring. On unavailable images or mesh failure, a texture-free violet accretion ring, dark horizon and four-point stars remain available for a standalone preview. Gameplay **retains its previous working renderer**, records the load error and retries after a five-second cooldown. A failed obsolete request cannot abandon a newer requested skin. No yielding asset work runs in the input handler or paint loop.

Roblox streams processed SurfaceAppearance packs separately. [ContentProvider preload does not certify SurfaceAppearance readiness](https://create.roblox.com/docs/reference/engine/classes/ContentProvider), and SurfaceAppearance exposes no public loaded-state flag for that pack. Raw probes succeeded and the actual mapped meshes were inspected in a fresh game session, but a device-specific processed-pack delay can still briefly affect appearance. No arbitrary wait is presented as proof of readiness.

## Texture selection and permissions

The comparison uses the same final geometry at **1254, 768, 512 and 384 pixels**, plus the approved 009 reference, at 168, 94 and 84 UI-pixel hosts. **512px** preserves the HUD identity and collection-preview definition with headroom over 384px. The approved images were resized with alpha-preserving Lanczos filtering; no new black-hole painting or color replacement was generated.

| Production image | Asset ID | PNG size |
| --- | --- | --- |
| Accretion / 512 × 512 | 134187332225528 | 258,767 bytes |
| Curved reflections / 512 × 512 | 85622929203350 | 189,591 bytes |

Both are **Approved, Active, revision 1**, owned by user 3165332375. With your explicit approval, Roblox granted **Use** to development universe **10772215833** for both IDs: HTTP 200, both success IDs, no errors. No edit grant or game publication was performed. [Grant receipt](evidence/PP-SPHERE-010/permission-grant.txt).

The selected PNGs total **448,358 bytes**, compared with 2,492,593 bytes for the originals. Raw RGBA pixels fall from about **12 MiB to 2 MiB**, an **83.3% reduction** before mipmaps; this is a pixel-budget estimate, not a measured GPU allocation. [Manifest with candidate IDs, sizes and hashes](assets/singularity-final/manifest.json).

Raw image probes for both selected IDs returned Success in the development universe. A fresh startup without QA hooks mounted the normal Singularity renderer and loaded both maps. A fresh non-owning physical-device client was not available; the successful universe grant is recorded separately from owner-session load observations.

## Geometry and performance

| Rendering state | Visible MeshParts | Visible authored triangles | Resident parts / triangles |
| --- | ---: | ---: | ---: |
| Approved 009 reference | 9 | 15,712 | 9 / 15,712 |
| Final / Full Effects | 10 | 7,728 | 12 / 9,328 |
| Final / Low Effects | 7 | 4,704 | 12 / 9,328 |
| Saved version 555 baseline | 10 | 16,552 | 10 / 16,552 |

Full visible triangles decrease **50.8%** from 009. Low Effects hides the extra shell, rim and highlight geometry and substitutes simpler accretion and ribbon/bezel meshes, reducing visible triangles another **39.1%** and visible parts from ten to seven. Ambient phases also freeze. Hidden alternatives remain resident to make preference changes immediate and avoid asynchronous allocation during play; Low Effects does not reduce texture memory.

The actual-game benchmark interleaves saved-555 and final renderers, reverses their order, holds the same Nexus camera and host, and samples 90 frames after warm-up in each block. The live HUD is hidden for the isolated sphere sample. The world and avatars still contribute to every result.

| Studio condition | Saved-555 frame median | Final frame median | Final frame P95 |
| --- | --- | --- | --- |
| Desktop / graphics 1 | 16.57–16.61 ms | 16.64–16.73 ms | 17.92–17.99 ms |
| Desktop / graphics 21 | 25.66–25.98 ms | 23.24–24.00 ms | 27.06–27.26 ms |
| Mobile landscape simulation / graphics 1 | 16.54–16.74 ms | 16.72 ms | 17.75–17.84 ms |
| Mobile landscape simulation / graphics 21 | 21.00–21.27 ms | 18.01–18.34 ms | 20.61–21.14 ms |

Final cosmetic paint medians were approximately **0.068–0.098 ms**; the largest measured P95 was **0.269 ms** in the first low-graphics block. Warm construction measured about **1.14–2.35 ms**; the first measured final template build took **564 ms**. Texture readiness can add network delay on a genuinely uncached client.

These are host-computer Studio results, **not physical-phone GPU or thermal measurements**. High-quality whole-game frames still exceed 16.7 ms. Frame differences do not prove that geometry alone caused the improvement. SceneAnalysisService's world composition query did not account for these GUI meshes, so no ViewportFrame draw-call reduction is claimed.

[Desktop data](evidence/PP-SPHERE-010/performance-desktop.json) · [Mobile simulation data](evidence/PP-SPHERE-010/performance-mobile.json)

## Verification and preservation

- **5,884 integrated checks:** shared caching, independent state, mixed-axis continuity, held-shell recovery, attached orbit, contained passive geometry, preference behavior, real invalid-image fallback, retained previous renderer and bounded retry.
- **17 other official skins:** exact part names/cardinality, size, initial CFrame, color, transparency and authored triangle counts match the pre-integration renderer; preference layers remain present.
- **69 existing control checks**, **41 ownership/policy checks**, and **73 isolated commerce checks** passed.
- Existing collection lifecycle checks passed for nonblocking queueing, latest-request wins, close during loading and preview release.
- Native server-authorized switching passed for Starter Blue, Cyber Core, Royal Amethyst and Singularity, with one gameplay viewport. Initial unpaced requests were throttled by the existing operations rate limit; paced normal requests passed.
- A separate delayed-failure check confirms that a newer skin replaces an obsolete failed load without waiting for another request.
- All **143 mapped sources match Studio**, including restored original ClientMain and ServerMain without test hooks.
- Official artwork, catalogue keys, Singularity pass **2105735275**, prices, entitlement logic, camera, gravity and input math were not modified. EncapsulatedInterior retains SHA-256 E8F653B62F14D27DC27135B3DD99AC78A602E62C604AE99B4CD4585BF9A033DF.

[Integration results](evidence/PP-SPHERE-010/integration.json) · [Input](evidence/PP-SPHERE-010/input.json) · [Policy](evidence/PP-SPHERE-010/policy.json) · [Commerce](evidence/PP-SPHERE-010/pass-regression.json) · [Fresh startup](evidence/PP-SPHERE-010/fresh-startup.json) · [Source audit](evidence/PP-SPHERE-010/source-audit.json)

## Remaining limitations and saved state

The glass uses authored view-relative reflections, not optical refraction, caustics or environment ray tracing. Accretion is a texture on a closed flattened spatial volume, not volumetric fluid; it becomes thin edge-on. Stars can become edge-on or occluded. Alpha sorting and rear absorption can still flatten some bright-background views, and graphics 1 loses small edge detail. No exterior particles, world lights or bloom were added by this skin; existing avatar effects visible in gameplay captures belong to the game.

Native mouse/touch hardware, gamepad activation, fresh multiplayer clients, production networking, low-end-device memory limits and physical-phone sustained performance were not certified. Input-region/math regression tests include simulated mouse and touch, and the recordings use the existing game navigator rather than a new gesture implementation.

Temporary hooks, baseline copies, failure fixtures, character anchoring, midnight lighting and the asset server were removed or restored. Studio is stopped in Manual profile with the original edit camera and default device viewport. Automatic graphics was restored after command instrumentation; a deferred observation verified the setting between tool calls.

[Save receipt: development version 560](evidence/PP-SPHERE-010/save-result.json) · [Full summary](evidence/PP-SPHERE-010/summary.json) · [Rojo build artifact](artifacts/singularity-final-integration.rbxlx)

No publish was performed. Review the integrated Singularity before expanding this visual treatment to another skin.
