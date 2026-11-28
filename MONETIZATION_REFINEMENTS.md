# Final monetization refinements

PP-MON-003, 28 November 2026. Changes synchronized to development place
127176765363804. Product IDs remain 0 and purchasesEnabled remains false.
No product, icon, price, sale status or published place was changed through the API.

## Changes and verification

- New Gleams trials last **900 seconds / 15 minutes** at the approved 50/50/80
  Gleams prices. Catalogue text, confirmation text, cards and tests agree.
  Existing trial timestamps are read unchanged; no migration extends active trials.
- A player physically near a denied goal now receives the existing lower-left
  Notice: **“Portal sealed: traverse the revealed path before finishing.”**
  If path evidence is valid but required landing support is missing, the notice
  asks the player to settle onto the portal landing. Messages are emitted once
  per missing-requirement category per attempt, reset by normal attempt entry.
  They do not reveal a solution angle or remove creative movement options.
  Movement, crossing, goal support, gravity checks and geometry are unchanged.
- `UIAssets.productSlots` explicitly maps all 11 product keys to replaceable
  artwork slots. Every slot exists and retains an empty `image` reference with
  its existing fallback; no IDs were fabricated or placeholder catalogue icons copied.

Actual tests: the existing LiveOperations suite and 21 monetization regression
groups passed in Studio with memory profiles. Updated trial tests checked a new
expiry of 1900 at time 1000 and preservation of an existing expiry of 1600.
Live Dual Coil unaligned routes in **Levels 1, 4 and 5** reached the goal, remained
unsolved, and emitted exactly one path notice while lingering at the portal.
Level 1 needed later jump timing after several failed gap landings; those falls
were not counted as feedback tests. A subsequent aligned Level 1 Dual run cleared
normally. All four shop sections rendered without duplicate top-level controls;
11 distinct icon mappings resolved correctly. Approved prices, VIP benefits,
ownership/equip logic and coil multipliers were preserved.

The four sections were re-rendered on desktop and on an emulated iPhone 17 Pro
in both landscape directions (eight phone layouts). Grids fit their scroll
containers and action buttons retained 44-pixel height. Physical phone/gamepad
and real-checkout checks remain pending. Temporary test modules and the memory Gleams seed were
removed; Studio was returned to Edit. No live DataStore was accessed.

## Authenticated catalogue inspection

Unlike the earlier empty catalogue, authenticated GETs now return the complete
**four gamepasses and seven developer products**, with no further pages.
All are currently on sale, at the approved base prices; managed pricing is off.
The seven products share icon asset 88963008124478 and the four passes share
133448903949274. These are observed existing references, not newly assigned art.

| Key | Existing Roblox ID | Type | Base Robux | UIAssets slot |
| --- | ---: | --- | ---: | --- |
| VIP | 2100337602 | Gamepass | 299 | VIPEmblem |
| Speed | 2098807534 | Gamepass | 99 | SpeedCoil |
| Jump | 2099725718 | Gamepass | 99 | JumpCoil |
| Dual | 2098309544 | Gamepass | 149 | DualCoil |
| GleamsSmall | 3737168212 | Developer product | 19 | GleamsSmall |
| GleamsMedium | 3737168251 | Developer product | 49 | GleamsMedium |
| GleamsLarge | 3737168296 | Developer product | 99 | GleamsLarge |
| GleamsPremium | 3737168332 | Developer product | 199 | GleamsPremium |
| GleamsVault | 3737168362 | Developer product | 499 | GleamsVault |
| GleamsTreasury | 3737168388 | Developer product | 999 | GleamsTreasury |
| Skip | 3737168417 | Developer product | 19 | SkipCredit |

**Reuse these existing items; do not create duplicates.** They are intentionally
not wired into ProductRegistry in this task. Since on-sale products exist while
development IDs are unmapped, their receipts would remain pending until an
approved configuration recognizes those IDs. No sale-status change was authorized
or performed here.

## Integration capabilities and remaining setup

Harmless authenticated GET probes with `developer-product:read/write`,
`game-pass:read/write` and `asset:read/write` all succeeded. The integration exposes
multipart file uploads. Roblox documents creation and icon updates through the
[developer product API](https://create.roblox.com/docs/cloud/reference/features/developer-products.md)
and [gamepass API](https://create.roblox.com/docs/cloud/reference/features/game-passes.md).
Thus creation and icon upload capabilities/scopes are available. Actual write
endpoint and upload success were deliberately not exercised. Approved local files
and upload-directory permission are still required; that directory permission
cannot be verified by a read-only probe.

Exact remaining steps, requiring the appropriate later authorization:

1. Supply the 11 approved square PNG files corresponding to the slot table, each
   within the documented 5 MB product-icon limit. Confirm their directory is
   approved in Assistant MCP upload settings.
2. Reinspect the catalogue immediately before writing and match the existing IDs
   above. Creation is unnecessary in this universe. If testing in a separate
   universe, inspect that universe first and use only its own product IDs.
3. Upload the approved product icons with multipart `imageFile`, using
   `PATCH /game-passes/v1/universes/10772215833/game-passes/{id}` or
   `PATCH /developer-products/v2/universes/10772215833/developer-products/{id}`.
   Send only the icon field; omit price, sale and other configuration fields.
4. Upload/resolve the corresponding approved in-game image assets using the asset
   integration, wait for processing/moderation, and record returned references in
   the matching `UIAssets.slots.<slot>.image`. Product icon and in-game image
   references must each be verified; do not guess or blindly interchange them.
5. After authorization, wire the existing IDs into matching ProductRegistry rows.
   Preserve all outstanding receipt mappings. Keep purchasing disabled during
   configuration and test checkout, regional quotes, ownership/rejoin, duplicate
   receipts, saved credits and stale/cancelled auto-skip in a dedicated test setup.
6. Verify artwork loading in all four shop sections and both phone landscapes,
   plus physical gamepad navigation. Enable sales in the game and publish only
   under separate explicit approval. No such approval is assumed here.

Changed files: `GleamCatalogue.luau`, `OperationsUI.luau`,
`ServerMain.server.luau`, `UIAssets.luau`, `tests/MonetizationBalance.studio.luau`,
this report and the active direction in `AGENTS.md`. PP-MON-002's catalogue and
economy observations remain historical; current trial duration is 15 minutes.
