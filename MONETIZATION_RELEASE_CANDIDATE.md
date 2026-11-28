# Monetization release candidate — PP-MON-006

28 November 2026. **Stopped at the release approval gate.** Production checkout
remains disabled. No publication, public-server restart, real purchase, price/sale
change, real badge award or production player DataStore access was performed.

## Candidate and configuration

Only UI behavior changed: `ModalBackpack.luau` captures the prior native Backpack
visibility when any existing full modal opens, suppresses it while the aggregate
modal state is active, and restores that exact prior setting on close/teardown.
Overlapping Shop/selector/completion dialogs share one capture. A throttled 0.2s
reconciliation handles CoreGui resets during respawn, without changing Tools,
ownership, effects or the shop layout. ClientMain integrates the guard; Rojo maps
the module. `tests/ModalBackpack.studio.luau` covers enabled/disabled restoration,
overlap/re-enable, initialization read failure and teardown.

An initial CoreGuiChangedSignal implementation failed in an ordinary LocalScript
because that signal requires RobloxScript capability. It was replaced with
supported Heartbeat/GetCoreGuiEnabled/SetCoreGuiEnabled calls before final testing.
No unsupported API or workaround remains. Original commerce/economy code is frozen.

## Source-level safety audit

| Check | Result and evidence |
| --- | --- |
| Catalogue | Fresh authenticated creator GETs match all four pass and seven product IDs, names, types, prices and icons in ProductRegistry and `assets/uploads/catalogue-verified.json`. Universe 10772215833; no extra pages. |
| Single handler | Repository search and installed Edit scripts find exactly one ProcessReceipt assignment, in ParallaxLiveOperations; ServerMain constructs that service once. |
| Checkout independence | `Operations:receipt` never checks purchasesEnabled. Production valid receipts reach ReceiptJournal even when new checkout is off. |
| Unknown receipts | Unknown ProductId returns NotProcessedYet. Invalid journal inputs and storage failures also remain pending. No blanket PurchaseGranted acknowledgement. |
| Prompt-finished events | Developer-product event records Studio diagnostics and cancels pending Skip intent on cancellation. It never credits rewards. Pass event triggers verified ownership refresh. |
| Durable receipts | ReceiptJournal serializes through a profile pending slot, commits reward and applied marker together, persists ledger completion, then clears the slot. Duplicate IDs verify owner/product; retry boundary and concurrency tests pass. |
| Durable Skip | `Operations:change` performs one profile UpdateAsync containing wallet and progression; `Progress.spendSkip` decrements credit and records skipped/unlocked level together. Intent revalidation after storage yields, single-request ownership and duplicate guards remain. |
| Historical mappings | No ProductRegistry mapping changed in this task. Repository history contains the same 11 positive product/pass IDs; legacy Hints/Pranks entries remain at their original 0 values. Unknown historical IDs outside accessible source cannot be certified because published source remains unavailable. Never invent or remove mappings. |
| Studio overrides | `StudioCommerce.new` requires IsStudio AND explicit test flag AND memory-profile context. Main chooses memory profiles only from IsStudio. Studio checkout/receipt guards additionally require the memory context; published checkout ignores test objects and uses Config.purchasesEnabled. |
| Production ownership | Normal `checkPass` calls UserOwnsGamePassAsync. Simulated ownership is reachable only through the guarded Studio mode. API failure retains last verified state rather than granting new ownership. |
| Welcome | ServerMain calls independent asynchronous WelcomeBadge.join before progress loading. ID 1732062848702578; protected ownership/metadata/award calls, three attempts, native notification only; Studio never awards. Fresh BadgeService metadata reports enabled and icon 136551625143194. |
| Artwork | All 11 existing Image assets are still Approved/Active via authenticated reads. All 11 load successfully in actual client ImageLabels. Procedural cosmetics/earned sphere art remain unchanged. |
| Clean final state | Studio is Edit, default viewport, ServerStorage attributes empty. No purchase flag, Explore fixture, TestStage, seeded rewards, simulated ownership or temporary test scripts remain active. Fresh default memory join starts Level 1. |

Known product IDs, prices and artwork references are listed in
[PRODUCT_INTEGRATION.md](PRODUCT_INTEGRATION.md); no values changed here.
DataStore keys, profile schema, receipt ledger and pending-slot format are unchanged.

## Actual verification

Final run: existing **LiveOperations** suite, all **32 monetization groups**
(10 Monetization + 11 MonetizationBalance + 7 ProductIntegration + 4 StudioCommerce),
and **3 new modal groups** passed. Rojo build and Git whitespace checks passed.
These transaction suites use memory test doubles, not production DataStores.

Runtime smoke used the normal production remotes and real Studio physics, with
coils explicitly unequipped. Final healthy-client traversal results:

| Level | Server-confirmed clear | Seconds | Movement |
| --- | --- | ---: | --- |
| 1 | Yes | 8.6 | Floor and optical path |
| 2 | Yes | 10.9 | Floor, wall gravity and landing |
| 3 | Yes | 16.4 | Ceiling, wall and airborne gravity transition |
| 4 | Yes | 20.8 | Optical route and exterior wall |
| 5 | Yes | 29.5 | Optical route, wall, recess and interior |

The existing Explore memory profile provided level access during these traversal
replays; this was not a fresh-account onboarding/unlock playthrough. The harness
did not set character transforms, velocities, evidence or completion flags. It
observed normal unboosted movement around 16 studs/s and checked geometry unchanged.
After Level 5, normal advancement entered waiting context 0, with Skip unavailable.
Fresh default initialization was checked separately after removing Explore.

Other runtime checks:

- Actual account ownership supplied the pass benefits with checkout off; no
  simulated ownership or native purchase suite was needed. Native nonowner pass
  purchase success is still unverified and was not fabricated.
- Shop opened through the existing shortcut. All four categories navigated through
  their real controls: 4 passes, 6 packs, 5 sphere cards and 3 trials. Product image
  loading passed; cosmetics retain procedural previews and approved existing icons.
- An equipped Dual Tool remained equipped while the modal hid Backpack. Overlap
  retained suppression until the last modal closed. Respawn with Shop open kept
  Backpack hidden. Back restored visibility; a pre-disabled setting stayed disabled.
- Normal Level 5 earnings produced 30 Gleams with actual VIP ownership; first daily
  claim added the approved 25 VIP extra, producing 55. Existing Gleamkeeper purchase
  spent 35, leaving 20; repeating it charged nothing. No rewards were seeded.
- Desktop and both emulated iPhone 17 Pro landscapes rendered the production shop.
  Cards use vertical scrolling; action targets remain 44px high. Backpack stayed
  hidden through navigation/orientation changes and restored on mobile Back.
- Actual no-credit/latest/waiting Skip availability matched the existing server
  restrictions. Receipt/retained-credit cases remain the passing simulated suites
  and PP-MON-005 native evidence; the full native product suite was not repeated.

The first session's UI initialization failure was corrected and retested; it does
not count as a passing UI run. No gameplay geometry, coil values, trials, catalogue,
VIP values, reward amounts or transaction behavior was changed to satisfy tests.

## Published revision 249 limitation

Supported authenticated Assets GET again confirms revision 249 is published,
created 27 November 16:24:29 UTC (28 November 00:24 Singapore). This endpoint
provides metadata, not scripts. Previously failed version-history/source/download
authentication approaches were not repeated. Published source recognition of the
seven developer products remains **unconfirmed**, as do any unknown historical
receipt mappings present only in that source.

The version predates product creation, so missing mappings remain a strong
inference, not a source-verified claim. Products are on sale externally even while
in-game checkout is off. Treat outstanding live receipts as at risk until a
receipt-capable version is running and verified. Publishing/restarting was not
authorized and has not occurred.

## Two release options

**A — Receipt-capable safety release (current configuration).**
`src/ProductRegistry.luau` retains all configured IDs and `purchasesEnabled=false`.
Publish this candidate only after approval. It processes valid outstanding
receipts, keeps unknown ones pending, gives actual pass owners their benefits and
awards the enabled Welcome badge to eligible joining players. New in-game Robux
checkout stays off. Gleams cosmetics and earned rewards continue normally.

**B — Full monetization activation.** Includes A. The exact configuration change is:

```luau
-- src/ProductRegistry.luau
purchasesEnabled = true, -- currently false
```

No product, price, icon, sale flag, receipt flag or badge change is needed. Normal
server Shop/save/eligibility checks still apply. Review the one-line diff, rerun
the guards/regressions and publish only after separate activation approval. Do not
turn on Studio test mode or alter the IsStudio guards to activate production.

## Approval gate and remaining verification

**Candidate prepared; no unconditional full-activation readiness claim.** Recommend
Option A before B because externally purchasable receipts need a capable handler.

Mandatory before B: successful native pass checkout/cancellation with a genuinely
unowned Roblox account; read-only audit of published source/history if access can
be obtained, or explicit acceptance of its documented limitation; approved
post-publication verification of real receipt persistence and Welcome award.
An approval decision is required before either publication or public-server restart.
No production player data may be accessed under this task's authorization.

Additional recommended coverage: fresh-account onboarding/unlock playthrough,
physical phone/tablet/gamepad input, regional/nonowner account prices, native phone
checkout and stable-network repetition of the PP-MON-005 Chest failure. Real
cross-server retries and badge notifications can only be validated in an approved
published environment. Studio tests cannot prove those production outcomes.

## Recommended publication and restart sequence — do not execute yet

1. Review this report, candidate commit and the 11 mappings against Dashboard.
   Resolve/accept the published-source audit limitation and choose A or B explicitly.
2. Prefer A first. Confirm checkout=false, no test attributes/scripts, correct main
   place/universe and unchanged persistence keys. Retain an external place/source
   backup and the exact candidate commit before publication.
3. Under explicit approval, publish the receipt-capable candidate to the main place.
   Confirm the published revision and source configuration. Then, under restart
   approval, gracefully migrate/restart old public servers so old handlers are not
   left processing purchases. Coordinate the potential interruption to players.
4. Check new-server initialization, actual owners' benefits, Welcome behavior,
   artwork and UI; have affected players rejoin to retry pending receipts. Observe
   existing pending-purchase/profile-write alerts. Any production record inspection
   requires separate authorization. Do not manually grant a second reward for an
   already durably applied receipt.
5. After mandatory checks, separately approve B's one-line change, regression run,
   publication and server migration. Native checkout remains intentional and opt-in.

## Post-release checklist

- Correct published revision running in new servers; no test mode/seed attributes.
- No client initialization, receipt, profile-write or entitlement-refresh errors.
- Recognized outstanding receipts settle exactly once; unknown IDs remain pending.
- Rejoin preserves wallet, cosmetics, trial absolute expiries and Skip credits.
- Skip consumes once only when eligible; stale/disconnected intent retains credit.
- Actual owners retain VIP/coils with A's checkout off; B prices come from Roblox.
- Welcome ownership/award works for new and returning nonowners; owners get no repeat.
- Shop/modal open/close, overlap and respawn hide/restore Backpack correctly across
  desktop and both landscapes; Tools/effects survive. Waiting area is not progression.

## Safe rollback

Never restore revision 249 or a pre-integration build blindly: it may lack valid
receipt mappings. Never clear player profiles, receipt ledger records or pending
slots, change DataStore keys, rewrite absolute expiries, revoke owned cosmetics,
or subtract already purchased rewards.

If B has problems, first return **purchasesEnabled=false** in a forward recovery
build that retains this candidate's ProductRegistry, ReceiptJournal, profile schema,
ownership and Welcome logic. Seek approval to publish/migrate it; disabling new
checkout must not disable outstanding receipt processing. External sale settings
remain unchanged unless separately authorized.

For UI-only regression, revert only ClientMain's ModalBackpack integration and its
Rojo mapping/module, preserving the complete commerce baseline and all receipt IDs.
For a transaction defect, keep checkout off and repair forward from this candidate;
retain pending receipts for safe retry. Restore gameplay geometry/source from the
verified backup only while carrying the compatible receipt/profile code forward.
Any compensation or manual data repair requires a receipt-level audit and separate
authorization; do not guess grants.

Changed files: ClientMain, new ModalBackpack module, Rojo mapping, new modal tests,
this report and AGENTS direction. Studio-only Explore attribute was removed. The
unrelated local backup place and GuideUI test remain outside this checkpoint.
