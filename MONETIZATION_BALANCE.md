# Monetization balancing and gameplay validation

PP-MON-002, 28 November 2026. Implemented in development place 127176765363804.
**Every Roblox product/pass ID remains 0, purchases remain disabled, and nothing
was created, repriced or published.** The PP-MON-001 receipt journal, product keys,
Robux recommendations, VIP rewards and existing earned cosmetics remain intact.

The main gameplay finding is that **Dual Coil can physically bypass all optical
gaps in Levels 1, 4 and 5 at the new balance**. The unchanged server rejected
completion in all three goal-reaching attempts because required optical support
evidence was absent. This is a significant feedback/balancing concern, although
no progression bypass was observed. No puzzle geometry or completion rule was
changed in response.

## Implementation

`src/ProductRegistry.luau` now sets speed to **1.5x** and jump launch strength to
**1.2x**. The shop reads both values from the server. The Creator Dashboard copy in
`MONETIZATION.md` was updated; its Robux prices and all 11 product keys are unchanged.

`src/GleamCatalogue.luau` centralizes the new Gleams keys, prices, item types,
trial durations and native visual definitions. The server resolves this catalogue
independently for every transaction. Permanent ownership and the Gleams deduction
commit together through the existing `Operations:change`/profile `UpdateAsync`.
Duplicate ownership, insufficient funds, invalid keys/types and failed saves do
not spend currency. Equip requests require saved ownership. Spheres use the
existing `ownedSpheres`/`equippedSphere`; other items use additive
`ownedCosmetics`/`equippedCosmetics` fields in the existing rewards record.
DataStore names and existing progress fields are unchanged.

The old Gleamkeeper and Trailblazer flags migrate to owned title entries without
charging. Existing title display is retained on first read; players can now
choose or unequip a title. Starter Blue and earned Aurora remain available under
their existing rules. The seven-day reward, daily schedules, tickets, VIP reward
exclusions and historical saves were preserved.

Character ribbons use root-local attachments and a native solid-color `Trail`;
they rotate with arbitrary gravity and have no collision or movement effect.
References are owned by the character, recreated on respawn, and destroyed on
unequip. Sphere finishes use the existing native renderer. Completion variants
reuse `Presentation:celebrate`, with color/burst changes only after a server clear;
quality and reduced-motion behavior remain in place. Three Constellation bursts
are used on High; Medium uses two and reduced motion retains the static accent.

## Final Gleams catalogue

Permanent purchases unlock inventory entries; they do not automatically equip.
One sphere, title, ribbon and completion effect can be selected independently.

| Category | Item | Gleams | Key | Ownership/behavior |
| --- | --- | ---: | --- | --- |
| Trial | Speed Coil, 10 minutes | 50 | `trial.speed` | Consumable, real-time expiry |
| Trial | Jump Coil, 10 minutes | 50 | `trial.jump` | Consumable, real-time expiry |
| Trial | Dual Coil, 10 minutes | 80 | `trial.dual` | Consumable, real-time expiry |
| Sphere | Amber Sphere | 150 | `sphere.amber.v1` | Permanent bronze/amber finish |
| Sphere | Verdant Sphere | 400 | `sphere.verdant.v1` | Permanent jade/mint finish |
| Sphere | Starlight Sphere | 750 | `sphere.starlight.v1` | Permanent violet/gold finish |
| Character trail | Azure Ribbon | 250 | `trail.azure` | Permanent azure gradient |
| Character trail | Verdant Ribbon | 600 | `trail.verdant` | Permanent jade/gold gradient |
| Character trail | Aurora Ribbon | 1,000 | `trail.aurora` | Permanent violet/mint gradient |
| Title | Wayfarer | 100 | `title.wayfarer` | Permanent nameplate title |
| Title | Stargazer | 750 | `title.stargazer` | Permanent nameplate title |
| Title | Parallax Sage | 2,000 | `title.parallax` | Permanent nameplate title |
| Completion | Sunburst | 750 | `completion.sunburst` | Permanent gold sparks |
| Completion | Aurora Bloom | 1,500 | `completion.aurora` | Permanent mint/violet sparks |
| Completion | Constellation | 2,500 | `completion.constellation` | Permanent celestial sparks |

The **12 new permanent items total 10,750 Gleams**. The existing Gleamkeeper title
remains 35 Gleams as a compatibility exception to the new title price range.
Previously earned/owned items remain free to equip; no retrospective purchase is
required. Trailblazer remains an existing earned entitlement. Aurora remains a
seven-day earned sphere, not a Gleams purchase.

Trial expiry is stored as `now + 600` in the existing `rewards.trials` entry.
Respawn, level changes, serialization and rejoin do not restart or extend it.
The timer continues while offline; the confirmation and trial cards say so.
Buying another copy while the same or a superior Dual trial is active is refused.
After expiry, buying a new trial starts another ten-minute period. Permanent
Speed/Jump blocks its matching trial; permanent Dual blocks all three trials.
Owning separate Speed and Jump passes does not block Dual, because those two
Tools cannot be equipped simultaneously. Failed/in-flight ownership verification
refuses the trial purchase without spending Gleams. Existing active trials are
not deleted or charged again when permanent ownership arrives.

## Skip flow and safety

The existing Skip HUD and level selector open the same compact confirmation.
Confirming sends the current level only. The server first tries an existing
credit against the **durable current balance**. If none exists, it opens checkout
only for a configured, enabled Skip product. With IDs 0, this path refuses the
purchase action and clears the pending intent.

A pending purchase intent is memory-only and binds the original level and the
server's attempt generation. After `ProcessReceipt` durably credits the wallet,
a deferred continuation rechecks the same player/session, attempt, level,
progression frontier, alive/independent-control eligibility and successor. It
rechecks again inside the spending transaction after storage yields. The existing
`Progress.spendSkip` atomically spends one credit and unlocks only that successor;
the skipped level remains unsolved/replayable and grants no solve reward.

Duplicate or concurrent receipt callbacks share one queued continuation. The
intent is claimed/cleared before level entry, and durable progression validation
also prevents repeated consumption. Cancelled checkout, disconnect, reset,
manual entry, completion, changed progression, Watch/Guide ineligibility, invalid
successors and the latest level retain any credited balance. The intent does not
survive disconnect; the credit does. A crash after a successful durable skip
retains its unlocked successor on rejoin. A failed auto-attempt leaves the saved
credit available for deliberate retry.

`PromptProductPurchaseFinished` is used only to cancel a pending intent on a false
result. It never grants or consumes products. All grants still use the one
`ProcessReceipt` handler. This separation follows Roblox's
[purchase-finished and receipt contract](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService).
Real checkout-to-auto-skip remains unverified while product IDs are unconfigured.

## Shop and artwork

The shop has four main tabs: **Gamepasses, Gleams, Cosmetics, Trials**. Cosmetics
has Spheres, Trails, Titles and Effects filters. Existing cards, typography,
palette, scroll containers, confirmation dialogs and notification paths are reused.
Skip remains a contextual HUD/selector action and an eligible Gamepasses-page
shortcut; no additional primary category or unsolicited prompt was introduced.

Cards distinguish owned permanent items, equipped selections, earned rewards,
active temporary trials and purchasable trials. A superior active Dual trial is
identified explicitly. Countdown labels update in place, preserving the focused
button rather than recreating the grid every second. Primary tabs and action
buttons have 44-pixel minimum height. The viewport was restored to default after
phone emulation.

No external asset IDs were invented. The three spheres have live native previews;
ribbons use native gradients; titles are text; completion effects reuse the
existing particle presentation. **Optional new artwork:** separate catalogue
thumbnails for the three ribbons, three titles and three completion effects.
`UIAssets.slots.Trail` and `.Title` are replaceable empty slots with native vector
fallbacks; completion uses the existing emblem. Distinct thumbnails can be added
later without changing ownership or purchase logic. The PP-MON-001 Robux product
icon requirements remain outstanding.

Screenshots (test wallets are memory-only):

- [Final native shop, four tabs and 1.2x benefit display](artifacts/monetization-balance/shop-native-final.jpg).
- [Gleams packs](artifacts/monetization-balance/shop-gleams.jpg).
- [Owned sphere cosmetics and native previews](artifacts/monetization-balance/shop-spheres.jpg).
- [Trial purchase cards](artifacts/monetization-balance/shop-trials.jpg).
- [Phone cosmetics, landscape left](artifacts/monetization-balance/phone-cosmetics-landscape-left.jpg).
- [Phone temporary/superior trial states, landscape right](artifacts/monetization-balance/phone-trials-landscape-right.jpg).

The section and phone screenshots use production UI components with actual
server catalogue/ownership state in a temporary layout fixture. The final native
shop screenshot uses the normal runtime modal. Phone captures preceded the final
40-to-44-pixel tab height adjustment; final native tab measurements were 44.

## Actual coil traversal results

These were **real Studio physics runs through production sphere, movement, jump,
equip and level-entry remotes**. No avatar teleport, CFrame/velocity assignment,
injected completion/support evidence, direct gravity mutation or moved geometry
was used to obtain a clear. Automated sphere packets exercise the production
protocol rather than physical mouse/touch gestures. All sessions were memory-only.

| Level | Speed | Jump | Dual | Additional physical checks |
| --- | --- | --- | --- | --- |
| 1 — First Alignment | Cleared | Cleared | Cleared | Floor jumps, aligned bridge crossing, goal confirmation |
| 2 — The Rising Path | Cleared | Cleared | Cleared | Floor/wall jumps, 90-degree gravity change, wall landing/ascent |
| 3 — The Celestial Ring | Cleared | Cleared | Cleared | Floor, ceiling and wall jumps; airborne gravity change, landing and restoration |
| 4 — The Broken Aqueduct | Cleared | Cleared | Cleared | Three supported optical crossings, wall jump, tower ascent |
| 5 — The Sealed Observatory | Cleared | Cleared | Cleared | Two supported crossings, exterior wall jump, elevated entry, interior passage and portal |

Successful runs measured approximately **16.0 or 24.0 studs/second** planar speed.
Floor/wall/ceiling jump rises were about **5.5–5.9 studs with Speed** and
**8.0–8.5 with Jump/Dual**. Grounded sphere-hold drift was at most about 0.329
studs in these runs. These are sampled observations, not an exhaustive physics
bound. The theoretical rise is 1.44x baseline and ideal same-height Dual range
1.8x baseline at 1.2x launch; those calculations were not substituted for gameplay.

The traversal log retains 20 attempts: 15 successful combinations and five early
Level 3 harness failures. The initial harness checked airborne velocity at a
fixed delay, included pre-acknowledgement jump travel in grounded hold drift, and
used an acknowledgement sequence too slow for the existing 1.25-second air budget.
The corrected harness observes takeoff, measures acknowledged suspension and
uses a shorter legal airborne packet sequence. Production suspension bounds,
momentum policy and watchdogs were not changed to make these tests pass.

### Unaligned route probes

| Level | Actual result | Interpretation |
| --- | --- | --- |
| 1 | Dual jumped the inactive gap and reached the goal; no clear. Speed and Jump failed the tested unaligned landing. | Dual physically avoids alignment; server crossing evidence still required. |
| 2 | All three intended wall routes cleared with jumps and gravity changes. | No trivial new bypass demonstrated; broader alternative routes were not exhaustively searched. |
| 3 | All three floor/ceiling/right-wall routes cleared with airborne reorientation. | Legitimate gravity alternatives remain available; no trivial new progression bypass demonstrated. |
| 4 | Dual jumped all three inactive gaps, ascended the tower and reached the goal; no clear. Speed crossed the first gap but failed the second; Jump failed the tested first landing. | Significant physical alignment bypass with confusing denied goal feedback. |
| 5 | Dual jumped both inactive approach gaps, entered and traversed the interior and reached the goal; no clear. Speed and Jump failed the tested first landing. | Significant physical approach bypass; interior barriers/route and server evidence remained effective in this probe. |

These are focused launch/route probes, not a proof that Speed or Jump can never
cross a gap with different timing. The raw log retains failed setup/late-jump
attempts as well as corrected probes; none is counted as a successful bypass.
No geometry change is proposed as already implemented. The user should review
the Dual routes and the denied-goal feedback before choosing a mitigation.

## Verification and limits

- **21 transaction/regression groups passed**: ten PP-MON-001 groups plus eleven new
  balancing groups, and the separate existing LiveOperations regression suite.
  Covered all item purchases/equip/serialization, legacy ownership migration,
  duplicate protection, failed writes, insufficient funds, concurrent spending,
  trial expiry/priority, ownership queries in flight, immediate and automatic
  skip, cancellation, disconnect, stale intent, latest restrictions and duplicate
  receipts. Persistence and checkout services were isolated doubles in these suites.
- **Actual cosmetic transactions:** all 12 new permanent items bought through the
  runtime remote in the memory profile, exactly 10,750 Gleams deducted. Starlight,
  Aurora Ribbon, Parallax Sage and Constellation equipped; actual ribbon instance,
  nameplate text and sphere renderer were inspected. This does not establish real
  DataStore durability across published servers. A separate purchased/equipped
  High-quality Constellation run cleared Level 1 and produced the expected three
  particle emitters through the normal server-confirmed celebration path.
- **Actual skip:** a fresh memory-only Level 4 frontier with one credit entered
  Level 5, spent exactly one, retained Level 4 as skipped/unsolved, and rejected
  a repeated stale request. Level 5 had no eligible skip. Receipt-triggered
  auto-skip was tested with durable-store doubles, not paid checkout.
- **Actual respawn/expiry:** an active trial retained the exact expiry after a
  normal character reload and its Backpack Tool returned. A separately expired
  trial retained its old timestamp and supplied no Tool. Rejoin serialization was
  tested with persisted-record doubles; live cross-server rejoin is pending.
- **Actual two-client simulation:** Speed on one player gave 24/50, Jump on the
  other 16/60. One player's rotation left the other's up axis and camera unchanged
  (look-vector dot 1). Avatar groups were noncolliding. Respawn/reequip retained
  expiry and left the other player's coil untouched. Initial startup attempts
  timed out; configuring two test players and retrying rate-limited startup
  purchase requests produced the passing run.
- **UI:** desktop runtime shop opened by keyboard Return; injected Button B
  closed it. iPhone 17 Pro layout checked in LandscapeLeft and LandscapeRight.
  Cards and long catalogues scroll; final primary/action targets are 44 pixels
  high. Timer labels changed without replacing the focused button.
- **Build/source:** Rojo build, sourcemap, Git whitespace/diff review and final
  normalized Studio source checks completed. Targeted Source synchronization
  followed the Rojo mapping; Rojo plugin transport was not exercised.
- **Cleanup:** Studio left in Edit, device simulation stopped, original Explore
  profile retained, multiplayer count restored to 0, temporary scripts/modules
  and Gleams/stage/skip seed attributes removed. No paid prompt or real player
  DataStore was used. Existing backup-file and Guide-test workspace changes were
  preserved and excluded from the checkpoint.

Remaining: real checkout/receipt retries and cross-server persistence in a
separate published test experience with that universe's own IDs; physical
gamepad activation/navigation and physical phones/tablets; full native sphere
gestures; broader shortcut exploration and the Dual denied-goal decision. The
tool's Button A injection appeared as keyboard input and did not validate
gamepad activation. Completion variants' full visual appearance, including the
High-quality three-burst variant, needs an art/device review; ownership/equip
and integration were verified, not every effect on every quality level.

## Economy observations

No base earning rate was changed. Under a repeat-week calendar, assuming one
daily claim and successful challenge every day, rewards are **200 Gleams/week**
without VIP (165 daily + 35 challenge), or **575/week** with the existing VIP
settings (330 + 70 + 175 flat daily extra). First solves of the five current
levels add a finite 50 or 100 respectively. The introductory week differs.

At those assumptions, a 50-Gleam ten-minute trial costs about 1.75 days of repeat
weekly earnings without VIP; Dual about 2.8 days. The 2,500-Gleam completion effect
is roughly 12.5 weeks without VIP or 4.35 with VIP if nothing else is bought.
That is a long saving target; usage/retention data should guide later tuning.
The 12,000-Gleam Treasury exceeds the entire 10,750-Gleam new permanent catalogue
by 1,250, so the largest pack still nearly represents a full collection purchase.
These are balancing observations, not changes to live products or earning rules.

## Reproduction and changed files

Use Studio's existing memory profile. For traversal only, set
`ServerStorage.ParallaxStudioProfile="Explore"` and `ParallaxTestGleams=50000`
before Play. The latter is a bounded Studio-only seed, ignored in published
servers. Temporarily run `tests/CoilTraversal.client.studio.luau` as a client
ModuleScript, call `buyTrials()`, then `run(levelId, "Speed"/"Jump"/"Dual")`.
Use `tests/CoilBypass.client.studio.luau` with that harness for unaligned probes.
Let failed falls recover before starting another attempt. Remove test attributes
and temporary instances in Edit afterward.

The three server suites are `tests/LiveOperations.studio.luau`,
`tests/Monetization.studio.luau`, and `tests/MonetizationBalance.studio.luau`.
Run from fresh temporary ServerStorage ModuleScripts during Server Play. The
multiplayer fixture files are intentionally not Rojo mapped: install their server
and client scripts and the traversal module temporarily, set Studio test player
count to 2, and use `StudioTestService:ExecuteMultiplayerTestAsync(2, ...)`.
They end the test through `EndTest` and have a watchdog. Restore the count and
remove all three fixtures afterward.

| Files | Change |
| --- | --- |
| `src/GleamCatalogue.luau` | New catalogue, prices, trial coverage and native palettes |
| `src/ProductRegistry.luau` | 1.2x launch balance; product IDs/prices unchanged |
| `src/RewardRules.luau` | Atomic purchase/equip rules, additive inventory, legacy migration and absolute trial expiry |
| `src/LiveOperations.luau` | Server dispatch/state, entitlement checks, attempt-bound Skip intent and post-receipt continuation |
| `src/CosmeticPresentation.luau` | Character-owned ribbon lifecycle and selected title |
| `src/continuous/Skins.luau` | Three native sphere finishes |
| `src/Presentation.luau`, `src/ClientMain.client.luau` | Selected completion effect through the existing celebration path |
| `src/OperationsUI.luau`, `src/MenuKit.luau`, `src/Interface.luau`, `src/UIAssets.luau` | Four tabs, inventory/trials/equip/timers, sphere previews and replaceable fallback art |
| `src/ServerMain.server.luau` | Attempt invalidation and bounded memory-only Gleams seed |
| `default.project.json` | Two new module mappings |
| `tests/Monetization.studio.luau` | Updated expected balance |
| `tests/MonetizationBalance.studio.luau` | Transaction/concurrency/skip/expiry regressions |
| `tests/CoilTraversal.client.studio.luau`, `tests/CoilBypass.client.studio.luau` | Reproducible real-physics route and shortcut probes |
| `tests/CoilMultiplayer.server.luau`, `tests/CoilMultiplayer.client.luau` | Temporary two-client verification fixtures |
| `MONETIZATION.md`, `MONETIZATION_BALANCE.md`, `AGENTS.md` | Current setup copy, measured results and active direction |
| `artifacts/monetization-balance/` | Raw traversal, bypass, multiplayer, suite/skip evidence and screenshots |
