# Reset View contextual action styling

Saved to main development place 127176765363804 as **version 480**, unpublished. Manual profile and default viewport restored; Play stopped. No sphere rendering or gameplay code changed.

Interface.contextAction now applies the shared Theme blue navigation family, white Nunito Bold lettering, dimensional shell, plum silhouette, restrained gradient and raised base. Reset adds a passive white circular vector arrow with dark edging inside the moving front face. No asset upload or tooltip is used. Existing Theme hover, press, gamepad selection and Reduced Motion behavior is reused.

Reset retains its 94×30 hitbox, position, visibility predicates, Activated handler and resetView function. The contextual-action audit found object-control Done/Cancel were also flat; they now use this helper with their original 76×28 bounds and callbacks. Sync/Duo actions already use shared styling and were preserved.

Verification used a temporary additional CameraView instance bound to a review ScreenGui with the production Sibling ZIndex setting. This exercised the real constructor and reset callback without changing the gameplay camera. Mouse press moved the face from (3,2) to (3,5), while the button stayed 94×30. Reduced Motion restored (3,2). Release reset target yaw/pitch to zero and preserved the test zoom value 1. Gamepad selection has the shared focus image. No tooltip was created. TextFits passed on desktop and iPhone 17 Pro in both landscape directions. Screenshots were inspected at gameplay size. The additional review instance/GUI existed only in Play and was removed by stopping.

Screenshots: [desktop](evidence/RESET_VIEW_STYLE/desktop.jpg), [phone left](evidence/RESET_VIEW_STYLE/LandscapeLeft.jpg), [phone right](evidence/RESET_VIEW_STYLE/LandscapeRight.jpg).

Git whitespace checks and Rojo build pass. CameraView changed by one styling call only; reset visibility and camera mechanics are unchanged. Physical mobile/gamepad hardware and a complete Level 7 object-control session were not retested for this cosmetic change.
