# PP-DUO-001 — Pod based split control prototype

Optional Duo uses First Alignment and the Pathfinder's existing physical avatar.
Solo remains the default. The final continuous course, multiplayer progression,
rankings, rewards and checkpoints are outside this prototype. Do not publish.

Saved to main development place `127176765363804` as development version **383**
on 30 November 2026, without publishing. Manual mode is restored; test hooks,
attributes, controller templates and runtime fixtures are removed. All seven
changed runtime sources checksum-match the repository. Rojo build and
`git diff --check` passed.

## Entry and controls

The additive Nexus staging inlay is centred at local `(49, 0, 26)`, away from
Continue and the authored Solo routes. Its cyan Sphere Pilot pod is centred at
local `(42, .12, 26)` and its gold Pathfinder pod at `(56, .12, 26)`. Framed role
boards explain the controls; floor orbit and footstep marks distinguish the roles.
Existing Nexus enclosure, lounges, seating, Gateway and all Solo templates remain.

Hold E, Button X or the native touch prompt while standing inside a pod to reserve
it. A server check requires the correct room, live upright character, proximity,
and no conflicting tutorial, seating, object, Guide, Watch or commerce operation.
Walking past is inert. Each pod has one occupant; an account can have one
reservation or session. The first occupant sees Waiting for Partner. Others see
Occupied. Both must remain eligible and inside their pods for the three second
countdown. Cancel, walking away, death or departure releases the reservation.

The pair starts a fresh First Alignment attempt. The Pilot rotates the existing
sphere, including horizontal, vertical and rim gestures, and controls framing.
The Pathfinder walks and jumps relative to the shared displayed camera. Compact
cards show role, partner and Leave; K or Button R3 also exits. Return to Start,
replay and level selection end Duo and return to Nexus before Solo selection.

## Authority and reuse

`DuoService` keeps reservations by pair and roles, and sessions by their two
members. Pair definitions accept independent IDs and authored frames, so more
pod pairs can be added without a matchmaking service. Only the server assigns
roles. Each input carries a session GUID, attempt epoch, exact subject ID and
character reference, plus a strictly increasing sequence. Wrong roles, stale
attempts and foreign targets are rejected. Raw Solo input cannot bypass an active
Duo grant. Accepted intent then uses the existing action handler and its movement,
rotation, rate, optical, proximity and gravity validation.

The Pathfinder retains the production continuous physics assembly. The Pilot's
own controller is removed while that consenting avatar is anchored in its pod,
hidden and made noninteractive; its appearance and effects are restored on exit.
There is no second playable rig or duplicate Pathfinder controller.

The prototype reuses continuous Navigator/Renderer gestures, orientation smoothing,
bounded suspension, collision masks, optical evaluation, screen movement mapping,
Framing/CameraView, obstruction fading and HoldPresentation lifecycle. It reuses
Guide/Watch's compact HUD and validated camera packet format/interpolation while
keeping Duo membership and authority separate. Guide/Watch logic is not rewritten.
Pilot camera packets are relayed only to the Pathfinder. The Pilot's cosmetic
remains a personal entitlement; displaying it never grants ownership.

Movement and jump during a hold are dropped rather than queued. StopMotion clears
movement; Pause separately cancels holds for either participant's menu. Leaving,
death, respawn, attempt/controller changes, camera timeout and player removal
revoke both grants first, cancel holds, clear presentation, restore each avatar
and return surviving participants to safe independent Solo control in Nexus.

## Progression and commerce

Prototype completion still requires the existing supported optical crossing and
goal checks. Its completion branch then returns the pair to Nexus before any
Solo completion, score application, permanent best, reward, badge or unlock path.
The attempt is classified as assisted, and no prototype performance is committed.
Manual persistence cannot save First Alignment as an active Duo destination.
Existing Solo data is preserved.

Hint, Skip and checkout requests are blocked during reservations and sessions.
No tickets or credits are consumed automatically. Receipts and their durable
journal remain independent. Personal coil ownership stays with the character
owner; the parked Pilot cannot lend a coil. Product IDs, sale settings and
production checkout configuration are unchanged.

## Verification and limits

Three real Studio network clients were used, with memory only profiles. Native
E prompts paired the participants; native Pilot horizontal, vertical and rim
drags changed the shared orientation. Native Pathfinder W and Space moved and
jumped the shared body while Pilot W/Space could not move it. Recorded W travel
was 7.6767 studs with direction dot .999984 against the displayed camera, and a
sampled native jump rise was 4.3933 studs. A stationary camera comparison measured
0 studs position error, .001196 radians rotation error and 0 degrees FOV error.
These are observations from the native input pass, not physical device results.

The scripted three client scenario uses actual production remotes, real physics
and server completion checks. Pod placement, role reservations and surface setup
are fixtures. Its floor, wall, ceiling and diagonal holds use temporary slabs;
they are not claims of native traversal of those surfaces in a Solo level. The
full First Alignment crossing uses scripted Pathfinder intent without a traversal
teleport. Server completion records an explicit prototype clear and grants no
Solo completion or performance record.

All 28 checks passed in the final three client run, including reservation
contention/cancellation, role and stale-target rejection, hold/menu cleanup,
shared optical support, the actual clear, repeated pairing, death/respawn,
unchanged Solo records, ordinary Guide/Watch afterwards and actual client
departures during both countdown and gameplay. Each staged surface hold drifted
less than .322 studs. The initial disconnect check was changed from a fixed
one second delay to awaiting actual client departure; the final run uses Studio's
client LeaveTest operation and confirms server removal before checking cleanup.

All eight additional two client recovery checks passed: Return to Start, replay,
character replacement, client controller disable/camera timeout, restarted client
view and proxy cleanup, simultaneous Leave idempotency, and restored own sphere
and walking controls. The controller trigger is an independent pre-authored test
LocalScript, so it can re-enable the production client after disabling it.

The iPhone 17 Pro simulator was tested in landscape (effective viewport 749 by
381). Input tracing confirmed Touch events; the Pilot sphere held and rotated,
and the native touch jump produced a 5.5993 stud peak rise. The role card and Leave
control were clear of the sphere and native touch controls. Virtual Button Y/B
focused and released the existing controller sphere binding. The available key
injector did not produce an analog gamepad axis; analog hardware remains untested.
Studio was reset to the default viewport.

Physical phone, tablet and gamepad QA, impaired network timing, extended soak and
the final cooperative course remain outstanding. Camera streaming uses the
existing 20 Hz relay and interpolation; stationary matching is not a claim of
zero latency during motion. Avatar/texture/audio asset SSL failures and existing
plugin warnings occurred in Studio, so asset delivery and subjective listening
quality are not certified by these tests.

Machine readable results are in `evidence/PP-DUO-001`. The fixture source and
scenario in `tests/Duo.*.luau` are excluded from the Rojo project and must never
be installed in a saved production controller. For repeat verification, use
Ephemeral Studio profiles, append the server/client fixtures to their respective
production scripts, run three clients and install the scenario only in the test
server. The additional recovery scenario also requires the controller fixture
pre-authored as `ReplicatedStorage.ParallaxDuoControllerFixture`; the client clones
it rather than attempting to write Script.Source at runtime.
Restore the clean scripts and Manual profile, remove test attributes and fixtures,
then save the development place without publishing.

## Changed files

- `src/DuoPods.luau`, `src/DuoService.luau`: additive pods, reservation and session authority.
- `src/ServerMain.server.luau`: input dispatch, shared state, lifecycle and reward isolation.
- `src/ClientMain.client.luau`: roles, input routing, shared camera and cleanup.
- `src/SyncHUD.luau`: role/wait cards and accessible Cancel/Leave actions.
- `src/LiveOperations.luau`, `src/StudioProgress.luau`: commerce and active destination guards.
- `default.project.json`: module mappings; test fixtures remain unmapped.
- `tests/Duo.*.luau`: reproducible fixture driven network verification.

The final save, source verification and Git checkpoint are recorded in the
completion report and evidence manifest.
