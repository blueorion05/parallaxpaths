# Native mobile controls — 26 November 2026

Removed the redundant directional pad and custom JUMP button from
`src/ClientMain.client.luau`, including their button factory, held-key table,
visibility logic, state resets and movement consumers. The perspective/gravity
sphere and all other HUD elements are unchanged.

The active Roblox runtime uses the newer player scripts, so it has native touch
controls without `PlayerScripts.PlayerModule`. The previous lookup therefore
fell through to the custom pad. The client now supports both APIs:

- Legacy `PlayerModule:GetControls()` remains supported.
- Current player scripts use the public `require("@rbx/PlayerModule").ControlModule.Enabled`
  flag and the native CharacterContext MoveAction/JumpAction states. Raw native
  movement is passed into the existing server-authoritative gravity direction
  mapping, preserving arbitrary-angle movement rather than projecting intent
  back onto the world-horizontal plane.
- Modern touch jumping sends one request on the native action's rising edge.
  Its legacy JumpRequest fallback is excluded when that native action is in use.
  Keyboard Space and gamepad ButtonA retain their existing discrete handlers.
- Accepted Sync drivers keep native controls enabled to collect touch intent.
  Their own root remains anchored by the existing server session. Mobile Drive
  samples the native move vector; desktop/gamepad Drive bindings remain intact.

No server physics, gravity, movement validation, progression, Sync consent or
other HUD code was changed. Only ParallaxClient was synchronized to Studio.
Roblox's current import API is described in its
[release notes](https://create.roblox.com/docs/release-notes/release-notes-746);
native actions expose [GetState](https://create.roblox.com/docs/reference/engine/classes/InputAction#GetState).
The shipped native PlayerModule source was inspected in Studio before adapting it.

## Verified in Studio

Main development place: 127176765363804, memory profiles, landscape emulation.

- Native joystick and native JumpButton remain visible; no TouchDrive or custom
  JUMP controls remain. The official HUD and interactive sphere remain present.
- Native InputActions were exercised using temporary Scriptable input bindings.
  These test bindings were destroyed after release; no alternate controls were
  installed. They exercise the client-to-server movement/jump path without
  claiming physical touch-screen testing.
- Final LandscapeRight client: native movement displaced the avatar 1.14 studs;
  a held native jump raised it 3.54 studs and emitted exactly one jump request.
  Earlier LandscapeLeft checks also confirmed native movement and jumping.
- Normal-script input tracing showed one `jump.capture`/`jump.send` pair and one
  server `jump.accepted`/`jump.applied` pair for a held native jump.
- Keyboard D produced move intent `(1, 0)` and returned to `(0, 0)` on release;
  Space added one jump request. Emulated gamepad Y focused the sphere and B
  restored normal interaction.
- `tests/continuous/NativeMovement.studio.luau` passed: tangent-plane direction
  checks across 24 signed-axis frames plus 128 arbitrary rotations. Its isolated
  cloned rig moved, stopped, jumped and landed under all six cardinal gravity
  directions and one oblique orientation, using production Camera and Physics.
  The test rig and fixture were removed afterward.
- Rojo build and diff whitespace checks passed. No new runtime errors observed;
  the existing Assistant-plugin/Animation-Spoofer messages and unrelated
  `rbxassetid://203785492` type mismatch remain.

Play was stopped, trace attributes cleared, and the simulator reset to the
default viewport. No test diagnostics remain in the shipped client. The matching
client source was saved to the main development place as **version 147**.
Nothing was published.

Remaining hardware/multiplayer checklist: physical joystick drag and jump taps
in both landscape directions, full physical gamepad movement, and two-player
accepted Sync Drive/Stop. These checks cannot be represented by the single-client
emulation results above. No upload or implementation blocker remains.
