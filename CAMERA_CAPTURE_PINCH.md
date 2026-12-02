# PP-CAMERA-FIX-002 — Capture, sphere reset and pinch

2 December 2026. Main development place 127176765363804. Started from 476; saved unpublished development version 478.

The previous right-drag handler changed look but never requested a cursor lock. Valid desktop capture now saves MouseBehavior and MouseIconEnabled, sets LockCurrentPosition, hides the cursor, and uses InputObject.Delta. Release restores both saved values without centering. Focus loss, text focus, Roblox MenuOpened, character removal, framing/context reset, disabled input and destroy all release capture. The context key includes level, sphere epoch, Duo session, Guide role and Watch target. The implementation follows the supported [UserInputService mouse API](https://create.roblox.com/docs/reference/engine/classes/UserInputService).

The existing successful sphere-capture callback now cancels local look input and targets zero local yaw/pitch. Existing camera damping performs the return while sphere manipulation proceeds immediately. Zoom, authoritative sphere state and gravity are not reset. The callback acts on the current client's CameraView, so it does not reset the Pathfinder's local view when the Pilot grabs the sphere.

The prior pinch path waited for TouchPinch, rejected processed events, and required its supplied touch objects to match entries in the local eligible-start table. Until it recognized a pinch, touch movement still followed the single-finger look path. The replacement does not subscribe to TouchPinch. It tracks at most two touches whose starts passed the same UI, sphere and processed-input exclusions as free look. The second eligible touch suspends look immediately and stores initial separation and zoom. Zoom is initial zoom multiplied by initial/current separation, with an eight-pixel denominator floor and existing 8–80 stud preference clamps. This scale ratio is independent of screen resolution. Existing zoom smoothing/collision handling remains in CameraView.

Either finger release consumes the survivor until all owned touches release; look requires a fresh gesture. Cancellation and context changes clear touch identifiers. Sphere, joystick, jump, UI, menu and scrolling starts never enter the owned table. Sphere capture cancels any camera touch gesture. No duplicate event path applies zoom.

## Verification

- Real Studio right-button capture reported LockCurrentPosition and MouseIconEnabled=false. Release restored Default/true. Opening the Roblox menu during capture also restored Default/true.
- The MCP absolute move tool supplies zero InputObject.Delta and GetMouseDelta while locked, so those moves did not prove relative rotation. A native Windows window drag while right capture remained active changed the rendered camera and showed Reset View. This is native mouse/window input, not a synthetic camera pose.
- Native left-button sphere capture cleared the visible look offset after easing and retained zoom target 1. It restored normal cursor behavior. No sphere manipulation delay was added.
- 162 synthetic owned-touch checks passed: 20 repeated pinch cycles, one-to-two transition, separation doubling/halving, stationary stability, both zoom clamps, alternating first-finger release, survivor consumption, clean restart, reset preserving zoom, and cancellation clearing identifiers. These call the same recognition methods used by the event handlers, but do not simulate real simultaneous hardware touch or native UI arbitration.
- Separate synthetic CameraView instances confirmed Pilot reset leaves Pathfinder look/zoom unchanged. Saved cursor-state restoration also passed. These are state-isolation checks, not a new two-client Duo playtest.
- The existing Stage 4 driver used production sphere/movement packets and actual physics to activate and cross all three optical spans, change gravity to the tower wall, ascend, and receive server-confirmed completion. Permanent geometry remained stationary. No character pose or puzzle proof was injected. Console output showed existing plugin/audio warnings and no new camera runtime errors.
- Both changed scripts compiled in Studio. Rojo build and Git whitespace checks passed. Manual profile/default viewport, absent test-stage fixture and zero test players were verified before save.

## Limits

No genuine simultaneous-touch device or simulator test was performed. Physical pinch comfort, native joystick/jump/UI exclusion, narrow landscape interaction, both Duo roles on touch, focus-loss/respawn/Duo-exit cleanup under native active capture, and physical gamepad behavior remain unverified. The corresponding cleanup paths are implemented; their presence is not claimed as native test coverage. No gravity, geometry, server optical authorization, progression, IQ, records, receipts, cosmetics, rewards or commerce source changed. Prior ceiling/diagonal verification limits remain.
