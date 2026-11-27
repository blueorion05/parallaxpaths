# PROMPT ID: PP-CAMERA-001

Zoom/framing behavior is superseded by [PP-CAMERA-002](CAMERA_CONSISTENCY.md).
The following records historical verification of the earlier implementation.

Implemented 27 November 2026 in main place **127176765363804**. No level geometry,
live player records, sphere controls, gravity, physics, save schemas or server
optical rules were changed. No temporary RBXL copies were created or published.

## Behavior and files

- `src/continuous/CameraView.luau`: smooth wheel zoom, cumulative touch pinch and
  D-pad Up/Down zoom. Each wheel/D-pad step changes distance/lens scale by about
  13%; exponential smoothing settles predictably. Text entry, menus, dialogs,
  unauthorized Watch and Guide-owner input do not consume zoom. Pinch is ignored
  during an active sphere gesture, keeping touch sphere input independent.
- Non-optical cameras use a character-following 8–80 stud arm, default 36 studs.
  A spherecast retracts before solid geometry and eases back out. Collision may
  require a shorter arm than the selected minimum. Gravity-relative orbit and
  deliberate sphere roll are retained; zoom never sends a gameplay request.
- Optical cameras keep their **exact authored origin**, including during zoom.
  They use a 20–85 degree lens range and aim toward the avatar while retaining
  the sphere's roll. They do not dolly into the puzzle. Zoom preferences persist
  across entry/respawn while framing resets through the existing camera lifecycle.
- `src/ClientMain.client.luau`: integrates the presentation camera and keeps
  preview evaluation on `Continuous.Camera.pose` with authored level FOV. Server
  alignment, depth ordering, private collision masks and support evidence are
  unchanged. Guide/Watch packets already carry the final camera pose and FOV;
  authorized observers receive that view without applying another zoom.
- `src/continuous/Visibility.luau`: preserves/restores local obstruction fading,
  uses gravity-relative avatar samples, handles geometry containing an optical
  camera and nonqueryable facade decoration. Decorative sightline checks are
  cached and limited to 10 Hz. Optical clues and optical routes remain excluded.
- The passive location pill and a thin local avatar outline help identify an
  obscured/distant character. The outline follows the existing held-avatar proxy
  during sphere suspension. They do not alter character or structure collisions.
- `default.project.json`: maps the new module. `tests/CameraView.client.studio.luau`
  checks installed presentation contracts. `tests/CameraZoomSync.server.luau` is
  the temporary two-client scenario; its minimal companion hook is
  `tests/CameraZoomSync.client.luau`. Neither is in the Rojo production tree.

## Actual Studio checks

- Native tool-generated wheel in/out passed at normal, sideways, ceiling and
  diagonal gravity. Sphere frame, released gravity and camera roll were unchanged;
  the avatar remained on-screen in the tested poses. Optical wheel zoom changed
  FOV from 62 to about 43 degrees and back without moving the authored origin.
  Non-optical wheel zoom reduced the tested arm from about 36 to 27 studs.
  A final 90-frame waiting-platform zoom sample had a maximum camera displacement
  of 1.06 studs per rendered frame and an unobstructed camera sightline.
- Native rim mouse drag, wheel during suspension and release passed. The final
  wheel handler accepts scrolling over the actively dragged sphere; measured hold
  drift was zero and the scroll did not change sphere orientation or gravity.
- Simulated native D-pad input changed zoom. Pinch cumulative scale, bounds and
  ending behavior passed through the installed controller methods, not a physical
  touchscreen. Lens/dolly limits and smoothing contracts passed in Studio.
- Full Level5 traversal passed with zoom enabled: both private spans, recessed
  gravity entrance, perpendicular interior passage, server-confirmed completion
  and separate waiting-platform transfer. Geometry remained stationary. The final
  outline pass was visually inspected in the enclosure; the avatar was on-screen,
  the outline/pill were active and optical origin error was zero.
- Two actual Studio clients passed 11 checks: independent zoom/POV; Watch zoom
  rejection, lens sharing and stop restoration; explicit Guide consent; owner
  zoom rejection; helper zoom and owner camera replication; Guide stop restoration;
  unchanged gravity. Test helpers called the same zoom acceptance path as wheel
  input. They were removed and the production client source restored afterward.
- Installed Levels 1–5 geometry/optics, tutorials/progression/save preservation,
  continuous SO(3)/protocol and optical evaluator regressions passed. Rojo build
  and Git whitespace checks passed. Sources were installed by targeted MCP Source
  writes using the Rojo mapping; plugin transport was not exercised.
- All play sessions used Studio memory profiles. Existing plugin, Animation
  Spoofer and asset-type warning 203785492 remained. Early test attempts ran before
  character readiness or reached Level3's nearby goal; corrected ready/safe-side
  checks passed. No successful final run introduced a game-script exception.

## Limits and follow-up checklist

The observatory interior still needs visual review: a fixed optical origin can
remain outside the enclosure or below architecture during a sphere rotation.
Zoom, avatar tracking, local fading and the outline prevent losing the avatar's
location, but do not provide a close interior view of the entire passage. The
authored origin is deliberately preserved rather than moved through solid walls.
This improves the PP-LV05 camera limitation without claiming it is fully resolved.

- [ ] Physical touch pinch and physical gamepad, including sustained input.
- [ ] Phone/tablet landscape directions, resize and mobile control clearance.
- [ ] Longer sessions with chat, native Roblox menu and Backpack focus changes.
- [ ] Broader arbitrary-angle collision/jitter exploration; no claim of exhaustive
  clipping prevention for fixed optical origins or extreme geometry.
- [ ] Reopen the final saved cloud version before a release milestone.

Saved to Roblox as development **version 220**, not published. Studio is left in
Edit with test remotes/scripts and the test-stage attribute removed. Version 220
has not been reopened. Installed production sources match the workspace. See the
completion report for the Git checkpoint.
