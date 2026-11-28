# Product and badge integration

PP-MON-004 — 28 November 2026. Universe **10772215833**, development place
**127176765363804**. Code synchronized to Studio; **purchasesEnabled remains false**.
No products or badges were created. No price, description, sale status or place
publication was changed. Existing receipt mappings and the single durable receipt
handler are preserved. Hints/Pranks remain unconfigured legacy entries.

## Verified catalogue and artwork

Authenticated creator catalogue reads returned exactly four passes and seven
developer products, with no further pages. All are on sale at the approved base
prices; managed pricing is disabled. Icon-only multipart PATCH requests succeeded
for all 11 existing products. A before/after comparison verified unchanged names,
descriptions, base prices, sale flags and managed pricing settings.

| ProductRegistry key | Type | Product ID | Base Robux | Reward/benefit | UIAssets image ID |
| --- | --- | ---: | ---: | --- | ---: |
| VIP | Pass | 2100337602 | 299 | 2x eligible earned Gleams; +25 daily; tag/nameplate/aura | 93973402875757 |
| Speed | Pass | 2098807534 | 99 | 1.5x speed while equipped | 90053784398361 |
| Jump | Pass | 2099725718 | 99 | 1.2x jump launch while equipped | 92892854102516 |
| Dual | Pass | 2098309544 | 149 | Both boosts; no stacking | 127098438879245 |
| GleamsSmall | Product | 3737168212 | 19 | 100 Gleams | 80340790692211 |
| GleamsMedium | Product | 3737168251 | 49 | 300 Gleams | 105803289932238 |
| GleamsLarge | Product | 3737168296 | 99 | 750 Gleams | 117748573663370 |
| GleamsPremium | Product | 3737168332 | 199 | 1,750 Gleams | 120404999852279 |
| GleamsVault | Product | 3737168362 | 499 | 5,000 Gleams | 73486432100281 |
| GleamsTreasury | Product | 3737168388 | 999 | 12,000 Gleams | 137300165985317 |
| Skip | Product | 3737168417 | 19 | One persistent Skip Credit | 84566399044110 |

All image IDs above are returned product icon assets, separately verified as
Image assets with **Approved** moderation and **Active** state. They were tested
as actual ImageLabels in this experience and reused by UIAssets, including coil
trial cards and native Tool.TextureId. References are not guessed or placeholders.

Original files in `assets/monetization` and `assets/badges` are unchanged.
`scripts/prepare_product_art.py` deterministically creates transparent 512x512 PNG
copies in `assets/uploads`, crops transparent margins, fits the complete subject
within 448x448, preserves aspect ratio, and centers it with at least 32 pixels of
padding. Source and upload SHA-256 hashes and crop bounds are in
`assets/uploads/manifest.json`. All 12 source hashes were rechecked unchanged.
The original `GleamsMedium,.png` filename is preserved; its upload copy is
`GleamsMedium.png`. Visual inspection matched each filename to the correct art.

An additional group-owned VIP decal **76366658775949**, underlying Image
**89352690656890**, was uploaded while investigating the first loading failure.
Its initial child operation reported ModerationPending; a later authenticated
asset read confirmed Approved/Active. It is recorded but not referenced by the UI,
because subsequent real ImageLabel tests verified the product icon assets work.
No further duplicate in-game image uploads were needed.

## Welcome badge

Existing **Welcome!** badge **1732062848702578** belongs to universe 10772215833,
root place 127176765363804, and is enabled. Its existing icon **136551625143194**
is Approved/Active. The downloaded Roblox thumbnail visually matches approved
`assets/badges/Welcome.png`, so no badge artwork change was needed. Public badge
catalogue association and actual BadgeService:GetBadgeInfoAsync metadata agree.
Badge write scopes are not exposed by the MCP integration; that limitation did
not block this task because the correct badge and art already exist.

`WelcomeBadge.luau` starts a separate asynchronous job on join, before progress
loading. Each attempt checks ownership, checks that the badge is enabled, then
uses protected AwardBadgeAsync. It makes at most three attempts, with two/four
second waits between failures. It rechecks ownership after uncertain API results,
stops when the player leaves, guards duplicate session work, and never blocks
initialization or sends a custom player notification. A later join retries
unconfirmed ownership, covering both new and returning nonowners. Studio skips
real awards. The older genuine-solve milestone badge setting remains separate.

## Actual verification

- Rojo build and Git whitespace checks passed. All affected existing Studio
  scripts matched the Git baseline before replacement. Final sources were synced
  as UTF-8 and checked against the assigned source strings.
- Existing LiveOperations suite passed; Monetization **10 groups**,
  MonetizationBalance **11 groups**, and new ProductIntegration **7 groups** passed
  in a memory-only Studio session. This covers durable retry boundaries,
  concurrent spending/duplicate delivery, cosmetics, trials, entitlement priority,
  automatic Skip, cancellations, stale intents and disconnects.
- New tests simulated nonowner award, existing ownership, transient/persistent
  ownership failures, metadata/award outages, disabled badge, departure, Studio
  exclusion and asynchronous scheduling. They also fed all seven configured
  product IDs through an isolated receipt handler with checkout disabled:
  duplicate receipts credited exactly **19,900 Gleams and one Skip Credit**.
  Unknown IDs remained NotProcessedYet. No live DataStore or real receipt used.
- Actual client GetProductInfoAsync calls succeeded for all 11 IDs with correct
  InfoType, on-sale status and displayed account prices matching the table.
  The four real ownership lookups returned true for the test account and agreed
  with the shop. An isolated unowned UI state confirmed all four purchase buttons
  remain noninteractive/nonselectable while quotes are available. No prompt or
  real purchase was performed. Different regional accounts remain untested.
- All 11 actual ImageLabels returned successful load status. Scrolling through
  all pass/pack cards and all trial cards verified visible artwork. Off-screen
  images can report IsLoaded=false until scrolled into view; that was not a
  permission failure. Existing sphere artwork and procedural cosmetics remain.
- All four categories rendered on desktop and emulated **iPhone 17 Pro**, both
  landscape directions. LandscapeSensor is retained. Cards stayed inside the
  scroll container horizontally; action buttons remained 44 pixels high. Tall
  catalogues require normal vertical scrolling. Sphere/Trail/Title/Completion
  filters rendered 5/3/4/3 cards with no extra top-level category controls.
- Three server-issued Tools had the correct TextureId, and Dual equipped through
  the normal request. Native Backpack CoreGui was enabled and present, but its
  hotbar/inventory controls did not appear in this Studio viewport, including
  after Backquote. Native Backpack visual rendering remains unverified; no
  unrelated CoreGui behavior was changed.
- Studio returned to Edit and default device viewport. Temporary test modules
  were removed; no temporary seed attributes remain. Explore memory profile was
  retained. Initial sync serialization/encoding errors were corrected before the
  successful final run. No gameplay traversal was repeated for this integration.

Screenshots in `evidence/PP-MON-004`: desktop Gamepasses, Gleams, Cosmetics and
Trials, plus both emulated mobile landscape directions. These show the production
panel rendered with captured server state in a disposable client UI fixture;
the unowned state was a UI-only fixture, not an entitlement change.

## Published receipt risk and remaining checkout steps

**Treat live receipt delivery as at risk until the published source is audited.**
The authenticated Assets version listing identifies latest published version
**249**, created **2026-11-27 16:24:29 UTC / 28 November 00:24:29 Singapore**.
All 11 products were created later, starting 28 November 05:48 UTC. The newly
configured receipt mappings are only in this development change. It is therefore
strongly inferred that the currently published version does not recognize these
IDs; its scripts were not directly readable through this session's integration.
Version-history API rejected a granted read token, public place delivery required
authentication, and computer use stopped because the browser URL could not be
verified. No credentials were extracted or permission controls bypassed.

With products on sale, external purchase surfaces can generate receipts even
while in-game checkout is disabled. Unknown IDs remain pending in the current
architecture rather than being falsely acknowledged. Publishing was prohibited,
so this task cannot deploy the receipt repair to running public servers.

Exact remaining checks, requiring a separately authorized release/test phase:

1. Open published revision 249 read-only through Studio/Dashboard and inspect its
   ProductRegistry and ProcessReceipt. Compare every seven-product mapping and
   historical receipt ID; preserve all fulfilled/retired mappings. Establish what
   any currently running older servers do with unknown receipts.
2. Review and authorize a receipt-capable release while keeping new checkout off
   if outstanding receipts need recovery. Publish/restart only with explicit
   approval. Have affected players rejoin and verify durable, exactly-once grants;
   never manually grant a second reward for a receipt already durably credited.
3. Before checkout enablement, use an authorized published test environment with
   its own verified product/badge IDs. Verify native prompt price for each product,
   cancellation, completion/ownership refresh, rejoin, duplicate receipt delivery,
   and account/regional differences. Real spending requires separate approval;
   none is included here. This universe's IDs must not be reused for another
   universe's test catalogue.
4. Join with a real nonowner to verify the native Welcome notification and badge
   ownership, then rejoin as an owner and confirm no new award. Studio doubles
   cannot establish real award permissions or native notification behavior.
5. Verify native Backpack icons on a real client, physical desktop/gamepad and
   both phone landscapes; check scroll, modal close, ownership/equip states and
   purchase buttons with checkout enabled only under separate authorization.

Changed implementation: ProductRegistry, UIAssets, CoilTools, LiveOperations,
OperationsUI, ServerMain, new WelcomeBadge, Rojo mapping, two existing regression
suites and new ProductIntegration suite. Artwork sources, normalized copies,
manifests, preparation script, screenshots, this report and AGENTS direction are
included. No geometry, multipliers, Gleams prices, VIP benefits, trial expiry,
save schema or receipt-journal implementation changed.
