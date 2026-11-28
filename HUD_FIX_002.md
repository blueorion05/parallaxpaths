# PP-HUD-FIX-002 — HUD refinements

Implemented and Studio-tested on 28 November 2026. Main place 127176765363804,
universe 10772215833. Saved to Team Create development version **286**; not published.

## Confirmed causes and changes

- The old 580×156 entry announcement occupied the lower center. On desktop its
  measured bottom was 521.2 while the native hotbar began at 459.2. LevelArrival
  now uses a 48-pixel-high upper announcement, 316 pixels wide normally and 240
  on the tested small phone. Repeated active announcements are coalesced; latest
  entries replace earlier entries. Suppression pauses their lifetime.
- ContextNotifications still started Position tweens toward its old lower-left
  layout while HUDDock repeatedly assigned upper slots. During exit the traced
  instance alternated from (564,14) through (311,243), (131,407), (35,494) and
  (12,515), returning to (564,14) between updates. Its parent stayed SafeArea.
  HUDDock now owns position; entrance and exit animate opacity only. The same
  dismissal/layout trace recorded no position or parent changes afterward.
- The clock is now 112×28 with translucent blue/stone fill, a faint cyan outline
  and smaller text. Server timestamps, timing lifecycle, IQ scoring, saved data
  and the shared cartoon brain icon are unchanged.
- HUDDock reserves navigation, IQ, Skip, tutorials, sphere and active chat. It
  assigns compact entry, clock and notice slots above a conservative native
  inventory corridor and lower touch-control band. Completion notices have
  priority over entries; the clock takes priority when space is constrained.
  Narrow phone notices can use a side column and wrap; otherwise feedback waits.
- ClientMain no longer constructs or calls ModalBackpack, including its deferred
  panel listeners. Native Backpack remains enabled while custom panels open.
  Custom panel content leaves lower clearance. Production code neither reads
  protected CoreGui geometry nor changes it; privileged measurements were tests
  only. The unused ModalBackpack module remains for compatibility.

## Actual verification

- Desktop, cold-start iPhone 7 landscape (666×374 viewport), and 13-inch iPad
  simulator. Resizing a desktop session alone retained desktop native slot sizing;
  the phone was therefore restarted with simulation enabled before Play.
- Phone native hotbar measured (233,246), 200×70; expanded inventory measured
  (233,66), 200×180. Visible entry and notice intersected neither native region.
  Native slot clicks equipped coils, including with a custom panel open. Backpack
  remained enabled. Desktop native keys 1/2/3 switched all three coils, one at a
  time; Backquote expanded inventory. Tablet inventory started at y723 and hotbar
  at y903, while the compact announcement ended at y54.
- Timer, level navigation, IQ, Skip, entry and notifications were checked at these
  sizes. Rapid Level 3/4/3/2 entries and Return to Start retained the latest entry.
  Tutorial-active states paused feedback while leaving the clock visible.
- A normal memory-profile Level 1 physical replay clear recorded 6.231 seconds
  and +100 IQ. After automatic entry into Level 2, the queued “Level complete”
  notice still showed the time, IQ reward and personal best.
- Two-client Studio checks passed all 10 assertions for independent timers,
  panel feedback queues, native Backpack enabled state, Guide ownership/helper
  behavior and Watch start/stop restoration.
- All 39 regression groups passed: HUDFix 7, HUDFeedback 5, HUDDock 5, Gleams2 18,
  GleamsFix 4. Tests cover stationary fades, duplicate entry suppression, paused
  lifetime, exclusion fixtures, constrained clock priority, completion queues,
  existing score/unlock/receipt behavior. All installed scripts compiled; Rojo
  build and Git whitespace checks passed.

Raw MCP results: [studio-results.json](evidence/PP-HUD-FIX-002/studio-results.json).
Test fixtures are in tests/HUDFix*. They are not mapped by Rojo. Temporary probe
source/remotes, multiplayer runner and Explore attribute were removed before save;
device simulation was stopped. Existing unrelated badge work and RBXL modification
were excluded from this checkpoint.

## Limits

No physical phone/tablet verification. Native inventory was verified through its
actual Visible/bounds state and native clicks/keys: MCP captures did not render
the CoreGui inventory layer. The exclusion policy is conservative rather than
dependent on inaccessible runtime CoreGui geometry; unusually narrow or future
native layouts may defer feedback longer. No live profiles, Robux purchases,
geometry/physics/camera/economy changes, external product changes or publishing.
