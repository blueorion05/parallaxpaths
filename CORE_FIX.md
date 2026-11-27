# PROMPT ID: PP-CORE-FIX-001

Main development place 127176765363804, 27 November 2026. No geometry redesign,
historical-place copies, publication, live DataStore access or commerce changes.

## Confirmed causes and changes

- **Camera:** room-only spherecasts could retract the follow boom to 0.5 studs;
  avatar accessories were not included in near-camera fading. Zone arm lengths
  also gave the same zoom scale different requested distances. CameraView now
  uses a common 20-stud default and 8–40 stud requested range for follow contexts,
  with the existing exponential input steps. When blocked close, it searches for
  clearance away from the support surface and eases the boom direction. Geometry
  still takes precedence over the requested distance. Close avatar parts and
  accessories fade locally and restore when clear, including held-avatar visuals.
- **Movement:** the dome's displayed follow camera used a different basis from
  the authored optical camera used to interpret movement. Camera.screenBasis
  projects visible screen axes onto the gravity plane, with pole/horizon fallbacks.
  Client input is mapped back into the **existing bounded canonical input** before
  transmission. The server still owns movement, speed, physics and validation.
  No second controller or new world-position remote was added. Existing server
  support-plane projection and idle-facing transport remain intact.
- **Studio testing:** all Studio records intentionally live in a new Lua table
  each Play session. The opt-in Explore preset provides an equally convenient,
  repeatable baseline rather than persisting player saves: the latest playable
  level is selected, predecessors are complete, and earlier tutorials are dismissed.
  The preset is an Edit-mode attribute that survives Play/Stop. It seeds memory
  only; the published-server path ignores it. It does not retain arbitrary new
  completion history, currency, receipts or purchases across Play sessions.

Files changed: continuous/CameraView, continuous/Camera, ClientMain, ServerMain;
focused tests and this report. Optical origins, canonical FOV evaluation, server
private bridge masks, gravity controller and level geometry are unchanged.
Studio camera diagnostics report requested and actual distance separately.

## Minimal testing workflow

Explore is enabled in the development place for the next manual Play session.
It starts at the latest playable level and allows earlier-level replay without
repeating the unlock sequence. To enable it from the Edit Command Bar:

```lua
game.ServerStorage:SetAttribute("ParallaxStudioProfile", "Explore")
game.ServerStorage:SetAttribute("ParallaxTestStage", nil)
```

For a specific level/tutorial, set `ParallaxTestStage` to its ID instead of nil.
For a fresh onboarding test, clear **both** attributes before Play:

```lua
game.ServerStorage:SetAttribute("ParallaxStudioProfile", nil)
game.ServerStorage:SetAttribute("ParallaxTestStage", nil)
```

`STUDIO_TEST_PROFILE.luau` supplies the same Explore/Fresh switch. No API access,
DataStore configuration, player-data reset or test receipt management is needed.

## Actual Studio results

- Level2 native wheel extremes measured **8.43–40.38 studs** camera-to-root.
  At minimum zoom, the nearest avatar bounding sphere had **3.02 studs** clearance
  and zero opaque avatar parts in the tested near-camera exclusion region. Its
  tutorial was visible; production wall traversal and server-confirmed clear passed.
- Level5 real keyboard W/A/S/D on open chamber floor moved **4.46–4.73 studs**,
  direction agreement **0.993–1.000** with the captured screen-plane axes.
  At 20-degree diagonal gravity, agreement was **0.997–1.000**. On the ceiling,
  all four keys moved about **3.14 studs**, agreement **>0.99999**. Idle facing
  dot after .8 seconds was **0.999999**. These are actual key events, not injected
  test movement. Existing routes used production movement packets to reach the fixture.
- Wall input was exercised in the dome without leaving Level5. Unblocked S/D
  agreed **>0.99999**; W/A encountered adjacent barriers and slid/retracted, so
  their displacement is not treated as an unobstructed direction pass. A first
  arbitrary-wall test touched the portal and auto-transferred; those samples were
  excluded and the wall test repeated away from the goal.
- Fresh reset in a new Play session produced Level1, no completions and a visible
  tutorial. Explore in a separate new session produced Level5, completions1–4 and
  tutorial statuses1–3, confirming restoration of the test baseline in memory.
- Full Level1 production optical/tutorial traversal, invalid crossing rejection,
  replay/reset, private collision groups and completion passed. Level2 and Level3
  production gravity traversal/completion passed. Installed Level1–3 content and
  tutorial suites, continuous SO(3)/protocol and optical evaluator suites passed.
- 16 basis cases passed normal, sideways, ceiling, diagonal and camera-pole
  projections. A stale Edit-mode require initially hid the new method; the test
  now loads a fresh module clone and passed. No production module cache mutation.
- Native Level1 wheel extremes reached **20.000–85.000 degrees** with **zero**
  optical-origin displacement; physical distance stayed about **93.05 studs**.
  This verifies the authored origin rather than treating a lens change as dolly.
- Two actual Studio clients passed 11 independent zoom/POV, consent Guide,
  Watch camera-sharing, input-rejection and Stop-restoration checks. The first
  fixture timed out during avatar startup; the longer-startup rerun passed.
- The final camera contract suite passed lens/dolly bounds, smoothing, pinch
  scale/end and no gravity mutation after updating the former 80-stud expectation
  to the new 40-stud maximum. Rojo sourcemap and Git whitespace checks passed.

Saved development **version 227**, not published. Final save after validation
reported no unsaved changes. Studio is in Edit, Explore enabled, per-level override
cleared and temporary test scripts/remotes removed. Version227 has not been reopened.

## Limits

Requested zoom distance cannot be guaranteed inside a confined solid space;
collision retraction and local avatar fading remain necessary fallbacks. Optical
zoom is still lens-only at the authored origin and therefore has different physical
distance behavior by design. Large avatar particle effects can still obscure close
views. Physical touch/gamepad and extended collision/transition play remain pending.
The Explore workflow is a preset, not automatic persistence of manual test clears.
