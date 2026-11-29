Current IQ scoring and HUD policy: see [IQ_HUD.md](IQ_HUD.md). The legacy daily,
wallet and spending runbook below is historical and is not the active economy.

# Parallax Paths operations

## v0.9.4 interface and Gleams

- The top bar contains Daily, Shop, Sync, Level, Settings, Hint and Skip. The server balance for Gleams sits beneath it at the safe upper-right edge. Q/E and the POV indicator sit at mid-right. Sync offers consent-based Drive, Watch, Ping and eligible confetti. Settings holds the Plaza effects preference and creator entry when authorized.
- A validated clear advances the character owner after 1.5 seconds if the registered successor is accessible. Drive ends before advancement. Manual level selection cancels a pending advance. The latest level opens the release dialog, with a reminder to revisit skipped puzzles when applicable.
- First clears and their Gleams are merged into the existing progress record. Failed writes remain queued for retry during the server session and through the shutdown save window.
- The centered level controls move one released registry entry at a time. An eligible locked successor opens the skip confirmation. Confirming a purchase opens Roblox checkout for a saved credit. Redeeming a credit is a separate action. The server checks the expected current level before offering checkout.
- Speed, Jump, and Dual Coils appear in the native Backpack while entitled. The server reconciles the exact Tool instances at runtime and applies a single held coil's stats only in the solved Plaza replay, outside Control Sync. Held models use built-in Roblox parts and native text hotbar labels.
- Gleams award **10** per first genuine solve, **5** per daily claim, **5** per daily challenge, and **5** for the eligible Plaza bonus. Older solves remain intact and earn no retroactive Gleams. The **Gleamkeeper** nameplate costs **35 Gleams** once. Gleams do not buy level access or paid credits.
- Gleam balance, the cosmetic entitlement, and the per-level award ledger are additive fields in the existing rewards subrecord. First-solve markers and the award commit with progress. Daily and event payouts use their existing UTC guards. Purchases and grants still use the existing centralized receipt journal.

### v0.9 checks

- Test Current, Previous, Next, a locked successor, unavailable checkout, credit confirmation, and the latest released chamber.
- Equip and unequip a trial coil through the hotbar, move to a restricted chamber, fall and respawn, and check precise trial expiration. In a separate published test experience verify Roblox entitlement refresh after buying a pass.
- Compare the centered HUD, scrollable cards and full-screen scrim on portrait and landscape screens. Close with the modal close button and with Esc or gamepad B. Confirm the native Roblox controls remain available.
- Run `tests/LiveOperations.studio.luau` to check balance migration, streaks, first-solve idempotency, and cosmetic spending alongside the previous receipt tests.

## Player experience

- Levels 1-3 keep free tutorial hints. Each new verified authored hint tier from Level 4 onward costs one ticket. The server releases the text and third-tier highlight after a confirmed, successful spend. Previously unlocked tiers can be reread for free.
- Daily rewards reset at 00:00 UTC. The seven-claim cycle continues where the player left off after a missed day. A daily challenge alternates between solving any level and replaying a solved level for one ticket. The cycle includes a cosmetic title, one confetti charge, and timed coil trials.
- A skip credit moves the current, highest unlocked, unsolved chamber to the next available registry entry. The skipped entry stays replayable. A current-release win requires every available level to be genuinely solved.
- Monument Plaza becomes a social replay and coil area after the player solves Level 3. Permanent coils and timed trials pause outside that context and during Control Sync. Confetti requires target opt-in, both players in the social replay, and a saved charge.

## Persistence and security

The existing `ParallaxPaths_Progress_v1` DataStore and `user_<UserId>` keys are still authoritative. Level IDs, the legacy `stage` field, highest unlock and solved flags retain their existing meaning. Old records gain an optional `skipped` map and a `rewards` subrecord on write. Real clears take precedence over skipped flags. The rewards subrecord stores inventory, claimed hint tiers, a rolling seven-claim history, UTC challenge day, trial expiration timestamps, opt-in and cosmetic state.

`UpdateAsync` serializes each spend and reward with the saved profile. `ParallaxPaths_ReceiptLedger_v1` stores a separate record per Roblox purchase ID. A player record contains a single recoverable receipt slot and monotonic sequence. A receipt settles by authorizing the slot in the ledger, applying inventory and marking the slot applied on the player key, then finalizing the ledger. Keep the receipt ledger for the lifetime of the experience. Unknown products or failed writes return `NotProcessedYet`. Existing receipts for configured products are still handled while the shop is paused. [Roblox MarketplaceService receipt handling](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService#ProcessReceipt)

Movement sampling reuses raycast filters for each occupied room and character collision group. Goals require a nearby living avatar, plausible motion and, when applicable, supported traversal of the matching bridges or illusion route. Stage 4 uses its validated seam transfer. Only server-authorized transfers and respawns reset movement sampling. Corrections return players to the checkpoint and emit rate-limited diagnostics. They do not ban players.

Creator flags and social pauses are server-local and reversible. The panel lists registered levels, save availability, movement corrections and recent activity. Preset announcements contain fixed text. Temporary plaza effects expire after one minute and can be stopped immediately. The bonus event gives at most one ticket per opted-in player per UTC day. Published admin actions use the separate `ParallaxPaths_AdminAudit_v1` store. The panel displays the recent audit for its current server. There are no kick, ban, arbitrary text or code-execution controls.

## Creator Hub setup after approval

1. Prepare a separate published test experience with all twelve stages. Leave `purchasesEnabled = false` in the production branch while testing.
2. In the test experience's Monetization section, create the four intended passes and three developer products only after approving the SKUs and prices. Keep Skip unlisted and omit external purchase links for it. An external Roblox listing cannot check whether the player currently has a released successor. [Passes](https://create.roblox.com/docs/production/monetization/passes) · [Developer products](https://create.roblox.com/docs/production/monetization/developer-products)
3. In `src/ProductRegistry.luau`, replace the zero IDs for **Speed**, **Jump**, **Dual**, **VIP**, **Hints**, **Skip**, and **Pranks**. Enter the optional badge ID for the fixed milestone of genuine solves of Levels 1–12. Roblox's own prompt displays the configured price. There are no hardcoded Robux prices.
4. Set `ownerUserIds` to the exact numeric UserIDs approved for creator access. Use individual UserIDs for the allowlist even if the experience is group-owned. An empty list disables the creator panel.
5. Validate callback retries, purchase and reconnect, ownership, trial expiry, and save persistence in the separate experience. The daily trial uses a custom saved expiration because it must last a fixed interval across reconnects. Official pass trials are session-based. The server checks the platform's `Owned` result for permanent benefits. [Roblox pass ownership and trials](https://create.roblox.com/docs/production/monetization/passes#free-trials)
6. Enable `purchasesEnabled` only after approving live rollout. Keep existing product IDs routed to their original grants while outstanding receipts remain possible.

## Studio verification

- Execute `tests/LiveOperations.studio.luau` with MCP in Edit mode. It simulates duplicate receipt delivery and a write outage after inventory credit, then verifies recovery. Also run the existing progression and illusion template tests.
- Set `ServerStorage.ParallaxTestStage` in Edit mode for a DataStore-free playtest. v1.1 Phase 1 skips opening progress, receipt and audit DataStore handles for this fixture, so it can run in a local unpublished copy. Optional fixture attributes are `ParallaxTestSkips`, `ParallaxTestClaims`, `ParallaxTestTrialSeconds`, and `ParallaxTestOwner`. These seed memory-only credits, claim count, Speed trial duration and a single mock owner. Remove all fixture attributes before saving.
- On multiple clients, walk through another avatar, rotate independently, exercise Control Sync, and verify matching bridge collision. At the solved Plaza, check equip, opt-out, confetti, event stop, and owner audit. Repeat social actions from a puzzle chamber to confirm denial.
- Run portrait and landscape device checks, profile representative mobile devices, and run a separate published save/rejoin test. Use only test SKUs for end-to-end marketplace verification.
- In the published test experience, verify the Roblox analytics dashboard receives level entry, solve, replay, abandonment, hint, skip, claim, returning player, completed purchase and Control Sync events. [Roblox custom analytics events](https://create.roblox.com/docs/production/analytics/custom-events)
