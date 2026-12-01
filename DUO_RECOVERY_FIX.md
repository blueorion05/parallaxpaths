# PP-DUO-FIX-001 — recovery, guidance and pod camera

Development place 127176765363804; starting development save 403. No publication or live records/marketplace changes.

## Causes and recovery policy

The original course used the shared 850-stud radial movement limit and ordinary swept hazards beneath its route. Neither gave the course a close, gravity-independent outer envelope. Generic movement rejection called `Duo:finish`, so reaching that radius or a finite gravity-speed violation ended both grants and restored Nexus. The sphere-hold movement shortcut also bypassed the generic spatial check. Normal unsupported continuous physics returned success without an air-duration failure check.

The course now authors one root-centre envelope relative to `DuoCourse.ORIGIN`: X -20…1220, Y -26…58, Z -48…48. This includes all ten sections, their side piers, wall/ceiling supports and ordinary jump space. It adds no collision geometry. The server checks it independently of gravity and sphere holds. A four-second unsupported-motion fallback bounds long falls that remain inside the long aqueduct envelope. Actual support resets that interval; a bounded sphere hold pauses it. A short unsupported jump alone does not trigger recovery.

Ordinary boundary failures and finite excessive gravity speed enter the existing checkpoint death/respawn lifecycle. The recovery phase is set before death, and repeated callbacks join the same recovery. Input is suppressed, holds released, unfinished traversal evidence reset and the latest Recovery pad selected (StartPad at checkpoint zero). Existing completed proof, roles, GUID and `DuoRun.started` remain. New character/controller grants use a fresh epoch and floor frame; both clients acknowledge readiness again. Readiness tolerates replacement packet tables and retries while recovering. The server also repeats authoritative recovery state while acknowledgements are pending: an initial upward probe exposed a readiness timeout, and a repeated upward physics probe succeeded after this repair. This avoids relying on a single new-character reference packet reaching a streaming client. A deferred Pathfinder death signal also cannot turn an ordinary death into participant loss during validation.

Invalid authorization, non-finite controller state, unexplained displacement, participant loss and bounded camera/controller initialization failure still terminate safely. Intentional Leave also retains its existing cleanup. After checkpoint 10, a boundary recovery retains Complete and the already-finalized time rather than reopening or retiming the finished run.

## Minimal feedback

Removed `DuoRun:cue`, server Cue polling/network messages, client cue state, and the target/solution billboard. No equivalent instruction panel replaces it. Timer, role/partner, checkpoint count, numbered activation effects, hazard warnings, architecture and the existing optical geometry/alignment presentation remain. Checkpoint effects no longer allocate a target marker or its UI.

## Pod view

Server reservation packets carry the exact authored pod reference. The existing camera render owner takes a queued-only branch using that pod's local -Z entrance. Its target is local (0, 8.2, -22), looking toward (0, 7.2, 0), with a 55-degree field of view. This authored framing keeps the character and role/status sign below the compact top bar on the tested desktop and narrow landscape views. It does not use the avatar's incoming gravity or a world-axis direction.

The same obstruction cast and local environment visibility handling remain active. Entry eases into the view; reduced motion settles directly. Waiting is stable. Cancellation releases that branch and briefly blends back to the normal Solo camera; launch initializes the existing shared course camera without blending across the distant course. A nearby-Nexus/context guard prevents stale reservation packets from casting across the distant course during a handoff. No new camera controller or render owner was introduced.

## Verification distinctions

Unmapped fixtures are in `tests/DuoFix001*`. Pod entry probes stage approach poses, then use production walk-in/capture and live camera measurements. Directional probes stage an initial pose, use production sphere rotation, wait for server-confirmed release, and record subsequent physics displacement/speed before recovery. They are not human-authored approach routes. Separate static out-of-envelope probes must not be counted as physical fall coverage. Course traversal uses the existing production-input driver without route poses or proof writes.

The evidence directory records actual test outcomes, measurements and cleanup. Physical-device comfort, adverse-network scheduling and unaided human puzzle balance remain outside these scripted/emulated checks. The newer uncommitted PP-LOBBY-FIX-002A seating work is preserved separately.

## Final results and saved state

- Final fresh two-client run: all ten sections cleared without a driver retry or false recovery. Real optical crossings, genuine jumps and ordered checkpoint proof remained required.
- Twenty measured physics-driven probes from staged starts: six principal directions, eight diagonal octants, departure during/after sphere holds, a high-speed impulse, a long in-bounds unsupported fall, and failures after checkpoints 1 and 5. Boundary failure began recovery in 0.054–0.403 seconds in these probes. The unsupported case reached the four-second air-time fallback (3.400 seconds after the final staging step).
- A separate static boundary probe after checkpoint 10 retained Complete, all ten proofs and finalized time. It is not counted as physics-driven coverage.
- All probes retained GUID, checkpoint and completed evidence, produced exactly one replacement character, restored a correct floor spawn and acknowledged a fresh epoch. Both rendered cameras matched at the sampled post-recovery idle points. Active-run clocks continued; completed time remained fixed.
- Eight final pod cases covered both roles and floor/wall/ceiling/diagonal approaches, with desktop and 515×339 landscape measurements. Exit restored the normal 75-degree Solo view. A native touch Exit also passed with Low/reduced-motion settings. See [mobile view](evidence/PP-DUO-FIX-001/pod-camera-mobile.jpg).
- Twenty-three Solo/social/lifecycle checks passed: native Guide movement, consent and release, Solo gravity/floor restoration, Watch synchronization/release, native Solo movement, independent IQ/progression and entitlements, intentional Leave, fresh launch, actual disconnect cleanup and no stale camera/guidance ownership. Mutual replay required both consents and restarted with a new GUID/checkpoint zero/timer. Duo Hint/Skip/paid-movement requests remained isolated.
- Final project/server/client logs contained no project script errors; only the pre-existing Studio plugin/avatar-asset warnings appeared. Rojo build, source compilation and preservation checks passed.

All seven changed runtime sources match the clean Studio source. All nine Solo builders, the extra WelcomeIsland builder, registry, Gateway, core gravity and the five newer seating-related sources match the preserved working files (comparisons normalize line endings/terminal whitespace). Manual, default viewport and test-player setting zero were restored; temporary attributes, remotes, scripts and previews were removed. Saved cloud development version **413**, never published. The Git checkpoint contains only this fix; the prior contact-seating changes remain separate in the working tree.

For repeat QA, the unmapped test client appends to ClientMain. The existing Duo002 and Duo003 server fixtures append to ServerMain; the pod, flight, course and regression scripts then exercise their production-input remotes. Remove all fixture appendices and restore Manual before saving. The final committed runtime sources contain none of these hooks.
