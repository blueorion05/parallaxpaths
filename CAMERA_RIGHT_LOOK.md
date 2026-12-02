# PP-CAMERA-FIX-001 — Right-click free look

2 December 2026. Main development place 127176765363804. Saved cloud development version 476, unpublished. Starting version 475.

Desktop camera capture now begins with MouseButton2 and stays owned by that input until release. Left-drag outside the sphere does not capture the camera; sphere left-drag is unchanged. Locked mouse movement uses InputObject.Delta without changing Roblox's MouseBehavior. Mobile touch and gamepad mappings, optical evaluation, zoom, follow, Duo relay and camera ownership are unchanged.

## Actual Studio checks

- Native left-drag outside the sphere left the rendered look vector unchanged at (-0.5621, -0.2219, -0.7968).
- Native right-drag changed it to (-0.2510, -0.2219, -0.9422), showed Reset View, and retained the identity authoritative sphere frame.
- Native V reset was followed by the existing Stage 4 production physical traversal driver. Alignment activated all three private spans, the character crossed them alive, changed gravity onto the tower wall, and received server-confirmed completion. Permanent geometry remained stationary. The driver sends production intent and sphere packets; it does not set character poses or completion proof.
- Native left-drag on the sphere changed the authoritative frame (including a resulting up vector approximately 0.044, 0.956, 0.289), confirming sphere input remained active.
- A production protocol hold traversed 72 updates through a full 360° turn. All eight sampled intermediate angles retained the same epoch and active hold. This validates continuous sphere/camera rotation during a hold; actual released gravity remains unchanged during that hold by design.
- A released 90° protocol turn produced actual up (-1, 0, 0) with the same epoch and health 100. The rendered camera's up had positive alignment with that gravity direction (dot 0.568), and its origin continued tracking the falling character. A transient 9.82-stud focus error occurred during this fast fall; this is not a settled wall-walking measurement.
- Subsequent 180° and diagonal 225° released probes recovered to a new epoch and floor gravity before settling. They are failed coverage attempts, not successful ceiling/diagonal walking tests. The subsequent floor recovery rendered with a 0.952 camera-up/gravity-up dot and negligible settled focus error.

## Verification limits

Settled ceiling/diagonal walking and jumping, free look/zoom at every orientation, checkpoint recovery in Duo, fresh two-client independence, physical mobile/gamepad input, system-menu arbitration, and locked-mouse hardware behavior were not revalidated in this fix. The prior PP-CAMERA-003 evidence remains the baseline for unchanged paths; it is not new coverage. No gravity or movement implementation was changed to make these checks pass.

Rojo build, Studio compilation and Git whitespace checks passed. Manual profile and default viewport were restored, test player count was zero, and the test-stage fixture was removed before save. No progression, IQ, records, commerce, rewards, optical evaluator or collision source changed.
