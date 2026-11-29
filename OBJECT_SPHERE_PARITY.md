# PP-LV07-FIX-002 — Golden sphere parity

Direction mapping is corrected by PP-LV07-FIX-003; see
[OBJECT_ROTATION_DIRECTION.md](OBJECT_ROTATION_DIRECTION.md). This milestone
verified spinning and traversal but did not compare the sphere's signed visual
rotation against the physical monument in camera space.

The golden object sphere now uses the active blue personal sphere implementation,
instead of the retired globe camera and independent high-gain Euler drag widget.
Level7 geometry, ObjectService, isolation, progression and persistence are unchanged.
Saved as development version **311**, not published. Git checkpoint accompanies
this report. All seven changed runtime sources match Studio after newline
normalization; the original Unicode marker is preserved in GravityNavigator.

## Changes

- Continuous.Renderer creates the same 3D body, highlight, tilted orbit and rim
  feedback. Gold is an optional appearance override; the blue default and owned
  cosmetic catalogue are unchanged. The actual model spins, rather than rotating
  a camera around a uniformly recolored old globe.
- Continuous.Navigator supplies construction, acquisition, center/rim drag and
  release. Orientation supplies the existing 0.35 rad/radius gain, 0.004 input
  filter, 0.7 rim threshold and smoothing (45 exponential response, 4 rad/s cap).
- GravityNavigator supplies the exact same mouse/touch capture and gamepad
  focus/stick/deadzone/cancel adapter. Only the action name/priority is configurable.
- Golden diameter follows the blue control's responsive diameter; both were94px
  in the native comparison. Both use the same saved camera-speed preference.
- ObjectMath projects the shared gesture onto permitted axes and limits, keeping
  nearest equivalent Euler angles through90/180 degrees. The obsolete independent
  ObjectMath.drag implementation was removed.
- Idle acknowledgements no longer intermittently prevent grabbing. Server-blocked
  feedback clears capture and immediately restores the accepted sphere pose.

## Verified in Studio

- Native mouse center and outer-rim grabs on the real blue sphere: acquired the
  appropriate mode, visibly moved its rendered model and released normally.
- Native E at the real pedestal opened gold. Its center and rim modes visibly
  spun the shared 3D model. A half-radius center drag produced about0.174 radians
  of sphere/object rotation, matching the blue gain. Personal frame stayed identity.
- With an actual temporary solid blocker, server feedback reported blocked and
  the sphere's rendered orientation had zero angular error from the accepted pose.
  The blocker was removed. No collision/safety rules were weakened.
- A fresh90-degree gate was aligned by three native horizontal mouse drags.
  It reached about0.439 degrees, visibly connected, and the rendered sphere spun
  about1.563 radians. Native Done followed by production movement/real physics
  crossed the passage, received server-confirmed completion and reached waiting.
  No geometry alignment, solve flag, teleport or completion injection was used.
- ObjectSphereParity adapter tests passed: identical model part count, distinct
  colors, center/rim gain, shared smoothing, horizontal-only behavior, future
  enabled axes, limits, Euler continuity, blocked reconciliation and idle grabs.
- ObjectInput passed gamepad action registration, selection, stick-driven input,
  release and cleanup. ObjectMath, ObjectSafety and ObjectProtocol passed.
- The final two-client run passed all ten existing isolation checks: independent
  actual gates, unchanged personal frames/gravity, hidden foreign geometry/shadows,
  rejected foreign tickets, physical crossings at0/180 and separate completion,
  rewards and waiting transfers. It uses prompt/protocol adapters and real physics.
- Rojo build passed. Source was synchronized through targeted Studio MCP writes.
- Shared continuous sphere/optics regressions and Level7's138 aligned floor
  samples passed. Test runners, collision probe and fixture attributes were
  removed; Manual Studio persistence remains enabled.

## Remaining differences and limits

Gold rotates an environmental object, with server limits, collision and occupancy
protection. Level7 deliberately discards pitch/roll; a blue rim gesture that freely
rolls personal gravity contributes only its allowed yaw to gold. Gold's scene
orientation is the object's, independent of the personal frame. Its panel retains
Done/Cancel and connection/block notices. Release/cancel retains the last safe pose.

As with blue, normal dragging predicts smoothly and then reconciles server state;
network latency or a blocked turn can cause a visible correction. Actual object
geometry remains server-owned and rate-limited. A full revolution also requires
more pointer travel than the old gold widget because it now matches blue gain.

Touch uses the same native capture/final-sample path and has adapter coverage;
physical phones/tablets and physical gamepad QA remain outstanding. No production
data, purchase or publishing operation was performed. Evidence and the final saved
development version are recorded in `evidence/PP-LV07-FIX-002/`.

## Modified files and repeat checks

`ObjectNavigator`, `ObjectMath` and `ObjectControl.client` contain the object
projection, reconciliation and UI sizing. `continuous/Navigator`,
`continuous/Renderer` and `GravityNavigator` expose optional reusable appearance
and action settings with unchanged blue defaults. `ClientMain` exposes the local
camera-speed preference to the golden panel. No server or geometry file changed.

Run ObjectSphereParity and ObjectInput on a client, and ObjectMath/Safety/Protocol
on a server. For native comparison, drag center and rim on blue, restart the
ephemeral Level7 fixture, approach the pedestal, press E, repeat with gold, then
align the passage and walk to the portal. Test blocked feedback and a second
client independently. Remove fixtures before saving; leave Manual mode enabled.
