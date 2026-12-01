# Official UI identity — 26 November 2026

> Historical glossy-artwork record. Superseded by [PP-UI-013 arcade cartoon identity](ARCADE_UI_IDENTITY.md), saved unpublished as development version 431. Use that report and the current manifests for active asset mappings.

The official icon sheet is integrated into the main development place
**127176765363804** (universe **10772215833**). All ten images were uploaded to
the verified experience owner, group **33848393**, and approved by Roblox
moderation. Image content IDs were resolved from the uploaded Decals rather than
guessed. This changes development only; do not publish.

## Assets and verified mapping

Source: `assets/Neon Game UI Icon Set.png` (1774×887 RGBA). The source already
contains transparency. `tools/Extract-UIIcons.ps1` measures each authored cell's
artwork bounds, fits it proportionally to 448 pixels, and centers it on a
transparent 512×512 canvas with at least 32 pixels of padding. Bicubic resampling
preserves proportions and colour; no generative redraw, colour key, recolouring,
or sharpening is applied. An alpha threshold of 8 is used only for measuring bounds;
pixels inside those bounds retain their original alpha.

Preview: `assets/ui-preview.png`. Crop coordinates, Decal asset IDs and image
content IDs are in `assets/ui/manifest.json`. Re-extracting resets the manifest;
preserve the verified mapping before rerunning extraction.

| Purpose | PNG in `assets/ui/` | `UIAssets.icons` key | Verified image content ID |
|---|---|---|---|
| Daily Rewards | DailyRewards.png | Gift | `rbxassetid://72907113044358` |
| Shop | Shop.png | Shop | `rbxassetid://104760660343956` |
| Sync | Sync.png | Friends | `rbxassetid://93556758911855` |
| Previous Level | PreviousLevel.png | Left | `rbxassetid://118934093638667` |
| Next Level | NextLevel.png | Right | `rbxassetid://140627179471375` |
| Settings | Settings.png | Settings | `rbxassetid://105334980266915` |
| Hint | Hint.png | Hint | `rbxassetid://81719347308728` |
| Skip | Skip.png | Skip | `rbxassetid://117009789734268` |
| Gleams | Gleams.png | Gem | `rbxassetid://72959246940595` |
| Starter Blue Sphere | StarterBlueSphere.png | StarterSphere | `rbxassetid://114219391307927` |

`tools/Set-UIAssetIds.ps1` validates every manifest image ID before updating
`src/UIAssets.luau`. Never substitute a Decal ID for its image content ID.
The script was run with these verified IDs. All ten references are populated.

## Implementation

- `src/UIAssets.luau`, `default.project.json`: one shared artwork module.
- `src/Interface.luau`: untinted, aspect-preserving image icons; shared reduced
  motion aware hover, press and selection feedback; dimmed unavailable artwork
  and lock badges. Close/Back/Coil retain their existing vector treatment because
  the sheet supplies no replacements for them.
- `src/ClientMain.client.luau`: icon-only Daily/Shop/Sync/Settings/Hint/Skip,
  centered artwork, numeric Gleams balance, custom previous/next artwork, desktop
  hover and gamepad selection descriptions. Set the HUD ScreenGui's
  `HoverTooltips` attribute to false to disable descriptions; touch hides them.
  Existing TopbarSafeInsets/CoreUISafeInsets placement and scrolling overflow
  remain in use. Disabled/locked controls retain distinguishable artwork and badges.
- `src/OperationsUI.luau`: shared artwork on matching cards and an informational
  Starter Blue Sphere card. No purchase or equip transaction is added.
- `src/continuous/Skins.luau`, `Renderer.luau`: theme-independent blue body and
  cyan tilted orbit ring; cosmetic settings and inventory icon live in the skin
  definition for future variants. The inventory uses the supplied artwork and
  the rotation control remains a real interactive 3D sphere. Input, hit targets,
  SO(3) navigation, networking, gravity and permissions are unchanged. Ring parts
  have collision, touch and query disabled.

Built with Rojo. Six changed script/module sources were synchronized through
targeted Studio MCP Source writes following the Rojo mapping. No Studio geometry,
level catalogue, progression, DataStore schema, entitlement or Sync logic changed.

## Verification

Studio checks used memory profiles in the main cloud-backed development place.

- Rojo build and `git diff --check` passed.
- All ten PNGs are 512×512 RGBA with transparent corners. The extraction preview
  was visually compared with the source sheet.
- All ten Roblox uploads completed, with moderation state **Approved**.
- Initial immediate preload callbacks reported failure while new content was
  becoming available. Subsequent `GetAssetFetchStatus` queries returned **Success**
  for all ten IDs. All HUD ImageLabels reported `IsLoaded=true`; the Starter Blue
  Sphere shop icon also reported loaded. Desktop and phone screenshots visibly
  show the correct artwork.
- Desktop runtime viewport 828.8×587.2: compact centered artwork, blank shortcut
  text, numerical balance, disabled alpha 0.56, locked alpha 0.30. Focus scale
  1.035 and outline alpha 0.12 were checked.
- Hover: scale 1.035, background transparency 0.48, descriptive tooltip stayed
  visible. Press: `GuiState.Press`, scale 0.96 and background transparency 0.35.
  Releasing opened Shop; the modal hid the gameplay HUD. Starter sphere artwork,
  currency artwork and modal close were verified.
- Mouse sphere drag entered **Rotating/Center** and changed the 3D model rotation
  by approximately 0.45 radians before release.
- iPhone 17 Pro, LandscapeLeft and LandscapeRight: 748×381 reported runtime
  viewport. All eight navigation icon buttons were 44×44, caption-free and loaded.
  Phone screenshot showed balanced spacing and the sphere above the touch jump.
- iPad Pro M5 (13in): 1375×1031 runtime viewport; all eight navigation icons loaded.
  An additional 480×320 emulated resolution produced a 479×319 runtime viewport
  and correctly moved the six shortcuts into horizontal overflow below navigation.
- Emulated gamepad ButtonY selected WorldSphere and displayed right-stick
  instructions; ButtonB exited focus. Selection styling was checked.
- Console showed existing Assistant-plugin/Animation-Spoofer messages and the
  pre-existing `rbxassetid://203785492` type mismatch. No new UI runtime error
  was observed.

After verification, Play was stopped and the simulator reset to its default
viewport. All six synchronized sources matched the repository. The main
development place was saved to Roblox as **version 144**, without publishing.
Checkpoint only the UI sources, assets and report. The pre-existing modified
`Parallax-before-cloud-integration-20261126.rbxl` is unrelated and must remain
outside this checkpoint.

Remaining device/regression checklist: physical phone/tablet in both landscape
directions, full physical gamepad navigation, native chat/menu/Backpack interactions
and two-player Control Sync. These were not exhaustively retested in this art pass;
existing input, safe-area and Sync systems were preserved. There are no remaining
upload or asset-loading blockers.
