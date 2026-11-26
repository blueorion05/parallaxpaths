# Core engine development

The canonical development place is `ParallaxContinuousRuntime.rbxl` in this
repository, opened as a local file with place ID zero. The integrated Levels 1–12
checkpoint is `3d3961d`. All 16 levels are preserved. Level-specific development,
Levels 13–16 integration, redesign and catalogue migration are frozen.
Never modify or publish the cloud-backed main experience (`127176765363804`).

## Reusable Playground

The Playground reuses `tests/continuous/Prototype.server.luau` and
`Prototype.client.luau`, the existing continuous Physics/Session/Orientation,
Camera/Optics modules, blue Renderer and Skins. No mechanics were rebuilt.
Its existing six-sided chamber, diagonal slope, spawn and recovery boundary are
created only during Play; no level template is cloned, replaced or edited.
The default sphere remains `sphere.blue.v1`.

Sync the additive `tests/continuous/mechanics.project.json` overlay to the local
canonical place only. It preserves unknown instances and supplies the existing
prototype modules, targeted suites and `ServerStorage.MechanicsPlayground`.
Use `default.project.json` for subsequent production-source edits in that same
local place. Never run the default and prototype controllers simultaneously.

In the Edit-mode Command Bar:

```lua
require(game.ServerStorage.MechanicsPlayground).configure(true) -- then Play
```

Stop Play before switching back to the integrated game:

```lua
require(game.ServerStorage.MechanicsPlayground).configure(false)
```

The launcher remembers and restores the original main scripts' enabled states.
It removes stale pilot, test-stage and input-trace attributes. Its persistent
`ParallaxMechanicsPlayground` marker is intentional while configured. PP-MECH-002
leaves the saved canonical file in normal main-runtime mode; configure true when
Playground testing is wanted. Playground assertions grant no progression.

The current Playground covers physics, camera, suspension, recovery and sphere
input. Existing synthetic optics tests cover geometric alignment. It does not
yet provide a live synthetic bridge course or Drive/Watch UI; use the existing
systems when adding those engine fixtures, without adapting catalogue levels.

## Checkpoints and verification

Use focused Git diffs and commit tested changes. Preserve unrelated working-tree
edits. Do not create a new place for every milestone. Before this setup, the saved
canonical file was copied once to `Parallax-before-mechanics.rbxl`; source and
backup SHA-256 matched:
`150EF75D1C1126CE8D649401A247759C2F7C44E3E5D8C43787399019331A6276`.
Retain that full-place backup and the older artifacts; do not delete them.

Targeted checklist, performed on 26 November 2026:

- Rojo overlay build passed (temporary build artifact, not a new development place).
- Launcher installed through targeted Studio MCP source synchronization using the
  overlay's module path; automatic Rojo plugin synchronization was not exercised.
- Repeated enable and restore passed; the two main scripts restored enabled and
  both prototype scripts restored disabled. All 16 templates remained present.
- Existing ContinuousTests and ContinuousOpticsTests passed in Studio Edit mode.
- Play created ContinuousChamber with no pilot room and with the game server off.
- Existing ContinuousPhysicalTests passed: support, diagonal slope/corner,
  walking, braking, jumping/landing, falling, watchdog and cumulative air budget.
- Client blue sphere appeared; a real diagonal mouse drag changed the continuous
  frame and released with the avatar unanchored. Workspace.Gravity stayed 196.2.
- Stop Play removed transient fixtures. No level clear, cloud save or publish
  was attempted. Physical devices and two-client behavior were not tested here.

PP-MECH-001 and PP-MECH-002 are recorded in `CONTINUOUS_SPHERE.md`. The Playground
now calls the main Runtime's physical attach/message/motion/cleanup APIs around
the existing Physics adapter. `ContinuousRuntimePhysicalTests` exercises that
authority/lifecycle path; `ContinuousPhysicalTests` retains the 18 contact and
budget checks. There is no new catalogue entry or progression in the fixture.

Main-runtime physics wiring is implemented but gated for all existing levels.
Levels 1–12 remain world-down and 13–16 remain legacy. PP-MECH-003 makes physical
gravity the shared default for future content beyond that protected catalogue;
there is no per-stage opt-in. No new level or catalogue migration is authorized.
Physical devices and focus-loss input remain pending. Use center grabs for orbit
and outer-rim grabs for deliberate free roll; the existing Camera speed setting
adjusts main-game sensitivity.

The shared `HoldPresentation` centers and freezes a local, non-colliding avatar
visual during manipulation, indicates proposed down, and blends back on release.
It never controls the real body or rotates geometry. The grid-free blue sphere
uses a faint rim cue without adding instructions. See the PP-MECH-003 report in
`CONTINUOUS_SPHERE.md` for actual mouse tests, limits and visual compromises.
