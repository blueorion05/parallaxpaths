# Exclusive sphere gamepasses

PP-MON-SPHERE-001, 2 December 2026. Saved development place **127176765363804**,
universe **10772215833**, version **483**, unpublished. No Robux spent, Dashboard
writes, production player-data access or publication. `purchasesEnabled=true`
is unchanged. Manual profile mode and the default viewport are restored; all
ephemeral fixtures and the monetization-test attribute are removed.

## Verified discovery

Authenticated Open Cloud GET of
`/game-passes/v1/universes/10772215833/game-passes/creator?pageSize=50`
returned ten passes with no next page. Each name uniquely matched its existing
sphere. A second GET after testing was identical, including prices, sale status,
icons, descriptions and update timestamps. No passes were created or modified.

| Sphere | Pass ID | Existing sphere key | Verified base Robux |
| --- | --- | --- | --- |
| Candy Pop | 2108368760 | sphere.candypop.v1 | 49 |
| Cyber Core | 2104547288 | sphere.cybercore.v1 | 79 |
| Sakura | 2108656646 | sphere.sakura.v1 | 99 |
| Prismatic | 2107522873 | sphere.prismatic.v1 | 129 |
| Mastermind | 2108290759 | sphere.mastermind.v1 | 149 |
| Singularity | 2105735275 | sphere.singularity.v1 | 199 |

All six are on sale, with managed/regional pricing and trials currently disabled
in Dashboard. Client `GetProductInfoAsync(..., Enum.InfoType.GamePass)` independently
returned the same six prices. The UI uses that player's Roblox quote, never the
registry's base recommendation. A client double returning 23 Robux against the
79-Robux recommendation verified this distinction; actual regional variation was
not observed. Roblox's native prompt remains authoritative.

VIP remains **2100337602**, base 299 Robux. Both simulated and real server
verification granted Royal Amethyst, Celestial Royal, Royal Blossom and Imperial
Pearl. VIP chat/nameplate/aura policy is retained, with multiplier 1, daily bonus 0
and no paid IQ benefit.

## Implementation and preservation

- `src/ProductRegistry.luau`: configured only the six verified existing pass IDs.
  Retained VIP, all developer-product/receipt mappings and the two unavailable
  legacy premium slots.
- `src/LiveOperations.luau`: extracted the existing pass-completion handler for
  testing, refreshed ownership on completion/cancellation, reused existing notices,
  and blocked prompting when ownership verification fails or the context changes.
  Production purchase completion alone never grants ownership. Existing wallet
  transactions save verified skins; join and periodic checks restore access.
- `src/StudioCommerce.luau`: added guarded simulated ownership lookup/completion
  helpers and per-user query-failure injection. Existing Studio + explicit opt-in +
  memory-profile constructor safeguards and isolated receipt ledger remain.
  No client remote can set simulated ownership.
- `src/OperationsUI.luau`: refreshes collection quotes when async lookup finishes;
  premium Buy directly requests native checkout; distinguishes locked, owned and
  equipped, and removes the stale "not configured" label for owned premium skins.
  Existing cards, artwork, preview, filters, placement and responsive layout remain.

No sphere visual definition, renderer, catalogue condition, physics, gravity,
movement, camera, scoring, progression or receipt-processing module changed.
Free, achievement, IQ and VIP conditions remain intact. No Gleams offers, daily
rewards or retired multipliers were restored. Rojo builds passed before and after
the final UI correction. Synchronization used the existing Rojo source mapping,
with a preflight comparison against HEAD and a final **120/120 source match**;
Studio-only geometry was not replaced.

## Actual Studio results

| Suite | Final result |
| --- | --- |
| SpherePassIntegration.studio.luau | 73 checks passed |
| SpherePassUI.client.studio.luau | 11 checks passed |
| SphereCollection.server.studio.luau | 41 checks passed |
| StudioCommerce.studio.luau | 4 safeguard/storage cases passed |
| EntitlementSafety.studio.luau | 3 scenario groups passed |
| HintCheckout.studio.luau | 7 cases passed |
| SkipSafety.studio.luau | 5 scenario groups passed |
| HintPolicy.studio.luau | 6 scenario groups passed |
| SphereControl.client.studio.luau | 69 checks passed |

The new integration suite covers all six exact mappings, purchase requests,
simulated successful completions, cancellation, refresh, equip/switching, saved
wallet reload and fresh-wallet ownership restoration. It also checks per-player
isolation, unauthorized equip rejection, unavailable/off-sale products, failed
pricing/ownership lookups, preservation of previously verified access during
outages, unknown callbacks, false success without server ownership, stale-query
races, departed contexts and all four VIP grants without IQ effects.

Existing test fixtures in EntitlementSafety, HintCheckout, HintPolicy and SkipSafety
needed missing wallet/transaction or Player.GetAttribute doubles. Assertions and
production policy were retained. SphereCollection's former ID-zero assertion now
checks configuration, while its legacy ID-zero rejection uses SphereSolar.

Three historical suites were also attempted and still fail. Disposable clones of
the **pre-change HEAD** commerce modules reproduced the same failures:

- `MonetizationBalance.studio.luau:66`: expects retired IQ spending; actual message
  is "IQ cannot be spent."
- `Gleams2.studio.luau:100`: expects ten catalogue definitions; there are 25
  (18 official plus seven retained), as required by current sphere policy.
- `GleamsFix.studio.luau:17`: indexes the third collection entry as Verdant; current
  collection order includes Jade there. The keyed Verdant 1000-IQ policy is
  unchanged and passes SphereCollection.

These three suites were not weakened or used to restore retired behavior. Final
fresh-session logs contained only the existing built-in Assistant plugin-load
errors in PlayServer/PlayClient, with no game-script runtime error observed.

## Native checkout versus simulated entitlements

The signed-in account's real Roblox ownership queries returned true for all six
passes. Cyber Core was opened by clicking its actual collection Buy button.
Prismatic, Mastermind, Singularity, Sakura and Candy Pop were subsequently requested
through the normal client Purchase remote. Every native prompt reported:
**"You already own this item. Your account has not been charged."**
All six actual server completion events reported purchased=false, and the Studio
simulation map remained empty. This is native error-path evidence, not successful
mock purchases or user cancellation. No native successful purchase was fabricated.

Separately, server-only Play fixtures populated the Studio mode's in-memory pass
map. Normal Purchase refresh requests unlocked all six skins and the four VIP
skins in the actual running interface. Normal EquipSphere requests switched Cyber
Core, Candy Pop, Royal Amethyst and Prismatic with server-confirmed equipped
attributes. IQ remained zero. These were **simulated entitlements**.

Finally, the opt-in attribute was set to false for two independent fresh Play
sessions. Its temporary presence suppressed Manual persistence, while StudioCommerce
was disabled. Normal join therefore queried real Roblox ownership into fresh
ephemeral memory profiles. Both sessions restored all six premium passes and four
VIP skins, kept the two legacy slots unowned, kept IQ at zero, and reported checkout
disabled. No production profiles were read or written. Saved equip persistence is
covered by wallet reload tests; these intentionally fresh memory sessions start with
Starter Blue equipped.

## Screenshots and layout

Actual production collection UI was inspected on desktop and emulated iPhone 17 Pro
in both landscape directions (749 x 381 logical viewport). All six actions remained
inside the scroll container horizontally, with 44-pixel button heights and
282-pixel phone widths. The existing vertical scroll is required to reach card
actions and lower rows; no layout redesign was made. Phone screenshots were taken
after opening the collection on desktop and switching the active emulator; fresh
phone-open interaction was not verified because the automation's inset coordinates
did not activate the topbar button. This is not evidence of a physical-device bug.

- [Desktop Buy states](evidence/PP-MON-SPHERE-001/desktop-buy.jpg)
- [Desktop Owned and Equipped](evidence/PP-MON-SPHERE-001/desktop-owned.jpg)
- [Phone landscape left Buy](evidence/PP-MON-SPHERE-001/phone-left-buy.jpg)
- [Phone landscape right Buy](evidence/PP-MON-SPHERE-001/phone-right-buy.jpg)
- [Phone lower row, Sakura/Candy Pop](evidence/PP-MON-SPHERE-001/phone-right-lower-buy.jpg)
- [Phone Owned and Equipped](evidence/PP-MON-SPHERE-001/phone-left-owned.jpg)
- [Native Cyber Core already-owned dialog](evidence/PP-MON-SPHERE-001/native-cybercore-already-owned.jpg)

The native screenshot used the computer-use skill because Studio viewport captures
omit CoreGui checkout. Later native-window captures returned an unrelated foreground
surface, so that capture path was stopped; the remaining dialogs were read and
dismissed through the Roblox integration instead.

## Remaining limits and repeat checks

Native successful mock purchase and explicit user cancellation require a signed-in
account that does not already own the passes. Do not substitute IDs or spend Robux.
Verify the native no-charge test notice before confirming a mock purchase. Regional
variation needs an appropriate Roblox regional-pricing test context; current pass
settings were preserved. Player independence is covered by isolated two-player
fixtures, not a fresh two-client network test. Physical phone/tablet, fresh phone
opening, and gamepad checkout activation remain unvalidated.

To repeat simulated tests, temporarily enable ServerStorage.ParallaxMonetizationTest
in Edit, then Play. The fixture disables Manual persistence and uses isolated
memory. Run the server/client suites in their named contexts. Stop Play, remove
the attribute, restore Manual/default viewport, and save development only.

Machine-readable discovery, final suite outcomes, real ownership joins, source
audit, cleanup and save results are in `evidence/PP-MON-SPHERE-001/verification.json`.
