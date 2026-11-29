# PP-LV07-FINISH-002 — The Turning Gate completed

Implemented on 29 November 2026 in development place **127176765363804**, universe
10772215833, continuing from development version296. This supersedes the earlier
Level7 dependency state and the FINISH-001/FIX-001 directions. Saved development
version **307** to Roblox; not published. All twelve changed runtime source files
match Studio after normalizing line endings and the final newline.

## Result

The real golden pedestal now opens an independent object sphere. Dragging it
rotates TurningMonument's actual server geometry and colliders. The authored
90-degree initial pose is retained; zero and 180 degrees both connect the passage.
Released poses persist, and subtle mint entrance edges indicate connection.

The destination is now a simple floating sandstone island with azure paving,
gold ornaments, minimal vines and an openly placed golden portal. Its roof,
enclosing walls, recessed entrance, overhang and baffle were removed. Starting
island, pedestal, golden sphere and cube architecture were preserved.

The dependency metadata and unavailable-mechanic hint are removed. No orientation
check gates the goal. Creative physical gravity routes are accepted under the
existing movement and completion checks. No jumps are required on the intended
route. Levels1–6 and their templates remain unchanged.

See `OBJECT_CONTROL.md` for the reusable configuration and safety contract.

## Actual gameplay verification

- From an untouched initial 90-degree private gate, the character physically
  approached the pedestal. Native E interaction opened the golden panel. A real
  mouse drag rotated the actual gate to zero; no model alignment, solve flag,
  avatar teleport or completion injection was used.
- Production walking packets then traversed both approaches and the cube's
  physical passage, reached the open portal, received server-confirmed completion,
  recorded Level7 and transferred safely to the existing waiting platform.
- The personal sphere frame and gravity stayed unchanged. A separate real drag
  also preserved deliberately tilted gravity: approximately
  (-0.117307, 0.972521, 0.201103). Mouse-wheel input during golden control did not
  change the personal zoom preference.
- Native drag toward a temporary solid obstacle stopped without penetration.
  Cancel retained the last accepted pose. After a 180-degree release, actual
  death/respawn closed the panel, restored normal respawn gravity and retained
  that object pose. Leaving and re-entering Level7 restored yaw90.
- The normal follow camera was inspected at spawn, inside the passage and on the
  open destination. Its Level7 authored yaw now looks down the walkway. A streamed
  decoration-cache issue found during QA was fixed; own private geometry uses the
  existing local fading and endpoint-clearance behavior. No independent camera
  steering or alternate arm was introduced.

The native golden interaction was tested with E and mouse dragging. Long traversal
automation used production GravityMove packets and real physics; this is not a
claim of a full native keyboard/touch/gamepad playthrough.

## Two-client verification

Real two-client Studio tests verified:

- Both players started with independent 90-degree models.
- A's rotation changed only A's actual model. B's personal sphere frame and
  gravity were preserved, as were A's.
- Foreign models were hidden per client; their physical colliders did not block
  the other player. A crossed its open passage while B's remained closed at90.
- A foreign epoch/ticket was rejected.
- Foreign models also cast no local shadows. The final run passed all ten checks.
- A completed and reached waiting while B stayed on Level7 without a clear or IQ.
- B then connected the reverse 180-degree passage and independently completed
  and reached waiting.

This exercised physical collision isolation, not only separate angle variables.
The test adapter uses the standard prompt input API and normal object packets.

## Regressions and focused checks

- ObjectMath: bounded yaw/pitch/roll, both connection directions, input mapping,
  configured rate, OBB separation and occupancy including larger collider radii.
- ObjectSafety: physical obstacles, occupied volumes, coplanar seam permission
  and noncoplanar collision rejection.
- ObjectProtocol: owner epoch, replay, malformed/nonfinite angles, axis/limit
  rejection, cancellation and message budget.
- ObjectInput: actual action binding, selectable focus, stick-driven adapter
  rotation, release packets and selection cleanup passed in a running client.
  The final large-avatar occupancy contract passed in a fresh running server;
  Edit's earlier cached module did not include that update.
- Existing Levels1–6 installed geometry/optical checks, tutorial/save contracts,
  StudioProgress isolation and shared continuous sphere/optics suites passed.
- A real Level1 clear passed with the new modules loaded in a separate Manual
  validation slot. Level2 unlocked, saved and restored after Stop/Play. Target7,
  resume, save and reset developer commands passed; private models were removed
  on leaving. The default manual profile and production records were untouched.
- Rojo build and diff checks passed. Source sync used targeted Studio MCP writes
  following the Rojo mapping; the Rojo plugin transport was not exercised.

Initial test work caught a mock-service setup error and an overly strict
open-event predicate that could miss the following state acknowledgement. Those
test issues were corrected. Prompt-readiness retries handle simulated-client
startup timing. The streamed private-decoration issue was a presentation defect
and was corrected in the runtime cache.

## Modified files

New reusable modules: `src/ObjectService.luau`, `ObjectMath.luau`,
`ObjectIsolation.luau`, `ObjectNavigator.luau` and `ObjectControl.client.luau`.
`default.project.json` maps them.

`ServerMain.server.luau` supplies context, room preparation and exclusive input
handling. `ClientMain.client.luau` gates the personal sphere/zoom while golden
control is active. GravityController's change is query filtering; its gravity,
forces, contact cone and motion rules are preserved. CameraView and Visibility
include the appropriate private object without changing authored optics.

`src/levels/TurningGate.luau`, LevelRegistry and the Level7 installer contain the
destination redesign, object configuration, clearer authored view and removal of
the dependency. TurningGate tests now exercise the real prompt/control route.
Additional ObjectMath/Safety/Protocol/Input and multiplayer fixtures cover the
new service. Earlier milestone reports remain historical references.

## Remaining limitations and repeat checklist

- Mouse interaction and real two-client physics are verified. Touch/gamepad
  bindings reuse the established capture/selection paths and have adapter/math
  coverage; physical phones/tablets and physical gamepad QA remain outstanding.
- The safety policy locks occupied objects. Rider carrying is not implemented.
- The collision guard uses conservative boxes. Future complex meshes, very thin
  colliders, larger objects and many-player performance need author-specific QA.
- Normal passage/island views passed; broader arbitrary-angle camera and gravity
  alternative exploration, Watch/Guide handoff QA and cloud-version reopen remain.

For a repeat run, set ephemeral fixture7 and run `tests/TurningGate.client.studio.luau`.
It uses the real prompt and validated control packets and never edits the model.
For native input, walk near the pedestal, press E/tap/Button X, drag the golden
sphere, wait for the connected cue, choose Done and walk to the portal. Repeat
with180, then test cancel, respawn and a second client with a different angle.

Run the installed-content and ObjectMath/Safety/Protocol contracts in Edit.
Use the temporary multiplayer runners for two-client checks. Remove the runners,
RPC, result attributes, test stage and validation slot before saving. Manual mode
is intentionally retained for the user's persistent Studio testing.

Recovery sources and the original version296 Stage7 are retained under
`ServerStorage.PP_LV07_FINISH002_Recovery`; installer iterations remain in
`ParallaxLevel7Backups`. Evidence is in `evidence/PP-LV07-FINISH-002/`.
No publishing, production data access, purchases or commerce changes were used.
