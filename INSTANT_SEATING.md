# PP-LOBBY-FIX-003

Saved development version **415**, unpublished. Changes build on the current413 development state, preserving newer Duo work and prior contact-seat changes.

SocialSeating owns server contact and exclusive occupancy. Physics now immediately assigns the authored seat pose and gravity frame, with a rigid positional restraint only while seated. Jump destroys that restraint immediately and applies the existing six-stud gravity-relative jump speed, including the current jump multiplier. There is no standing-apron movement, waiting phase or jump buffer used to initiate standing. Short .06-second animation blends do not gate physics or input.

The spherical collider stays enabled. Temporary NoCollisionConstraints exclude only the occupied furniture until the body leaves its contact regions, avoiding a visible forced clearance move. Other environment collision remains active; occupied-pose clearance is checked. Death, departure and controller cleanup destroy exclusions. Region-exit rearm prevents immediate recapture. Invisible cushion regions are broader/taller for side and back access; decorative geometry is unchanged. Authoritative placement resets MovementGuard, preventing false recovery after a back approach.

Modified runtime files: src/SocialSeating.luau, src/continuous/Physics.luau and src/NexusInterior.luau. AGENTS.md documents the new contract. Three modules and the restored main server match repository sources after newline/trailing-whitespace normalization. Rojo build and diff whitespace checks passed. Manual restored; runtime timing hooks and test probe scripts removed. Recovery retained in ServerStorage.PP_LOBBY_FIX003_Recovery.

Thirty initial physics integration checks passed across six contact directions, mismatched gravity and floor/wall/ceiling contact, immediate release and jump velocity. After the movement-validation correction, actual native back contact passed and all three real furniture orientations were rechecked: health100, collision enabled immediately, authored gravity dot1 and upward velocities32.17?32.99studs/second approximately50ms after jump. Native keyboard front/side contact and simultaneous Space plus movement also passed.

Measured server admitted-contact-to-placement processing was1.69ms in an early sample and1.97?2.28ms in final samples. Release processing was0.16?0.28ms. Native Space-to-client-observed release was64.5ms initially and63.0ms in the final sample. Contact detection is sampled each simulation frame; these processing measurements exclude that sampling delay. Native client timing includes local Studio transport/render scheduling and is not a production latency guarantee.

Two-client replication was not rerun for this amendment; the server occupancy and replicated Animator architecture remain. Physical mobile/gamepad, unusual rigs and latency simulation remain untested. Six-direction/falling tests use explicit setup fixtures, with production seating physics; native movement tests also use staged starts. No other level, Gateway, progression, commerce, persistence, Duo or decoration sources were changed by this task.

[Measured verification](evidence/PP-LOBBY-FIX-003/verification.json)
