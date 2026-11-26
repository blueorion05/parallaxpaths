# Core engine development — PP-MECH-004R-CLOUD

The sole development destination is main place 127176765363804, universe 10772215833.
The user authorized transfer; cloud development version 136 was saved, reopened and
tested on 26 November 2026. Do not publish. Team Create autosaves. The single
PP004-migration-candidate.rbxl and ParallaxContinuousRuntime.rbxl are recovery
references, not active development destinations.

The user's verified PP003 source was recovered from their temporary file to
backups/PP003-mechanics-source.rbxl. Keep it unchanged. Orientation, Physics,
HoldPresentation, Renderer, Camera, Session and GravityController were compared
with the repository source. The UTF-8 prototype client also matches; an initial console encoding mismatch was resolved.

Use default.project.json for the production runtime. It provisions the remotes,
room container and continuous modules while preserving unknown Studio assets.
Do not sync or enable the historical prototype/pilot overlay into the candidate.
Only ParallaxServer, ParallaxClient and ParallaxGravityAnimationClient are active.
The Navigator reuses the existing input binding class once; no legacy sphere or
second gravity assembly is active.

LevelRegistry and PuzzleHints are empty. Development creates the neutral PP003-sized
six-surface chamber, diagonal contact surface and neutral spawn at runtime. Context
0 is not a playable level, unlock, completion or reward. GravityPolicy is universal,
including profiles with no ID. Retain historical IDs in saved records; never reset,
renumber or overwrite them. All Studio play uses memory profiles. Empty content
performs no automatic release-reward writes. Existing currency/inventory and
explicit daily operations remain available through the unchanged schemas.

# Backups and restore

- backups/PP004-main-before-cloud-transfer.rbxl: refreshed from the confirmed main
  destination before transfer; reopened with all 16 stages, 16 archived stages,
  horizon and all 34 original script fingerprints matching the destination. Its
  final restored-file SHA-256 is recorded in PP004-cloud-transfer-verification.json.
- Parallax-before-cloud-integration-20261126.rbxl: reopened in Studio, all 16 stages
  and 16 archived stages inspected. Geometry signatures and the horizon matched
  the connected main place. SHA-256: 38763513C6D62DB8BA1CDE1F7B0264D54983033D9CC61233AB1E4F8ABF991EBC.
- backups/PP004-integrated-before-clean-slate.rbxl: complete candidate after mechanics
  integration and gameplay verification, before geometry removal. Reopened with all
  32 stage models and continuous modules inspected. SHA-256:
  1BB12BD02CA6E73AF69CE87C178F9E8E4072AE88963405DD205E593F0FC6102E.
- backups/PP003-mechanics-source.rbxl: reopened and scripts inspected. SHA-256:
  1EB4E7E90D24E61B93C40642A1D75EC622D851D2068BD658F189EBC44CE556B1.

Restore a backup by opening that file in Studio. Keep backups immutable; copy to the
single candidate if restoration is needed. Geometry recovery does not rely on Git.
Full manifest and final candidate hash are in backups/PP004-verification.json.

# Targeted verification

Rojo build and git diff --check passed. Sources were synchronized by targeted Studio
MCP edits according to default.project.json; automatic Rojo plugin sync was not tested.
Run the existing Continuous/Optics suites and Progression regression in Play.
CleanSlate.studio.luau checks empty boot, ID-independent policy, data preservation,
skip rejection and geometry-driven occlusion. Physical.studio.luau and
RuntimePhysical.studio.luau cover support, movement, jump/landing, diagonal/corner
recovery, bounded suspension, watchdog, cancellation, reticket and cleanup.
MainRuntime.client.studio.luau uses real remotes and the real production avatar for
floor/wall/ceiling transitions and cancellation; respawn afterwards to renew tickets.

Actual mouse checks passed for center dragging, rim input, stationary hold under
W/Space, screen-upright visual and release blending. Actual W/Space movement,
jump/landing and death/respawn passed. Post-removal boot, selector and invalid-level
requests passed. Studio emitted pre-existing plugin warnings and asset-type warning
203785492. Physical touch/gamepad and multiplayer Drive/Watch are pending.
Cloud-place gameplay passed after the authorized transfer; no publish was performed.
See backups/PP004-cloud-transfer-verification.json for transfer and restore evidence.
