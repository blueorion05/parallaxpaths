# PP-DUO-002 — Twin Paths

Optional Duo now has automatic walk-in stations and one continuous cooperative
course. Solo remains independent. The course uses internal session context -1,
never a Solo registry entry, unlock, IQ source or saved destination. No publication,
marketplace changes, new currencies, rewards or leaderboards are included.

## Stations and controls

The existing Nexus staging position is retained. Cyan orbit inlays identify the
Sphere Pilot; gold footsteps identify Pathfinder. Limestone posts, navy/gold
vector role boards, subtle glass fields and two shadowless, distance-limited
lights preserve the Nexus identity. Client animation respects quality and reduced
motion. Authored orbit pivots prevent phase jumps when the station scan refreshes.

The server checks actual upright character occupancy, health, Nexus context and
conflicting operations before reserving a role. There is no entry prompt or touch
event authority. A reversible AlignPosition constraint centres the existing body;
server movement/jump input is suppressed and displacement has a containment guard.
Queued avatars are not anchored. Exit Pod removes the hold, restores input and
places the avatar on the clear apron, with a 2.5-second re-entry guard. Mouse,
touch, K, gamepad Back and R3 support exit. Both live occupants must remain valid
through the three-second countdown. An abandoned reservation expires after two
minutes rather than retaining an immobilized character indefinitely.

During play Pilot retains the production blue sphere gestures, zoom and gravity;
Pathfinder retains movement/jump intent on their existing physical assembly.
Pilot's own avatar remains parked, hidden and noninteractive in Nexus, as in
PP-DUO-001. Leave Duo, K or R3 revokes both grants and restores independent Nexus
control. The Roblox menu remains available and cancels an active sphere hold.

## Continuous course

`DuoCourse` authors a connected 1,200-stud aqueduct at `(6000,60,0)`. Its ten
atomic streaming galleries share piers, recessed connections, gardens, limestone
and azure surfaces, gold cut-edge landmarks and dark recovery pits. Distinct
cornices, ascending fins, suspended ribs, gyres, arches, basalt spires and the twin
laurel crown distinguish sections. There are 910 BaseParts, 307 colliders and no
course lights. Four of those colliders are authored gravity crest bevels. All
decorative landmarks are non-colliding and non-queryable.

| Checkpoint | Section | Cooperation and physical evidence |
|---|---|---|
| 1 | Linked Beginning | Pilot aligns the first optical deck; Pathfinder crosses it to the supported landing. Linked crowns mark the entrance. |
| 2 | The Broken Walkway | A new optical crossing leads to a running jump from the launch onto the far walkway. Broken cornices mark the gap. |
| 3 | Rising Together | Floor-to-wall gravity, an actual wall ascent and a bevel crest lead to an elevated landing and descent ramp. |
| 4 | The Suspended Gap | Pathfinder jumps from the launch; Pilot changes gravity to catch the separated wall, then releases onto its upper landing. |
| 5 | Rotating Corridor | Traverse the first wall, ceiling underside and descent wall. Restore floor gravity while still supported before dropping to the return floor. |
| 6 | Shifting Perspective | Two optical orientations, a recessed turn and sightline baffle prevent a straight walking route. |
| 7 | Hazard Passage | Two flush floor strips and one wall strip reuse the proven swept spherical-body hazard service. Running jumps and a wall-gravity jump pass them. |
| 8 | The Split Horizon | Two alignments separated by a six-stud jump and offset turning apron. The far gallery begins at the second bridge endpoint to give unambiguous support evidence. |
| 9 | Gravity Relay | Entry jump, wall/ceiling/descent sequence and a final six-stud jump. Rotate to floor gravity before walking below the descent wall's lower edge. |
| 10 | Twin Alignment | First optical deck, wall ascent, upper apron and a second diagonal optical deck lead down to the twin-laurel finish landing. |

No section portals or Solo level transitions occur. The final sections combine
the same gravity, sphere, optical collision and jump systems already in production.
Global gravity, jump height and Solo geometry are unchanged. Section 8's baffle
was moved beside its jump corridor after a real collision blocked the route.
Its jump margin and the last relay jump were refined during latency testing.

## Checkpoints, timing and authority

`DuoRun` stores only ephemeral run evidence. Checkpoints must occur in order.
Authored nodes require actual server support on the expected surface, a compatible
gravity normal and bounded proximity. Optical crossings additionally require the
server-authorized route and sustained entry-to-far-side deck contact. Required
jumps use a real server launch, its prior support, airborne samples and subsequent
landing; a coordinate visit cannot substitute for the jump. The final landing
also requires all preceding evidence, upright floor gravity and no sphere hold.
MovementGuard still invalidates impossible movement. Visible architecture limits
obvious bypasses, while the ordered evidence prevents falling or wall-walking to
a distant checkpoint from earning credit. This is a prototype validation policy,
not an exhaustive exploit-resistance certification.

The server clock starts after both clients acknowledge the new streamed view.
Waiting and countdown time are excluded. Ordinary deaths retain the GUID, pair,
clock and activated checkpoints; the current section's partial evidence resets.
A fresh character and epoch resume on the last checkpoint's safe floor frame.
Camera interruptions during recovery have a bounded loading grace. Ordinary
camera loss, unexpected character changes and departure invalidate the attempt.

Finish requires both members to remain valid. The server freezes the duration to
milliseconds and publishes both usernames, deaths and ten cleared checkpoints.
Return to Nexus ends the run. Replay Together records separate consent from both
members before assigning a new GUID, zero checkpoints and a new playable clock.
Neither client supplies completion time, checkpoint proof or a streamed region.

## Camera, streaming and isolation

The supported server-only AddReplicationFocus API gives Pilot an additional focus
on the moving Pathfinder root. Both clients also receive a server-owned authored
section focus. Root focus follows the body across the full distant course and is
replaced after respawn; replay retains an unchanged root focus. Extra focus parts
and registrations are removed on cleanup. StreamingEnabled remains true, with
the existing 64/1024 minimum/target radii. Gallery and bridge models are atomic.
The client requests readiness around the server-authored focus only.

The existing validated 20 Hz camera relay and 75 ms interpolation remain. Motion
is intentionally buffered, so the views are not zero-latency identical. In 55
sequential paired samples during a wall ascent, mean camera position difference
was 2.203 studs, maximum 25.003 studs and maximum angle difference 27.956 degrees.
Samples include rapid rotation and camera reset boundaries; they are observations,
not a perceptual comfort or network-latency benchmark. Stationary finish views
and the final server time matched on both clients.

GUID, epoch, subject, exact character, role and increasing sequence validation
remain separate from Guide/Watch. Raw Solo inputs cannot bypass a Duo grant.
Movement and jumps during sphere holds are dropped, never queued. Pause cancels
holds independently of StopMotion. Paid coils are unusable during reservation
and Duo, while ownership and absolute trial expiries remain intact. Hint/Skip
checkout remains isolated. Solo progression, IQ, best times, receipts and product
configuration are preserved; no Duo destination reaches Manual persistence.

## Evidence and repeat verification

Evidence is in `evidence/PP-DUO-002`; fixtures and drivers in `tests/Duo002.*`
are deliberately excluded from Rojo. All Studio tests use Ephemeral profiles.
They must be removed from controller sources and the saved DataModel afterwards.

Three real network clients exercised physical traversal and outsider rejection.
The intent driver calls the real client sphere and movement paths. Course clears
do not teleport the body, set node/checkpoint proof or bypass the server validator.
Pod placement, protocol probes, trial seeding, forced deaths, a staged ceiling
pose and an invalid coordinate warp are explicitly synthetic setup/negative tests.
They are not native traversal claims.

The first development clear was 07:14.527 with 11 deaths while geometry and driver
approaches were refined. The landmark builder then cleared in 04:33.655 with two
deaths. Mutual replay under 30/30 ms inbound/outbound delay, 12/15 ms jitter and
0.2/0.3 percent packet loss completed all ten checkpoints in 09:18.873 with eight
retries, including the final section 8/9 refinements. Those times include test
inspection pauses and are not course par times. Network settings were restored
to six zero values on both clients.

Native keyboard walk/jump and Pilot mouse drag were accepted in the new course;
the exploratory movement left the entry platform and recovered normally. The
clean final-source run traversed all ten sections in 05:07.702 with two deaths:
the native entry experiment and one scripted section 8 miss. The harness stopped
on that miss; a natural checkpoint recovery followed by a repeated section 8
and actual section 9/10 traversal completed the same run. Both the initial harness
failure and complete server proof are retained, rather than calling it a single
uninterrupted automated pass. All 25 lifecycle checks passed, including queued
exit/death/disconnect, trial suppression, recovery, invalid-warp rejection,
character replacement, simultaneous leave, ordinary Guide/Watch, camera loss,
active disconnect and unchanged Solo progression/performance records.
Native walk-in re-entry from the apron, queued walking/jump confinement, K exit,
virtual gamepad Back cancellation, mouse replay and Return to Nexus were checked.
The iPhone 17 Pro simulator used landscape left/right at an effective 749×381;
the waiting/gameplay/finish panels were inspected. Traced Touch events activated
Exit Pod and replay consent. Exit Pod's touch target is 84×44. Studio was reset
to its default viewport.

Physical phone/tablet/gamepad play, analog controller axes, low-end GPU/memory,
larger simultaneous-pair populations, prolonged soak, severe loss and subjective
camera comfort remain unverified. Fast rotation produces visible relay lag, and
camera reset boundaries deserve further human playtesting before ranked timing.
The hazard/jump route remains execution-sensitive. Existing Studio plugin and
asset-type warnings occurred; asset delivery and audio comfort are not certified.
Leaderboards, saved partner records, anti-cheat hardening and reward design remain
future milestones. Do not publish.

## Delivery

Runtime mappings are in `default.project.json`. The new Course, Run, HUD and
Presentation modules supplement DuoPods/DuoService and focused client/server
hooks; shared Continuous.Runtime only selects a per-run profile and route list.
Solo builders, registry, core physics, movement mapping, receipts and marketplace
settings are unchanged. Final source matching, fixture cleanup, Manual restoration,
cloud development save and Git checkpoint are recorded in the evidence manifest
and completion report.

Saved to the main development place as cloud development version **389** on
30 November 2026, without publishing. All ten changed runtime sources compiled
and matched Studio after temporary fixture removal. Manual mode, default viewport
and six zero network settings were verified. Rojo build and `git diff --check`
passed; temporary build/one-off integration scripts were removed. The final timer
HUD also hides with custom modals; that final visibility guard was compiled and
source-matched after the gameplay runs.
