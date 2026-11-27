# PROMPT ID: PP-CHAR-FIX-002

27 November 2026. Main place 127176765363804, universe 10772215833.
Cloud development **version 235** saved after fixture removal; not published.

## Confirmed reproduction and cause

**Abandoned dummy:** ordinary walking, release and rapid regrabs initially left
zero idle proxies. Interrupting/restarting ParallaxClient during a real native
sphere hold reproduced the stationary duplicate in Level5. Its model was the
local-only `Workspace.SphereHoldPresentation.HeldAvatar`, created by
continuous/HoldPresentation for that controller. It had CosmeticOnly=true and
Holding=true, no server counterpart and no Player character ownership. The real
character moved 11.288 studs away. A subsequent hold briefly produced two proxies.
CameraView's name lookup selected the abandoned one as its turquoise outline and
near-fade target, even though the new controller did not own it.

The controller unbound render callbacks at destruction but did not dispose its
proxy or restore its appearance. A stricter test of the initial repair also
confirmed Roblox skips callbacks belonging to a destroyed script: handoff cleaned
up, but teardown without a replacement still left one model. An independent
event observer now owns those cleanup subscriptions. This is an observed
interruption/restart cause; an unrelated ordinary-walking-only creation was not
reproduced and is not claimed as independently explained.

**Fragmented visibility:** at 8.730 studs in the dome, all eight accessory Handles
had LocalTransparencyModifier=1 while all 15 visible body sections had value 0.
The old code always hid accessories below 10 studs and independently hid body
parts by camera distance/bounding radius. This was temporary rendering state,
not broken parts or connections. The previous permanent-fade defect stays fixed.

## Changes

- `src/continuous/HoldPresentation.luau`: explicit per-client owner handoff,
  tracked controller/HUD lifetime, character death/removal and camera changes;
  scoped disposal restores only this presentation's parts/effects and destroys
  only its folder. `displayed(character)` supplies the exact owned visual.
- `src/AvatarPresentationLifecycle.client.luau` and `default.project.json`: small
  independent observer of controller Destroying/Enabled and HUD Destroying.
  Cleanup happens through lifecycle events; no timer, polling or model sweep.
- `src/ClientMain.client.luau`: binds ownership, derives held state after gesture
  cancellation, clears invalid camera/room/sample contexts and passes explicit
  displayed models to visibility/outline work. Environment fading precedes avatar
  fading. The prior restore-before-hold-capture order remains.
- `src/continuous/CameraView.luau`: removes Workspace name lookup and unrelated
  component hiding. More collision-clearance directions are considered in tight
  spaces. If unavoidable, every visible part receives the same fade fraction,
  capped at .65; full invisibility is not the fallback. Authored transparency is
  retained and temporary modifiers restore when clear. Requested zoom ranges,
  FOV policy, input gains and optical origins are unchanged.
- `src/continuous/Visibility.luau`: environment obstruction checks include the
  displayed body/accessory centers, bounded to 32 samples. Optical clues/routes
  retain their existing exemptions; collision/query/geometry are unchanged.
- Added AvatarPresentation probe/lifecycle regressions, updated the eight-case
  HoldPresentation test and extended CharacterHoldSync to check model counts and
  non-subject avatar visibility. Tests/fixtures are not mapped into production.

## Actual Studio evidence

All sessions used memory profiles. Source writes followed the existing Rojo
mapping; Rojo sourcemap and final equality checks passed for all five production
sources. No RBXL development copies or historical places were opened.

| Scenario | Observed result |
| --- | --- |
| Normal walking without sphere | Zero proxy models; outline follows the real character |
| Native sphere drags and 20 rapid navigator regrab/release/cancel attempts | At most one proxy, zero after return; no render errors |
| Reproduced controller restart during hold, after repair | Zero abandoned models; real avatar restored |
| Final controller destruction with replacement deliberately withheld | Zero models and all visible-part LTM=0 before replacement starts |
| Final live controller disable during hold, then re-enable | One model before disable, zero immediately after; no hidden parts/errors |
| Level5 wall, ceiling and diagonal gravity | Healthy physical rig, coherent displayed parts; 48 tracked BaseParts/AnimationConstraints/RigidConstraints retained parents |
| Tight diagonal camera at 3.769 studs | All 23 visible parts at .65 LTM, no isolated hidden sections |
| Camera at 5.948 studs | All visible parts at .279256 LTM |
| Clearance restored at 40.696 studs | All visible parts LTM=0; zero proxies |
| Final visibility dome run | 13,141 sampled frames, max one proxy, zero idle-proxy frames, zero mixed-fade frames, no render errors |
| Menu cancellation / camera replacement during hold | Temporary visual returned/removed; zero abandoned models |
| Death during a hold / respawn | Proxy removed; new character health 100, full appearance restored |
| Level change during hold and same-level replay | Zero models and LTM=0 after both transitions |
| Two actual clients, final implementation | All 20 checks passed: independent POV, one scoped hold visual per viewing client, Watch/Guide, input rejection, release/cancel/Stop, no non-subject avatar hiding |

The dome was reached repeatedly through production optical spans, wall ascent and
walking; no rig/geometry teleports. Native W/A/S/D, mouse drags and wheel input
were exercised. Programmatic orientation/traversal fixtures used existing
production remotes, epoch/sequence validation and physical movement.

Eight synthetic R6/R15 layout, duplicate-accessory, orientation, quick-regrab,
uniform-fade/restoration and death tests passed. Lifecycle handoff, disabled
owner, HUD teardown and unrelated named-model isolation tests passed. Camera
lens/dolly/pinch contracts and hybrid zone boundaries passed. The final full
Level1 gameplay regression passed optical alignment, supported completion,
tutorial dismissal, replay, gravity cancellation, invalid crossing fall/respawn
and private collision masks. Continuous protocol, 16 input bases, tutorial
contracts, installed FirstAlignment and Level5 enclosure checks also passed.
Git whitespace checks passed. No historical retired-level suites were relied on.

## Limits and handoff

The ordinary-walking-only dummy was not reproduced; the confirmed dummy sequence
requires an interrupted presentation owner. Physical R6 gameplay, additional
avatar packages, touch/gamepad and prolonged device stress remain untested here.
Very large accessories, existing particle effects and extreme near-plane clipping
can still obscure a close view; coherent fading does not guarantee an unobstructed
silhouette for every possible asset or confined camera pose.

No character collisions, joints, gravity physics, sphere mapping, zoom settings,
progression, commerce or level geometry were changed. No other player's avatar
was deleted or reconstructed. Intentional turquoise obstruction highlights remain
bound to the active owned visual or real subject. The existing .28-second release
blend may briefly retain one visual while returning to the real pose.

Studio is left in Edit with Explore enabled and ParallaxTestStage cleared. All
temporary hooks, scripts, remotes and play-only instrumentation were removed.
Development version235 has not been reopened. No publishing or live save access.
