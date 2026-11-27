# PP-CAMERA-002 — Hybrid optical/follow camera

Zoom scales and independent interior arm below are superseded by
[the universal camera correction](CAMERA_CONSISTENCY.md). Historical verification
below describes version224.

Continues PP-CAMERA-001 / development version 220 in place 127176765363804.
Saved as development **version 224**, not published. Final save reported no
unsaved changes after fixtures were removed.
Only CameraView, client presentation and Level5 camera metadata change. No level
geometry, server optics, character movement/gravity, save or reward code changes.

## Reusable configuration

`level.camera.zones` is an ordered list of boxes defined relative to an existing
part (`reference`, `frame`, `size`). `mode="Follow"` selects collision-aware dolly
framing; optical context uses the unchanged canonical camera. Multiple boxes and
explicit optical boxes can be interleaved; put smaller, higher-priority boxes
first. Author follow zones away from any perspective-dependent support. This is
presentation configuration, never a server authorization source.

Level5's box is relative to StartTerrace, center offset (0,30,116), size (76,34,76).
Its front boundary lies at local Z=2, inside the raised recess, beyond the exterior
spans. Entry requires a one-stud inset and .18-second dwell. Three studs of exit
padding retain context near the boundary. Leaving restores the authored optical
origin. A .6-second smooth blend follows mode changes; follow-side positions are
spherecast against room collision. Collision clearance takes precedence over a
long smooth camera path through walls. Follow arm (0,8,-10) is authored in the
reference part's basis and rotated with the continuous sphere frame.

Optical and follow zoom targets are remembered separately. Follow zoom moves the
camera rather than changing FOV, with collision retraction in tight passages.
Sphere orientation/roll and held-avatar cosmetics remain active. Obstruction
fading, location pill and outline remain fallback presentation tools.

Private route parts are hidden immediately in follow mode and throughout optical
restoration. Canonical optical evaluation remains unchanged on server and client;
a follow view never supplies optical scores or authorizes a bridge. Watch/Guide
receive the final presentation pose/FOV through the existing camera stream. A
receiver suppresses bridge rendering when the received origin differs from the
canonical optical origin. Network delays may hide a bridge conservatively.

## Studio evidence and verification

- Actual Level5 traversal crossed both private spans, entered the raised recess,
  navigated the right-angle passage and reached the portal. Server completion and
  waiting-platform transfer passed after physically leaving and re-entering the
  camera zone. No traversal teleports, gravity injection or progression edits.
- Screenshots `HybridEntrance`, `HybridCorner`, `HybridChamber`,
  `HybridDollyInterior` show the camera inside the enclosure: azure walking tiles,
  passage corners/barriers, sanctuary markings and the golden portal are visible.
  These are actual gameplay captures, without an edit-time camera override.
- Native wheel input inside changed camera-to-avatar distance from about 14 to
  11 studs while FOV remained 62 degrees, demonstrating actual dolly zoom.
- Installed context checks passed dwell, boundary retention without chatter,
  exit/re-entry and unchanged Levels1–4 default context selection.
- Two actual clients passed independent interior/exterior context, independent
  POV/zoom, Watch follow-pose replication, consent-based Guide follow-pose sharing,
  blocked observer/owner zoom and independent control restoration on Stop.
  Initial raw-packet route fixtures timed out under multi-client load; the
  successful run used longer acknowledgement deadlines and one traversing player.
- A production sphere release with 20-degree interior gravity tilt retained Dolly
  mode, kept the avatar on-screen and left all exterior route parts fully hidden.
  `HybridInteriorTiltVerified` records the actual tilted gameplay view. An earlier
  attempt reused a disconnected test listener; a fresh production snapshot passed.
- Installed Levels1–4 geometry/alignment suites, Level5 enclosure checks and
  continuous SO(3)/optical evaluator suites passed. Rojo sourcemap and Git whitespace
  checks passed. Installed production sources match the repository; synchronization
  used targeted Studio Source writes using the existing Rojo mapping.
- The first visual route test paused at the goal longer than auto-advance and
  missed its completion event; the player was already on the waiting platform.
  The corrected test does not pause at the goal and passed.

`tests/HybridCamera.client.studio.luau` checks authored context boundaries without
moving the avatar. `tests/HybridCameraRoute.client.studio.luau` exercises production
sphere/movement packets and the physical exit/re-entry route in a memory session.

## Remaining limits

Camera collision can shorten the selected arm sharply at tight corners; wings,
large accessories and existing avatar particles can occupy much of a close view.
The sphere remains freely adjustable. Physical touch/gamepad, broader arbitrary
gravity poses, and long-session/device checks remain necessary before release.
Studio is left in Edit with test-stage attributes and temporary multiplayer
scripts/remotes removed. No live player records were accessed; tests used memory
profiles. The saved cloud version has not been reopened. No publishing.
