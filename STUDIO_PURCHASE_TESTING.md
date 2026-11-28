# Native Studio purchase testing

PP-MON-005, 28 November 2026. Production purchasesEnabled remains false.
No Robux spent, production player DataStores accessed, real badges awarded,
products created, sale settings changed or place published.

## Implementation and activation

`StudioCommerce.luau` enables native mock prompts only when all three hold:
RunService:IsStudio(), the existing memory-profile context is exactly true, and
ServerStorage's boolean `ParallaxMonetizationTest` attribute is explicitly true.
It supplies a copy-safe session-only receipt ledger and initially unowned pass
map. Native developer-product callbacks use the existing ReceiptJournal, profile
transactions, exact rewards, notifications and automatic Skip path. Native pass
completion updates only simulated ownership, then uses normal entitlement refresh.
Product completion notifications never grant developer-product rewards.

Production servers ignore the flag, use real ownership, and continue processing
valid outstanding receipts independently of checkout enablement. Studio receipt
processing additionally requires the memory-profile guard. No client remote can
enable the test mode or set simulated ownership. Server-only inspect/record helpers
are Studio guarded; traces and all transactions disappear when Play stops.

To repeat: in Edit, set ServerStorage.ParallaxMonetizationTest=true, optionally
ParallaxTestStage=4 for an eligible Skip, then Play. Use the normal Shop. Verify
the native prompt explicitly says **"This is a test purchase. Your account will
not be charged."** Stop Play and remove both attributes afterward. Never enable
production checkout to perform these tests. All Studio progress already uses
memory profiles, including this cloud-backed development place.

## Native checkout results — actual UI interactions

The Studio window was inspected and clicked through the computer-use integration.
Native CoreGui checkout and Backpack are omitted by the MCP viewport capture;
native window screenshots, shown in the conversation, revealed those controls.
Every completed checkout displayed the free test-purchase notice. The seven
distinct delivered product receipts reported CurrencySpent=0.

| Offering | Native result | Observed grant |
| --- | --- | --- |
| Pocket | Completed, then a legitimate second purchase completed | 100 each |
| Pouch | Completed | 300 |
| Bag | Completed | 750 |
| Chest | First UI completion hit Studio DnsResolve; second native attempt delivered | 1,750 once |
| Vault | Completed | 5,000 |
| Treasury | Completed | 12,000 |
| Skip | Cancelled first; subsequent checkout completed | One credit, automatically consumed for Level 4 -> 5 |
| VIP | Native error: already owned | No simulated entitlement granted by that result |
| Speed | Native error: already owned | No entitlement granted |
| Jump | Native error: already owned | No entitlement granted |
| Dual | Native error: already owned | No entitlement granted |

Six delivered pack receipts summed to exactly **19,900 Gleams**, confirmed in
server-supplied client state and the visible HUD. This was not a clean six-click
run: Chest required a retry. Its initial native success dialog was followed by
`MarketplaceService::getProductInfo - GetDeveloperProductInfo failed: HTTP request
failed: DnsResolve`; no Chest receipt reached the handler on that attempt and the
balance stayed unchanged. No receipt was fabricated to fill that gap. The retry
delivered one Chest receipt and reached 19,900. A subsequent legitimate Pocket
purchase raised the balance to **20,000**.

Actual Skip cancellation left Level 4, zero credits and Gleams unchanged. The next
native checkout durably credited one Skip, automatically entered Level 5, and left
zero credits. Requesting Skip at Level 5 was rejected with the existing saved-credit
message. Native disconnection/stale-intent/retained-credit combinations were not
repeated; those scenarios remain simulated regression coverage below.

All four configured pass IDs reached the native prompt, but Roblox checked actual
account ownership and returned "You already own this item. Your account has not
been charged." The server-side simulated unowned map correctly remained unowned.
It cannot make Roblox's native prompt disregard real ownership. A signed-in test
account that does not own these passes is required to verify native successful
pass purchase and cancellation. No account ownership was altered or pass IDs
substituted to bypass this limit.

Approved pack/Skip artwork appeared in native checkout. Bag's image was briefly
blank in one captured prompt; the remaining native cards and the previous in-game
loading tests showed artwork. Treat transient native thumbnail loading separately
from the configured IDs and moderation checks in PRODUCT_INTEGRATION.md.

## Simulated tests and UI verification

Separately from native checkout, a disposable server Play fixture set the mode's
in-memory ownership map. Normal requests refreshed all four owned states. VIP
reported multiplier 2 and daily extra 25; unchanged regression tests verified
eligible earnings, flat daily bonus and purchased-currency exclusions. Each coil
equipped and unequipped via normal server requests, with the correct TextureId.
These are simulated entitlements, not native purchase completions.

The actual native Backpack hotbar and expanded inventory showed orange Speed,
purple Dual and blue Jump artwork. Number-key 1 equipped Speed with native selected
highlight. This resolves PP-MON-004's missing native Backpack visual check.
The hotbar remains visible over the lower shop area; CoreGui behavior was not
changed. Existing scrolling exposes lower cards/actions.

The production shop rendered on desktop and an emulated iPhone 17 Pro in both
landscape directions (LandscapeSensor retained). Cards stayed inside the scroll
container horizontally and actions remained 44 pixels high. Phone layouts require
vertical scrolling, particularly with the existing status message, VIP and coil
controls above cards. Physical-device/gamepad testing was not performed. Native
phone checkout was not separately completed in both orientations.

Actual notices used the existing lower-left system: "Purchase credited.", Skip
cancellation and the existing level-skipped message. No new banners or unsolicited
prompts were added. Initial attempts with short fixed delays hit existing operation
serialization; later verification waited for state changes before the next action.

Final Studio regression run, with test mode disabled:

- Existing LiveOperations suite passed.
- Monetization: 10 groups passed.
- MonetizationBalance: 11 groups passed, including concurrent spending, duplicate
  receipts, retained credits, disconnects, cancelled/stale Skip intents and trials.
- ProductIntegration: 7 groups passed, including exact 19,900 simulated grants,
  disabled-checkout receipt processing, duplicate protection and badge failure paths.
- StudioCommerce: 4 groups passed: Studio/explicit-flag/memory guards; initially
  unowned simulation; copy-safe isolated session ledger; checkout/receipt isolation.
- Rojo build and Git whitespace check passed.

These suites use test doubles; they do not constitute real purchases or live
persistence verification. A fresh default Play session confirmed shop=false and
Gleams=0 after removal of the opt-in, proving the native mock balance did not persist.
Temporary Play scripts/modules disappeared on Stop. TestStage and MonetizationTest
attributes were removed. Explore profile was preserved; Studio returned to Edit
and the device simulator to default. Welcome awarding remained disabled in Studio.

## Published receipt audit and release readiness

Supported authenticated GET of
`/assets/v1/assets/127176765363804/versions/249` confirms published=true and creation
at 27 November 16:24:29 UTC (28 November 00:24 Singapore). It exposes metadata, not
script source. Previously tested source/history access remains unavailable through
this integration; no credentials or unsupported authentication methods were used.

**Published recognition of the seven developer-product IDs is not confirmed.**
Revision 249 predates creation of all products, strongly suggesting it lacks their
mappings. Outstanding receipts therefore remain a release risk despite successful
Studio mock processing. This task did not repair public servers by publishing.

**Not ready for production checkout.** Remaining verification:

1. Open published revision 249 read-only through supported Studio/Dashboard access;
   inspect ProductRegistry and ProcessReceipt, retaining every historical mapping.
   Authorize any receipt-capable publication/restart separately.
2. Repeat all four pass native success/cancellation paths with an actual nonowner
   account in Studio. Verify callback-driven ownership refresh without injection.
3. Repeat a clean six-pack native run when Studio networking is stable, then repeat
   native stale-intent/disconnection/credit-retention cases and native phone checkout.
4. Separately authorize published test/live receipt and persistence checks, regional
   accounts and real badge award/notification checks. Studio memory tests cannot
   establish cross-server durable behavior. No real spending is authorized here.

Changed files: LiveOperations, new StudioCommerce, Rojo mapping, new StudioCommerce
regression suite, this report and AGENTS direction. Catalogue IDs, prices, artwork,
geometry, physics, rewards and production checkout configuration are unchanged.
