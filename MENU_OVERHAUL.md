# Parallax Paths menu, rewards, and Sync overhaul

## Implementation

| Area | Changes |
| --- | --- |
| Shared menus | A content-sized safe-area panel with official title icons, layered navy surfaces, scrollable content, gamepad selection and a 44 px close button. The panel uses 320 ms opening, 220 ms closing, and a 150 ms Shop tab fade. Reduced Motion keeps the fades and removes translation and scaling. |
| Daily Rewards | Claim card, streak meter, server-clock UTC countdown, seven-day calendar, featured Aurora preview, Daily Challenges, balance feedback, and a dismissible Aurora unlock panel. |
| Shop | Responsive collectible cards with existing categories, inventory states, entitlement offers, Gleamkeeper and sphere equipment. Aurora and Starter Blue use the same equipment entry point. |
| Settings | Effects quality and camera speed segments, a stepped sound slider with gamepad-friendly −/+ controls, and Reduce Motion, Tutorial Hints and Plaza Effects toggles. |
| Skip Level | Current and next level preview, credit status, and a confirm action. The server still only permits the immediate registered successor from the eligible progression frontier. |
| Get Gleams | The currency chip plus opens the dedicated store. Four reusable pack cards use progressively larger official gemstone artwork. All four packs currently display Unavailable. |
| Sync | The roster shows headshots, display names, levels, and availability. One request card at a time is displayed in a passive HUD layer, below or left of the live Gleams chip as space permits. Menus and tutorial UI have priority. A pending request has a Cancel action, and Drive and Watch have dedicated Stop and Exit controls. Keyboard K and gamepad R3 also exit an active session. |

## Economy and saved data

The introductory UTC sequence is **1 Hint Ticket, 15 Gleams, 1 Hint Ticket, 25 Gleams, 2 Hint Tickets, 50 Gleams, Aurora Sphere**. The first streak starts with the new schedule for existing accounts. A missed UTC day resets introductory progress and preserves eligibility. The date of an earlier same-day claim still prevents a second grant. After Aurora, the rolling weekly sequence is **15 Gleams, 20 Gleams, 1 Hint Ticket, 25 Gleams, 30 Gleams, 1 Hint Ticket, 75 Gleams**. This cycle advances per claim and resumes at the same day after an absence. The first-clear award remains 10 Gleams and Daily Challenges award 5 Gleams. Daily Challenges previously also gave a ticket. Levels 1-3 retain free tutorial hints; Level 4 onward requires one ticket per new verified authored tier (PP-HINT-FIX-002). Tickets have no expiry.

The existing profile key and UpdateAsync path now carry a bounded introductory claim history, a weekly claim count, sphere ownership and equipped ID, and validated settings. The claim date, reward grant, and sphere ownership change are one atomic profile update. Equipped Aurora requires saved ownership. Existing balances, hint tiers, trial expirations, titles, progression, and receipt records are preserved. Plaza Effects uses its existing opt-in field.

Developer Product ID and amount must both be configured server-side before a pack can be offered. The client requests the Roblox price for display and the server verifies the product and sale state before opening checkout. ProcessReceipt uses the existing journal to award the configured wallet amount. The registry has no live Gleam pack IDs, quantities or prices. [Roblox Developer Products documentation](https://create.roblox.com/docs/production/monetization/developer-products)

Drive requests retain the existing 20-second lifetime and eight-second sender cooldown. A server-issued request token links actions and notifications to the correct request. Ending or expiring a request clears both client displays. Watch and Drive still use the existing server authorization, camera, movement, and teardown paths.

## Artwork requirements

Temporary artwork uses the official icon set with Luau-drawn symbols and the procedural Aurora sphere. Future replacements should use transparent square masters, maintain the blue/cyan/gold visual language, and be sized by the main object silhouette. Keep decorative glows inside the safe padding. Asset IDs remain subject to approval.

| Artwork | Current treatment | Replacement brief |
| --- | --- | --- |
| Hint Ticket | Gold perforated ticket mark | Glossy gold ticket with cyan clue motif, legible at calendar size. |
| Skip Credit | Gold ticket with advance mark | Distinct cyan/gold skip token, separate silhouette from Hint Ticket. |
| Aurora Sphere | Teal and purple procedural bands and bright tilted orbit | Approved 3D skin materials and a matching transparent collectible render. Keep the original sphere’s optical weight and grip. |
| Four Gleams packs | Approved standalone gem at four sizes | Progress from one gemstone to a small cluster, pile and premium stack. No price, value or rarity labels in the art. |
| VIP emblem | Gold crown mark | Gold crest with cyan highlights in the official style. |
| Reward chest | Gold chest mark | Compact puzzle chest with a readable clasp and gold/cyan accents. |
| Completion emblem | Gold check shield mark | Approved shield or medal for the unlock presentation. |
| Watch, Drive and STOP | Eye, gamepad and stop-square marks | Compact matching icons with distinctive silhouettes and clear semantic cues. |
| Coil product cards | Existing coil mark | Use matching previews of the existing Speed, Jump and Dual Coil items if approved. |

## Verification and screenshots

| Test area | Observed results |
| --- | --- |
| Build and startup | Rojo build and Git whitespace checks passed. The 13 changed Studio sources compiled. A clean Play boot loaded Level 1, tutorial UI and the world sphere. Console output still included the pre-existing plugin and asset-type messages. |
| Daily Rewards | Duplicate Day 1 requests over the production remote yielded one ticket. A seeded six-day memory profile claimed Day 7, opened the unlock panel, then equipped Aurora in the gameplay sphere. The rule suite checked missed-day reset, repeat denial after profile re-read, first-week grants, the weekly cycle and legacy wallet compatibility. |
| Shop and Get Gleams | Locked, owned and equipped sphere states appeared. The HUD currency chip opened Get Gleams. All unconfigured packs were disabled. In-memory receipt tests covered re-delivery, a write outage between the wallet and receipt ledger, and a duplicate Gleams receipt. |
| Settings and Skip | The settings write round-trip stored the supported values and loaded them back into the client. Reduced Motion kept full scale while opacity animated. A real click on the Skip confirmation spent one credit, entered Level 2, and left Level 1 skipped and unsolved in the memory profile. |
| Device simulation | Desktop, iPhone 17 Pro in both landscape orientations, iPad Pro M5, a 479×318 viewport, and Xbox preset layout were checked. Synthetic Button B closed the shared modal, and selected-button focus rendered. Full D-pad traversal and physical devices remain unverified. |
| Two production clients | Tested incoming and outgoing cards, passive delivery, sphere holding, Settings deferral and reappearance, ignore/expiry, stale acceptance, decline, cancel, tutorial admission, Drive roles and STOP across menus, and Watch and Exit. The test script’s direct movement and jump probes did not establish displacement. A separate desktop run used actual Studio keyboard input with a presentation fixture and measured 9.73 studs of displacement and 5.62 studs of jump rise while the card stayed visible. |
| Cloud | Saved only to main development place 127176765363804 and reopened **version 194**. The 13 changed sources matched the Rojo workspace, all four stage templates were present, and fixture scripts and attributes were cleared. The place was not published. |

Live marketplace checkout and a live cross-server DataStore reconnect remain unverified. Commerce stays disabled until real product IDs and quantities are configured. A full puzzle solve during request delivery and physical touch/gamepad navigation, chat, and Backpack/Roblox menu overlap checks remain open.

### Studio captures

- [Daily Rewards](artifacts/menu-overhaul/rewards-desktop.jpg) and [Aurora unlock](artifacts/menu-overhaul/aurora-unlock.jpg)
- [Shop with Aurora equipped](artifacts/menu-overhaul/shop-equipped.jpg) and [narrow Shop](artifacts/menu-overhaul/shop-narrow.jpg)
- [Settings](artifacts/menu-overhaul/settings-desktop.jpg) and [tablet Settings](artifacts/menu-overhaul/settings-tablet.jpg)
- [Skip Level](artifacts/menu-overhaul/skip-level.jpg) and [Get Gleams](artifacts/menu-overhaul/gleams-store.jpg)
- [Sync roster](artifacts/menu-overhaul/sync-roster.jpg), [incoming Drive request](artifacts/menu-overhaul/sync-incoming.jpg), [active Drive](artifacts/menu-overhaul/sync-drive-stop.jpg), and [Watch Exit](artifacts/menu-overhaul/sync-watch-exit.jpg)
- [Phone landscape left](artifacts/menu-overhaul/rewards-phone-left.jpg), [phone landscape right](artifacts/menu-overhaul/gleams-phone-right.jpg), and [phone incoming card](artifacts/menu-overhaul/sync-phone-left.jpg)

The Day 7 capture used a seeded memory profile. The standalone Sync screenshots used server-sent presentation fixtures to keep capture timing repeatable. Consent and session tests separately used two real Studio clients. Phone screenshots were captured during layout verification.

### Source map

- Menu frames, controls, transitions, and fallback artwork live in [MenuKit](src/MenuKit.luau), [OperationsUI](src/OperationsUI.luau), and [Interface](src/Interface.luau).
- The notification queue and active HUD live in [SyncHUD](src/SyncHUD.luau). [ClientMain](src/ClientMain.client.luau) connects the HUD, settings, and Sync roster.
- [RewardRules](src/RewardRules.luau), [LiveOperations](src/LiveOperations.luau), and [ProductRegistry](src/ProductRegistry.luau) handle economy and persistence. The [in-memory operations suite](tests/LiveOperations.studio.luau) covers reward and receipt behavior.
- [ServerMain](src/ServerMain.server.luau) and [SyncCameraServer](src/SyncCameraServer.luau) report request outcomes and session availability. [Skins](src/continuous/Skins.luau), [Renderer](src/continuous/Renderer.luau), and [Navigator](src/continuous/Navigator.luau) apply the cosmetic sphere.
