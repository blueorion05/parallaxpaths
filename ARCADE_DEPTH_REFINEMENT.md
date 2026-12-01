# PP-UI-013 graphical depth refinement

Saved to development place 127176765363804 as **cloud version 433**, unpublished. Manual profile and default viewport restored; play stopped; temporary review dispatcher removed. Prior unrelated seating/recovery changes remain excluded.

## Rendering construction

The shared Theme now builds native passive layers: directional shadow, dark plum silhouette, darker raised base, inset saturated front face, controlled vertical gradient and a restrained inner highlight. These are reusable Frames, UICorners, UIGradient and an inner UIStroke. Existing redundant border strokes are disabled where the shell supplies the silhouette. No custom textures, fabricated IDs or new uploads are required. All 20 official artwork mappings are unchanged.

Buttons retain their original root hitbox. The front face moves from y=2px to y=5px on press and returns with a .09s tween. Button lettering is a passive foreground label mirroring the original TextButton properties, preserving its text, callback and selection owner. Original native lettering is hidden to avoid doubled shadows. No root scale compression remains. Focus keeps the plum selection indicator; existing hover treatment remains. Reduced Motion suppresses front-face travel.

Shared MenuKit round surfaces use the shell for menu headers, product cards, tutorial/notification/Sync/arrival surfaces and the attempt timer. Layout containers are excluded: decoration must never become a UIGridLayout or UIListLayout item. Transparent surfaces hide the shell. Existing bespoke location/completion and loading constructions retain their shapes and receive shared palette/font changes; their decoration remains more restrained than interactive controls.

Greens, blue, purple, orange and IQ pink are more saturated. FredokaOne now supplies all bold shared typography, including actions, timer and score. Nunito remains for descriptions. HUD labels use FredokaOne with bounded scaling (8–10px inside the established footprint); SETTINGS scales to fit. Supporting text retains its prior dimensions. Dark text outlines are restrained to avoid muddy small lettering.

Permanent HUD lock badges are suppressed via actual HUD/IconOnly identity. Non-interactable controls have desaturated front faces, reduced artwork, flatter bases and reduced highlights. A locked control that remains Interactable retains full artwork and an actionable surface. Meaningful ownership/progression locks elsewhere remain. Access rules, purchase callbacks and server validation are unchanged.

## Visual review and evidence

Compared against the user-supplied arcade concept sheets and the previous PP-UI-013 captures at the same exported viewport width. The new HUD has visible dark bases, brighter faces, inset highlights and heavier lettering. Product art remains unmodified. The implementation approximates the reference bevels with native geometry; it does not reproduce hand-painted ribbon curvature or textured brush shading. No overlay artwork is required for this construction. Bespoke authored nine-slice textures could improve that fidelity in a future art pass.

- [Before/after HUD comparison](evidence/PP-UI-013-REFINE/hud-comparison.jpg)
- [Normal Shop button](evidence/PP-UI-013-REFINE/shop-button-normal.png) / [pressed Shop button](evidence/PP-UI-013-REFINE/shop-button-pressed.png)
- [Shop and VIP](evidence/PP-UI-013-REFINE/shop-desktop.jpg)
- [Desktop HUD](evidence/PP-UI-013-REFINE/hud-desktop.jpg)
- [Phone left](evidence/PP-UI-013-REFINE/hud-phone-left.jpg) / [phone right](evidence/PP-UI-013-REFINE/hud-phone-right.jpg)
- [Tablet](evidence/PP-UI-013-REFINE/hud-tablet.jpg) / [narrow](evidence/PP-UI-013-REFINE/hud-narrow.jpg) / [console](evidence/PP-UI-013-REFINE/hud-gamepad.jpg)

## Verification

Repeated the existing 14-case interface matrix on six viewport setups: desktop, iPhone 17 Pro in both landscape directions, iPad Pro M5, narrow phone resolution and Xbox emulation. **84 cases: zero missing visible images and zero text-fit failures.** Matrix records include sphere rectangles; dimensions/placement remain stable per device. [Raw results](evidence/PP-UI-013-REFINE/matrix.results.json).

Native mouse press: Shop hitbox remained **44×44 at (264, −44)** in the TopbarSafeInsets coordinate system; front face moved **(3,2) → (3,5)**. Reduced Motion with the button held in GuiState.Press left the front at **(3,2)** with the same hitbox. Normal mouse release opened the existing Shop. Final clean-source join took **5.010s**, with server gate released. No new game-script errors appeared; existing Studio plugin/legacy asset warnings remain.

Rojo build and git diff whitespace checks pass. Only Theme, Interface, MenuKit and HUD label styling changed. No world geometry, lighting, materials, native controls, asset mappings, scoring, progression, persistence, commerce or Sync protocol code changed. No purchases were made. Request/session matrix cases use staged data through real UI templates.

This refinement did not repeat full physical level traversals, actual two-player Sync/Duo, production persistence or real checkout. Physical device/gamepad ergonomics and TV-distance readability remain unverified. Earlier PP-UI-013 gameplay evidence remains in [the original report](ARCADE_UI_IDENTITY.md).
