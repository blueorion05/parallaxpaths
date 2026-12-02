# PP-SPHERE-001 — Sphere control refinement

Saved to main development place **127176765363804** as **cloud version 438**, unpublished. Manual profile, default viewport and Edit mode restored. Temporary comparison models/listeners and test UI existed only in Play; none remain in the saved place. Unrelated seating/recovery work is preserved outside this checkpoint.

## Visual and interaction changes

The default blue sphere retains its 3D body and tilted orbit. Richer blue shading, a clean camera-facing pearl highlight and shaded SmoothPlastic orbit segments replace the small central dot and uniformly luminous cyan orbit. The sphere/orbit still occlude each other in 3D. The highlight is a passive native UI shape over the ViewportFrame, without texture uploads. Other skins retain their original colors, materials, bands, orbit geometry and idle lighting.
    
Idle shows no circumference helper. Hovering the body gently lifts its lighting. Hovering the circular band reveals a thin circular contour, separate from the tilted orbit. Active circular dragging strengthens that contour and retains it until release, even when the pointer crosses the center. Body dragging retains body emphasis. There are no particles, constant sparkles or added instruction labels.

The inherited pointer drag/status caption is suppressed for mouse/touch. No Rolling or replacement persistent pointer label is shown. Existing gamepad focus/right-stick/Back guidance and bindings remain.

## Actual input regions

Coordinates are normalized by the existing control radius **R**. Placement and responsive control dimensions are unchanged: **94px desktop**, **84px in the tested phone/tablet configurations**.

| Region | Before | Mouse now | Touch now |
|---|---|---|---|
| Center mode | r < .70R | r < .72R | r < .72R |
| Circular mode | .70R–1.00R | .72R–1.22R | .72R–1.38R |
| Outside capture | rejected | r > 1.22R rejected | r > 1.38R rejected |

The visible sphere body projects to approximately .80R. The new inner edge therefore overlaps the silhouette by only about .08R. Almost all added tolerance is outward. At 94px control size, circular selection starts at **33.84px** from center and extends to **57.34px mouse / 64.86px touch**. Compared with the previous .30R band, the usable band is now **.50R mouse / .66R touch**.

The shared classifier in GravityNavigator supplies both capture and hover feedback. The expanded portion uses a guarded global InputBegan listener because it extends outside the original GuiButton. Processed input, text focus, disabled/hidden state and an existing pointer capture prevent a new grab. The original grip still owns ordinary input and gamepad selection. Native UI processing takes priority over the outward tolerance.

Continuous Navigator chooses Center/Rim once at Begin and retains that choice through drag/end. Rotation equations, sensitivity, filtering, smoothing, packet format, sequence/epoch validation and server permissions are unchanged. Existing tutorial mode constraints and gamepad classification remain intact. Every skin uses the same classifier; no cosmetic can configure its hit region. ObjectNavigator reuses the shared capture/feedback adapter without changing object projection or authority.

## Verification

- Native mouse horizontal and vertical drags selected **Center**; circular drag begun at approximately **1.13R**, outside the old boundary, selected **Rim**. All three produced server holding acknowledgements and advancing sequence/frame data with **no rejection**. Release followed the existing lifecycle.
- Native circular capture remained Rim after the cursor moved into the center. Core tests also moved center drags outward and rim drags inward without switching mode.
- `tests/SphereControl.client.studio.luau` passes **42 core assertions** covering mouse/touch boundaries, six gesture paths, mode selection/locking, unchanged Camera.drag results, Begin/End packets and caption removal. Another 13 checks confirm the common region classification against the skin catalogue. Touch checks set the production touch flag and exercise the real Begin/drag path; they are simulated, not physical touch events.
- Native gamepad Y selected the sphere, displayed its existing right-stick/Back guidance, and Button B released focus. Analog-stick code/rate/deadzone is unchanged; physical analog hardware was not tested in this pass.
- Studio phone landscape **both directions** and tablet retained responsive placement and native-control clearance. Phone touch capture radius **57.96px**; nearest jump-button edge **107.03px** from center. Tablet nearest jump edge **383.53px** from center. Joystick regions also remained clear. [Device measurements](evidence/PP-SPHERE-001/devices.results.json).
- With Shop open, clicking the expanded sphere region left server holding false. This checks the disabled/menu capture guard.
- Before/after and idle/body-hover/circumference-hover/active-circumference screenshots were captured at gameplay size and inspected. [Screenshot index](evidence/PP-SPHERE-001/SCREENSHOTS.md). The controlled before/after uses the previous and new native renderer at identical 94px size; it is a comparison fixture, not two active gameplay controls.
- Final clean runtime join **5.028s**, gate released and native Backpack enabled. Updated runtime sources match the workspace after surrounding-whitespace/line-ending normalization. Rojo build and Git whitespace checks pass. An invalid hover enum in the first prototype was corrected against the runtime enum list before final tests.

[Core and native results](evidence/PP-SPHERE-001/checks.results.json). No server gameplay, physics, camera rotation math, scoring, persistence, commerce, tutorial completion rules, official artwork IDs, world geometry, lighting or native controls were changed.

## Limits

Physical phone/tablet touch input, multitouch ergonomics, low-end GPU performance and physical gamepad analog feel remain unverified. Touch path simulation and Studio safe-area/control measurements cover logic and layout, not hardware feel. Real two-player Sync/Duo control handoffs were not repeated; their networking/permission code remains unchanged. No new assets or uploads are required. No publication or live player data access occurred.
