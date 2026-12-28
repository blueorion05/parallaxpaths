# PP-LV02-VISUAL-FIX-001 — Stable Level 2 Celestial Pop presentation

**Saved development version 523, unpublished**, in development place 127176765363804, universe 10772215833. Nothing was published.

Version 519's fixed-camera and isolated checks missed defects that normal streamed transitions exposed. This correction was reproduced and verified in the production gameplay session, using normal progression, level selection, replay and a physical fall/respawn.

## Confirmed causes

1. **Late gray horizon replicas bypassed a one-time visibility snapshot.** CelestialPopEnvironment hid only the ParallaxHorizon parts present during apply. New streamed parts retained their default visibility. The Level 1 completion transition left **12 of 40** resident horizon parts visible; a subsequent Nexus entry exposed **17**. These gray global horizon ruins are separate from Stage2's Distant decorations, explaining why hiding the latter did not solve the screenshots.

2. **Cached shells were mounted in an unordered child's frame.** Level 2 authored each cached group relative to `parts[1].CFrame`, then reused the cache while choosing a different first replicated child. A real Nexus round trip changed child order. Wall1 moved approximately **(-4, -24, 0) studs**, and Floor1 moved **16 studs along Z**, despite unchanged source geometry. Pillar components also separated. Mesh Size and MeshSize matched: the apparent stretching/overhang was displaced cached geometry, not resized colliders. [Reproduction data](evidence/PP-LV02-VISUAL-FIX-001/reproduction.json), [broken reentry screenshot](evidence/PP-LV02-VISUAL-FIX-001/before-reentry.jpg).

3. **Repeated thin bevel boxes exposed the backing at their joints.** Individually rounded tile/masonry panels created noisy seams and irregular edges. Incorrect cache placement could additionally superpose those panels on unrelated surfaces. The fixed source-bound audit and continuous strips remove both causes.

Inspection also found lifecycle weaknesses: groups hid their original sources while still constructing an unmounted model; stale clear operations could restore a source another owner needed hidden; readiness stopped after eight seconds; concurrent cache requests could author the same key twice; and the camera's nonqueryable decoration cache did not discover later-arriving room meshes. Duplicate live environment models were not observed in the reproduction. These weaknesses were corrected and exercised separately rather than presented as proven causes of every screenshot.

## Fixes

- **Stable coordinates:** every Level 2 cached shell now uses the same canonical room frame, independent of child order. A new cache namespace prevents reuse of the old coordinate convention.
- **Continuous surfaces within the source envelope:** Level 2 floor/wall colors and foundation fascia use closed strips instead of many intersecting thin bevel boxes. Their outer source-union bounds and authored top/front limits are retained. Original parts, colliders, raised inlays and Gateway geometry remain untouched.
- **Transactional mounting:** construction stages a model without changing source visibility. It mounts and acquires source visibility in one non-yielding commit, after checking its room/generation revision. Cancelled work never hides originals.
- **Shared visibility leases:** originals remain hidden until the final active owner releases them. Late descendants and subsequent visibility-property updates are handled. Source Transparency and the camera's LocalTransparencyModifier have separate ownership.
- **Shared environment lifecycle:** one job per room; event-driven readiness including all 18 EdgeMasonry sources; source revisions invalidate interrupted work; room replacement and exit revoke pending jobs. There is no arbitrary initialization delay or eight-second abandonment.
- **Shared mesh cache:** simultaneous requests share one authoring operation.
- **Camera cache repair:** descendant additions/removals invalidate the existing decoration cache. Existing obstruction policy and fades remain active; no camera limits, forced view, zoom restriction or new fade exemption was introduced.

Shared changes are in CelestialPopEnvironment, Style, Mesh, Scenery and Continuous/Visibility. Level 2's continuous-strip authoring is opt-in. Level 1's mesh authoring, palette, scenery layout and cache keys are unchanged.

## Continuous normal-gameplay verification

Each row was monitored on **every Heartbeat for at least 65 seconds**, with one-second records and repeated source-bound checks. Sphere rotation changed actual gravity; native right-drag/look and wheel zoom were exercised inside the observation windows. No fixed-camera override or staged room was used.

| Actual entry path | Duration | Violations | Maximum shell-bound error |
| --- | ---: | ---: | ---: |
| Completed Level 1 → Level 2 | 65.003 s | 0 | 0.000032 studs |
| Nexus → Level 2 through normal selector | 65.010 s | 0 | 0.000032 studs |
| Level 2 replay through normal selector | 65.005 s | 0 | 0.000032 studs |
| Walked off platform → death → replacement character | 65.008 s | 0 | 0.000032 studs |

Checks covered visible horizon ruins, obsolete room decoration, exposed replacement sources, duplicate craft/scenery, presentation errors and source-relative mesh bounds. Camera distance records demonstrate zoom changes; actual up-vector records demonstrate gravity changes. Normal camera obstruction fades remain intentional.

[Full continuous records](evidence/PP-LV02-VISUAL-FIX-001/continuous-gameplay.json) and [summary](evidence/PP-LV02-VISUAL-FIX-001/continuous-summary.json).

### Gameplay screenshots

These are unrestricted gameplay views with different timer values and camera positions, not claimed pixel-matched captures.

| Evidence | Screenshot |
| --- | --- |
| Before: initial seams/background | [Before](evidence/PP-LV02-VISUAL-FIX-001/before-initial.jpg) |
| Before: displaced cached shells on reentry | [Broken reentry](evidence/PP-LV02-VISUAL-FIX-001/before-reentry.jpg) |
| After: Level 1 completion entry, early | [Early](evidence/PP-LV02-VISUAL-FIX-001/after-completion-early.jpg) |
| After: same entry, later than 65 seconds | [Later](evidence/PP-LV02-VISUAL-FIX-001/after-completion-late.jpg) |
| After: Nexus entry, later than 65 seconds | [Nexus](evidence/PP-LV02-VISUAL-FIX-001/after-nexus-late.jpg) |
| After: replay during active observation | [Replay](evidence/PP-LV02-VISUAL-FIX-001/after-replay-active.jpg) |
| After: gameplay fall/respawn, later than 65 seconds | [Respawn](evidence/PP-LV02-VISUAL-FIX-001/after-respawn-late.jpg) |

The selector replay retains the existing attempt-timer behavior; this fix does not change that mechanic. Observation durations use independent monotonic timestamps.

The native Roblox Reset Character menu produced a client-only dead Humanoid while the authoritative server Humanoid remained alive. That existing reset behavior was not certified or modified here. The session was recovered through the existing authoritative death handler; the **measured respawn case then used actual movement off the platform and the normal fall/death/replacement lifecycle**, not a staged spawn or teleport.

## Preservation, solution and regressions

- [Exact template audit](evidence/PP-LV02-VISUAL-FIX-001/fixPreservation.json): all **579 original Level 2 parts**, both colliders and their effective physical properties—including acoustic absorption—remain exact. Original finishes, transforms, dimensions, hierarchy, collision/query/touch flags and shadows are unchanged. Only a presentation revision attribute was added.
- Entire canonical Gateway, original markers/inlays, tutorial, controls and gravity mechanics remain intact. Level 1 and Levels 3–9 templates match pre-fix clones.
- [Level 2 solution](evidence/PP-LV02-VISUAL-FIX-001/fixL2Client.json): physical walk from spawn to wall, original 90-degree sphere rotation, **0.001 studs** hold drift, wall landing alive, supported portal traversal and server-confirmed clear. No jumps, teleports or moved geometry.
- [Level 1 solution](evidence/PP-LV02-VISUAL-FIX-001/fixL1Client.json): original yaw-only optical alignment and physical portal clear passed.
- [Level 1 shell comparison](evidence/PP-LV02-VISUAL-FIX-001/fixL1Geometry.json): all **ten** shells match the prior implementation's exact mesh content, transforms, bounds, materials, reflectance, colors and passive flags.
- [Ownership/concurrency checks](evidence/PP-LV02-VISUAL-FIX-001/fixOwnership.json): reversed child order plus rotated/translated room; overlapping owners; late source/property updates; cancelled craft; two simultaneous requests authoring one template; rapid apply/clear/reentry; delayed architecture readiness and late horizon restoration.
- [Ten lifecycle cycles and fallback](evidence/PP-LV02-VISUAL-FIX-001/fixEnvironment.json): original visibility, lighting and Sky restoration; no leaked models; stale work cancellation; missing meshes retain visible architecture and passive primitive scenery.
- [Camera regression](evidence/PP-LV02-VISUAL-FIX-001/fixCameraRegression.json): a late nonqueryable blocker enters the existing cache, fades through the existing policy and restores on cleanup.
- [All 133 mapped sources match Studio](evidence/PP-LV02-VISUAL-FIX-001/source-parity.json). Rojo build and `git diff --check` pass.

## Cost and saved state

Level 2's authored cosmetic MeshPart triangles decrease **34,320 → 16,932** (about 51%). Eight separately bounded architectural shells, six hanging sprays and 20 shared cloud/garden meshes remain. This counts authored mesh triangles, excluding primitive/SpecialMesh foliage rendering; it is not a device frame-rate benchmark.

New QA sources are tests/RisingPathContinuous.client.studio.luau and tests/CelestialPopOwnership.studio.luau. Existing preservation/lifecycle runners were reused. artifacts/level2-celestial-lifecycle-fix.rbxlx is the mapped-code build, not an export of Studio-only installed templates.

[Restoration audit](evidence/PP-LV02-VISUAL-FIX-001/restoration.json): **Manual**, automatic edit/play graphics, original camera/FOV and original lighting restored. Test observers ended on Stop; fixtures and temporary sky are removed. All gameplay progression was Ephemeral memory only. Existing unrelated working changes were preserved.

Physical-device, multiplayer and production performance coverage remain unverified. **Development version 523 saved, unpublished.**
