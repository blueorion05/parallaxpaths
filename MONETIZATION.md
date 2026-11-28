# Parallax Paths monetization

Historical PP-MON-001 report. Current balances, Gleams catalogue, automatic Skip
intent and gameplay results are in [MONETIZATION_BALANCE.md](MONETIZATION_BALANCE.md).
The Dashboard copy and balance row below are updated to the PP-MON-002 1.2x jump value;
the original verification/architecture observations otherwise record PP-MON-001.

PP-MON-001, 28 November 2026. Implemented and synchronized to development place
127176765363804, universe 10772215833. Nothing was published. Authenticated
Creator catalogue GET requests returned **zero gamepasses and zero developer
products** with no further pages. No products were created or prices changed.

Purchasing remains disabled: every Roblox ID is explicitly `0` (unconfigured),
and `purchasesEnabled = false`. The implementation is ready for product setup
and checkout verification in a separate test experience.

## Implementation and configuration

`src/ProductRegistry.luau` is the server-only source of product keys, IDs,
names, descriptions, exact rewards, suggested Dashboard prices, icon slot names,
and benefits. Configure the `id` on the row with the corresponding `key`.
Suggested `targetPrice` values never drive displayed prices or grants.
The existing client price cache calls `MarketplaceService:GetProductInfoAsync`
for each configured offer; Roblox checkout remains the final price display.
This follows Roblox's [regional pricing guidance](https://create.roblox.com/docs/production/monetization/regional-pricing).

Defaults under `benefits`:

| Key | Value | Meaning |
| --- | ---: | --- |
| `vipGleamsMultiplier` | 2 | Eligible first-solve, daily challenge, and base daily Gleams |
| `vipDailyGleams` | 25 | Flat extra daily Gleams, once with the existing daily claim |
| `speedMultiplier` | 1.5 | Equipped Speed or Dual: 16 to 24 studs/second target speed |
| `jumpMultiplier` | 1.2 | Equipped Jump or Dual: launch speed/impulse multiplier |

Purchased Gleams and creator grants keep their exact amount. Hint tickets,
Skip Credits, sphere unlocks and cosmetics are not doubled. The flat VIP daily
extra is added after multiplication. A VIP daily reward of 15 base Gleams grants
55 total; a ticket-only or sphere day also grants the flat 25 Gleams. Buying VIP
after today's claim does not create a second claim. Aura preference persists in
the existing rewards record as `vipAura`; the gold Sparkles effect uses Roblox's
built-in texture. No new DataStore name or migration is introduced.

Ownership is checked on join, following a successful gamepass prompt, and
periodically. A purchase finishing during an older lookup queues a fresh lookup,
so a stale pre-purchase result cannot swallow that refresh. Failed or malformed API responses retain the last verified
ownership in that session; a fresh session never assumes ownership during an
outage. Successful negative responses remove the benefit. Roblox owns the
permanent gamepass entitlement, and it is queried again on rejoin. The client
never supplies ownership, reward amounts or multipliers.

Coils use the existing server-issued native Backpack Tools. The shop also offers
Equip/Equipped and Unequip. Only one registered coil can be equipped; effects do
not stack. Existing timed trials remain eligible until their server expiry.
Coils now work throughout active levels and the waiting area, replacing the old
solved-Plaza-only scope. The onboarding lesson, Watch and the anchored Guide
helper suppress coil use; the controlled avatar uses its owner's equipment.
Respawning recreates eligible Tools in the Backpack; players equip them again.

The custom gravity controller applies the jump multiplier along its current up
axis; continuous and discrete adapters both forward the server value. Native
Humanoid jump power and height are kept consistent. Gravity authorization,
contact cones, airborne limits, suspension, acceleration limits, camera policy,
private bridge support, geometry and completion evidence were preserved.

The existing shop, currency entry point, Skip HUD/level selector, modal spacing,
cards, fonts, responsive grids and notifications are reused. Gamepasses includes
all four passes; the VIP tab adds the aura toggle. Get Gleams opens the six packs.
Owned passes remain usable with sales disabled. No automatic purchase prompts
were added. Blank icon slots use the existing artwork or vector fallbacks.

## Creator Dashboard setup table

Use the development universe's **Monetization > Passes** and **Developer
Products** destinations. Reinspect for existing items immediately before setup
to avoid duplicates. The descriptions below can be pasted into the Dashboard.
Prices are suggested base Robux prices, subject to approval and regional pricing.

| Type | Exact name | Recommended Robux | Description | Configuration group / key |
| --- | --- | ---: | --- | --- |
| Gamepass | VIP | 299 | Permanent VIP chat tag and nameplate, 2x eligible gameplay-earned Gleams, 25 extra daily Gleams, and an optional gold aura. Purchased Gleams and creator grants are excluded from the multiplier. | `passes / VIP` |
| Gamepass | Speed Coil | 99 | Permanently unlock the Speed Coil in your Backpack. Equip it for 1.5x movement speed across gravity orientations. Coil effects do not stack. | `passes / Speed` |
| Gamepass | Jump Coil | 99 | Permanently unlock the Jump Coil in your Backpack. Equip it for 1.2x jump strength along your current gravity axis. Coil effects do not stack. | `passes / Jump` |
| Gamepass | Dual Coil | 149 | Permanently unlock the Dual Coil in your Backpack. Equip it for 1.5x movement speed and 1.2x jump strength. Coil effects do not stack. | `passes / Dual` |
| Developer product | Pocket of Gleams | 19 | Adds 100 Gleams. Repeatable purchase. VIP does not multiply purchased Gleams. | `gleamPacks / GleamsSmall` |
| Developer product | Pouch of Gleams | 49 | Adds 300 Gleams. Repeatable purchase. VIP does not multiply purchased Gleams. | `gleamPacks / GleamsMedium` |
| Developer product | Bag of Gleams | 99 | Adds 750 Gleams. Repeatable purchase. VIP does not multiply purchased Gleams. | `gleamPacks / GleamsLarge` |
| Developer product | Chest of Gleams | 199 | Adds 1,750 Gleams. Repeatable purchase. VIP does not multiply purchased Gleams. | `gleamPacks / GleamsPremium` |
| Developer product | Vault of Gleams | 499 | Adds 5,000 Gleams. Repeatable purchase. VIP does not multiply purchased Gleams. | `gleamPacks / GleamsVault` |
| Developer product | Treasury of Gleams | 999 | Adds 12,000 Gleams. Repeatable purchase. VIP does not multiply purchased Gleams. | `gleamPacks / GleamsTreasury` |
| Developer product | Skip Level | 19 | Adds one persistent Skip Credit. Spend it to unlock the immediate next released numbered level. The skipped level stays unsolved and replayable. Credits cannot skip the latest released level. | `products / Skip` |

After approved setup, assign the returned gamepass/developer product IDs to the
matching rows. Keep `purchasesEnabled` false until the separate test experience's
checkout checks pass. Test-universe IDs must not be copied into the main universe.
Never reuse an existing product ID for a different reward. Keep retired products
mapped for outstanding receipts. Legacy `Hints` and `Pranks` rows remain supported
by the same handler, hidden while unconfigured; they are outside these 11 items.

## Required icon assets

Provide square approved PNG artwork in the existing limestone, bronze and Gleams
style. Use each image as the corresponding Dashboard product icon and assign the
approved uploaded image reference to `src/UIAssets.luau`'s `slots.<slot>.image`.
Empty references are intentional, not invented IDs. Product icon upload IDs and
in-game image IDs must be verified in their respective contexts.

| Slot | Artwork | In-game placement |
| --- | --- | --- |
| `VIPEmblem` | Gold VIP crest | Featured, Gamepasses and VIP cards |
| `SpeedCoil` | Orange speed coil | Speed Coil card |
| `JumpCoil` | Cyan jump coil | Jump Coil card |
| `DualCoil` | Purple combined coil | Dual Coil card |
| `GleamsSmall` | Pocket of Gleams | 100-Gleam card |
| `GleamsMedium` | Pouch of Gleams | 300-Gleam card |
| `GleamsLarge` | Bag of Gleams | 750-Gleam card |
| `GleamsPremium` | Chest of Gleams | 1,750-Gleam card |
| `GleamsVault` | Vault of Gleams | 5,000-Gleam card |
| `GleamsTreasury` | Treasury of Gleams | 12,000-Gleam card |
| `SkipCredit` | Skip Credit emblem | Skip product card and credit balance |

Existing Shop, Gleams currency and Skip HUD artwork is retained. VIP aura needs
no uploaded texture. Replacing icons does not require changing purchase logic.

## Persistence and skip contracts

There is one `MarketplaceService.ProcessReceipt` assignment, in LiveOperations.
It dispatches the existing hints/confetti/skip products and all Gleams packs by
server configuration. Developer products never grant from purchase-finished
events. Studio always returns `NotProcessedYet` for real receipts and never
opens real purchase prompts.

The existing journal uses one durable pending receipt slot per account, with a
sequence and an applied marker. Wallet mutation and that marker commit together
inside the existing profile's `UpdateAsync`. The independent permanent receipt
ledger is marked done only afterward; slot cleanup comes last. Retries settle a
previous pending slot before the new receipt. The permanent ledger prevents
replayed acknowledgements from becoming new grants. Exceptions propagate to the
handler's `NotProcessedYet` decision. Duplicate completed receipts also refresh
the session wallet. This implements the durability requirement in Roblox's
[receipt processing contract](https://create.roblox.com/docs/production/monetization/developer-products).

Skip purchase grants a balance, never an automatic level jump. The existing
`Progress.spendSkip` atomically validates the current progression frontier,
records the skipped level, unlocks its immediate registered successor and spends
one credit. Only after that transaction succeeds does normal level entry run.
A disconnect after commit retains the unlock for rejoin. Latest Level 5,
waiting context 0, completed-level replays, invalid successors and stale requests
do not consume credits. Latest-content completion still follows the existing
server clear/celebration/waiting behavior.

## Actual verification

All Studio sessions used memory profiles (`ParallaxStudioProfile="Explore"`).
Real player stores and paid transactions were not used. Changed Source strings
were synchronized through the existing Rojo mapping after checking the original
Studio sources against Git; no whole-place import or geometry installer ran.

| Check | Actual result |
| --- | --- |
| Rojo sourcemap and build | Passed |
| Git diff whitespace check | Passed |
| Authenticated product/pass catalogue GETs | Both empty; no additional pages |
| Existing `tests/LiveOperations.studio.luau` | Passed daily streak/Aurora, hints, skips, settings, legacy rewards and receipt retry suite |
| `tests/Monetization.studio.luau` | 10 groups passed in Server Play; final receipt/UI revision retested |
| All six packs | Exact 100/300/750/1,750/5,000/12,000 grants; duplicate delivery did not add rewards twice |
| Persistence failure injection | Before and after each of 3 profile writes and 2 receipt-ledger writes; all recovered exactly once |
| Concurrent receipts | 12 interleaved workers delivering 3 distinct receipts; total 300 Gleams, no duplicate reward |
| Ownership failures | Disposable Marketplace stub: verified ownership retained on failure; fresh failure granted nothing; successful negative removed ownership; purchase during older lookup received a fresh result |
| Coil lifecycle | Isolated native Tool fixtures passed switching, no stacking, trial expiry, destroyed-Tool recreation and owner independence |
| Gravity calculation | Stubbed physical assembly verified impulse and motor speed for six signed axes and two arbitrary directions; no airborne jump granted |
| Desktop shop | Production runtime shop inspected; all six packs had configured rewards and disabled unconfigured actions |
| iPhone 17 Pro layout | Production OperationsUI components with server catalogue in a temporary display fixture; LandscapeLeft and LandscapeRight checked, six cards scrollable, all action buttons 234x44 and disabled |
| Cleanup | Play stopped, temporary test modules/display fixture removed, device simulation stopped and default viewport restored; Explore retained |

The physical-assembly checks verify calculations, not actual wall/ceiling
collisions. Phone checks verify layout, not hardware touch input or checkout.
Console output contained existing Assistant/Animation Spoofer plugin warnings
and a pre-existing animation asset-type warning for asset 203785492; no
monetization script error was observed.

To reproduce the suites, sync the repository scripts, temporarily place each
Studio test file's contents into a ModuleScript under
`ServerStorage.ParallaxMonetizationTests`, and start Studio Play. In the Server
command bar run `require(game.ServerStorage.ParallaxMonetizationTests.Monetization)`
and the module containing `tests/LiveOperations.studio.luau`. The first returns
`passed=10`; the second returns its success message. Use fresh ModuleScripts or
restart Play to avoid require caching. Remove temporary test modules in Edit
mode afterward. No test remote is included in production or the Rojo mapping.

## Remaining manual verification

Use a separate published test experience, its own product IDs and disposable
test accounts for real ownership, checkout and durability checks. Publishing
the main game is not authorized by this task.

1. Buy each of the four passes. Verify VIP chat/nameplate, aura on/off, each
   Backpack Tool, Buy to Owned/Equip/Equipped, and correct entitlement after
   leaving and rejoining a different server. Disable sales and confirm existing
   ownership remains usable. Cancel checkout and confirm no new entitlement.
2. Buy all six packs separately with and without VIP. Check the exact configured
   increment and persistence after immediate leave/rejoin. Use Roblox's regional
   price testing to compare displayed price with checkout; exercise failed price
   fetches. No Robux target price should appear as a fallback quote.
3. Repeat receipt delivery and server termination around persistence boundaries
   in the isolated test experience. Compare durable wallet totals across two
   sessions. The in-memory suite covers these interleavings but does not prove
   the behavior of Roblox's production storage service.
4. Purchase Skip on an eligible unsolved frontier, confirm credit persists before
   use, spend it and check one credit spent, only the next level unlocked, no
   completion/first-solve reward for the skipped level, and replay still possible.
   Try a stale stage request, two simultaneous spends, a completed replay, Level
   5, and waiting context 0. Check refusal retains balance. Complete the latest
   level normally and check the existing waiting destination/earned progress.
5. Equip Speed, Jump and Dual across floors, walls, ceilings and oblique surfaces
   in Levels 1–5. Walk, jump, rotate gravity midair and release sphere hold. Check
   normal landing, bounded suspension and preserved momentum. Switch coils,
   unequip, die, respawn and change levels. Test two players with different coils,
   Watch and accepted Guide handoffs; one player's purchase/equip must never
   change another player's physical effects or POV.
6. Verify VIP first-solve 20 versus 10, challenge 10 versus 5, and a 15-Gleam
   daily becomes 55 with the default flat extra. Ticket/sphere days also add 25
   Gleams once. Confirm pack/admin amounts remain exact. Toggle aura, rejoin,
   respawn and grab/release sphere hold; inspect for duplicate/abandoned effects.
7. Leave every ID 0, then test a mixture of configured/unconfigured rows with
   sales on and off. Unconfigured products must stay disabled; unknown receipt
   IDs must stay `NotProcessedYet`. Try forged ownership, amounts and IDs through
   the client: only recognized server keys should affect anything.
8. On desktop, both phone landscape directions, tablet and real gamepad: open
   Shop and currency packs, scroll to the last offer, review/cancel a purchase,
   equip/unequip and toggle aura. Check controller selection and Back, touch
   targets, native Backpack, chat focus, Roblox menu, safe areas and modal HUD
   hiding. Real gamepad input and physical device interactions remain unverified.

## Economy conflicts and puzzle risks

The old coil restriction was solved-Plaza replay only. This task deliberately
extends boosts to puzzles. A 1.35x launch speed gives roughly 1.8225x jump height;
Dual's ideal same-elevation range is roughly 2.025x baseline (1.5 x 1.35), before
acceleration, contact and level geometry effects. With gravity 196.2 and the
controller's six-stud base rise, ideal rise is about 10.94 studs and ideal range
about 16.0 studs versus 7.9 at baseline. These are calculations, not measured
level traversal outcomes.

Higher ledges, shorter gaps and alternate wall/ceiling routes may become
reachable. Level 1's optical decks, Level 2's rising ledges, Level 3's ring,
Level 4's aqueduct and Level 5's interior routes need boosted playthroughs before
sales are enabled. Existing server bridge/crossing/course/goal evidence still
applies; it should not be treated as proof that every spatial shortcut is
impossible. No puzzle geometry or completion check was weakened to accommodate
boosts, and no full boosted-level playthrough is claimed.

The only current Gleams spending action found is the 35-Gleam Gleamkeeper title.
The largest packs dwarf that sink; even the smallest pack exceeds its cost.
VIP also increases daily issuance substantially. Rewards, sinks and prices were
not rebalanced. Additional cosmetics/economy design requires a separate request.
Legacy hints refer to reserved Levels 9+ and confetti to the historical Plaza;
their compatibility handlers were retained without enabling that content.

## Changed files

| File | Change |
| --- | --- |
| `src/ProductRegistry.luau` | Eleven offerings, six exact pack amounts, prices for setup, benefits and icon keys; legacy products retained |
| `src/LiveOperations.luau` | Entitlement refresh/failure handling, VIP benefits/aura, coil authorization/equip, safe waiting/latest skip visibility, shop state |
| `src/ReceiptJournal.luau` | Reward-balance validation, documented durability invariant, duplicate-receipt wallet refresh |
| `src/RewardRules.luau` | Gameplay-only multipliers, effective daily reward/extra, captured first-solve multiplier, persisted aura preference |
| `src/CoilTools.luau` | Current scope description, one equipped authorized Tool, suppression outside usable contexts |
| `src/GravityController.luau` | Server jump-strength argument along current gravity up |
| `src/continuous/Physics.luau`, `src/continuous/Runtime.luau` | Forward the server jump multiplier through continuous physics |
| `src/ServerMain.server.luau` | Capture clear multiplier, forward discrete jump boost, coil-use context |
| `src/MonetizationPresentation.client.luau` | VIP chat prefix from the server-verified attribute |
| `src/OperationsUI.luau` | Gamepasses, six packs, ownership/equip states, VIP aura control and benefit text |
| `src/UIAssets.luau` | Two additional replaceable pack icon slots |
| `default.project.json` | Map the VIP chat LocalScript |
| `tests/Monetization.studio.luau` | Isolated monetization and failure regression suite |
| `AGENTS.md`, `MONETIZATION.md` | Active direction and implementation/setup/verification handoff |

Pre-existing changes to `Parallax-before-cloud-integration-20261126.rbxl` and the
untracked `tests/GuideUI.server.luau` were left untouched and excluded from the
monetization checkpoint.
