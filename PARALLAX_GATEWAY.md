PP-PORTAL-001 - Parallax Gateway

Implemented 29 November 2026 in main development place **127176765363804**.
Saved to Roblox as **development version 322**, unpublished. Manual Studio progression remains enabled. All traversal fixtures were ephemeral; normal Studio progress and production records were not changed.

## Implementation and modified files

- `src/Gateway.luau`: canonical cosmetic builder and idempotent legacy-decoration migration. Sandstone/limestone voussoirs and columns, metallic gold trim, azure panels, engraved accents, diamond crown, translucent golden veil, floating diamond and optional azure/gold activation insignia. Approximately 13.1 studs wide and 14.3 high; opening is over eight studs wide. Every generated part is anchored, noncolliding, nontouching and nonquerying.
- `src/GatewayEffects.luau`: one client controller, 30 Hz maximum animation, three slow energy ribbons, bobbing/rotating diamond, sparse local drifting motes, ground aura and subtle point-light pulse. Animation/lights/ribbons stop beyond 110 studs; continuous motes stop beyond 65; spatial ambience rolls off by 42. Low quality and reduced motion retain a static readable gateway. No shared animation remotes or physics changes.
- `src/Presentation.luau`: controller lifecycle and a completion hook after the existing confirmation/deduplication checks. Existing selected completion cosmetics remain. The portal adds golden motes and a 0.75-second expanding local ground ring. The existing single Complete cue now uses the built-in `rbxasset://sounds/electronicpingshort.wav`; there is no second completion sound player. Ambience uses Creator Store audio 9063726568 at 9% of the user's effects-volume setting.
- All eight `src/levels/` builders (`FirstAlignment`, `RisingPath`, `CelestialRing`, `BrokenAqueduct`, `SealedObservatory`, `CelestialDescent`, `TurningGate`, `FracturedStairway`): use the canonical builder and remove their old independent portal construction. Existing environment reuse remains.
- `default.project.json`: maps both gateway modules to ReplicatedStorage.
- `INSTALL_PARALLAX_GATEWAY.luau`: Edit-only migration of the registered catalogue, retaining a pre-migration template backup at `ServerStorage.ParallaxBeforePortal001`. Never reconstructs installed level geometry.
- `tests/Gateway.studio.luau`, `tests/GatewayEffects.client.studio.luau`: preservation, orientation, idempotence, preferences, culling, burst expiry, cleanup and local CPU probes.
- Existing traversal tests for Levels 1-6 exclude the deliberately animated gateway from their stationary-geometry snapshots. The Turning Gate test compares target-mode completion against its starting completion state, so seeded profiles can be tested without an incorrect assumption that Level7 is unfinished.
- `AGENTS.md`, this report, and `evidence/PP-PORTAL-001/`: maintenance instructions and evidence.

## Reuse and themes

Call `Gateway.install(room, theme)` after creating the authored `GoalPad`, or `Gateway.build(parent, supportFrame, theme)` for a direct cosmetic prefab. The support frame's +Y is the surface normal and -Z is the approach side. The installer uses the complete goal CFrame, including its rotation, and the existing one-stud frame depth offset. It never changes the trigger. All attachment positions, ribbon motion, particle emission, diamond motion and rings use that same local basis.

Theme options are `stoneColor`, `limestoneColor`, `stoneMaterial`, `limestoneMaterial`, `inlayColor`, `platform=false`, and an optional `decorate(model, frame)` callback for additional cosmetic ornaments. Keep decorations noncolliding, nontouching and nonquerying; retain the silhouette, crown and golden effects. The platform is a thin cosmetic inlay, not added support or a gameplay step. Omit it where the authored landing has insufficient space. All eight current landings accommodate it.

Use the existing Presentation confirmation path; touching the visual field never completes a level. Do not add a new completion remote or transition wait.

## Verified results

| Check | Observed result |
| --- | --- |
| Registered catalogue | Levels 1-8 each have exactly one canonical gateway. No additional level registered. |
| Physical preservation | All 138 checked original collision parts and Start/Goal/Fall markers retain their transforms, sizes and collision/touch/query flags. GoalPad references remain in place. |
| Orientation | Level2 local up = world -Z; Level3 = world -X; Level4 retains its diagonal horizontal normal. Upright portals retain +Y. Synthetic ceiling and diagonal bases passed. |
| Repeated installation | One gateway remains after two successive installs. |
| Fresh builders | All eight builders produce a canonical gateway and preserve installed physical geometry. |
| Level1 real traversal | Aligned private support, walked to goal, server clear and normal automatic transition to Level2. Session IQ 100; memory fixture only. |
| Levels2 and3 | Real 90-degree gravity rotations, supported wall landings and walks through their sideways goals; both server-confirmed. No teleports, jumps or completion injection. Hold drift approximately 0.320 and 0.313 studs. |
| Level4 | Crossed three private spans, reoriented gravity and climbed the tower to server-confirmed completion. |
| Level5 | Crossed both private spans, ascended into the recess and followed the perpendicular passage to server-confirmed completion. |
| Level6 | Monolith, transfer and destination landings, followed by the recess route and server-confirmed completion; approximately 26.25 seconds. |
| Level7 | Real pedestal prompt, validated physical gate rotation, personal frame preserved and walk to server-confirmed completion. Target-mode progress/IQ unchanged. |
| Level8 | Real pedestal prompt, staircase alignment, actual stair ascent and all four physical jumps; server-confirmed completion and automatic transition to waiting context0. Personal frame preserved. |
| Confirmation integration | The real confirmations in Levels5,6,7 enabled the 24-segment expanding ring. Unconfirmed feedback does not invoke the gateway completion hook. |
| Effects | Near animation, reduced motion, low quality, distance culling, burst expiry and attachment cleanup passed. Final 120-step client probe averaged **0.095 ms per controller update** for one nearby gateway on this Studio machine. This excludes GPU rendering and asset loading. |
| Audio | Ambience loaded (5.17 seconds), spatial playback activated nearby; the one existing completion cue loaded (0.72 seconds). No second completion audio path added. |
| Appearance | Final portal viewed in all eight rooms; special close/front views used inside the Level5 and Level6 enclosures. Saved final upright and sideways images below. |
| Source checks | Rojo build and `git diff --check` pass. Matching modules/builders installed through Studio MCP at the Rojo-mapped paths without overwriting Studio-only geometry. |

Levels2-7 used Studio's no-grant targeted commands. Their traversal harnesses stopped after confirmation where a normal successor assertion would be inappropriate for target mode. Levels1 and8 used normal ephemeral fixtures to verify actual auto-advance. No validation, evidence requirement, reward rule, persistence key or transition timer changed.

## Visual evidence and remaining checks

- [Level8 upright gateway](evidence/PP-PORTAL-001/level8-gateway.png)
- [Level2 wall-mounted gateway](evidence/PP-PORTAL-001/level2-wall-gateway.png)
- [Level3 wall-mounted gateway](evidence/PP-PORTAL-001/level3-wall-gateway.png)
- Machine-readable preservation, effect, traversal and transition results are in the same evidence folder. Screenshots use temporary inspection cameras; these were removed before saving.

The construction is a native geometric interpretation of the supplied artwork, rather than a textured replica. The golden veil uses an ellipsoid SpecialMesh to preserve its thin, nonuniform shape; ribbons provide the swirling motion. No global bloom or shared lighting settings were changed.

Physical phone/tablet/gamepad review, low-end GPU/frame-rate measurement, true two-client Watch/Drive interaction review, and subjective listening/volume review remain outstanding. Watch/Drive and player independence retain the existing client Presentation confirmation path and server contracts; this task did not rerun a two-client suite. Manual persistence implementation was unchanged and restored, but a new persistent write/read roundtrip was deliberately not performed for this cosmetic task. Existing Studio plugin-load and unrelated asset-type warnings were observed; the final gateway probes completed without gateway runtime errors.

Temporary fixtures, probe models, inspection cameras and duplicate Edit-test modules were removed. The intentionally retained pre-portal backup is recovery data, not active gameplay. Existing unrelated working-tree changes were not included in this implementation. **No publication, live-data access or purchases.**
