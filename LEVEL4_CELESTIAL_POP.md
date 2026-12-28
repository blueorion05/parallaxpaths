# PP-LV04-VISUAL-001 — Level 4 Celestial Pop

Saved to Roblox as development **version 535** on 8 December 2026. Unpublished.

The installed Stage4 is authoritative. BrokenAqueductStyle applies the shared
Celestial Pop palette and polished finishes, then mounts 20 bounded client-local
shells around the four terraces, their separate supports, five blue lanes and
tower. Continuous strips remove tile and pillar seams without spanning optical
gaps. A closed 44-triangle bevel avoids subdividing flat faces. The existing
CelestialPopMesh cache and corrected center placement are reused.

Four shared foliage sprays root inside existing outer arch capitals. Eight shared
cloud meshes and four garden meshes provide distant depth. Cloud/garden bounds
have a minimum 26.99977-stud separating gap. Scenery and foliage remain passive,
noncolliding, nontouching, nonqueryable and shadowless.

The existing environment owner handles cancellation, descendant readiness,
transactional mounting, late obsolete decoration/horizon hiding, shared visibility
leases and cleanup. Camera LTM ownership remains independent. LightingStandard
continues to own global surface lighting: GlobalShadows=false, matching ambient
145/145/151, brightness 1.8, exposure -0.10, diffuse .35, specular .42, top shift
8/6/2 and black bottom shift. No per-part shadow rewrite or shared shading restore.

## Preservation and verification

- All **1,103 original parts and eight colliders** retain their transforms, sizes,
  hierarchy, collision/query/touch settings, CastShadow and effective physical
  properties, including acoustic absorption. The entire canonical Gateway is exact.
- Installed Levels 1–3 and 5–9 pass exact snapshot comparisons. Tutorial, optical
  landmarks, camera, gravity, movement, scoring and progression sources are unchanged.
- All **136 mapped sources** match Studio. Rojo build and Git whitespace checks pass.
  Synchronization used targeted Studio source writes following the Rojo mapping;
  the Rojo plugin transport was not exercised.
- Final code completed the intended solution through production sphere and movement
  packets and actual physics: align all three optical spans, cross each supported
  deck, turn away on safe destination ground, rotate gravity onto the tower, ascend
  and receive server-confirmed completion. No teleports, injected completion or
  progression/gravity mutations were used.
- Entry, replay and actual gameplay-fall respawn observations each exceeded 65
  seconds with sphere rotation and mouse-wheel zoom. They recorded zero presentation
  violations, zero mesh displacement, one craft/scenery mount, and no obsolete
  scenery or source overlap. Respawn replaced the character and attempt epoch.
  The respawn listener and entry event produced two overlapping respawn records;
  summary.json reports one. The entry window began after the initial mount.
- Ten environment restoration cycles passed. Cache order, rotated/translated room
  placement, concurrent mesh author deduplication, overlapping visibility owners,
  late horizon hiding, nine-second descendant readiness, cancellation during mesh
  construction and missing-mesh architecture/scenery fallbacks passed. Level 3's
  environment regression also passed ten cycles and fallback checks.
- Final envelope audit: 20 shells, 376 hidden original sources, 6,160 triangles,
  maximum bounds error 0.0000251 studs, four physically attached foliage roots.
  Final foliage roots were inset a further .25 studs after the long observations;
  the final attachment audit and full solution run include that adjustment.

## Rendering costs and limits

Architecture adds 6,160 authored triangles; scenery adds 10,272 triangles in 12
shared mesh instances, plus four shared sprays containing 136 primitive parts.
The first implementation's architecture used 18,576 triangles and 28 meshes;
the final implementation reduces those counts to 6,160 and 20.

Matched Automatic spawn camera: opaque triangles **20,202 → 27,298** and opaque
draws **15 → 23**. This adds rendering work. These are view-dependent Studio
samples, not a frame-time benchmark. Gameplay captures retain live avatar/particle
animation. No physical-device, multiplayer or production performance claim is made.
The full native mouse/touch/gamepad sphere-gesture route was not verified in this
pass; production Begin/Update/End packets exercised sphere rotation and the native
mouse wheel exercised zoom. Existing plugin warnings and the asset-type warning
for 203785492 remained. Temporary test-harness errors were corrected; they are not
reported as passing checks or production game-script failures.

Manual profile, Automatic graphics and original edit camera are restored. All
fixtures and test-stage attributes are removed. Do not publish.

## Changed files and evidence

BrokenAqueductStyle owns the Level 4 treatment. CelestialPopEnvironment adds its
opt-in branch; LevelRegistry enables only Level 4; BrokenAqueduct's builder applies
the same finishes; default.project.json maps the new module. Existing unrelated
working changes were retained.

`evidence/PP-LV04-VISUAL-001/summary.json` links the measured results. The folder
contains matched `before-spawn.jpg` / `after-spawn.jpg`, additional oblique, zoom
and wall-gravity gameplay captures, preservation, bounds, ownership, environment,
source parity and continuous observation records. The final wall capture includes
the foliage-root adjustment; the matched spawn pair predates that .25-stud inset.

Reusable checks are in `tests/BrokenAqueductBounds.studio.luau`,
`BrokenAqueductEnvironment.studio.luau`, `BrokenAqueductOwnership.studio.luau` and
`BrokenAqueductContinuous.client.studio.luau`; the existing installed geometry and
production gameplay driver remain available. The continuous observer is intended
for execute_luau's persistent client environment, not a separate LocalScript _G.
