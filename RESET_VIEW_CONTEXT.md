# Contextual Reset View refinement

Saved to development place **127176765363804**, **cloud version 488**, unpublished. Studio stopped, Manual profile/default viewport restored, temporary review hook removed. Gameplay, resetView logic, look thresholds, sphere rendering and menu layout are unchanged.

## Placement and appearance

Reset View now follows the live level-navigation rectangle, centered beneath the current level and arrows with a **5px gap**. Coordinates are converted between TopbarSafeInsets and the existing gameplay CoreUISafeInsets parent; resizing/input changes use the current measured bounds. The helper remains outside the sphere, IQ and native mobile controls. HUDDock reserves its visible rectangle so the attempt timer cannot occupy the same slot; no new timer positioning system is introduced.

At the **355px narrow safe width**, the existing secondary shortcut-overflow row lies beneath navigation. The helper clears that row while retaining navigation's horizontal center. It uses a **70×30px “Reset”** variant below 400px safe width so it also clears the native joystick's larger capture rectangle. Other layouts use **100×30px “Reset View”**, smaller than the 44px main HUD controls. Existing controls are not relocated.

The shared Interface.contextAction/Theme construction supplies blue, plum silhouette, shallow raised base, controlled gradient, Fredoka white label, padded icon spacing, hover, press and focus. The reset icon is a thick rounded cream circular arc with plum edging and a broad filled arrowhead built from passive native geometry. No system refresh glyph, uploaded asset or tooltip is used.

## Visibility

The exact existing predicate is retained: enabled view and at least one target/rendered yaw/pitch magnitude **>0.02 radians**. It now feeds a **.14-second alpha fade**, with immediate appearance/disappearance under Reduced Motion. Input/selectability turns off immediately when the control ceases to be useful; fading does not leave an invisible click target. A disappearing selected button returns gamepad selection to Current Level. Context cleanup hides it immediately.

## Verification

- Default view hid the helper. A controlled .4-radian offset exercised the production camera owner/predicate and showed it; reset returned yaw to zero and the helper disappeared after look settled.
- Desktop, both phone landscapes, tablet, narrow and console/gamepad viewport captures inspected at gameplay size. Labels fit and helper center matched the navigation center. Normal gap is 5px; narrow clears the existing shortcut row (109px safe-local y in the 355×299 case).
- Measurements checked against IQ, sphere, timer, jump and joystick capture bounds. The initial narrow 100px design overlapped 15px of the broad thumbstick frame; the final 70px variant starts at x142, at that frame's right edge, and text still fits. This narrow adjustment was applied to the live control for the final capture and then integrated into source.
- Shared focus image exists. With Reset selected, the existing reset method was invoked through the review hook; after hide, selection returned to **CurrentLevel**. Native Button A automation did not activate it in this session, so this is a focus-return check rather than a claim of physical-controller activation. Existing Activated/V/L3 reset bindings remain unchanged.
- Controlled presentation checks verified half-opacity at .07s, full visibility under Reduced Motion, and immediate reduced-motion hiding.
- Rojo build and Git whitespace checks passed. No new production errors appeared; existing Studio plugin/legacy asset warnings remain. Native locked-cursor mouse automation did not reliably generate free-look deltas, so offset screenshots use the explicitly documented controlled hook, removed before saving.

Screenshots: [desktop](evidence/RESET_VIEW_CONTEXT/desktop-final.jpg), [phone left](evidence/RESET_VIEW_CONTEXT/phone-left-final.jpg), [phone right](evidence/RESET_VIEW_CONTEXT/phone-right-final.jpg), [tablet](evidence/RESET_VIEW_CONTEXT/tablet-final.jpg), [final narrow variant](evidence/RESET_VIEW_CONTEXT/narrow-compact.jpg), [console](evidence/RESET_VIEW_CONTEXT/gamepad-final.jpg). Raw layout passes and initial narrow failures are retained in the evidence folder; the final narrow correction is described above rather than mislabeling the failed initial check.

Remaining limits: physical phones/tablets and physical gamepad activation were not tested. Existing menus, look equations, thresholds, permissions, native inputs and sphere systems were not changed. No publication or production player data access occurred.
