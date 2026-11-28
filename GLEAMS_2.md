# PP-GLEAMS-2.0 — implementation and release notes

28 November 2026. Main development place **127176765363804**, universe
**10772215833**. Development save only; no publication, server restart, purchase,
product creation, real purchase-setting change or live player-record access.

## Dependencies and replacement

The audit compared all mapped repository scripts against installed development
sources before editing; normalized source hashes matched, including the recent
badge work. The existing profile used `rewards.gleams` for six Robux packs,
first-clear rewards, daily/challenge/admin grants, VIP multipliers, trials and
cosmetic spending. ReceiptJournal, Skip, hint tickets, absolute trial expiries,
owned cosmetics, pass checks, preferences, native coils, Guide/Watch and Level
all depended on that profile. There is no separate active quest/AFK score grant.

`LevelRewards`, `PerformanceScore` and `SphereCatalogue` now own score rules,
attempt records and collection unlocks. RewardRules, LiveOperations, ServerMain,
ReceiptJournal and the existing UI integrate them. GleamCatalogue retains legacy
item definitions for existing ownership, with prices retired. Skins adds visual
definitions; sphere input, physics, renderer geometry and optical rules remain
the existing implementations. Rojo maps the three new modules.

## Formula and records

Time starts on the server after the existing start teleport/reset, includes
waiting, hints, menus and sphere holds, and ends only after the existing alive,
current-level, movement, optical/crossing/support and portal checks. Character,
attempt epoch and a one-shot finish flag reject stale/duplicate finishes. Death,
recovery and Return to Start create a fresh attempt through normal reset paths.
No client-supplied score, elapsed time, category or finish request is trusted.

For elapsed seconds `t`, reward is:

`floor(minimum + (maximum-minimum) * clamp((standard-t)/(standard-mastery),0,1) + 0.5)`

Server elapsed time is rounded **up** to integer milliseconds; rewards use
nearest integer with halves upwards. Every eligible first clear earns at least
the minimum. Only the difference over a level's previous highest score is added.
Faster times update PB even without another whole Gleam. Slower/equal replays
leave the record unchanged. Highest eligible reward is derived from the best
eligible time; aggregate score is recomputed from canonical per-level keys.
Stored aggregate/reward drift and duplicate numeric aliases cannot inflate it.

The existing `ParallaxPaths_Progress_v1` store and `user_<id>` keys remain.
`rewards.performanceSeasons["development.gleams2"]` holds schema 2 with per-level
`bestMs`, highest `reward`, separate `assistedMs`/reason, hint-use metadata and a
validated total. `rewards.performance` is the current-season compatibility view;
the season map is authoritative. Gameplay and operations save through the same
profile UpdateAsync as progression. Pending records merge by best time, so
retries, out-of-order writes and repeat clears are idempotent. Shutdown/removal
retain the existing pending-save flush. Cosmetic unlock/equip shares that profile.

Equipped Speed/Jump/Dual (including an existing trial) and accepted Guide control
taint the entire attempt, even after unequip, expiry or Guide stop. Assisted runs
retain a separate PB and grant zero primary Gleams. A fresh unassisted restart is
eligible. Merely owning a pass does not taint a run. VIP has no score multiplier.
Hints are allowed and do not reduce score; optional use is recorded. Skip records
no solve/time/score. Existing server physics, ownership and movement guards stay.

`Level` still means active chamber, including waiting context 0. `Gleams` is an
additional stat. Public data includes overall mastery = earned / installed maximum,
and efficiency = earned / maximum of eligible-cleared levels, with sample count.
Efficiency must be compared with coverage/sample count; no global OrderedDataStore
leaderboard or claim of comparable difficulty across chapters was introduced.

## Provisional configuration

All current levels: **minimum 20, maximum 100**. These values and skin thresholds
remain provisional. Metadata `level.rewards` can override the central configuration;
invalid configurations fall back safely. New registered playable levels use the
same algorithm without code changes. Defaults: **20–100, mastery 60s, standard 180s**.

| Level | Mastery | Standard | Actual new unboosted valid clear |
| --- | ---: | ---: | ---: |
| 1 — First Alignment | 15s | 60s | 6.101s |
| 2 — The Rising Path | 20s | 75s | 7.218s |
| 3 — The Celestial Ring | 25s | 90s | 6.010s |
| 4 — The Broken Aqueduct | 30s | 120s | 16.783s |
| 5 — The Sealed Observatory | 40s | 150s | 25.242s |

Benchmarks began with PP-MON-006's documented physical routes and were checked
with fresh actual traversals. They include generous setup allowance; these are
**not optimal-time claims**. Freeze a season's reward thresholds/maxima before
release. Do not change those rules or remove released IDs within a live season:
the reader validates rewards against that season's configuration. A later change
needs an explicitly approved versioned policy preserving previously earned score.

## Sphere Collection

| Item | Permanent unlock |
| --- | --- |
| Starter Blue | Default |
| Amber / Verdant / Starlight / Aurora | 100 / 500 / 1,500 / 2,500 cumulative Gleams |
| Ruins Master / Horizon Master / Parallax Master | Maximum eligible score on every level in 1–10 / 11–20 / 21–30 |
| Solar / Lunar | Optional premium pass slots, both IDs 0 and disabled |

The 30-level default budget is 3,000; the current five levels provide 500. Only
the default, Amber and Verdant can currently be newly earned. Mastery needs every
specified level to be registered and mastered, not merely all currently released
levels in that range. A deterministic 30-level fixture verified all mastery grants;
no extra gameplay levels were installed. Existing owned skins remain owned.

Collection shows exact requirements/progress, static live-rendered previews,
ownership and equip controls. The existing HUD sphere's renderer is replaced;
grip size/position, gestures, sensitivity, gravity indicators and protocol remain.
No world sphere, collision object or particle emitter is added. Independent players
keep their own palette; Guide/Watch temporarily shows the subject's palette and
restores the viewer's own. Server-owned equipped-skin attributes replicate without
transferring ownership. Existing non-sphere cosmetics remain equippable in Shop.

Premium slots reuse verified pass ownership and the existing prompt architecture;
they are configuration support, not purchasable launched products. Missing IDs do
not block free items. Native premium checkout/fulfillment is untested with IDs 0.

## Commerce and release decisions

- Daily/streak/challenge Gleams, admin Gleams bonuses, direct score checkout,
  currency-priced trials/cosmetics and stale spending remotes are disabled.
- Free hints remain available through Level 8; Level 4's existing authored clue
  can now be opened. Existing later-level Hint Tickets still work, and the Robux
  hint prompt path remains. Its product ID is **0**, so new later-level hint checkout
  is not operational; no replacement product was invented.
- Skip retains its durable credit and attempt-bound immediate-successor flow.
  Coils, valid absolute trial expiries, ownership, VIP tag/nameplate/aura, preferences,
  badges and owner-only controls remain. No new trials can be purchased with score.
- **Existing source checkout=true was preserved.** It was already true in the latest
  repository and installed source, despite older reports saying false. Studio still
  requires IsStudio + explicit commerce flag + memory profiles for native commerce;
  that flag was never enabled here.
- All six historical pack IDs/amounts, the one ProcessReceipt handler, receipt
  ledger, pending-slot format and applied markers remain. Retired pack prompts are
  blocked before any marketplace request. Valid old pack receipts route their exact
  promised numeric credit into **`legacyGleams`**, outside ranking/unlocks, and remain
  idempotent across pending-slot and retry boundaries. Existing wallet amounts are
  retained there without becoming score. Already-applied pending receipts are not
  granted again.

**Release blocker:** retained legacy credit currently has no redemption interface.
It preserves obligations and journal evidence, but is not a completed consumer
settlement policy. The owner must explicitly approve how outstanding paid credits
are honored before publishing this redesign. Six old packs remain externally on
sale; disabling/altering their sale settings was not authorized. Existing externally
advertised VIP currency benefits also require a release decision when removing the
old currency economy. Do not treat archived numeric credit as proof of approved
purchase settlement. Never roll back to a receipt-unaware build.

## Verification and limits

**47 focused Studio groups passed:** 18 Gleams2, 5 SkipSafety, 3 EntitlementSafety,
4 StudioCommerce, 14 Badges and 3 ModalBackpack. Skip/entitlement cases were retained
from the earlier suites; only the checkout stub gained the new empty pass list.
Old economy suites asserting daily payouts/spending are superseded, not passing
evidence for this redesign. Receipt tests cover all pack amounts, concurrent
duplicates, every durable crash boundary and pre-redesign pending slots. Score
tests include boundaries/rounding, PB without reward, aggregate drift, lost write
responses, epoch/character guards, Skip, collection persistence and 30 future levels.

Actual physics: a 68.160s Level 1 clear earned minimum 20; the 6.101s replay added
only 80. All five unboosted routes reached maximum, total 500, with permanent
geometry checked stationary. Speed, Jump and Dual Level 1 replays retained
competitive score and stored assisted times. Verdant auto-unlocked/equipped, and
death/respawn retained skin and score. Latest clear advanced to waiting context 0.
Explore provided replay access, with zero seeded skill score; this was not a fresh
account's complete onboarding/unlock playthrough.

**13 two-client checks passed:** independent score/POV/palettes; actual milestone
clear and equip replication; Watch target skin/restoration; Guide skin without
ownership transfer; physical assisted clear with zero primary score; Guide stop,
respawn persistence and unchanged Level meaning. The helped player's assisted
time was 17.566s; the helper's independent unassisted clear was 5.632s.

Desktop, both emulated iPhone 17 Pro landscapes and iPad Pro M5 showed the
scrollable Collection. Phone refinement moved detailed fairness text below previews.
Back closed the modal/restored Backpack. Level 4's free hint was opened through its
actual control at zero score. Studio returned to the default viewport.

Initial harness failures are excluded: Level 3 measured pre-acknowledgement fall as
hold drift, then passed with acknowledgement-based measurement; an overlapping
test contaminated an initial Level 5 result, which was rerun alone. No production
physics/evidence was weakened. Evidence is under `evidence/PP-GLEAMS-2.0`.

Physical phone/tablet/controller testing, real reconnect/cross-server persistence,
native premium purchases, production receipt settlement and later-level Robux hint
checkout remain unverified. Reconnect/storage races were simulated using serialized
memory stores. No live player records were read. Known Studio plugin/old asset-type
warnings remain; there were no new game-script errors in the final run. Final Rojo
build, installed-source compilation and Git whitespace checks passed.

## Controlled launch reset — procedure only, NOT executed

1. Obtain explicit owner approval for release timing, data-retention policy, paid
   legacy-credit settlement and production access. Preserve an export/recovery
   checkpoint of profile and immutable receipt data under that approved operation.
2. Finalize all 30 level rules, skin thresholds and a new named release score season.
   Keep the development season archived. Never silently reuse its records as launch
   score or edit a live season's scoring rules.
3. Implement/review a separate versioned reset operation with an explicit run ID and
   approved account scope. No gameplay initialization or client remote performs a
   reset. The reset changes only approved progression/completion/tutorial fields and
   selects the fresh score season; new eligible score starts at zero.
4. Copy through receiptSequence, pendingReceipt (including applied markers), receipt
   ledgers, Skip/Hint/other paid credits, legacyGleams, legitimate pass ownership,
   premium/other retained inventory and preferences. Never clear the whole rewards
   object. Resolve the free pre-release cosmetic-retention policy explicitly.
5. Rehearse against memory/exported fixtures with pending/applied receipts and
   concurrent writes; prove idempotence and entitlement retention. Only then approve
   the scoped production operation, publication and any server transition separately.

Current gameplay initialization only reads the new development score season and
retains old data. It does not reset progression or access production data in Studio.

Saved development version: **276** (save_place result; the open DataModel retains
its loaded PlaceVersion 258). All **68 mapped sources** match the repository after
normalizing line endings/trailing whitespace. Clean memory join: Level 1, zero
Gleams, Starter Blue; all fixture attributes/scripts removed. Git checkpoint is
recorded in the completion report.
Pre-existing badge/configuration edits and the user's RBXL change remain preserved.
