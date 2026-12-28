# PP-LV07-VISUAL-001 — The Turning Gate

Celestial Pop styling is installed only on Level 7. Saved to Roblox as development
**version 549** on 9 December 2026. Unpublished. Do not publish.

TurningGateStyle reuses the shared palette, polished materials, optimized closed
bevels, foliage, clouds and garden islets. The gate has gold corner pillars,
ivory passage walls and shoulders, royal side panels and continuous sky-blue
floor/roof inlays. Original corner Neon blocks receive the gold finish; no lights
were added. The golden control sphere, its PointLight, the golden sphere UI,
controls, rotation mapping and passage-edge connection feedback remain exact.

## Moving geometry

The physical private gate is authoritative. The style derives its frame from
PassageFloor, with the retained 14-stud offset to the gate pivot. All source local
poses are captured before asynchronous mesh construction. The staged cosmetics
are placed against the latest physical frame at commit, then updated before the
camera render step. No target-angle prediction, easing or independent cosmetic
rotation is used. All 82 moving cosmetic parts, including the two hanging sprays,
follow that same frame. The stationary room never receives a visible gate copy.

Only the current viewed owner's private gate receives client-local cosmetics.
Owner changes, source replication, object replacement and room exit revoke stale
jobs and release the original-source visibility leases. Descendant readiness has
no timeout abandonment. Native camera transparency ownership stays intact, with
14 separately bounded gate shells and 11 stationary shells. Reversed child order
and a translated/rotated room pass shared-cache placement checks. Identical walls,
shoulders and gold pillars share cached mesh content: 25 shells use 17 contents.

All added parts are anchored, noncolliding, nontouching, nonqueryable and
shadowless. The global LightingStandard remains authoritative. The shared
environment owns only sky, fog and effects; no object pose or physical geometry
is changed by the visual module.

## Preservation and geometry

- All 722 original parts retain dimensions, transforms and physical flags.
  All 10 colliders retain their effective density, friction, elasticity, weights
  and acoustic absorption. Model pivots remain exact. The entire 274-part
  canonical Gateway, golden sphere and original light remain exact.
- The existing installed geometry suite passes 138 floor samples across both
  connected orientations, initial blocked passage, overhead clearance and open
  destination checks. Rotation limits remain −180° to +180°, rate 90°/second,
  initial yaw 90°, connected yaws 0°/180° and tolerance 3°.
- The cosmetic bounds audit covers all 210 tiles and 268 replaced source parts.
  The destination mosaic is one closed stepped strip, removing intersecting
  visual tile layers without adding support. Maximum measured outward bounds
  error is 0.000576 studs, within floating-point tolerance.
- Four sprays root in retained corner caps/ornaments. Two rotate with the gate;
  two hang from the destination. The three clouds and two gardens have at least
  38.5553 studs between their bounds and remain far outside the gate sweep.
- Installed Levels 1–6 and 8–9 pass exact geometry/appearance comparisons.
  Only three existing runtime sources changed during this task: LevelRegistry,
  CelestialPopEnvironment and the Level 7 builder. TurningGateStyle is new.
  All 140 mapped sources match Studio.

## Gameplay, lifecycle and multiplayer

The complete solution passed before and after through production movement/object
packets, actual physics and the real pedestal prompt: turn the gate, traverse
the connected floor and reach the Gateway. Server completion and normal Level 8
advancement passed. No player teleports, completion injection, controller changes
or scoring changes were used. Both continuous rotation directions and both
limits were exercised. A temporary inspection camera orbited while the physical
gate rotated; its fixture was removed and normal gameplay framing resumed.

Final entry observation: 65.0139 seconds. Replay: 65.0163 seconds. Character
respawn: 65.0003 seconds. Each has zero presentation violations. The respawn
test used staged server Humanoid death in an Ephemeral memory profile and the
normal CharacterAdded lifecycle. An additional simultaneous camera/gate-motion
observation lasted 65.0120 seconds, with zero violations. Maximum measured local
position error was 0.000245 studs and angular numerical error below 0.000914
radians. Source and shell surfaces remained aligned throughout.

Two actual Studio clients pass 14 checks. Both observe their own presentation
for 65.0127 seconds. A sweeps the full range in both directions, while B retains
its independent 90° gate and personal sphere frame. A traverses its open gate
through the foreign closed colliders and advances; B receives no completion or
IQ. B then sweeps both directions, connects at 180°, traverses and advances.
Foreign cosmetics are absent, foreign source geometry is hidden locally and
foreign session tickets are rejected. Maximum multiplayer cosmetic drift is
0.000224 studs; both clients remain shadow-free.

Ten environment/source restoration cycles, overlapping visibility leases,
concurrent cache authoring, cancellation, nine-second late descendant readiness,
simulated missing-mesh architecture and passive scenery fallbacks pass. The
normal source architecture remains functional when mesh content is unavailable.

## Rendering and screenshots

Architecture authors 1,452 triangles; scenery authors 4,560. Four shared sprays
contain 136 primitive parts. These authoring counts exclude engine tessellation
of foliage. Matched Automatic graphics captures use FOV 75. Camera differences
are below 0.013 studs at the pedestal and 0.212 studs inside the passage; the
avatar, animations and particles remain live.

| Gameplay view | Before opaque triangles / draws | After opaque triangles / draws |
|---|---:|---:|
| Connected gate at pedestal | 26,918 / 22 | 28,025 / 35 |
| Passage entrance | 23,978 / 19 | 26,277 / 30 |

Rendering work increases. Shared mesh content reduces the initial styled aligned
sample from 42 to 35 opaque draws, but the result still costs more than the
original. No frame-rate or production-performance improvement is claimed.

Matched pairs: [gate before](evidence/PP-LV07-VISUAL-001/before-aligned.png),
[gate after](evidence/PP-LV07-VISUAL-001/after-aligned.png),
[passage before](evidence/PP-LV07-VISUAL-001/before-interior.png),
[passage after](evidence/PP-LV07-VISUAL-001/after-interior.png).
Additional images show initial 90°, −45°, +180°, the roof and simultaneous
camera/gate movement. Evidence JSON records preservation, geometry, rendering,
observations, source parity, lifecycle and two-client results.

## Limits and rerun

Physical devices, production networking/performance and a full native
mouse/touch/gamepad sphere-gesture walkthrough remain unverified. The route
uses production packets rather than synthetic completion. Native right-drag
was attempted during object control, where the existing modal retains camera
ownership; the explicit orbit inspection is a temporary camera fixture.

Early harness attempts hit Sync throttling or the existing bounded object-control
timeout after long screenshot pauses. They are not counted as passes. A rotation
observer originally continued after normal Level 8 advancement and reported
missing Level 7 craft; it was corrected to mark a room exit as interruption.
Final in-room observations pass. Geometry-fixture attempts initially omitted a
palette dependency and assumed scenery roots were BaseParts; corrected reruns
pass. Existing plugin-version, Animation Spoofer and asset-type warning
203785492 messages remain unrelated to the presentation.

Run TurningGate.studio, TurningGateVisualGeometry and TurningGateVisualLifecycle
in Edit. TurningGateVisualPreservation requires the task's retained installed
baseline. In a fresh Ephemeral Stage7 session, run VisualContinuous.client and
VisualRoute.client. Resume route pauses with _G.LV07Continue="Control", then
"Aligned", then "Interior". The multiplayer server/client scripts are temporary
fixtures for StudioTestService:ExecuteMultiplayerTestAsync(2); remove them after
the test. They are not mapped into the game.

Manual, Automatic graphics, the original edit camera and zero test players were
restored. Test attributes and all fixtures were removed before the save. Final
lighting checks use a 0.000001 tolerance for engine floating-point storage; the
first strict double-versus-float ExposureCompensation assertion was corrected.
Rojo build and Git whitespace checks pass. Do not publish.
