# PP-SPHERE-013 — Starter Blue and Amber foundations

**Two unapproved local review prototypes. No integration, cloud save or publish. Singularity 562 and all production sphere sources remain unchanged.**

[Open the separate local review place](artifacts/solid-gemstone-review.rbxlx). Press Play to see the icon/current/proposed comparison. The source project is [review.project.json](prototypes/solid-gemstone/review.project.json); the [shared prototype renderer](prototypes/solid-gemstone/Foundations.luau) and [review board](prototypes/solid-gemstone/Review.client.luau) are separate from production.

## Visual comparison

| Skin | Official / current / proposed, including 200px inspection and 94px/84px HUD hosts | Bright background |
| --- | --- | --- |
| Starter Blue | [Dark/front comparison](evidence/PP-SPHERE-013/StarterBlue-front.jpg) | [Bright comparison](evidence/PP-SPHERE-013/StarterBlue-bright.jpg) |
| Amber | [Dark/front comparison](evidence/PP-SPHERE-013/Amber-front.jpg) | [Bright comparison](evidence/PP-SPHERE-013/Amber-bright.jpg) |

These are Roblox engine captures from the separate local place, not generated mockups. UI host sizes are 200, 94 and 84 pixels; Windows/Studio capture scaling applies to the resulting image. The small hosts reproduce the production projection, but are review fixtures rather than the actual gameplay HUD or mobile hardware.

**Starter Blue:** smooth saturated cobalt enamel, a permanently visible closed four-point white star attached to the body, curved view-relative reflection patches, and a cyan beveled ribbon. There are no particles, transparent glass layers or independently oriented contents. The permanent star remains visible in both effects modes and Reduced Motion.

**Amber:** the coarse triangular body becomes smooth honey-orange resin. Full Effects uses a translucent colored outer surface and an opaque smaller colored volume, separated by 0.105 units at their nominal radii. Broad golden/caramel color fields create stylized subsurface depth. The permanent front star is complemented by a complete raised star-shaped orbital ornament with front bevels, side walls and a closed rear pavilion. Ribbon ends terminate beneath the ornament. A very small slow color shift in the depth volume explores internal light movement; it does not add glow, particles or an independent orientation.

### Inspection views

| Skin | Front | Rear | Side | Top | Angled |
| --- | --- | --- | --- | --- | --- |
| Starter Blue | [View](evidence/PP-SPHERE-013/StarterBlue-front.jpg) | [View](evidence/PP-SPHERE-013/StarterBlue-rear.jpg) | [View](evidence/PP-SPHERE-013/StarterBlue-side.jpg) | [View](evidence/PP-SPHERE-013/StarterBlue-top.jpg) | [View](evidence/PP-SPHERE-013/StarterBlue-angled.jpg) |
| Amber | [View](evidence/PP-SPHERE-013/Amber-front.jpg) | [View](evidence/PP-SPHERE-013/Amber-rear.jpg) | [View](evidence/PP-SPHERE-013/Amber-side.jpg) | [View](evidence/PP-SPHERE-013/Amber-top.jpg) | [View](evidence/PP-SPHERE-013/Amber-angled.jpg) |

### Motion and preferences

[Starter Blue continuous rotation](evidence/PP-SPHERE-013/StarterBlue-rotation.mp4) · [Amber continuous rotation](evidence/PP-SPHERE-013/Amber-rotation.mp4)

Each recording performs one complete X turn, then Y, then Z, followed by a brief return to rest. Both completed in about 14.2 seconds without reported capture drops. These are cosmetic input-frame traces; production gestures, networking and gravity are not replaced or exercised by the isolated board.

| Skin | Full | Low Effects | Reduced Motion |
| --- | --- | --- | --- |
| Starter Blue | [Compare](evidence/PP-SPHERE-013/StarterBlue-front.jpg) | [Compare](evidence/PP-SPHERE-013/StarterBlue-low.jpg) | [Compare](evidence/PP-SPHERE-013/StarterBlue-reduced.jpg) |
| Amber | [Compare](evidence/PP-SPHERE-013/Amber-front.jpg) | [Compare](evidence/PP-SPHERE-013/Amber-low.jpg) | [Compare](evidence/PP-SPHERE-013/Amber-reduced.jpg) |

Low Effects uses lower-resolution body/ribbon/reflection meshes, and removes Amber's extra depth layer in favor of an opaque single surface. Permanent identity and complete star ornament remain. Reduced Motion holds Amber's depth light at a constant tint. Shell, ribbon, motif and ornament continue to follow the input frame immediately. Neither skin uses an inertial interior frame.

## Shared foundations and asset requirements

The local module shares a smooth material authoring path, curved reflection-patch authoring, beveled ribbon profiles, closed star/bezel geometry, passive mesh configuration and bounded template caches. Four template variants cover the two skins and two quality levels. Concurrent cold authors coalesce; compact mesh contents are reused. Failed construction cleans partial parts/resources.

The optional async replacement API stages a candidate, checks whether its request is still current, commits only the latest result and retains the previous renderer if construction fails. The actual production lifecycle is deliberately not modified. The review board itself constructs comparison rows as a separate showcase; approval would be followed by normal production integration and its full lifecycle tests.

**No new image or mesh asset uploads were needed for this study.** Broad low-frequency material fields, closed jewelry and curved reflection geometry were authored directly as cached vertex-colored meshes. The existing official icon assets are read-only. No IDs are fabricated, no map permissions changed, and no shine was baked into a body image. This choice is specific to these simple prototypes, not a restriction against asset-backed rendering. A future authored resin albedo/normal study remains possible if this Amber depth treatment is not approved.

Mesh authoring uses the same existing EditableMesh/compact-content workflow as the current collection. No claim is made that new production texture readiness, permissions or raw/processed texture-pack fallback paths were tested: these prototypes introduce no such maps. Production loading and allocation fallback integration remain a later gate.

## Geometry and performance

| Skin/state | Visible MeshParts | Authored triangles | Maximum radius |
| --- | ---: | ---: | ---: |
| Current Starter Blue, audit pose | 4 | 4,544 | — |
| Proposed Starter Blue / Full | 4 | 4,592 | 1.20926 |
| Proposed Starter Blue / Low | 4 | 2,232 | 1.20926 |
| Current Amber, audit pose | 5 | 3,304 | — |
| Proposed Amber / Full | 5 | 5,712 | 1.26931 |
| Proposed Amber / Low | 4 | 2,328 | 1.26931 |

Low geometry falls **51.4% for Starter Blue** and **59.2% for Amber** relative to their new Full variants. Starter Full is approximately 1.1% above its current triangle count. Amber Full is **72.9% above current**, because the smooth shell and depth volume replace a cheap faceted shell. Amber Low is 29.5% below current and removes the extra transparent depth surface. These are explicit quality/cost trade-offs, not a claim that every new variant is cheaper.

Both bounds fit the existing passive expanded viewport. Distance 6 and compensating FOV preserve body projection; the host and input area are not enlarged. The prototype renderer has no entitlement or gameplay dependency.

The local-place benchmark compares current, proposed Full and proposed Low at 94px, 60 measured frames per block after warm-up, two reversed orderings. The hidden comparison board still updates, consistently across blocks.

| Skin/state | Frame median range | Paint median range | Largest frame P95 |
| --- | --- | --- | --- |
| Starter current | 16.55–16.80 ms | 0.049–0.058 ms | 19.44 ms |
| Starter Full | 16.79–16.99 ms | 0.034–0.040 ms | 23.78 ms |
| Starter Low | 16.54–16.62 ms | 0.034–0.044 ms | 18.48 ms |
| Amber current | 16.78–16.85 ms | 0.051–0.052 ms | 18.22 ms |
| Amber Full | 16.82–16.86 ms | 0.037–0.038 ms | 18.07 ms |
| Amber Low | 16.73–16.80 ms | 0.033–0.040 ms | 18.10 ms |

Warm prototype construction measured about **0.42–0.79 ms**. Prototype cold authoring was not separately benchmarked. The first Starter Full block had a larger frame-time tail, so no universal frame-rate improvement is claimed. These are frame-cap-limited host Studio results, not physical-mobile GPU/fill, thermal, memory or production-game measurements. [Raw data](evidence/PP-SPHERE-013/measure.json).

## Checks, limitations and approval gate

**1,496 checks passed**, covering permanent stars, complete all-axis input-frame traces, passive part properties, viewport bounds, Low geometry reduction, removal of the Amber depth layer, Reduced Motion light stability, Full light change, error reporting, previous-renderer retention and stale-candidate disposal. The retention error test uses a deliberately unsupported constructor request; it is not a real device-budget denial. [Results](evidence/PP-SPHERE-013/validate.json).

Fourteen production renderer/catalogue dependencies still match their pre-prototype hashes, including approved Singularity. The main development Studio stayed in Edit; no production code, prices, ownership, controls, camera or gravity was edited. The local Play session was stopped. No development version was saved and nothing was published. [Preservation evidence](evidence/PP-SPHERE-013/source-preservation.json).

Remaining visual limits:

- Reflections are authored view-relative cues, not environment ray tracing or physically accurate enamel response.
- Amber depth is stylized broad golden/caramel fields, not true absorption, subsurface scattering or fluid simulation. Its outer edge can read dark or glass-like against a dark background, and Low Effects has visibly less depth.
- Transparent Amber surfaces can sort differently at some angles. The finished orbital star may be hidden behind the globe from the rear, as physical jewelry would be.
- Small highlights and bevels lose detail at 84px. Full/Low silhouette and permanent motifs are retained, but physical devices and gamepad/native touch controls have not been tested.
- These prototypes have not been integrated with the production navigator or collection menu. No claim of production-ready deployment is made before visual approval and integration testing.

**Visual approval is required before integrating either skin or beginning Jade and Prismatic.**
