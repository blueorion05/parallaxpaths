# PROMPT ID: PP-GRAVITY-FIX-001

27 November 2026. Main development place 127176765363804. Not published.

## Confirmed cause

Production optical-span traversal and wall ascent reached Level5's dome without
placing the rig or changing geometry. Releasing diagonal gravity into the acute
roof / ExteriorWall5 / ChamberEastRear corner reproduced the reported failure.
At world (1493.075, 39.350, -47.235), root speed was about .005 studs/s,
up=(-.774451,-.580031,.252567), yet server support was nil. The live Humanoid
reported FallingDown with its state machine intentionally disabled by the shared
gravity controller. That engine label alone is not the grounding classifier.

The three observed contact normals were (0,-1,0), (-.373341,0,.927694) and
(-.391988,0,-.919971), within about .22 studs of the shrunken probe surface.
The normals physically contain up in their nonnegative cone, but the old
dot-weighted sum pointed elsewhere. This is an acute physical wedge with false
airborne classification, not stale ownership or a duplicate controller. Native
Space and walking could not escape before the repair. A native hold consumed the
entire 1.25-second air allowance; subsequent grabs were immediately refused.
No client input-cancellation fault was needed to reproduce it. Ordinary menu
interruption still intentionally cancels a gesture.

## Focused changes

- GravityController: solve feasible nonnegative pairs/triples of the same nearby
  observed normals. Preserve the ordinary single-face support-angle test, probe
  distances, collision masks, speed/force limits, physical collider and jumps.
  Remote walls and unsupported vertical sliding do not create support.
- continuous/Physics and continuous/Runtime: retain existing 1.25-second cumulative
  airborne suspension, 12-second supported hold, .6-second packet watchdog and
  six-stud displacement bound; carry explicit refusal/expiry reasons to snapshots.
- ClientMain: brief deduplicated feedback for budget, cooldown and watchdog
  refusals. The current level's selector row explicitly says Return to Start.
- ServerMain: validate that recovery request and restart only the owner's current
  registered attempt using existing entry, assistance teardown, spawn and movement
  guard reset functions. No arbitrary destination or client position is accepted.
  Recovery resets the attempt, not earned completion, wallet or unlocks.
- Added actual-corner probe and traversal regressions plus temporary live-VM
  diagnostics under tests/Gravity*. They are not Rojo-mapped into production.

The contact-only live patch restored support and the full budget at the same
trapped position without moving the character. A native hold remained active
beyond the airborne limit, and native Space then escaped; landing restored
availability. No force, collision or automatic-teleport workaround was necessary.
Return to Start is a deliberate fallback for other possible traps.

## Actual verification

All sessions used Studio memory profiles. Final sources were transferred using
the existing Rojo mapping and UTF-8; no historical place or redundant development
copy was opened. Presentation, camera policy, gestures and geometry are unchanged.

- Fresh-runtime production traversal reproduced the same corner with the fix;
  supported native hold/release and Space escape passed. Maximum observed physical
  hold settling in the native run was .322 studs; the existing cosmetic hold
  presentation stayed scoped to one visual with no render errors or idle proxies.
- Repeated native/navigator regrabs, intentional menu cancellation, the 12-second
  supported hold limit, actual airborne budget expiry, landing recharge, death
  during hold and healthy respawn were exercised. The live character retained
  exactly one gravity body and one controller attachment.
- The level menu's native Return to Start action moved from the dome to Stage5's
  authored start and issued a fresh epoch. Unlocks/completions were unchanged;
  an old-epoch Begin was ignored. No automatic contact recovery was added.
  A later full progress/wallet comparison also matched exactly, including all
  four earned clears, owned inventory and 40 Gleams from the traversal session.
- Full Level1–4 production packet-driven traversal passed. Level1 additionally
  covered optical alignment, cancellation, invalid crossing, supported completion,
  tutorial dismissal, replay, death/respawn and private collision masks. Levels2–4
  completed through existing gravity/optical routes with stationary geometry.
- Installed Level1–5 geometry/optical contracts and continuous SO(3), epoch,
  sequence, rate and malformed-packet checks passed.
- The existing isolated physical suite ran on a temporary cloned rig in this
  main-place Play session (only its place-zero fixture guard was adapted in memory).
  All 18 checks passed: slope/corner support, movement, jump/landing, unsupported
  falling, watchdog release and exhausted cumulative budget/regrab rejection.

One initial new dome fixture stopped on a transient low-velocity sample and grabbed
before final landing, correctly receiving the airborne limit. Its landing predicate
was tightened to the recorded corner position; this was not counted as a pass.
The corrected GravityDome fixture then passed all six route/corner/escape checks.
Native ceiling and wall holds exceeded the airborne limit; native ceiling keys
that pointed out of the corner moved along the supported roof, and a wall jump
separated from its support. Input aimed into an adjacent wall remained blocked.
The final UTF-8 UI check visibly rendered the airborne-budget explanation.

During a separate start-terrace keyboard smoke check, movement stepped off the
unaligned approach and produced an ordinary fall/death/healthy respawn. This is
not counted as a supported walking pass. The production floor traversal and
isolated supported-movement checks above passed.

## Limits and handoff

Game-wide zoom/framing consistency, optical FOV, differing follow/optical zoom,
enclosed-space obstruction handling, large accessories and particles remain
deferred. Physical mobile/gamepad and prolonged multiplayer/network checks remain
pending. The repair is not a claim that every possible geometry trap is eliminated.
No save schema, DataStore key, commerce, authored geometry or progression changed.

Final two-client CharacterHoldSync regression passed all 20 checks: independent
POV, Watch input rejection and shared target pose, consent Guide owner/helper
authorization, cancellation/release/Stop restoration, and one scoped visual without
non-subject avatar hiding. See tests/GravityFix.results.json and the sampled native
runtime record in tests/GravityFix.runtime.json.

Development cloud **version 239** saved after fixture removal; not published and
not reopened. Studio is in Edit with Explore enabled and ParallaxTestStage cleared.
All five installed changed production sources exactly match the repository;
temporary scripts/remotes and appended client hooks are absent. Rojo sourcemap
and Git whitespace checks passed. No live save records were accessed.
