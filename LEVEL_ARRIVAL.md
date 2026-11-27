# Level Arrival Banner — 27 November 2026

Main development place **127176765363804**, cloud version **182**. Not published.
PP-UI-003 icon overrides, currency chip, standalone sphere, native touch controls
and all gameplay/level content remain intact.

## Implementation

- `src/LevelArrival.luau`: passive CanvasGroup with a dark, horizontally fading
  translucent band; separate uppercase level number, large bold level name and
  thin-space letter-spaced world name; restrained cyan lines and diamond details.
  Content comes from `level.id`, `level.name` and `level.chapter`. No example level
  names or world names are hardcoded in production presentation.
- The banner is centred in the lower CoreUISafeInsets area. A central corridor
  reserves space for the mid-right sphere and visible native movement/jump controls.
  Width is capped at 580px; phone uses 448px and the tested narrow viewport 255px.
  Transparent overscan accommodates the slide without cutting off the artwork.
  Titles wrap and scale between 14px and 30px (26px touch); the world line scales
  between 9px and 12px. The group and its labels are passive and unselectable.
- Entrance: 0.40s opacity fade and upward motion from 20px below rest, followed by
  a 0.15s gentle settle. Hold: 2.75s. Exit: 0.45s opacity fade with 8px upward drift.
  Reduced motion retains opacity transitions and removes translation, including
  when the setting changes during a slide. This uses direct opacity tweens because
  the general Presentation helper intentionally snaps animations in reduced motion.
- Each show cancels the previous task and all its tweens. Generation checks prevent
  stale phase callbacks from hiding or changing a newer level's banner. Destruction
  cancels remaining work. No input, physics, camera or progression state is owned here.
- `src/ClientMain.client.luau`: the existing server `entered` notification path now
  shows the banner instead of concatenating chapter/name into the generic toast.
  Same-level refresh/respawn does not repeat the arrival. Explicit same-level menu
  selection can show it again using a short-lived request tied to the current avatar.
  Leaving and returning to a level still announces it. Menus suppress the banner
  without restarting its timer. Other notices retain the original Toast and timing;
  they cancel the arrival to preserve the previous single-notification priority.
- `default.project.json`: maps the new shared module. Rojo build passed; the module
  and client were synchronized through targeted Source writes following this map.
- `tests/LevelArrival.client.studio.luau`: repeatable Studio client regression for
  timing, interpolation, replacement, reduced motion, long titles and passive UI.

## Actual verification

All sessions used the existing Studio memory profiles. A temporary
`ParallaxTestStage = 2` fixture allowed genuine entries between registered Levels
1 and 2; it was removed before saving. No profile keys, rewards or live records
were modified. Long-title stress metadata existed only in a temporary test banner.

- Real Level Selector/Continue displayed **LEVEL 01 / First Alignment** from the
  registry; actual entries then displayed **LEVEL 02 / The Rising Path** and the
  uppercase world from metadata. Existing top-left tutorial instructions remained.
- Two real level switches 0.65s apart left the final Level 2 banner visible with
  the latest sequence. The module regression also replaced arrivals at 0.10s and
  0.20s intervals without stale text or premature disappearance.
- State Sync refresh retained the arrival sequence. Actual avatar death/respawn
  did not restart the banner. Explicit same-level Continue did show an arrival.
- Timing regression passed twice. Final measured phase offsets from show were:
  settle **0.410s**, display **0.576s**, exit **3.327s**, hidden **3.794s**; the small
  differences from the 3.75s total reflect frame/task scheduling. Mid-entrance
  opacity was strictly between 0 and 1.
- Reduced-motion tests confirmed intermediate opacity while translation remained
  at rest through entrance/exit. Changing the preference mid-entrance stopped the
  positional tween and retained opacity animation.
- While a real banner was visible, keyboard movement and jumping moved the avatar
  approximately **8.36 studs**. The banner remained passive and visible. Emulated
  gamepad sphere Y focus and B exit remained functional.
- A server Notice fixture addressed only the current memory-profile player and
  displayed the original **40px generic toast**, cancelling the arrival. Other
  notification formatting, duration and completion priority code stayed intact.
- Responsive checks and captures: desktop **828.8×587.2**, iPhone 17 Pro in both
  landscape directions **748×381**, iPad Pro M5 **1374×1030**, narrow **479×318**,
  and Xbox preset **1920×1078**. Visible banner rectangles did not overlap the
  sphere or visible native JumpButton. Captures show the joystick clear of the
  central banner. Long-title bounds fit the narrow title area without truncation.
- Rojo build and diff whitespace checks passed. The first large source transfer
  was truncated and produced a client parse error; it was corrected with bounded
  transfers before verification. Final client equality passed in seven byte-range
  checks, and the installed module also matched the workspace exactly.
- Play stopped; default viewport restored; test-stage/trace attributes absent;
  temporary review banners destroyed. Existing plugin/animation/asset warnings
  remain. No new game-script exception remained in the final runs.

## Captures and remaining checks

- [Desktop banner](artifacts/level-arrival/rising-path-desktop.jpg)
- [Phone landscape left](artifacts/level-arrival/phone-left.jpg)
- [Phone landscape right](artifacts/level-arrival/phone-right.jpg)
- [Tablet](artifacts/level-arrival/tablet.jpg)
- [Narrow viewport](artifacts/level-arrival/narrow.jpg)
- [Gamepad layout](artifacts/level-arrival/gamepad.jpg)

Physical touch/controller testing, two-client Sync/Watch, and full native chat/
Backpack/menu interaction remain pending. The banner was exercised against the
existing bright scenes and native dark overlays; no dedicated dark-world geometry
was added for visual testing. Full gravity/progression suites were not rerun for
this presentation-only change; their source and geometry are untouched. No upload
or implementation blocker remains. The pre-existing modified recovery `.rbxl`
is excluded from this checkpoint. Do not publish.
