# PP-LV05-BUILD-002 — The Sealed Observatory

Built in main development place **127176765363804**, universe 10772215833,
on 27 November 2026. No publishing. Levels 1–4 retain their existing templates
and authored metadata. IDs 6–16 and historical save records remain reserved.

## Construction

`src/levels/SealedObservatory.luau` builds Stage5 deterministically with native
Parts and existing Celestial Ruins materials. It interprets the supplied image:
a broad floating terrace, two disconnected azure approach spans, matching gold
edges and diamonds, an octagonal sandstone enclosure, pilasters, azure banners,
vines, a blue faceted dome with gold ribs, and a luminous golden portal.
The protected sanctuary has azure floor tiles, concentric gold rings and lamps.
It is a Part-built interpretation, not a reproduction of the image's rendering.

The approach runs along an authored horizontal basis. Permanent islands are at
local Z=-76,-48,-20 with floor Y=0; two private 12×12 spans fill the gaps at
Z=-62,-34. All landmarks coincide with real walkway end caps. A short apron
meets the observatory at Z=-2. The recessed opening is 14 studs wide and elevated
to Y=14. Reorient gravity toward the front wall, ascend its azure strip, and
enter the opening. Reset to floor gravity inside. Turn east, pass around the
barrier, continue north, then turn into the sanctuary and reach the portal.

Floor, roof, outer walls and interior barriers collide. Decorative trim,
columns, dome panels, banners and vines do not collide, touch or participate in
queries. The roof under the dome is fully solid. Barriers meet the floor and
roof, blocking straight flight and ceiling/underside bypasses into the chamber.
No invisible sphere limits or mandatory orientation/course sequence were added.
The existing server still requires support evidence on both optical spans.
Legitimate interior gravity alternatives remain available.

`INSTALL_LEVEL5_SEALED_OBSERVATORY.luau` validates the replacement before
archiving any previous Stage5. `default.project.json` maps the builder and waiting
module. Scripts were synchronized through targeted Studio MCP Source writes using
the Rojo mapping; the Rojo plugin transport was not exercised. Rojo build passed.

## Completion routing

`src/CompletionWaiting.luau` supplies a large, simple 88×88 floating platform,
a central safe spawn, an azure inset and a low protective rim. It is created
separately at X=-720, never inside Stage5. Session context 0 is unnumbered and
is excluded from the registry, unlocks, completion maps and rewards.

`src/ServerMain.server.luau` keeps the existing server-confirmed completion,
rewards, celebration and 1.5-second delayed transition. A completed level whose
ID equals the last **successfully registered available** level routes to this
platform. The destination does not depend on a hardcoded Level5 check. Earlier
levels continue to their registered successor. Manual level selection cancels
the pending transition through the existing token. Drive ends before transfer.
Respawn/recovery uses the platform spawn. Normal menu replay remains available.

`src/ClientMain.client.luau` recognizes the unnumbered waiting profile and displays
“Waiting” in navigation. Shared sphere controls, gravity, physics, optical
evaluation, progression schemas and reward rules were not changed. No Nexus was
built. Source recovery copies and intermediate Stage5 drafts are retained in
`ServerStorage.PP_LV05_SourceRecovery`.

## Actual Studio verification

- Full Level5 traversal passed through production sphere and GravityMove packets:
  horizontal alignment, both supported spans, wall-relative ascent through the
  elevated recess, normal-floor landing, perpendicular passage turns, protected
  sanctuary and **server-confirmed completion**. No jumps, avatar teleports,
  completion injection, progression mutation or moving architecture were used.
- The final route test passed safe teleportation to SharedStage0 after the clear,
  retained Level5 completion in the memory profile, and confirmed that context 0
  appears in neither the registered level list nor completed-level records.
- An unaligned first-gap attempt fell and recovered with a new attempt epoch,
  without completion. Both spans are required by the unchanged crossing guard.
- Installed geometry checks passed: 21.5-degree horizontal activation window,
  default/reverse-view rejection, no decorative support, 301 floor/roof samples,
  32 direct exterior-to-goal rays, and the blocking entrance-to-goal barrier.
  These are focused shortcut checks, not an exhaustive arbitrary-gravity proof.
- Production Level4 traversal passed and automatically advanced to Level5 rather
  than the waiting platform. Selecting Level4 from the waiting platform also
  exercised replay through the normal server request.
- Levels 1–4 installed geometry/optical regressions, tutorial/save preservation,
  continuous SO(3)/protocol and optical evaluator suites passed. Catalogue-count
  assertions were updated for five levels. All Studio sessions used the existing
  memory-profile path; no live player records were accessed.
- Visual inspection covered the exterior, recessed entrance, protected sanctuary,
  golden portal and actual waiting-platform arrival. The existing plugin,
  Animation Spoofer and asset-type warning 203785492 remained; no new runtime
  exception appeared in the successful final route.

Initial checks caught an unusable camera/landmark alignment, an interior waypoint
outside the diagonal wall clearance, and a test that checked the waiting spawn
before replication. Those were corrected before the successful final route.

## Mechanics blocker and remaining checks

**Interior camera visibility is blocked by existing fixed optical camera behavior.**
Level5 needs a stable authored camera origin for its optical approach. The current
client bypasses camera obstacle avoidance whenever that origin is locked, so the
camera can remain outside the solid observatory while the avatar is inside.
The physical route completes, but normal gameplay cannot reliably see the
interior from that view. This is a player-facing blocker for release, not a
physics/traversal failure. No shared camera/control change or transparent-wall
shortcut was introduced. Separate camera work is needed before release.

- [ ] Resolve interior camera visibility, then verify a visually guided playthrough.
- [ ] Full native mouse/touch/gamepad route; automation used production packets.
- [ ] Physical phones/tablets in both landscape orientations and physical gamepad.
- [ ] Two-client private support/POV/gravity, Watch and consent-based Sync.
- [ ] Broader arbitrary-angle shortcut exploration and cloud-version reopen.

Do not publish or construct further levels without a new request.
