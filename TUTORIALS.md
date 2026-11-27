# Level 4 replacement — 27 November 2026

PP-LV04-BUILD-001 replaces the temporary Welcome Island with The Broken Aqueduct.
The Level 4 menu-tour step table is retired; this puzzle has no tutorial. Levels
1–3 guidance is unchanged. The placeholder-specific installation and verification
entries below are historical. See [BROKEN_AQUEDUCT.md](BROKEN_AQUEDUCT.md) for the
current Level 4 geometry, verified route, camera limitation and version 211 save.

# PP-TUTORIAL-FIX-003 ? 27 November 2026

Main development place 127176765363804 saved to Roblox as **version 190**. Not
published or reopened. Existing Level 1-4 templates, continuous sphere modules,
universal physics, progression keys and reward rules remain unchanged.

## Implementation

- Level 2 now has five steps: approach, upward rotation, horizontal exploration,
  jump, portal. Exploration displays ?Rotate left or right to explore your new
  floor.? with a horizontal white demo. The existing Navigator reports accepted
  released horizontal manipulation; either sign advances. Horizontal yaw uses the
  current navigation up and retains gravity. No automatic rotation or snapping.
- Arrow failures had multiple causes: the one-time room cache could retain a
  partially replicated route, no rebuild was keyed to orientation/step/activation,
  and Level 3 only marked its right wall (edge-on from spawn), omitting the starting
  floor entirely. Refresh now follows room/attempt/step/gravity/optical state, with
  periodic retry for late descendants. Support raycasts use the player's collision
  group and lift arrows 0.32 studs above the actual hit surface. Inactive bridge
  arrows remain hidden; unsupported locations generate no arrows. Level 3 now marks
  the starting floor as well as its right inner wall. Arrows remain local, animated,
  anchored, nonqueryable, noncollidable and removable at dismissal/level exit.
- `src/TutorialGate.luau` centralizes the interaction policy, saved HUD access,
  handler interception and per-step target whitelist. `Tutorial` reports start,
  step and exit immediately; the existing client render loop reconciles dynamic
  buttons. Existing custom menus, pending banners and invitations close on entry.
  Optional notices, pings and effects are suppressed during guidance. Native chat,
  Roblox system menus, movement and jump controls are not disabled by this gate.
- Gameplay guidance blocks optional custom menus. The Level 4 walkthrough enables
  only its current real entry, which runs a **read-only rehearsal in the tutorial
  card**, rather than opening transactional menus. Next closes any prior custom UI
  and moves the whitelist/spotlight. Hint is temporarily enabled for its rehearsal;
  it does not replay the tour and returns to disabled afterward.
- `ServerMain` validates the session-only TutorialMode message against the player's
  actual stage. Starting it resolves active assistance and cancels pending requests.
  Request/Accept/Watch check both participants; blocked senders receive feedback.
  Stale client invites are declined before showing UI. Server action handlers reject
  optional level/puzzle actions during guidance; sphere/movement/jump/Stop/Sync and
  tutorial status remain permitted. Level transitions clear the mode.
- `LiveOperations` rejects optional operations during the mode and disables coil
  usage through the existing reconciliation path. No claims, checkout, skips or
  optional transactions are launched by menu rehearsal. Mode changes cause no new
  durable writes. Dismissal restores HUD state immediately and uses existing tutorial
  status persistence. Disconnect removes the existing player state normally.

## Actual verification

- Native Level 2 upward manipulation followed by leftward exploration advanced to
  jumping; a separate native rightward exploration also passed. Both retained
  gravity exactly (before/after up-vector dot product 1.0). Real jump input advanced
  to the portal/walking step. No injected tutorial-step advancement was used.
- Native Level 3 roll screenshot visibly showed the added starting-floor arrows.
  Level 1 ground and activated private bridge screenshots verified arrows in game;
  inactive bridge locations were hidden/omitted. Level 2 arrows were visible during
  ground approach and are supported on its wall; some exploratory views can still
  occlude that surface. Arrows deliberately do not draw through structure.
- Skip restored Shop/Hint and the server gate; Level 4 restoration kept its Hint
  disabled. Death/respawn restarted active Level 1 guidance, and Hint replay
  reacquired restrictions. The full Level 1 production-client regression passed
  supported completion, level re-entry/replay, unrestricted arbitrary gravity,
  cancellation, fall recovery and private collision masks.
- Server rejected optional level selection during guidance. Outgoing Sync returned
  tutorial-unavailable feedback. A runtime-only stale Invite fixture did not display
  or steal focus. No real second player was connected.
- Level 4 arrival fixture enabled Levels only, then Hint only; native clicks produced
  read-only rehearsal without menus or replay. Shop rehearsal did not open commerce.
  Walkthrough completion restored normal HUD access and removed the mode.
- Installed TutorialGate policy/restoration contracts, tutorial eligibility/recovery
  (including both exploration signs), continuous SO(3)/protocol, optics and
  LiveOperations suites passed. Two mock participant states verified that either
  participant's tutorial blocks assistance without gating an uninvolved player.
- Rojo build and Git whitespace checks passed. Targeted Studio MCP source writes
  followed the Rojo mapping. Studio left in Edit with no fixture/trace attributes.
  Existing plugin/Animation Spoofer/asset warnings remain. Test-command assertions
  during iteration were corrected; final successful runs had no game-script error.

Remaining: live two-player invitations/Watch/Drive handoffs and independence,
physical devices/gamepad, full Level 2-3 traversal repetition, native-menu/chat
interaction review and reopening version 190. The pre-existing modified recovery
file is excluded from this task checkpoint. No publish is authorized.

---

# Guided Focus Cards and Completion Banner — 27 November 2026

Main development place saved as cloud version **187**, not published. The new
navy focus-card hierarchy, responsive Skip, quieter cyan sphere emphasis and
completion-banner family supersede the visual presentation below. Tutorial
progression/status, gesture mapping and server advancement remain unchanged.
See [GUIDED_MESSAGES.md](GUIDED_MESSAGES.md) for exact motion timings, shared
components, genuine clear verification, captures and remaining device checks.

---

# PP-TUTORIAL-FIX-002 ? 27 November 2026

Main place 127176765363804 saved as cloud version **176**, not published or reopened.
This section supersedes earlier tutorial presentation and rim-transform descriptions.

- A passive full-screen ScreenInsets.None layer dims everything except the live focus
  control and safe-area instruction card. Sphere cutouts/emphasis are circular;
  menu cutouts follow the real button. Skip remains above the spotlight layer.
- A looping white dot demonstrates rightward, upward and clockwise movement. It
  only renders UI and never sends sphere packets. Reduced motion uses a static cue.
- Only gesture lessons dim gameplay. Successful released actions clear the dimming
  for walking/jumping/portal steps. All six menu steps retain their own spotlight.
  Paused contexts, Skip, death/recovery and teardown use the existing lifecycle.
- Confirmed Level 3 cause: guided rim drag substituted an inverse camera-local
  Z-axis transform, and normalized pointer radius, instead of calling Camera.drag.
  Both substitutions are removed. Rim guidance now observes signed travel while
  using the exact production drag calculation. Gamepad motion likewise uses the
  normal stick calculation; guidance observes circular stick travel only.
- No core Orientation/Camera, physics, progression, rewards, Sync or geometry changed.
  Level 4 Hint remains disabled, and Levels 1-3 retain Hint replay.

Actual Studio verification:

- Native Level 1 drag passed through the circular spotlight and cleared dimming;
  Hint replay and actual death/respawn restored the first gesture spotlight.
- Native Level 2 walking entered the upward lesson; screenshot verified the undimmed
  sphere/white demo. An accepted upward release cleared dimming for the jump step.
- Native clockwise Level 3 mouse path was tested during guidance and, after Skip
  and respawn to the same frame, without guidance. Server-confirmed frames were
  identical: **0 radians difference**. Guided release advanced and cleared dimming.
- Controlled memory-profile Level 4 arrival fixture: screenshots verified Levels
  then Hint focus, and native Next completed all six spotlights and removed overlay.
  Hint stayed disabled. This did not fabricate a new Level 3 clear.
- Desktop and iPhone 17 Pro landscape screenshots verified cutouts and text placement.
  Phone Skip activated at measured device-inset-adjusted coordinates. The automation
  tool's instance-center click omitted phone insets; this was diagnosed via actual
  InputBegan/Activated observations, not treated as a game control fix.
- Installed Tutorial, continuous SO(3)/protocol, optics and LiveOperations suites passed.
  Added a regression requiring guided/unguided rim equality with varying pointer
  radius and sensitivity. Level 1 client regression passed traversal, clear, replay,
  unrestricted arbitrary rotations, cancellation, fall recovery and private collisions.
- Studio left in Edit, default viewport, no fixture attributes or persisted test code.
  Existing plugin/animation/asset warnings remain; some test-command assertions were
  corrected during verification. No new game-script exception remained in final runs.

Remaining: physical mobile/gamepad, two-client Watch/Drive, live durable reconnect,
full Level 3 route repetition and reopening cloud version 176. The pre-existing
modified recovery file is excluded from this checkpoint.

---

# PP-TUTORIAL-FIX-001 ? 27 November 2026

Supersedes the presentation and Hint replay details below. Main place saved as
cloud version 174; not published or reopened. Existing level geometry is unchanged.

- Floating translucent 74-pixel gameplay guidance, outlined type, compact progress,
  clockwise cue and existing safe-area Skip. Short menu copy uses a 126-pixel area.
- Accepted releases carry signed input travel: Level 2 requires upward dragging;
  Level 3 requires clockwise screen-space rim travel. Physics mapping, sensitivity,
  smoothing and suspension are preserved. Because the existing roll mapping is
  unchanged, continue clockwise toward the right wall after the first roll lesson.
- Larger cyan Neon chevrons with dark outlines and a restrained pulse follow the
  actual surfaces. Private bridge chevrons remain conditional on local route validity.
- Level 4 retains its one-time arrival tour; Hint is disabled/reserved for a future
  puzzle. Levels 1?3 retain manual Hint replay.

Verified with native Studio mouse input: L1 horizontal accepted/vertical filtered;
L2 downward rejected/upward release plus wall gravity accepted; L3 counterclockwise
rejected/clockwise accepted. Real screenshots verified path arrows on L1 ground and
L3 wall, compact desktop and iPhone landscape placement. Skip removed arrows;
L1 Hint replay and movement after dismissal passed. A controlled memory-profile L4
arrival fixture started its tour, and Hint did not restart it after Skip.
Tutorial, continuous SO(3)/protocol, optics and LiveOperations suites passed, as did
Rojo build and whitespace checks. No progression, rewards, Sync or physics files changed.

Remaining: physical devices/gamepad and two-client checks; full clockwise Level 3
traversal and real Level 3-to-4 transition were not repeated in this refinement.
Studio left in Edit, default viewport, no fixture attributes. The pre-existing
modified recovery file is excluded from the checkpoint.

---

# PP-TUTORIAL-001 — Gameplay tutorials and menu welcome

Implemented 27 November 2026 in main place **127176765363804**, universe
10772215833. Explicit cloud save succeeded as **version 171**. Studio was left
in Edit with its default viewport, LandscapeSensor orientation and no fixture or
trace attributes. Not published. Version 171 has not been reopened for verification.

## Behavior and files

- `src/Tutorial.luau` owns private, short instructions, pulsing real-control
  highlights, directional cues, Skip Tutorial and local ground arrows. Arrows are
  anchored, noncollidable, nontouchable and nonqueryable; Level 1 bridge arrows
  follow its actual private optical activation and authored rotated geometry.
- `src/continuous/Navigator.luau` filters guided horizontal, vertical and rim
  gestures in the existing pointer/touch/gamepad input layer. Only accepted released
  rotations advance a gesture lesson. Vertical/roll lessons also check the released
  gravity against the real goal surface. Walking requires movement intent and actual
  displacement; jumping requires jump input followed by real upward velocity.
- `src/ClientMain.client.luau` integrates arrival eligibility, Hint replay,
  existing menu targets, jump input, motion preferences and Watch/Drive/menu
  suspension. Skip has its own TopbarSafeInsets layer and 44-pixel touch target;
  finishing/skipping closes custom menus and releases tutorial restrictions.
  Recovery epochs restart active lessons. A missing optional alignment clue list
  is now handled safely. Gamepad B dismisses guidance outside sphere focus/menus.
- `src/Progression.luau`, `src/ServerMain.server.luau` and
  `src/LiveOperations.luau` merge a bounded additive `tutorials` dismissal map into
  the existing save record. Skip and completion both suppress repetition. Existing
  keys, historical completion/skips and wallet fields remain intact. Status writes
  are coalesced through the existing save queue; repeated dismissal is ignored.
  Studio continues using memory profiles exclusively.
- `src/levels/WelcomeIsland.luau` and `INSTALL_TUTORIAL_WELCOME.luau` add only
  the small Level 4 sandstone/slate terrace and low parapets. Levels 1–3 templates
  were preserved. The installer refuses to replace an unexpected Stage4.
- `src/LevelRegistry.luau` registers ID 4 as a temporary placeholder. It requires
  real Level 3 completion, cannot be skipped into, has no successor and cannot
  complete or award clear rewards. It is excluded from released-puzzle completion
  and release-version bookkeeping. The selector presents it as a welcome visit.
  Reserved historical records remain unchanged; IDs 5–16 stay unregistered.

The menu tour runs only on Level 4 and highlights Levels, Hint, the real Shop
equipment entry, Friends/Sync, Gleams and Settings. Equipment copy explains the
existing native Backpack; there is no invented Inventory screen. The tour opens
no checkout, spends nothing and never requires another player.

Hint can manually replay guidance even on completed levels/attempts and with
automatic hints off. It does not re-enter the level or reset gravity, attempt
epoch, progress or rewards. Completing guidance never completes a level.

Rojo build passed. The eight changed runtime/builder sources were synchronized
through targeted Studio MCP writes following `default.project.json`; exact
repository/Studio source equality was verified. Rojo plugin transport was not used.

## Actual verification

- Native mouse/keyboard Level 1 horizontal guidance, walking, supported clear and
  automatic Level 2 entry. Guided diagonal input filtered unwanted pitch.
- A separate memory-profile Level 2 fixture: native walking, upward sphere drag,
  wall-relative gravity, real Space jump, supported clear and automatic Level 3 entry.
- Native Level 3 outer-rim roll, right-face landing and keyboard traversal; real
  server-confirmed Level 3 clear automatically entered Level 4 and started its tour.
- Native Next through all six real menu highlights; Hint replay; Skip while the
  Friends menu was open; menus closed and walking worked after dismissal.
- Runtime-only Level 4 goal-proximity/touch fixture produced no clear or reward.
  Tour finish/replay left its balance unchanged. Invalid Level 5 selection and
  Level 4 skip were rejected; repeated/foreign tutorial status messages were inert.
- Actual death/respawn during active Level 1 guidance restarted its first step.
  Death after dismissal did not replay guidance. Completed-level Hint replay
  preserved released non-upright gravity, attempt epoch, completions and currency.
- Final walking-intent gate passed native input after the client settled; passive
  displacement was rejected in the controller fixture. Simulated gamepad B dismissed.
- iPhone 17 Pro simulator, both landscape directions: wrapped copy, real highlight,
  44-pixel Next/Skip and clear touch-control space. Default viewport restored.
- `tests/Tutorials.studio.luau`: saved-status round trip, returning/completed-level
  eligibility, manual replay on a finished attempt, reserved records, prerequisites,
  skip rejection, idempotency, suspended contexts, recovery, unrestricted high-frame-rate
  gamepad response and Level 3/4 configuration.
- Installed First Alignment, Rising Path and Celestial Ring geometry regressions;
  continuous SO(3)/protocol, optical evaluator and LiveOperations suites passed.
  Updated First Alignment client regression passed supported traversal, clear,
  replay, arbitrary rotations, cancellation, fall recovery and private collisions.
- Final Rojo build, source equality and Git whitespace checks passed. Existing
  Studio plugin/Animation Spoofer and asset-type warning 203785492 remain. No new
  game-script exception remained in successful final runs; intentional test-command
  assertions and an expected movement-guard correction appeared during testing.

## Remaining checklist

- Physical phones/tablets in both landscapes and physical gamepad interaction.
- Two-client independent tutorials/POV, Watch and consent-based Drive handoffs.
  Their blocked-context cleanup was exercised with a controller fixture, not live peers.
- Real network reconnect with durable records. Serialization/returning eligibility
  was tested in memory; no live DataStore access occurred.
- Reopen cloud version 171 before a release milestone. No publish is authorized.

Git checkpoint subject: `Add gameplay tutorials and temporary menu welcome`.
The pre-existing modified recovery `.rbxl` is excluded from the task checkpoint.

## PP-SYNC-UI-001 — Guide terminology, 27 November 2026

Player-facing Drive terminology was renamed to Guide in ClientMain's Sync menu,
SyncHUD invitation/acceptance/session cards, ServerMain's cancellation/expiry/
decline/unavailable/end notices, and the Level 4 Friends / Sync walkthrough.
The request still asks the selected friend to guide the requester: the invitation
says they are asking you to guide them, preserving the actual consent direction.

Only display strings changed. Internal Driver roles, Drive actions/activity values,
remote names, icon keys, UI object names and metrics are retained. No mechanics,
camera, gravity, progression, rewards, geometry or Watch behavior changed.

Rojo build and whitespace checks passed. Sources were installed in main place
127176765363804 / universe 10772215833 through targeted Source writes using the
existing Rojo mappings. Final test hooks and Stage4 memory fixture were removed.
No publish or live profile writes occurred; Team Create autosave is the cloud
save mechanism, with no new numbered cloud version independently verified.

Actual Studio checks:
- Existing four-client Sync suite ran: 14 failed assertions while its old setup
  left the new tutorials active. This scenario predates tutorial social gating;
  it is not reported as a passing full mechanics regression.
- Tutorial-aware two-client check passed Guide acceptance with unchanged Driver
  protocol, both guiding indicators, no old displayed terminology in active
  labels, helper STOP restoration, Watch start/camera stream and target STOP.
  First invitation-card sampling was too early; a later wait verified the Guide
  invitation. The scripted tour check still failed to sample the tour correctly.
- Separate clean Play on Level 4: three native mouse Next clicks reached the
  actual Friends / Sync card, step 4 of 6. Its rendered Instruction text contains
  Guide and Watch and no Drive terminology. No change to tour logic was needed.

Evidence: tests/GuideUI.results.json. Remaining Drive references under src are
internal identifiers/protocols/icon keys/object names/comments. Physical devices
and a full tutorial-aware mechanics regression remain outside this copy-only pass.

## UI polish following PP-UI-006 — 27 November 2026

Live Sync cards now follow the actual Gleams chip with a consistent six-pixel gap
and right edge. Compact layouts move the sphere clear of the card. Sync player
rows have larger actions, clearer availability/pending copy and a thumbnail
fallback. Ping teammates retains its name because it sends a location ping.

ContextNotifications replaces the generic centered toast with passive lower-left
semantic feedback, measured supporting text, a lifetime bar, bounded queue,
deduplication and reduced-motion fades. Menu feedback stays inline. Arrival and
completion retain their existing cinematic presentation. Daily Rewards has a
reflowing calendar and a more readable Aurora milestone; Shop/Get Gleams use
count-aware bounded-width grids. Settings spacing is slightly increased.
UIAssets centralizes the requested official artwork slots and optical metadata;
all new slots remain blank and preserve existing art. No new artwork was uploaded.

Actual main-place Studio verification:
- Two real clients: 17/17 checks passed for incoming/pending alignment, nonmodal
  movement while ignoring requests, authoritative 20-second expiry, decline,
  cancel, Guide acceptance, both participants' STOP, Watch camera packets,
  watcher Exit and watched-player STOP. See tests/UIPolish.results.json.
- Notification runtime: 17/17 checks passed for slide/fade entry, expiry,
  deduplication, bounded/draining queue, reduced-motion opacity-only animation,
  focus preservation, old toast removal, errors retained while menus are open,
  and arrival/completion banner display/expiry. Additional exit sampling showed
  X moving from 12 to -4 while fading before hiding.
- Studio emulation: iPhone 17 Pro in both landscapes, iPhone 7 narrow landscape,
  iPad Pro M5 and Xbox/gamepad. Sampled menu text reported no TextFits failures.
  Active Guide/Watch/audience cards had zero right-edge error and a six-pixel gap;
  sphere positions remained stable. Phone pending card also had zero edge error.
  Desktop and phone screenshots show notices above native joystick space and
  Sync separated from the sphere. Gamepad menu selection remained visible.
- Rojo build, Git whitespace check and exact normalized Studio/source equality
  passed. Temporary dispatcher/remote/server script and Stage4 fixture were
  removed before saving. No server mechanics/economy/geometry changes.

Saved directly to main Team Create place 127176765363804, universe 10772215833,
cloud version 202 using Save (not Publish). Existing modified recovery RBXL and
the pre-existing untracked GuideUI.server.luau are excluded from this checkpoint.

Evidence: artifacts/ui-polish/ contains before/after desktop, phone, tablet,
narrow settings, rewards/shop and gamepad captures. Physical phones/tablets,
physical gamepad and full gameplay completion traversal were not re-run in this
presentation pass; cinematic completion was exercised through its existing UI
component. The old four-client suite's 14 tutorial-gating failures described
above remain pre-existing, not a passing full mechanics regression.
