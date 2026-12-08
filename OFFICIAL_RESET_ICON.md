# PP-UI-019 — Official Reset View artwork

Saved to main development place **127176765363804** as **cloud version 491**, unpublished. Studio stopped; Manual profile/default viewport restored; temporary offset review hook removed.

## Verified asset

- Official source: `assets/Glossy Ivory Reset Arrow Icon.png`, identical SHA256 to the user attachment in Downloads (`349A8D48491780D08DB3D5CCB60C6FCCB1698A41A57FCD24D37429EC0BB3EB2B`).
- Prepared transparent RGBA PNG: [ResetView.png](assets/ui-arcade/ResetView.png), **512×512**. Original cream, plum, shading and proportions retained with proportional Lanczos resampling; no redraw or recoloring. All original alpha is retained, including faint edge pixels.
- Normalization: source fit within 448px on the transparent canvas. Visible alpha bounds (>8, used only for measurement) are `(84,81)–(417,448)`. Shared optical scale **1.22**, x offset **.013**, y offset **−.020** center the visible object and give it the same normalized optical extent as the official icons. In the 22px button slot, the visible object is approximately **17.5×19.2px**.
- Uploaded Decal **102300894886302**, approved by Roblox moderation and Active, owned by verified universe owner **group 33848393**. Operation `9a5a06a7-303d-498d-bfae-af22c32e2f74` completed successfully. No Robux fee was charged/requested.
- Actual image content ID: **`rbxassetid://92065398069155`**, resolved by loading the approved Decal and reading its Texture, not guessed from the Decal ID.
- [Manifest, SHA256 and optical metadata](assets/ui-arcade/ResetView.manifest.json).

`UIAssets.icons.Reset` and `UIAssets.presentation.Reset` centralize the mapping. The ReplicatedFirst and ReplicatedStorage copies match. Interface.contextAction uses the existing Interface.icon path inside the moving button front face. The previous procedural arc/arrowhead construction was removed. Image artwork is untinted; the 25px lettering inset and blue shared construction remain.

## Preservation and verification

Only **UIAssets and Interface** runtime sources changed. CameraView, ClientMain, Theme, sphere rendering, menu layouts, gameplay, thresholds and input bindings have no final source diff. The standard **100×30 Reset View** and narrow **70×30 Reset** variants, navigation anchoring, contextual visibility/fade, Reduced Motion, timer reservation, native-control clearance and focus behavior remain as PP-UI-018.

- Desktop: actual image **IsLoaded=true**, preload status **AssetFetchStatus.Success**, standard label fits and artwork is centered/readable.
- Phone landscape left/right: **749×381** runtime viewport, 100×30 button, image loaded and label fits, zero horizontal center error against navigation. No overlaps with IQ, attempt timer, sphere, jump or joystick capture bounds.
- Narrow: **355×299**, 70×30 Reset variant, image loaded and label fits. Existing compact placement clears the same native-control/HUD regions.
- The shared focus image remains present. Controlled reset invocation hid the helper after the view settled. Offset/visibility review used a temporary hook on the existing camera owner, removed before save. Native mouse activation automation did not confirm activation in this session; no callback or binding was modified. Physical mobile/controller activation remains unverified.
- All three updated Studio source mappings match local files after line-ending normalization. Rojo build and Git whitespace checks pass.

Actual-size captures: [desktop](evidence/PP-UI-019/desktop.jpg), [phone left](evidence/PP-UI-019/phone-left.jpg), [phone right](evidence/PP-UI-019/phone-right.jpg), [narrow](evidence/PP-UI-019/narrow.jpg). [Raw device/image checks](evidence/PP-UI-019/checks.results.json).

The captures verify the live HUD control, not a mockup. The 3D scene background did not render in these Studio captures, so they are not world-rendering evidence. Existing Assistant plugin-version/Animation Spoofer and legacy asset-type warnings remained; no new reset-image script/load errors appeared. No other artwork, product settings, sphere appearances or gameplay systems were changed. The place was saved only; it was not published.
