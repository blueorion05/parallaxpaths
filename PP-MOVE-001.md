# PP-MOVE-001 — idle facing

26 November 2026. Target verified: main place 127176765363804, universe
10772215833. Updated production sources through Studio MCP using the Rojo mapping.
No publish or live player-data access. Studio uses memory profiles.

Confirmed cause: continuous Physics.step assigned base.facing=frame.LookVector
each step. Movement replaced it while walking; idle exposed the sphere-heading
reset. Humanoid AutoRotate is already disabled by GravityController. The fixture
confirmed one AlignOrientation, not competing orientation controllers.

Changes: Physics preserves the previous heading projected onto interpolated
gravity up, using the gravity-frame delta when projection is nearly zero.
GravityController initializes heading from the spawned root's orientation rather
than world -Z. Movement still updates facing through the existing controller.
No sphere mapping/sensitivity, geometry, optics or progression changes.

Actual Studio verification:

- Production avatar W/A/D release: facing dot before/after idle >0.999999;
  AutoRotate false.
- New tests/continuous/IdleFacing.studio.luau: avatar-clone physics fixture on
  floor, wall, ceiling and diagonal surfaces; three movement headings each,
  idle stability, jump/landing, hold/release, gravity up and one orientation
  controller. Large-step parallel-heading singularity also passed.
- Existing RuntimePhysical suite passed (only the executed test's local-place-ID
  restriction removed to run its isolated fixture in the main Studio place).
- Existing FirstAlignment client suite passed: stationary suspension (~0.322
  studs), arbitrary gravity/cancel, no-jump clear, replay, death/respawn, tutorial
  and private collision masks. No geometry was edited.
- Rojo build and Git diff whitespace checks passed.

Remaining checks: physical-device and two-client gameplay; screen-upright visual
code was untouched, but no new visual measurement was taken in this task.
Console exposed unrelated ParallaxClient:537 highlightRoute nil iteration; left
unchanged to preserve task scope. Existing plugin/asset warnings also remain.

Ended in Edit mode. Team Create handles autosaving; a new cloud save version was
not reopened/verified. The pre-existing modified recovery .rbxl is excluded from
the checkpoint.
