# Guided Focus Cards and Completion Banner — 27 November 2026

Main development place **127176765363804**, cloud version **187**, not published.
The installed client, Tutorial, LevelArrival and MessagePresentation sources match
the workspace exactly. PP-UI-003 and level-arrival refinements remain intact.

## Visual and shared components

- `src/Tutorial.luau`: replaces the pale instruction box with a navy translucent
  Guided Focus Card: uppercase step eyebrow, bold short title, supporting instruction
  and subtle progress bars. Standard gameplay cards are 344×144px; compact cards
  are 311×100px in the tested narrow viewport. Menu-tour cards reuse the same
  hierarchy, with responsive Next/Finish placement and the original six steps.
- Skip remains a separate, lower-emphasis 44px-high control. It moves beside the
  sphere on phone when necessary, and uses an 88px-wide upper-right topbar control
  on narrow overflow layouts. Final bounds checks confirmed separation from the
  card, sphere and existing top HUD controls.
- The existing circular spotlight, directional demonstration and local ground
  arrows remain. The dim layer is quieter navy, the ring is a restrained 2px cyan
  accent, and the 10px demonstration dot starts after card entrance. Correct sibling
  layering keeps card text and Skip above dimming without a bright rectangular halo.
- `src/MessagePresentation.luau`: shared navy/cyan/gold/white palette and a cancellable
  tween owner. Tutorial, arrival and completion now share this presentation foundation.
- `src/LevelArrival.luau`: retains arrival behavior and adds a completion variant:
  **LEVEL COMPLETE**, level name and progression/reward line. Cyan lines and gold
  diamonds/header distinguish celebration from atmospheric arrival. The existing
  fading band, text fitting, safe-area corridor and passive input behavior are reused.
- A confirmed optional `gleams` amount renders the approved, optically padded Gleams
  icon beside its value. The current server completion payload has no confirmed
  awarded amount, so actual banners use its successor, e.g. “Continue to Level 02.”
  No amount is inferred from wallet changes or fabricated from an example. Optional
  completion messages/reward rows are supported for future server-supplied metadata.

## Animation and behavior

- Tutorial entrance: **0.35s** opacity fade and 12px slide from the left. Exit:
  **0.30s** opacity fade with 8px left/5px upward movement. Restrictions and status
  callbacks clear immediately; the exit is visual only. Focus pulse is gentle and
  delayed until the card appears. Reduced motion keeps opacity and removes movement.
- Completion: **0.40s entrance**, **0.15s settle**, **2.30s hold**, **0.40s exit**
  (approximately 3.25s total). Reduced motion uses opacity-only transitions. New
  messages cancel stale tweens/tasks through the shared owner and existing generations.
- `src/ClientMain.client.luau` shows completion only from the server completion
  notification, deduplicated by level/attempt camera-reset key. State refreshes do
  not show it again. Generic notification handling and the legacy release-end modal
  remain available; no new completion modal or input lock was introduced.
- The server's **1.5s automatic advance is unchanged**. Completion remains visible
  briefly across that handoff, then the latest pending level arrival appears.
  The two banners never stack. Fast manual changes replace the pending arrival.
- No server, reward transaction, DataStore schema, progression, gravity, Sync,
  native input, level metadata or geometry code changed. Tutorial step kinds,
  gesture observation, status eligibility, replay and progression conditions remain.
  `default.project.json` adds only the shared presentation-module mapping.

## Actual verification

All Studio sessions used memory profiles. No test-stage/trace attributes or test
scripts remain in Edit mode; the simulator was reset to default before saving.

- **Installed tutorial contracts passed**: status serialization/reconnect contract,
  reserved saves, Level 3/Welcome Island eligibility, replay/dismissal idempotence,
  pause/Watch/Drive contexts, recovery epoch reset, unchanged guided rim mapping,
  and the separate six-step menu tour. Its exit assertion now waits for visual fade;
  eligibility and restriction clearing are still checked immediately.
- **Native sphere drag** advanced Level 1 from Rotate the view to Find the alignment.
  The spotlight cleared for walking while the new card and progress bars remained.
- **Real Level 1 clear, twice**: the existing protocol-driven alignment/traversal
  fixture crossed the private route and received server-confirmed completion without
  teleporting or injecting a clear. Geometry stayed stationary and the tutorial
  dismissed. The real completion capture shows First Alignment and the server's
  Level 2 successor; the normal wallet independently received its first-clear reward.
- An observer recorded automatic handoff at **1.530s**, with completion still visible
  and arrival hidden. Arrival appeared at **3.317s**, with completion hidden. No
  movement delay or change to server advancement was added. State Sync refresh
  retained the completion sequence instead of replaying the banner.
- **GuidedMessages client regression passed**: tutorial fades/slide/transition,
  immediate release of restrictions on exit, opacity-only reduced motion, all six
  narrow menu instructions fitting, menu Next gamepad focus, completion metadata,
  timing, optional reward-icon contract, long title fitting and passive banner UI.
  Final completion phase offsets were approximately 0.417s settle, 0.583s display,
  2.900s exit and 3.316s hidden; differences are frame/task scheduling.
- **Existing LevelArrival regression passed** after sharing motion/palette: arrival
  timing, rapid replacement, reduced motion and mid-animation preference changes,
  long metadata, suppression and passive controls.
- **Responsive bounds/captures passed**: desktop 828.8×528, iPhone 17 Pro landscape
  left/right 748×381, iPad Pro M5 1374×1030, narrow 479×318 and Xbox preset 1920×1078.
  Card/Skip/sphere/top-HUD clearance and visible native joystick/jump clearance were
  checked. Completion fixtures also cleared the sphere and native controls.
- Actual Skip dismissed the tutorial after its fade. Emulated Y focused the sphere
  and B exited; gamepad instruction fitting and menu selection were checked with
  controller-context fixtures. Physical controller activation remains unverified.
- A client-only night readability fixture was captured and its lighting restored.
  Optional reward-row captures use UI-only confirmed-amount fixtures; they award no
  currency and are distinct from the genuine clear screenshot.
- Rojo build, diff whitespace checks and exact installed-source checks passed.
  Intermediate unsupported-value/layering issues were corrected during iteration.
  Final runs retained only existing plugin/animation/asset warnings, with no new
  game-script exception. The unrelated modified recovery `.rbxl` is excluded.

## Captures and remaining limitations

- [Tutorial desktop](artifacts/guided-completion/tutorial-desktop.jpg)
- [Native tutorial transition](artifacts/guided-completion/tutorial-transition.jpg)
- [Genuine server-confirmed completion](artifacts/guided-completion/completion-real-clear.jpg)
- [Tutorial phone left](artifacts/guided-completion/tutorial-phone-left.jpg), [phone right](artifacts/guided-completion/tutorial-phone-right.jpg), [tablet](artifacts/guided-completion/tutorial-tablet.jpg), [narrow](artifacts/guided-completion/tutorial-narrow.jpg), [gamepad](artifacts/guided-completion/tutorial-gamepad.jpg)
- [Completion phone](artifacts/guided-completion/completion-phone-left.jpg), [phone right](artifacts/guided-completion/completion-phone-right.jpg), [tablet](artifacts/guided-completion/completion-tablet.jpg), [narrow](artifacts/guided-completion/completion-narrow.jpg), [gamepad](artifacts/guided-completion/completion-gamepad.jpg)
- [Reward-row contract fixture](artifacts/guided-completion/completion-reward-contract.jpg) and [night fixture](artifacts/guided-completion/completion-dark-fixture.jpg)

Pending: physical phone/tablet/controller checks, two-client Watch/Drive, full
native chat/Backpack/menu interaction, native full Level 3 replay and durable live
reconnect. These are not claimed by the emulated/controller-contract results.
No upload or implementation blocker remains. Do not publish.
