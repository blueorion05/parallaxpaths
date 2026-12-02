# PP-LOBBY-FIX-002A — Contact seating and lobby modernization

This amends the automatic-seating rules of PP-LOBBY-FIX-002. The explicit amendment takes precedence: any actual seating-region contact may seat an eligible player, including fast falls and arrivals with opposite gravity. Passing outside the region does not seat. There is no approach-intent, heading, speed or gravity-orientation filter, and no manual seating prompt.

## Interaction and safety

The existing server PreSimulation loop checks the actual spherical character body against24 authored cushion regions. The existing exact sphere/box sweep from HazardService is reused only as a contact query; no hazard damage is involved. Sweeps catch contact between samples. Clients cannot claim a place. Occupancy, live character, lobby context and existing Sync/Watch/Duo exclusions remain server-authoritative.

The shared character constraint assembly settles the body into its authored seat and smoothly rotates the shared gravity frame toward the chair. The server publishes that same frame to the personal sphere and follow camera. A fresh epoch cancels any prior sphere hold and stale packets. The chair absorbs excess arrival momentum, then positional constraints settle at a bounded speed without root-position teleports or anchoring. Gravity remains seat-relative after standing.

Jump blends out the existing avatar sit animation and moves the body to the authored standing apron. Collision returns only after the body has reached a clear position and slowed. A per-character region-exit guard prevents automatic reseating until the body has left that furniture's seating regions. This has no arbitrary cooldown timer. Death, character replacement, departure and level changes clear occupancy, animation and constraints.

Server checks reserve a clear standing apron and reject a blocked route to the seat. The occupied furniture is excluded from that movement query because sitting intentionally brings the sphere into it. Other environmental collision remains checked. Missing sit animation or unsafe clearance fails closed.

## Modernization audit

| Interaction / presentation | Result |
| --- | --- |
| Press E to sit and manually match gravity | Removed; direct contact aligns the player automatically. |
| Sit / Stand prompt and “Match gravity” instruction | Removed from server and presentation code. Jump is the standing action. |
| Seated sphere capture conflicting with chair control | Contact releases the hold and retickets it; the existing seated gesture suppression remains. |
| Abrupt opposite-gravity change | Exponential orientation blending drives body, personal gravity and replicated sphere frame together. |
| Repeated automatic reseating | Guard rearms only after leaving the cushion region. |
| Generic upholstery edge | Existing trim becomes coordinated metal and gently warms to brass while occupied; no additional light, particles or floating label. |
| Architectural typography, sign spacing and local orientation | Retained the approved framed navy/gold boards and title/destination hierarchy. |
| Continue / replay | Retained the current destination display and deliberate existing selector. No new modal on passing a sign. |
| Duo stations / Exit Pod | Existing walk-in stations already avoid entry prompts; explicit exit preserves player agency. No Duo behavior changed. |
| Lighting and open space | Retained the three quality/distance-limited accent lights and approved spacious interiors. No decorative expansion. |

## Standing design principle

Future Parallax Paths implementations should prioritize modern, intuitive, responsive, cross-platform experiences. Do not retain a legacy interaction pattern merely because it is easier to implement. Proactively remove unnecessary steps and redundant prompts while preserving deliberate puzzle challenges, understandable feedback and player agency. Contextual behavior must still have clear boundaries and safe server authority.

## Verification

The two-client integration run passed **40 checks** with two actual Studio network clients. It covered all six arrival directions with setup velocities16/60/140/240/80/110studs per second, incoming mismatched gravity, jump exits, region-exit rearming, a near miss outside the region, falling onto actual furniture, exclusive occupancy, peer animation/orientation on floor/wall/ceiling, friends retaining different gravity, seated death/respawn, level-selection cleanup, selector return, locked-level rejection and physical Continue into unlocked Level1. There were no IQ grants.

The single-client run passed37 checks, with routing resumed after dismissing the existing free Level1 tutorial through its presentation actions. Native Space separately stood the player from the actual sideways and ceiling benches with health100, collision restored and seat-relative gravity retained. A production-input walk into an armchair seated without E, and native Space stood it.

The six-direction tests deliberately use an isolated, noncolliding copy of an authored seat region so that furniture or the enclosure cannot prevent contact from a particular side. Pose/velocity fixtures set up these cases and the real furniture falls; production PreSimulation contact detection, occupancy and constraints perform the seating. These are contact/physics and replication tests, not claims of complete native traversal routes. One low-speed ceiling setup bounced off furniture before reaching the cushion; the repeated-contact lifecycle setup was adjusted to make actual region contact. The test-only cleanup now tolerates the Nexus room unloading after Continue.

Actual floor, wall and ceiling sit clips reached weight1, with the upper-leg/up dot approximately-.052. Server and peer up vectors settled to the authored surface. Visual inspection used the existing follow camera and obstruction handling; screenshots do not establish subjective comfort on every device.

The preservation audit passed1088 enclosure rays and exact enclosure, canonical Gateway and Continue-trigger comparisons. All nine playable template counts and pivots remained unchanged. All five changed runtime sources plus ten preservation sources checksum-match Studio. Rojo build and `git diff --check` passed.

The lobby factory now contains1531 parts, including24 additional invisible noncolliding query regions; colliders remain120, cosmetic sphere meshes174, and the existing three accent lights are unchanged. Occupancy uses existing trim with no new lights or effects. No fresh hardware FPS comparison was performed in this amendment. Physical phone/tablet/gamepad, unusual avatar scales/rigs and simulated-latency validation remain outstanding. Missing sit animation and unsafe clearance remain guarded failures.

Network startup required sign-in to the separate test Studio and the Studio test player setting2. The final network run passed; the setting was restored to0. Test data used the ephemeral Fresh profile, with Manual restored afterward.

- [Floor contact seating](evidence/PP-LOBBY-FIX-002A/floor-contact.jpg)
- [Sideways contact seating](evidence/PP-LOBBY-FIX-002A/wall-contact.jpg)
- [Ceiling contact seating](evidence/PP-LOBBY-FIX-002A/ceiling-contact.jpg)
- [Two-client results](evidence/PP-LOBBY-FIX-002A/two-client.json)
- [Single-client results](evidence/PP-LOBBY-FIX-002A/single-client.json)
- [Complete verification and modified files](evidence/PP-LOBBY-FIX-002A/verification.json)

## Files and preservation

Runtime changes: `src/SocialSeating.luau`, `src/NexusInterior.luau`, `src/NexusPresentation.luau`, `src/continuous/Physics.luau` and `src/continuous/Runtime.luau`. Studio-only contact fixtures are in the three `tests/NexusContact*` files and are never mapped by Rojo. `AGENTS.md` records the standing design principle and current contract.

The lobby factory adds24 invisible noncolliding contact regions and reuses existing trim. No dimensions, enclosure, Gateway, Continue trigger, playable level builders, registry, progression, rewards, commerce, persistence schema or Duo source changes are part of this amendment.

Saved main development place127176765363804 as version **395** on 1 December2026. Unpublished. Manual restored; temporary hooks, scripts, isolated regions and attributes removed. Test player count0. Recovery sources are retained in `ServerStorage.PP_LOBBY_FIX002A_Recovery` with previous development-save reference389. No asset uploads or publication.
