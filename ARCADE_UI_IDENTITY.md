# PP-UI-013 — Arcade cartoon visual identity

Saved to the main development place **127176765363804**, universe **10772215833**, as **cloud version 431**. This save is **unpublished**. Studio is stopped, the default viewport is restored, and `ServerStorage.ParallaxStudioProfile` is **Manual**. No preview hooks or test attributes remain in the saved runtime sources. Unrelated seating/recovery work is preserved and excluded from the UI checkpoint.

## Artwork and verified mappings

Both user-supplied official sheets are used. The extracted assets are transparent **512×512 PNGs**, with proportional resampling and at least **32px transparent padding** before optical presentation adjustment. Original colors, outlines, alpha and proportions are retained; artwork was not regenerated or recolored. The second extraction removes small neighboring-cell fragments while retaining the connected icon and its antialiased fringe.

Sources: `assets/Cute Pastel Sticker Icon Collection.png` and `assets/Cute Game UI Icon Sheet.png`. Extraction tools: `tools/Extract-CartoonIcons.ps1` and `scripts/extract_arcade_icons.py`. Crop bounds, SHA256, resolved IDs and optical scales are recorded in [first manifest](assets/ui/manifest.json) and [second manifest](assets/ui-arcade/manifest.json). Contact sheets: [first](assets/cartoon-preview.png), [second](assets/ui-arcade/preview.png).

All 20 uploads were approved by Roblox moderation, owned by the verified experience owner **group 33848393**. The Image content IDs below were resolved from the uploaded Decals through the approved Studio workflow. Every unique image subsequently returned **Success** in client fetch checks. IDs were not guessed. Existing assets were reused after verification rather than uploaded again.

| Official artwork | Image content ID | Uploaded Decal ID | Optical scale |
|---|---:|---:|---:|
| Daily Rewards | 132929258397666 | 73661453581433 | .96 |
| Shop | 108345167300272 | 78858470945979 | 1 |
| Sync | 134921619500587 | 110481033171468 | 1 |
| Previous Level | 110360431253700 | 133125960604224 | .96 |
| Next Level | 122088622558903 | 100143978474092 | .96 |
| Settings | 71810146330394 | 75759472067011 | .96 |
| Hint | 79097212420002 | 80384232884624 | 1.18 |
| Skip | 131742485710942 | 136576816616858 | .98 |
| IQ Brain | 93956240787238 | 104432856941176 | .96 |
| Starter Blue Sphere | 111614283038162 | 105598342850172 | 1.10 |
| VIP Crown | 120832468153421 | 76803774488157 | 1 |
| Speed Coil | 73041759254171 | 88609114343842 | 1.08 |
| Jump Coil | 73173018622966 | 133666301733099 | 1.08 |
| Dual Coil | 79330270226509 | 104374474421743 | 1.08 |
| Hint Ticket | 88547067653182 | 107457133887357 | 1 |
| Skip Ticket | 105316065766967 | 122166244854563 | 1 |
| Watch | 103987222540017 | 134984462811859 | 1.06 |
| Drive | 134974613461062 | 113702635927708 | 1.10 |
| Level Completion Trophy | 115628813469594 | 83604738559793 | 1.12 |
| Aurora Sphere | 107321491679500 | 108923741488453 | 1.20 |

`UIAssets` centralizes these mappings and presentation offsets. Light-bulb rays, the planet orbit and trophy decoration do not determine the apparent main-object size. Hint is shifted vertically −.01 of its slot; Starter is shifted x .025 / y .015. Active legacy glossy image references and retired Gleams purchase-art slots were removed where safe. Historical source art remains for provenance. Commerce receipt mappings were preserved.

Daily Rewards remains disabled; its artwork is retained as an approved dormant mapping and was verified using a temporary passive image, without adding a reward control. Aurora is used only for the existing cosmetic and does not reopen its disabled acquisition path. New coil art also flows through existing Tool.TextureId references into the **native Roblox Backpack**. Marketplace listing icons and product settings were not changed.

## Fonts and shared tokens

The game uses Roblox-supported **FredokaOne** for large headings, **Nunito Regular** for supporting text and **Nunito ExtraBold** for bold small text/actions. Built-in `Font.fromName` families resolved successfully in Studio to the Roblox family JSON resources. No font assets were uploaded. Both upstream families use **SIL Open Font License 1.1**: [Fredoka license](https://raw.githubusercontent.com/google/fonts/main/ofl/fredoka/OFL.txt), [Nunito license](https://raw.githubusercontent.com/google/fonts/main/ofl/nunito/OFL.txt). Availability references: [Roblox Font enum](https://create.roblox.com/docs/reference/engine/enums/Font), [Font family resources](https://create.roblox.com/docs/reference/engine/datatypes/Font/Family).

The shared source is [Theme.luau](src/Theme.luau), mapped into ReplicatedStorage and ReplicatedFirst so the first join frame shares the identity.

| Token | Value / role |
|---|---|
| Panel / panel highlight | `#63428B` / `#8A60B2` |
| Lavender surface / card / inset | `#DAC5F2` / `#EFE0FB` / `#C1A6E1` |
| Plum outline / text / muted text | `#41253D` / `#341F41` / `#5E4374` |
| Text on purple / secondary | `#FFF9F0` / `#EDE0FD` |
| Primary action and Sync | `#74E249` |
| Coral destructive / Shop | `#F8647C` / `#FF667C` |
| Reward and VIP / IQ | `#FFD043` / `#FF85C3` |
| Settings / Spheres / Skip / navigation | `#52B9FA` / `#AE53EE` / `#FFA633` / `#64D1FF` |
| Cream | `#FFF8E8` |
| Type sizes | micro 10; caption 12; body/action 14; lead 16; heading 20; title 23; display 54 |
| Line heights | body 1.08; heading/action 1 |
| Corners / outlines | 10 / 14 / 20px; normal 2px, focus 3px |
| Spacing | 4 / 8 / 12 / 16 / 24px |
| Raised depth | 4px bottom edge, .42 outline mix; restrained vertical shading |
| Motion | press scale .96; focus scale 1.025; feedback .10s; enter .25s; exit .18s |
| States | hover/press mix .25; disabled/locked alpha .30; disabled artwork .56 |
| Primary touch actions | 44px height |

The compact SETTINGS label uses Nunito ExtraBold at 10px to fit its established HUD footprint; it was measured rather than clipped. Core body copy remains 12–16px. Long level names use bounded scaling and the actual font's text measurement. Existing special world-label dimensions and gameplay sphere rendering remain intact.

## Updated interfaces and layout

- **HUD:** six colored raised labeled controls in the existing order, icon-only previous/next arrows, cream level label, purple location panel, pink brain and actual IQ. Existing responsive sphere position and size are preserved.
- **Menus:** shared purple chrome, contextual artwork/title headers, lavender content, plum outlines, coral close, readable typography and clear focus/disabled states. Shared menu entrance/exit and button compression respect Reduced Motion.
- **Shop / VIP / inventory:** existing categories retained. Large official illustrations, warm gold VIP card and actual cosmetic benefits, clear owned/equipped/locked/unavailable actions. Cards appear before supporting disclosures. Desktop uses up to three columns; short/narrow menus use compact horizontal cards, scrolling and at most two columns. Existing purchase callbacks, verified-price data and entitlements remain authoritative.
- **Sphere collection / IQ:** Starter and Aurora use their official art; other actual skins retain existing 3D previews. Names, requirements and equip actions remain. IQ shows actual performance score and current supported unlock information.
- **Settings:** blue title identity, consistent segmented selections and controls, preserved supported settings and preference pipeline.
- **Level Selector:** colorful shared frame and readable actual level rows/status/actions; no invented thumbnails or levels.
- **Sync:** green menu identity, existing roster and empty states, official Watch/Drive art. Incoming, outgoing and active session cards retain their compact upper-right placement, lifetime, explicit accept/decline/STOP/Exit behavior and networking.
- **Hint / Skip / confirmations:** yellow/orange identity, official ticket art, existing policy, balances, secure purchase flow and cancellation. No free skips or new entitlement rules.
- **Tutorial / notifications:** rounded readable cards and existing spotlight/progress. Semantic lower-left notices retain queue, deduplication and lifetimes. Safe docking reserves the native joystick and inventory corridor and can suppress a notice if no safe slot exists.
- **Arrival / completion:** actual level labels, purple banner styling, golden trophy and pink brain on existing completion feedback. Automatic dismissal and advancement remain. Latest-level completion keeps its existing flow.
- **Splash / loading:** rounded wordmark, shared purple/cartoon colors, official Starter Sphere and retained atmospheric scenery/tagline. Original readiness and five-second join safeguards remain.
- **Other presentation:** Duo HUD/records/victory views, existing VIP nameplate crown, object-control labels and location marker; Nexus and Duo world sign fonts. No world geometry, material or lighting changes are included.

## Verification

The six-device matrix covered **14 interface cases per device, 84 total**: Shop, Collection, Owned cosmetics, IQ/Rewards, Settings, Sync, Hint, Skip, confirmation, Level Selector, incoming, pending, Watch and Drive. Each case checked visible image loading and text fitting, with effective visibility accounting for clipped scroll content. Sphere rectangles remained stable throughout each device's matrix. Screenshots were also visually reviewed.

| Setup | Runtime viewport | Cases | Missing visible images | Text-fit failures | Sphere stable |
|---|---|---:|---:|---:|---|
| Desktop | 888×587 | 14 | 0 | 0 | Yes |
| Phone landscape left | 749×381 | 14 | 0 | 0 | Yes |
| Phone landscape right | 749×381 | 14 | 0 | 0 | Yes |
| Tablet | 1375×1031 | 14 | 0 | 0 | Yes |
| Narrow | 355×299 | 14 | 0 | 0 | Yes |
| Console/gamepad | 1920×1078 | 14 | 0 | 0 | Yes |

The place remains landscape-only (`LandscapeSensor`). Runtime HUD uses its existing safe-inset setup; simulator captures include the native mobile joystick and jump control. Compact requests did not displace the sphere or permanent HUD. Short/narrow menus deliberately scroll.

Additional checks:

- **Artwork:** all 20 unique image content IDs fetched successfully; extracted PNGs have transparent corners, 512px canvases and recorded SHA256. Optical scales reviewed in the actual interface.
- **Join:** real initial joins measured ~5.03s; final clean-source smoke test **5.011s**, server gate released with native Backpack enabled and no test hook. Fast/slow/Reduced Motion presentation cases measured **5.022s / 7.531s / 5.035s**. Slow readiness delayed reveal correctly; motion was absent in Reduced Motion. JoinGate source is unchanged.
- **Actual gameplay clear:** existing protocol-driven yaw alignment followed by full-speed supported physical Level 1 traversal, without injected completion or teleports. Server confirmed the clear, tutorial dismissed, IQ became **100**, completion showed **14.25s / +100 IQ**, and automatic advancement reached Level 2. Geometry CFrames remained unchanged. All test progress was ephemeral.
- **Native controls:** focused native W input produced 16-stud/s movement; sphere drag was accepted and released normally. Native jump reached **5.61 studs** with peak upward speed **18.16**. No native input/control code changed.
- **Equipment:** clicking actual Speed Coil Equip moved the existing Tool from Backpack to character. All three Tools used the verified new icons and remained enabled. Native Backpack stayed enabled. Existing unequip action restored the state.
- **Settings:** actual High selection acknowledged Quality 3, survived closing/reopening the menu, then was restored to Medium/Quality 2. This tested the memory-only server preference roundtrip.
- **Gamepad:** native Button B closed the menu; selected Close used the shared plum focus indicator. Simulator focus/navigation checks passed.
- **Source preservation:** all **113** mapped runtime sources match the workspace after line-ending and surrounding-whitespace normalization. All 24 updated source mappings also matched exactly at sync. Score, rewards, progression, purchases/receipts, hint policies, physics, level builders, Sync/Duo protocol and JoinGate were not changed by this UI work. Existing unrelated seating modifications remain present.
- **Build:** `rojo build default.project.json` succeeded; `git diff --check` passed. Final clean-source Play created the HUD and completed joining without new game-script errors. Existing Studio plugin messages and the unrelated asset-type warning for `203785492` remain.

Evidence: [matrix summary](evidence/PP-UI-013/verification-summary.json), [source checks](evidence/PP-UI-013/source-match.results.json), [join timings](evidence/PP-UI-013/join.results.json), [equipment/settings](evidence/PP-UI-013/equipment-settings.results.json), [native jump](evidence/PP-UI-013/native-jump.results.json), [physical traversal](evidence/PP-UI-013/traversal.results.txt).

## Screenshots, deviations and limits

See [individual screenshot index](evidence/PP-UI-013/SCREENSHOTS.md). It includes HUD, Shop/VIP/coils, collection, IQ, settings, level selector, Hint, Skip, confirmation, Sync roster/request/session views, tutorial, notifications, arrival, actual completion, splash, loading and device/focus examples.

These are maintainable functional Roblox UI components. Decorative ribbons, wordmark and loading scenery approximate the references with native UI and approved art; whole concept sheets are not menu backgrounds. The existing fixed HUD footprint and compact Sync cards take priority over the larger illustrative mockups. The actual categories, names, benefits, prices and flows take priority over reference-only examples. No extra VIP lounge, currency packs, daily grants, sphere types or confirmation steps were added.

No further official artwork is required for the 20 supplied icons. Existing vector symbols remain for close/back/check/lock, levels, trails, titles and other concepts without supplied official art. Other sphere skins retain their authored 3D previews. Marketplace listing imagery was outside this in-game presentation pass.

**Unverified:** physical phone/tablet/gamepad ergonomics and low-end GPU performance; a fresh production rejoin for persisted preferences; real purchases/receipt delivery; real two-player Sync consent/control and Duo traversal after this visual pass. Request/session screenshots use the real templates with staged test-player data; Duo victory is a staged presentation, not a real Duo clear. The single-player roster was also inspected in its real empty state. The paid/locked states were reviewed through existing state-driven UI, without buying products or changing ownership. Object-control labels were updated, but the final Level 7 capture is an arrival view, not evidence of a complete object-control interaction.

No live player data, real purchases, product sale settings or publication were used. No implementation blocker remains for the supplied artwork; the limits above remain follow-up device/network/commerce QA.
