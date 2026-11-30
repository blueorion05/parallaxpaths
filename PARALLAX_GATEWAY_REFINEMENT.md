PP-PORTAL-002 - Parallax Gateway luminosity refinement

Implemented 29 November 2026, continuing development version322 in main place127176765363804. **Saved as development version325, not published.**

## Changes

`src/Gateway.luau` now supplies a version2 field following the existing arch's straight sides and curved crown. It replaces the ellipsoid with two opaque, noncolliding Neon contour layers: a nearly white core and warm golden edge. The field reaches from the foundation into the underside of the existing inner frame. Its 96 static strips are not animated or sent across the network every frame.

`Gateway.refine(existingGateway)` replaces only the field and version attribute. This was used on all eight installed gateways. Existing architectural instances were retained. `Gateway.build` calls the same refinement for future portals; theme materials and decorations remain available.

`src/GatewayEffects.luau` adds gold-white sparkles around the outer arch and columns, upward drift, occasional small outward emissions, soft localized glow sprites, a gentle arch light and a wider translucent ground halo. The geometric platform insignia remains unobscured. The existing slow ribbons are positioned in front of the luminous surface with warm gold coloring; they intentionally remain faint against the intense white core. Light pulses remain slow and subtle. Glow uses native textures, local particles and shadowless point lights rather than changes to shared Lighting or reliance on Bloom.

The original ambience, its distance/volume behavior, the single completion audio cue, completion confirmation path, ring duration, rewards, progression and transition timers were not edited. Local coordinates continue to define the particles, lights, ribbons and ground rings, including on sideways/diagonal portals. Low quality and reduced motion stop the animated effects; the static luminous opening remains. Continuous particles stop beyond65 studs and animation/lights beyond110. Existing particles fade out naturally after culling.

## Modified files for this refinement

- `src/Gateway.luau`
- `src/GatewayEffects.luau`
- `tests/GatewayEffects.client.studio.luau`: additionally checks all new sparkle/glow emitters and the arch light respect preferences/culling.
- `tests/GatewayRefinement.studio.luau`: architectural preservation and opening coverage.
- `AGENTS.md`, this report and `evidence/PP-PORTAL-002/`.

Level builders, goal triggers, server completion/reward/progression code and audio configuration have no additional changes in PP-PORTAL-002. The earlier PP-PORTAL-001 working-tree changes remain in place.

## Actual visual inspection

Close and distant upright Level8 views were inspected, as were close wall-mounted Level2 and Level3 portals and an unobstructed distant Level2 view. Close-view tuning increased particle size and moved sources outside the bright inner frame so they remain visible. Darker warm ribbon coloring complements the white core. A real close Level2 view was also checked with Bloom disabled, confirming localized luminosity and glow remain visible. Shared Lighting was never changed in Edit; the temporary client inspection setting was discarded with the test session.

An initial straight distant Level2 camera was behind existing geometry. The final distant view uses a lateral offset to see the gateway without changing the level. The saved images use temporary inspection cameras, not new gameplay camera behavior.

- [Upright close](evidence/PP-PORTAL-002/upright-close.jpg)
- [Upright distant](evidence/PP-PORTAL-002/upright-distant.jpg)
- [Sideways close, Level3](evidence/PP-PORTAL-002/sideways-close.jpg)
- [Sideways distant, Level2](evidence/PP-PORTAL-002/sideways-distant.jpg)

## Verified results

- All eight portals retain all178 existing non-field BaseParts with their transforms, dimensions, colors, materials, transparency and collision/touch/query flags. This includes all approved architecture, insignia and trim. The recovery snapshot is retained at `ServerStorage.ParallaxBeforePortal002`.
- All215 sampled points per portal inside the existing inner opening are covered by the new field; visual inspection confirms the previous oblong gaps are gone. Field parts are anchored, noncolliding, nontouching and nonquerying.
- A real Level2 physics traversal rotated gravity90 degrees, landed on the wall and walked to server-confirmed completion. No teleport, jump or injected completion was used. The real server confirmation activated all24 completion-ring beams. This used the existing ephemeral no-grant target mode.
- Near animation, reduced motion, low quality, distance culling, completion-ring expiry and complete attachment cleanup pass. The additional emitters are included in these checks.
- The final120-step client probe averaged **0.155 milliseconds per controller update** for one nearby gateway on this Studio machine, versus approximately0.095 in PP-PORTAL-001. This measures CPU property/animation work, not GPU rendering, total frame rate or asset loading. The controller still caps updates at30 Hz.
- The new field adds95 static BaseParts per portal relative to the old single veil. The new local sparkle/glow sources and halo add rendering cost. Particle rates are bounded and distance culled; no animated field geometry is replicated from the server.
- A fresh future-builder invocation produced GatewayVersion2 and the96-part contour field.
- Rojo build and `git diff --check` pass. Sources are synchronized at their existing Rojo-mapped Studio paths.

Machine-readable evidence: `architecture-and-coverage.json`, `effects.json`, and `sideways-completion.json` in the evidence directory.

## Remaining limitations

Physical phone/tablet/gamepad viewing, low-end GPU/frame-time profiling, and fresh two-client Watch/Drive testing remain outstanding. The intense core intentionally obscures the scene behind it and makes ribbons faint at some phases/views; it remains physically traversable. The curved contour is a fine segmented approximation of the existing segmented arch, not a custom uploaded mesh. Particle placement and glow can look different with device quality/exposure settings, so hardware review remains useful.

Only Level2's real completion traversal was repeated for this cosmetic follow-up; the full catalogue traversal results remain those recorded for PP-PORTAL-001. Persistent data was not written or reset for testing. Manual Studio progression is restored; temporary fixture attributes, probes and inspection cameras are removed. No publication, commerce actions or live-data access.
