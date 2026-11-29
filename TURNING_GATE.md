# PP-LV07-BUILD-001 — The Turning Gate

Historical build record. Superseded by [PP-LV07-FINISH-002](TURNING_GATE_FINISH.md),
which implements physical object control and replaces the destination monument
with an open island.

Geometry built and registered on 29 November 2026 in main development place
**127176765363804**. Levels1–6 retain their existing geometry and registry entries.
**Development version 296 is saved, not published.** IDs8–16 remain reserved.

## Construction

`src/levels/TurningGate.luau` builds a starting island with a dedicated golden
object sphere and pedestal, two azure approach walkways, a suspended sandstone
cube with a real hollow passage, and a protected destination monument. Matching
gold entrance edges, diamonds, azure slate, limestone/sandstone masonry, gold
corner lamps, vines, banners and the reused First Alignment portal interpret the
supplied image using the established native-Part architecture.

The cube is 36×36×36, centered at (0,18,0), with a 16-stud-wide, 20-stud-high
passage and a floor at Y=8. Correctly aligned, its floor physically meets both
approach walkways at Z=-18 and Z=18. Zero and 180-degree yaw both connect them.
The authored **90-degree initial yaw** points the passage sideways and places a
solid side wall across the starting approach. The model stores an AlignedPivot
and initial-yaw metadata for future object-control integration.

The destination has a broad apron, an offset recessed entrance, solid floor,
roof, side/back walls, an overhang and an interior baffle. The portal is reached
by entering near X=10, passing the baffle, then turning left toward the portal.
These are real barriers rather than view-dependent bridges or invisible route
gates. Creative gravity alternatives remain subject to existing movement and
goal checks. No required new traversal mechanics were introduced.

Stage7 has 673 descendants. Previous template counts remain unchanged:
253 / 321 / 794 / 862 / 1,486 / 1,054 for Levels1–6.

![Authored Stage7 with its passage initially turned sideways](evidence/PP-DEV-001-LV07/turning-gate-authored.png)

## Outstanding object-control dependency

**The intended rotating-gate puzzle is not operational.** The existing tower dial
changes a server boolean used by optical evaluation and rotates a client-side
presentation model. It provides no server-owned moving colliders, physical cube
rotation or transport of avatars standing inside a rotating passage.

Per the request, no independent core object-control system was introduced. The
golden sphere and pedestal are authored geometry with dependency metadata. There
is no fake working interaction or misleading ProximityPrompt. The level's hint
states that object control is not operational. The actual cube remains anchored
at its misaligned initial yaw during normal gameplay.

Level7 is registered and selectable, with a `TraversableObjectControl` development
dependency. Its intended route is blocked until that system is implemented and
integrated. This is a development build, not a release-ready puzzle. Completion
through legitimate alternative physical routes has not been exhaustively explored.

## Actual validation

- Installed geometry checks confirmed the initial approach strikes a solid cube
  wall. A physical walking test stopped at local Z=-20.65. Redirecting gravity
  directly into that face did not bypass it or complete the level.
- Disposable geometry clones were aligned to zero and 180-degree yaw. **138 floor
  samples** confirmed continuous Y=8 support across both approaches and the cube;
  the zero-yaw passage also passed avatar-height clearance samples.
- **Nine direct spawn-to-portal rays** struck protective architecture. This is a
  focused shortcut check, not an arbitrary-gravity security proof.
- In disposable Play sessions only, the cube was explicitly placed in its aligned
  pose as a geometry fixture. Production GravityMove input traversed the approaches,
  full interior walkway, recessed entrance, baffle turn and portal without jumps
  or avatar teleports. The server confirmed completion.
- A normal ephemeral fixture clear then transferred safely to the existing
  unnumbered waiting platform. A targeted Studio clear granted no completion7 or
  IQ. Neither test demonstrates a working gameplay rotation system.
- A physical Level6 regression cleared and advanced into Level7, confirming the
  successor changed dynamically. Earlier Level5→Level6 behavior remains intact.
- Levels1–6 installed geometry checks, tutorial/save compatibility and shared
  sphere/protocol/optics checks passed. Only catalogue-count/latest-level test
  expectations changed. Shared camera, gravity, collision and scoring rules were
  not rewritten.
- The authored exterior, an actual aligned-passage traversal view and the normal
  recessed portal approach were visually inspected. Both avatar and route/portal
  remained visible with the existing follow camera. Full
  native object-control/camera QA awaits the missing control system. Narrow-room
  and off-axis enclosed-camera behavior remains a shared presentation concern.

The aligned tests were explicit geometry setup, not a hidden controller, solved
state injection or a claim that the golden sphere worked. Runtime test alignment
and QA attributes disappear on Stop; the saved template retains yaw90.

## Integration and repeat checks

`default.project.json` maps TurningGate. The additive installer validates the
new model before archiving an earlier Stage7; it never replaces Levels1–6.
Source was synchronized by targeted Studio MCP Source writes following the Rojo
mapping; `rojo build` passed. The Rojo plugin transport was not exercised.
Previous server/registry source is retained in
`ServerStorage.PP_DEV001_LV07_SourceRecovery`, and Stage7 iterations in
`ParallaxLevel7Backups`.

1. In Edit, run `tests/TurningGate.studio.luau` for installed geometry checks.
2. For the authored blocked approach, use ephemeral fixture7 and run
   `tests/TurningGateBlocked.client.studio.luau` on Client.
3. For geometry-only traversal, use a disposable Play session and explicitly
   align its runtime clone on Server:

   ```luau
   local room=workspace.ParallaxRooms.SharedStage7
   local cube=room.TurningMonument
   cube:PivotTo(CFrame.new(cube:GetPivot().Position))
   room:SetAttribute("QAAlignedFixture",true)
   ```

   Then run `tests/TurningGate.client.studio.luau` on Client. This test refuses an
   unmarked room. Never apply or save this alignment to the Edit template.
4. Stop and remove fixture attributes. The saved Manual mode belongs to the
   separate PP-DEV-001 task; see `STUDIO_PERSISTENCE.md` for isolated testing.

Remaining release checks: actual dedicated-sphere input, server physical rotation,
avatar occupancy/carrying, independent multiplayer state, broader gravity bypass
exploration, native mouse/touch/gamepad and physical-device camera checks. Do not
publish or construct further levels without a new request.
