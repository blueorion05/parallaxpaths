# PP-DUO-003 — Twin Paths refinement

Development place 127176765363804. This builds on PP-DUO-002 and preserves the newer, initially uncommitted PP-LOBBY-FIX-002A contact-seating work. No publication, live records, marketplace settings, rewards or Solo level additions are part of this change.

## Pods

The role stations are rounded limestone chambers with faceted glass, metallic collars, integrated role/status signs, a cyan orbit or gold footsteps, and a broad opening facing the Nexus arrival apron. Available, occupied, waiting and starting are server-owned states. The occupancy field and orbit are restrained client cosmetics.

`DuoCapture` temporarily takes over the existing continuous assembly using AlignPosition and its existing orientation constraint. It checks collision clearance before capture, cancels stale sphere holds, settles the real body upright and suppresses the normal motor during the transition. Its centre-of-mass correction follows the rotating rig. The body is never anchored for pod reservation. Both stations must settle before the countdown can start. Exit carries the same assembly to the nearby clear apron, checks overlap, restores collision/motor and retains the canonical floor frame. An interrupted or obstructed transition has bounded safe recovery. The pre-existing parked Pilot policy during an actual session remains separate.

Entry uses the actual server body inside the chamber, independent of gravity alignment. It does not reserve from outside the doorway or above the roof. The existing 2.5-second pod re-entry guard remains. It is unrelated to Nexus contact-seating rearm, which is unchanged.

## Ten-section review

All galleries share open aqueduct arcades, weathered stone, gold recessed moulding, low parapets, cliffs and cypress scenery. Decorative additions do not collide, touch or supply camera/gravity queries. The ten original section identities and ordered proof remain.

| Section | Architecture and traversal refinement |
| --- | --- |
| 1 Linked Beginning | Paired cyan/gold crowns, stone staging chevrons; wider first optical deck and more forgiving alignment. |
| 2 Broken Walkway | Broken cornice fragments and engraved landing; gap reduced from 8 to 6 studs. Genuine jump remains required. |
| 3 Rising Together | Ascending fins, broader wall/crest landing and stone moulding make the gravity ascent readable. |
| 4 Suspended Gap | Suspended rib/keystone, gold catch-face guides; longer launch and broader catch wall reduce simultaneous jump/turn precision. |
| 5 Rotating Corridor | Gyres and orientation rosettes identify floor, wall and ceiling transitions; wider supports preserve the three-plane route. |
| 6 Shifting Perspective | Opposed perspective arcs and a larger turning apron separate the two alignment decisions. |
| 7 Hazard Passage | Basalt spires, advance warning strips and narrower corrupted bands; floor and wall hazards still use real swept contact. |
| 8 Split Horizon | Contrasting offset arches, larger intermediate landing/apron and wider second deck give room to stop before realigning. |
| 9 Gravity Relay | Relay ribs and rosettes; both jump gaps are 6 studs, with wider staging for deliberate orientation changes. |
| 10 Twin Alignment | Twin laurels and a victory crown; broader upper apron/crown retain two optical crossings and a wall ascent. |

Default straight supports are 18 studs wide, optical decks 10, walls 22, and checkpoint landings 24. Optical tolerances are .12/.09. These are authored Duo geometry changes; Solo geometry and global movement/gravity rules are unchanged.

## Checkpoints and communication

Each checkpoint has a 16-segment engraved ring, numbered seal and short architectural markers. Both clients derive activation from the same confirmed server checkpoint. A check mark plus number distinguishes active state without color alone. One reusable burst/light pool emits six small particles and a short gold/cyan sweep. Low quality or reduced motion keeps static recognition and disables particles, animated sweep and light. Respawn retains activation; replay resets it; leaving restores neutral state and removes local effects. No new audio asset or intrusive checkpoint cue was added.

`DuoRun:cue` reads actual support, next authored node, optical authorization and motion to send a shared target with WAIT, TURN, aligned-path, safe-wall and jump guidance. It supplies no traversal proof. Timing, real jumps, support normals, optical crossings and ordered checkpoints remain server-authoritative.

## UI and performance

`DuoUIMode` owns queued/active Solo UI exclusion and restores the captured state. Hidden controls lose interaction/selection; stale social invitations are discarded. Existing server exclusions remain. Solo arrival/completion/path notices are suppressed while unrelated queued notification keys and receipt state are retained. Settings remains accessible. The sphere is hidden while waiting and belongs only to Pilot in active Duo.

The Duo card uses native TopbarSafeInsets: a 48-pixel row on wide screens and a compressed two-row layout on narrow ones. It contains only team time, checkpoint count, own role/partner and an 82×44 Exit/Leave control. Completion has two explicit consent choices. Native Backpack remains enabled.

The authored course has 1,572 BaseParts and 307 colliders. The added dress has no extra checkpoint lights per section. Optical rendering caches only route parts in Duo and invalidates that cache when streamed descendants change; Solo rendering follows its existing path. This is a complexity observation, not a physical-device frame-rate benchmark.

## Verification and limits

Evidence and reproducible, unmapped Studio fixtures are under `evidence/PP-DUO-003` and `tests/Duo003*`. Tests use Ephemeral profiles. Approach tests stage starting poses and then use production movement/autoreservation; they do not prove a human can naturally reach every approach pose. Course drivers send production input only along the route; they do not set course poses or grant checkpoint proof. Forced deaths are lifecycle probes, not a casual difficulty/death-rate benchmark.

Two real-client runs cleared all ten sections: one without traversal deaths, and a final-source run with nine intentional checkpoint deaths. Every recovery retained the pair, clock and completed checkpoints, restored a floor frame and issued a fresh epoch. Both clients recognized checkpoints. The final run used Low/reduced-motion on Pathfinder and Medium on Pilot. There were 33 passing pod checks and 18 passing lifecycle checks, including waiting death, active disconnect, stale/wrong-role rejection, conflicting Guide/Watch requests, cleanup and no Solo IQ/progression. A separate waiting disconnect and camera-loss cleanup also succeeded. Native touch Exit worked at 515×339; native Solo movement afterward covered 10.3 studs. The receipt-notification test used an injected visual key, never a receipt or purchase.

An initial forced-respawn run ended safely after checkpoint 5. Recovery validation was hardened to tolerate the authorized character-replacement gap; the final nine-recovery run passed. The diagnostic record is retained. No server traversal evidence was relaxed.

A 180-frame Studio sample averaged 68.7 ms, with a 169.6 ms maximum, while the two-client test was running. Window/background scheduling was not controlled, so this is not an isolated renderer benchmark or evidence of acceptable mobile frame rate. The larger decorative scene and glass overdraw still need physical-device profiling. Human pairs still need to assess unaided discovery, no-voice communication, pacing and fairness, especially sections 4, 7–10. Studio phone simulation does not establish sustained touch comfort or adverse-network behavior. No claim of fully balanced or human-validated difficulty is made.

All 15 changed runtime sources compiled and matched Studio. All nine Solo builders, Gateway, registry, contact-seating modules and core gravity remained preserved (the gravity-controller Studio/file comparison differs only in its terminal newline). Manual was restored, temporary hooks/attributes/previews removed, device simulation stopped and TestService.NumberOfPlayers remained 0. Cloud development version **403** was saved, never published. The Git checkpoint contains PP-DUO-003 changes; the pre-existing contact-seating working changes remain separate and uncommitted.

## Images

- [Before pods](evidence/PP-DUO-003/before-pods.jpg) / [after pods](evidence/PP-DUO-003/after-pods.jpg): isolated builder previews, viewed from each design's entrance. The new doorway faces Nexus arrival.
- [Before course](evidence/PP-DUO-003/before-course.jpg) / [after course](evidence/PP-DUO-003/after-course.jpg): matched authored preview camera.
- [Phone gameplay](evidence/PP-DUO-003/phone-pathfinder.jpg) and [narrow waiting](evidence/PP-DUO-003/narrow-waiting.jpg): native landscape simulation. The narrow waiting image includes an explicitly injected receipt-notification visual fixture; it represents no purchase.
