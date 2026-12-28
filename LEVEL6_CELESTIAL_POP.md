# PP-LV06-VISUAL-001 - Celestial Descent

Saved to Roblox as development **version 543**, unpublished, on 8 December 2026.
Do not publish.

CelestialDescentStyle opts only installed Stage6 into the shared Celestial Pop
palette, polished finishes, optimized closed bevels, foliage, clouds and garden
islets. The 1,292-part installed template remains authoritative. Native destination
walls retain their geometry; 27 separately bounded client-local architecture
meshes replace repeated visual seams inside their original source envelopes.
All 549 original landing tiles are represented by seven continuous blue panels.
Golden borders and diamond landmarks remain. Platform sides and undersides share
the ivory/royal treatment. Scenery uses small botanical pavilion silhouettes,
separated from broad blue playable surfaces and entirely outside the fall corridor.

The CameraFocus frame supplies stable placement. The existing shared mesh cache,
transactional commit, visibility leases, descendant readiness, stale-job
cancellation and environment restoration are reused. The camera retains ownership
of local transparency; there is no combined whole-room obstruction box. The
canonical Gateway is excluded from finishes and replacement shells. No interior
lights or other lights were added. LightingStandard retains global shadow-free
surface lighting; this environment owns only sky, fog and effects.

## Verification

- Installed content tests pass 24 intended landing rays and 83 blocked shortcut
  rays. All 13 colliders retain geometry and effective physical properties.
- Bounds audit passes 27 shells, 759 hidden sources, all 549 landing tiles and
  four roots attached inside retained capitals. Outward envelope error is zero
  at the measured precision. The three clouds and two gardens have at least
  36.6109 studs of separating space between their world bounds.
- Ten exact lighting/sky/source-restoration cycles pass. Cache placement survives
  reversed child order and rotated/translated rooms. Concurrent requests author
  one mesh. Shared leases, late horizon/property changes, cancellation during
  construction, rapid reentry and nine-second descendant readiness pass. Simulated
  missing mesh content retains original architecture and passive scenery fallbacks.
- Final styled route passed through actual physics and production input packets:
  fall onto the monolith wall, traverse downward, restore normal gravity to descend
  onto the transfer terrace, traverse its intended turn, fall through the entrance
  onto the destination wall, restore floor gravity, follow the recessed passage
  and clear the Gateway. Server completion and normal Level7 advancement passed.
  No teleports, completion injection, scoring changes or controller mutations.
- Additional inverted gravity settled physically on DestinationRoof; floor gravity
  was restored and the route then completed with the same character. Normal,
  sideways, inverted and a fall-transition gameplay screenshot were captured.

## Rendering

Architecture authors 1,848 triangles across 27 meshes. Scenery authors 4,560
triangles across five shared instances. Four shared sprays contain 136 primitive
parts. Every added part is anchored, noncolliding, nontouching, nonqueryable and
shadowless. These authoring counts exclude the engine tessellation of foliage.

| Matched gameplay view | Before opaque triangles / draws | After opaque triangles / draws |
|---|---:|---:|
| Starting island | 22,214 / 14 | 18,597 / 29 |
| Transfer terrace | 21,242 / 15 | 18,489 / 25 |
| Destination recess | 17,346 / 11 | 17,326 / 15 |

Automatic graphics was retained. Each matched camera differs by less than .04
studs and uses FOV 75. Avatar animations and particles remain live. The starting
and transfer views reduce triangles but increase draw calls. No frame-time,
production, physical-device or multiplayer performance improvement is claimed.
Low/high manual graphics coverage was not repeated in this task.

## Runtime and remaining limits

Normal entry: 65.0074 seconds; replay: 65.0125 seconds. Both record zero
presentation violations and zero mesh displacement. Character respawn: 65.0091 seconds, also with zero presentation violations and
zero mesh displacement. An additional normal reentry measured 65.0061 seconds
with the same results. All 1,292 original parts, all 13 colliders/effective physics
and all 274 Gateway parts pass exact preservation. Levels 1-5 and 7-9 pass exact
installed snapshot comparisons. All 139 mapped sources match Studio; Rojo build
and Git whitespace checks pass. Sources were synchronized by targeted Studio
writes following the Rojo mapping; plugin transport was not exercised.
The character-replacement test uses staged server Humanoid death in an Ephemeral
memory session and the normal CharacterAdded/respawn lifecycle.

The original angle-dependent enclosed-camera close-up remains in the recess,
including large avatar wings/particles obscuring the view at close camera distance.
It was observed before and after. Camera and avatar cosmetics are outside this
visual task. Physical-device, multiplayer, production performance and full native
mouse/touch/gamepad sphere-gesture walkthroughs remain unverified. Route tests use
production sphere and movement packets rather than native gestures.

The first route harness hit startup Sync throttling; retry after initialization
passed. An initial preservation assertion incorrectly compared passive decorative
parts' default material physics. The corrected check compares all colliding
surfaces' effective physics and all original parts' geometry/flags. These initial
harness failures are not counted as passes. Edit overview attempts initially used
stale cached modules, omitted a palette dependency and sampled asynchronous
construction too early. A fresh isolated preview with readiness waiting succeeded;
only its final captures were retained. Those fixture errors did not occur in the
fresh production play session. Existing plugin version, Animation
Spoofer and asset-type warning 203785492 messages remained.

## Files and rerun

CelestialDescentStyle owns the new opt-in style. CelestialPopEnvironment adds only
the CelestialDescent layout branch; LevelRegistry enables only Level6. Its builder
applies the same finishes, and default.project.json maps the new module. Other
levels' builders and presentation definitions are unchanged by this task.

Run tests/CelestialDescent.studio.luau, CelestialDescentBounds,
CelestialDescentEnvironment and CelestialDescentOwnership in Edit. The Preservation
script requires the retained pre-edit installed snapshot. Start a fresh Ephemeral
Stage6 session for CelestialDescentContinuous.client and VisualRoute.client.
The route pauses at Start, Monolith, Transfer and Interior; resume by setting
_G.LV06Continue to the checkpoint label in the tool's Client context. The observer
records 65-second windows. Evidence includes matched screenshots, route, rendering,
bounds, ownership, restoration, observation, preservation and source parity data.

Manual profile, Automatic graphics and the original edit camera were restored.
All temporary fixtures and test-stage attributes were removed before saving.
GlobalShadows=false and every LightingStandard property passed final checks.
