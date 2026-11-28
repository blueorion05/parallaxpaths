# PP-HUD-TIMER-001 — Puzzle IQ and timed HUD

28 November 2026. Main place 127176765363804, universe 10772215833.

## IQ identity

The permanent performance score is now **IQ** (Puzzle IQ in longer copy). HUD,
level cards, results, sphere requirements/progress, collection, shop, retired-action
feedback, VIP/Hint descriptions and the native score stat use IQ. `Level` retains
its active-chamber meaning. The legacy Gem icon alias renders a small pink cartoon
brain with dark outlines, folds and a highlight using native UI shapes at 16–32px;
HUD, menu and reward icons share this one implementation. No asset upload needed.

Internal `gleams`, season names, receipt mappings, product keys and saved fields
remain compatible. PerformanceScore and LevelRewards scoring code are unchanged.
Awards, positive replay differences, fairness categories, atomic writes, VIP parity
and 500/1000/2000/3000 sphere thresholds/mastery requirements are unchanged. Existing
Gleamkeeper cosmetic ownership keys remain; its displayed name/title is IQ Keeper.

Legacy pack names/descriptions and artwork remain in the server-only historical
product registry and external marketplace; packs are not offered in-game. Their
receipts/legacy credits remain intact. Historical audit reports retain original
Gleams terminology. README and the old operations runbook point here for current
behavior. No known active player-facing Gleams copy remains in the game UI.

## Timer and layout policy

ServerMain publishes a display-only GetServerTimeNow timestamp immediately after
the existing attempt reset. The scoring timer still uses its original server
os.clock start/finish. The display attribute is cleared at validated completion
and death; waiting context 0 has no timer. Respawn/recovery/replay use the normal
reset flow. The display is hidden for dead/unready avatars, Watch, a Guide helper,
or the Roblox menu. A Guide owner retains their own attempt clock.

HUDDock uses a 132×32 capsule with MM:SS.xx formatting, truncating centiseconds
cleanly through minute rollover. It updates at 20Hz locally without network polling.
Normally it occupies the safe top-center below the native bar. It tries center,
left and right slots, then clear edges beside occupied regions and lower top rows.
Actual rectangles reserve navigation, IQ, overflow/Skip, hints, sphere, tutorial
card/Skip Tutorial and chat. The startup inset transition is bounded. If no slot
fits, presentation waits instead of drawing over a control.

Opening a full custom panel hides navigation and moves the running clock into the
vacant TopbarSafeInsets region. The existing responsive scrollable modal supplies
the panel/sheet behavior. Notifications pause their remaining lifetime and queue
while panels, tutorials or the Roblox menu need the space. After closure they
resume in a free top-safe slot, separate from the timer and lower gameplay controls.
Completion feedback uses compact queued IQ notices instead of the old wide lower
banner; completion items survive automatic level entry. The existing terminal
release-complete dialog remains. Notice movement is fade-only to avoid sliding
through adjacent controls. The native Backpack visibility guard is preserved.

A relevant pre-existing bug was fixed in MenuKit: immediate modal closure did not
call its completion callback, leaving the gameplay HUD suppressed after the panel
had disappeared. Immediate and animated closures now reconcile the HUD consistently.

## Actual verification

Final Studio run: **32 groups passed** — five docking cases, five feedback/brain/
immediate-close cases, 18 scoring/receipt regressions and four milestone/Hint/VIP
regressions. Docking tests include desktop, small phone, phone and tablet dimensions,
plus an occupied-region case. No physical-tablet claim is made from those fixtures.

Actual rendered tests: desktop default viewport and iPhone 7 simulator (667×375
preset, live viewport 666×374), both landscape orientations. Tested active tutorial,
Skip Tutorial, IQ, sphere, native-topbar and secondary-IQ layouts, compact feedback,
Shop/collection access, panel-open clock docking, queued notices and restoration.
The final phone check caught tutorial Skip/sphere overlap; both became reserved
rectangles and the corrected layout was viewed before delivery. Input-mode changes
were allowed to settle before clicking the moving tutorial/toolbar controls.

Memory-only Explore provided replay access, without seeding score. Real production
remotes and physics cleared Level 1 in 6.062s; a 6.043s replay improved PB with zero
additional IQ. A completion observer found the timer hidden and display timestamp
cleared during the clear, before next-level advancement. Level 5 cleared in 23.577s
and advanced to waiting context 0, where the timer remained hidden. These are
observations, not optimal-time benchmarks. Geometry/evidence was not altered.

Clean default memory join: Level 1, IQ 0, no old Gleams leaderboard stat, active
timer. All temporary test remotes/modules/extensions and Explore attributes were
removed; Studio returned to Edit and its default viewport. Rojo build, installed
source compilation and Git whitespace checks passed.

Limits: no physical device/controller session or new two-client run. Chat rectangles
are reserved, but every native chat/window combination was not exercised. Injected
Backquote did not reliably demonstrate an expanded native Backpack, so its expanded
inventory layout is not certified; custom Shop/panel overlap and the retained native
visibility policy were checked. The clock hides if all safe regions are occupied.
One temporary completion observer used a stale widget path after reparenting; the
production widget and terminal-state checks used its retained reference instead.
No native purchase, live-record access/reset, publication or product-setting change.

The existing legacy-credit consumer settlement release blocker remains separate.
Saved cloud development version: **280**. Git checkpoint is recorded in the completion report.
