# PROMPT ID: PP-CAMERA-002

27 November 2026; main development place 127176765363804. This correction
supersedes the independent optical/follow zoom scales and zone arm described in
CAMERA_ZOOM.md, HYBRID_CAMERA.md and CORE_FIX.md. Their gameplay authority and
zone boundary contracts remain intact.

## Confirmed causes and change

The former optical 20–85° lens and follow 8–40 stud boom represented different
screen scales. Default reference-avatar height varied by more than tenfold.
Independent zoom memories restored different preferences at zone crossings.
The dome also changed orbit direction through its authored interior arm and
automatic lift/side clearance search. Ray-to-avatar collision retracted for
intervening walls even when environment fading could clear the sightline.

`continuous/Framing` now defines one preference: 1 targets a five-stud vertical
reference at 10% of viewport height; .75–1.25 permits roughly 13.3–8%.
Wheel/D-pad steps retain the .14 exponential gain; cumulative pinch uses the
same bounds. The reference excludes accessories so a large wing cannot change
the player's zoom. Actual posed body bounds are also recorded in the evidence.

Follow views use 75° FOV and a derived, globally bounded 24–40 stud requested
boom (at the current preference limits, 24.44–40). Optical views retain their
authored origin. Once per room/character/context entry, camera-space avatar
depth calibrates the lens to the same projected scale. Ordinary walking and
sphere rotation do not recalibrate or autozoom. The optical lens stays within
12° and the authored FOV; actual projection/space constraints can limit scale.
The preference is never overwritten by those constraints or obstruction.

Both modes use the current canonical sphere ray and roll. Follow zones select
context without a second arm; positional transitions remain on the current ray,
never blending an old sphere orientation. Camera-endpoint overlap checks avoid
placing the near camera volume in colliding architecture. Only endpoint blockage
retracts the boom, with a .2-second restoration delay and eased recovery. Walls
between camera and avatar fade locally to .94; camera-containing architecture
is hidden immediately. Optical clues and route parts remain excluded. Existing
explicitly owned avatar visuals, uniform close fade and pre-hold restoration
remain unchanged. No environment or avatar collision is disabled.

Files: `src/continuous/{Framing,CameraView,Visibility}.luau`, `src/SyncCamera.luau`,
`src/ClientMain.client.luau` (Studio diagnostics), `src/LevelRegistry.luau` (remove
Level5 camera arm only), `default.project.json`, focused tests and documentation.
Sync camera validation accepts the shared 12° presentation floor. Server optical
evaluation still uses the authored camera/FOV, not presentation packets.

## Measured actual gameplay

Each row is default / zoom-in limit / zoom-out limit, after settling. Height is
the five-stud vertical reference as a percentage of viewport height, not a claim
about every avatar package's silhouette. Body screen bounds exclude accessories.
Full samples: `tests/CameraConsistency.measurements.json`.

| Level/context | Before height % | After height % | Before separation, studs | After separation, studs |
|---|---|---|---|---|
| 1 optical | 6.04 / 15.24 / 2.93 | 9.92 / 13.22 / 7.93 | 93.05 throughout | 93.05 throughout |
| 2 follow | 25.17 / 61.29 / 12.70 | 9.84 / 13.05 / 8.05 | 20.39 / 8.43 / 40.37 | 33.12 / 24.98 / 40.50 |
| 3 follow | 26.65 / 66.05 / 13.37 | 9.91 / 13.17 / 8.09 | 20.15 / 8.19 / 40.12 | 32.90 / 24.76 / 40.28 |
| 4 optical | 2.76 / 8.67 / 1.67 | 9.97 / 13.29 / 7.97 | 163.58 throughout | 163.58 throughout |
| 5 optical | 2.59 / 8.84 / 1.70 | 9.97 / 13.29 / 7.98 | 160.42 throughout | 160.42 throughout |

After-change actual body height at default: 9.71%, 8.84%, 9.30%, 9.95%, 9.90%
for Levels1–5. Pose and viewing angle explain the remaining variation.
Optical default FOV is about 30.32° / 17.44° / 17.77° in Levels1/4/5;
physical optical separation is intentionally unchanged.

At the dome entry, before-change default/in/out measured 16.42/8.73/16.42 studs
and 25.38/47.89/25.38% reference height: zoom-out was collision-limited despite
a 40-stud request. After-change entry samples were 25.75/24.61/29.08 studs and
12.66/13.25/11.21%. Clear chamber framing restored to about 32.72 studs and 9.96%.
A stationary 120-frame sample varied by zero measured studs. Native wheel in
the chamber measured 24.63–40.15 studs, 13.24–8.12%, with unchanged sphere frame
and gravity. Native W moved 4.54 studs, forward agreement .9999998.

Production sphere rotations on diagonal / wall / ceiling / floor gravity
measured 32.67 / 25.98 / 32.98 / 32.77 studs and 9.98 / 12.55 / 9.88 / 9.95%.
All kept the subject on screen, health 100, no leftover proxy and uniform visible
part transparency. Horizontal/vertical/rim navigator holds and cancellation
restored the real coherent avatar. Screenshots were captured from gameplay,
without edit-time camera overrides.

## Verification and limits

Clean Level2/3/4/5 production-input routes passed server-confirmed completion;
Level5 also passed optical/follow exit/re-entry and the unnumbered waiting
platform. No traversal teleports, injected gravity/completions or geometry edits.
Installed Levels1–5 geometry checks, 45 sphere-ray/roll/framing cases, 16 input
bases, eight synthetic R6/R15 hold cases, continuous protocol/SO(3), optical
depth/aperture rules and acute-corner contact-cone checks passed.

The fresh Level1 route also passed supported completion/tutorial dismissal,
replay, arbitrary sphere release/cancellation, invalid crossing fall and actual
death/respawn reset, plus private collision masks. A non-default preference 1.13
survived optical/follow level changes and an additional actual respawn; the clean
probe reported no errors.

Two actual clients passed all 26 optical/follow Watch and consent Guide checks:
independent position/FOV/preference, shared final pose/FOV, blocked observer and
owner zoom, and STOP restoration of independent roles and saved preference.
One client reached the dome via production sphere/movement packets. Independent
camera position moved zero measured studs; FOV drift after waiting for zoom
convergence was .000040–.000063°. The first fixed-delay fixture sampled a .019°
easing remainder; the test now waits on measured value/target convergence.

The final two-client CharacterHoldSync suite passed all 20 checks: full held
orientation, independent ownership, scoped Watch/Guide visuals, blocked inputs,
cancel/release/STOP restoration and no remaining proxy models or hidden avatars.

The optical sweep checked 9,774 combinations across Levels1/4/5: yaw at 2°
intervals, three tilt/roll poses, min/default/max zoom and both hysteresis states.
No rendered alignment was accepted while the canonical server evaluator rejected
it. Every sample retained the authored origin and never widened the authored
lens. This is sampled evidence for the existing content, not exhaustive proof
for arbitrary future optical geometry. Narrowing magnifies landmark differences;
the unchanged server state continues to gate all private route rendering/support.

During development, a removed query's stale reference caused render errors in
the first candidate; it was removed and the complete measurement run repeated
without camera errors. Tests first invoked against the wrong mode/context were
rerun correctly. An interrupted route used for extra chamber measurements failed
after the avatar was deliberately moved off its queued route; the subsequent
clean full Level5 route passed. These failures are excluded from passing evidence.

Close endpoint constraints can still temporarily change apparent size. The
six-stud emergency floor and camera-containing environment fade remain fallbacks
when the selected ray has no room. Bounds checks conservatively approximate
non-box collision shapes. Large accessories/particles, physical touch/gamepad,
very different avatar packages and prolonged device/network stress remain limits.
The optical crop favors avatar readability over the old very wide overview.
Future levels with farther authored origins or very broad clues need visual QA;
no per-level zoom override is introduced. No publication or live save access.

Release checklist: desktop wheel and W, level routes, sphere poses, optical
authorization, obstruction recovery, transitions/respawn, synthetic hold
integrity and two-client sharing passed as described above. Physical mobile
pinch/gamepad, additional avatar packages and extended network/device stress
remain unchecked. Programmatic cumulative pinch bounds/end checks passed.

## Checkpoint and cloud state

Development cloud **version243** saved after fixture removal; not published or
reopened. Studio is in Edit, Explore enabled and ParallaxTestStage cleared.
All six changed production sources exactly match the repository. No temporary
test scripts/remotes/modules or appended client hooks remain. Synchronization
used the existing Rojo mapping with targeted Studio Source writes; Rojo sourcemap
and Git whitespace validation passed. The camera correction is committed as
`Unify camera zoom and preserve sphere framing across contexts`.
The pre-existing modified backup RBXL and untracked GuideUI fixture are excluded.
