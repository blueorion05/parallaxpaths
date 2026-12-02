# PP-CAMERA-003 — Independent Free Look and Continuous Follow

2 December 2026. Main development place 127176765363804, universe 10772215833. Saved development cloud version 475; unpublished.

## Root cause and ownership

`Continuous.Camera.pose` reconstructs the authored optical ray on both client and server. In optical levels, the old `CameraView` rendered directly from that fixed orbit; panning its aim toward the moving avatar did not move the camera origin. The avatar therefore shrank or left the frame while crossing. In Duo, the Pathfinder also rendered the Pilot's 20 Hz camera packet, so their view could not be independent.

The server still evaluates alignment and collision masks from its own root, level, and authoritative sphere frame. The rendered camera is local presentation only. The Pilot's 20 Hz packet remains for Watch/Guide and Duo liveness; Duo relay now fills its frame from the server protocol. The Pathfinder renders from the same `CameraView` follow owner as Solo, with local look and zoom. Movement continues to project the displayed camera's screen axes onto the current gravity plane before sending bounded canonical intent.

Camera priority is pod waiting, shared Watch/Guide, then local Solo or Duo gameplay. The pod owner keeps its established front-facing view. `CameraView` runs within the existing `ParallaxCamera` render step; it adds no render loop. Context reset clears framing and cached route parts but preserves the local look and zoom preference. Reset View eases look back to canonical without changing zoom, sphere, gravity, or physics; reduced motion applies the target in one frame.

## Controls and optical constraint

- Desktop: right-drag on unused gameplay space looks around (PP-CAMERA-FIX-001); a left-drag grip hit remains a sphere gesture. Mouse wheel zooms only when UI did not process the scroll. Buttons, text boxes, scrolling frames, menus, and the sphere's existing tolerance area are excluded from look capture.
- Touch: an unclaimed gameplay touch looks around. Two touches that began on unused gameplay space pinch to zoom; captured sphere, joystick, jump, and UI touches do not become camera gestures. The gesture owner is fixed at touch start.
- Gamepad: right stick looks around except while sphere focus owns it. D-pad up/down adjusts zoom. V or L3 resets the view; a small Reset View button appears after free look.
- Follow distance is 8–80 studs, with the original projected-size distance as the default. Lens zoom remains for a fixed optical alignment view. In follow mode, a spherecast and endpoint overlap retract the arm near solid geometry, never below the 8-stud third-person minimum. Existing obstruction fading and avatar clearance remain.

An authored optical view remains fixed during alignment. Free look switches its rendered view to local follow, while the server evaluation stays at the authored ray. Once an authorized route is approached within 18 studs, follow remains active for that level/section so crossing does not abandon the avatar. Active bridge parts stay visible while their server collision mask is active even from a local look angle; inactive preview parts are hidden during free look. This is a scoped presentation constraint: a different viewing angle may make the active bridge look less geometrically aligned, although its visible surface and authorized collision stay together. No new solution is obtained from free look or zoom.

## Verification

The four changed runtime scripts compiled in Studio and matched local UTF-8 byte length, byte sum, and position-weighted checksum. Rojo build and `git diff --check` passed.

- Native desktop mouse drag changed the rendered look vector while the authoritative frame stayed identity. Wheel zoom changed 33.1 to 19.2 studs; V restored the canonical look without resetting zoom. During lobby movement, sampled camera focus error was 1.10 studs while moving and 0.02 studs after stopping.
- The existing production Stage 4 physical traversal driver aligned the sphere, activated all three private optical spans, crossed each on server-authorized support, changed gravity onto the tower wall, and completed the level. During bridge crossing, 113 follow samples showed 106.6 studs of camera-origin travel and a 1.44-stud maximum gravity-relative focus error. Permanent geometry stayed stationary. [Traversal recording](evidence/PP-CAMERA-003/stage4_optical_traversal.mp4) contains the optical crossing and wall-gravity camera operation; its 30.01-second capture reported 901 encoded frames and zero capture drops. This is capture health, not a frame-rate benchmark.
- A real two-client Studio session entered Pilot and Pathfinder pods. The Pathfinder's native drag changed only their rendered camera; the Pilot view remained independent. Wheel zoom placed Pathfinder at 21.6 studs while Pilot remained at 32.9. Pathfinder W movement followed the displayed screen direction and jump remained active. A native Pilot sphere drag changed the server frame to an oblique up vector (approximately 0.023, 0.951, 0.309) while the Pathfinder camera continued rendering. The Pathfinder used the normal Leave Duo button; both server busy flags cleared and both avatars returned to context 0. An early two-client run exposed a nil-snapshot fallback in the Pathfinder renderer; it was corrected, and the subsequent run completed these checks.
- Studio's iPhone 17 Pro landscape simulator showed the existing HUD, sphere, joystick, and jump regions. Wheel input on that simulated viewport reached requested 8 and 80 studs; at 8, actual root distance was 8.57, retaining a third-person view. The compact Reset View control was moved below the top navigation after this layout inspection.

## Limits and preservation

The Studio phone simulator did not verify physical two-finger pinch or simultaneous real touches. No physical gamepad or phone/tablet test was available. Native gamepad stick arbitration and reduced-motion easing are implemented but await hardware QA. The Stage 4 route is an actual physical clear; other optical configurations, all ten Duo optical sections, rapid Pilot rotation during crossing, camera-stream interruption, and near-wall/ceiling zoom still need dedicated playtests. No paired renderer benchmark or isolated camera latency profile was measured. The observed follow error is a sampled position error, not input latency.

No server optics, physics, route collision authorization, progression, Puzzle IQ, commerce, entitlement, registry, sphere cosmetic, seating, or reward source changed. Manual Studio profile, default viewport, zero test-player setting, and absent test-stage fixture were restored before saving.
