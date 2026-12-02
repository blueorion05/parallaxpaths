# PP-SPHERE-005 — Royal Amethyst final polish

Only Royal Amethyst is refined. The other 17 visual definitions, all input code,
physics, networking, ownership, prices, IQ, VIP policy, UI placement and lobby
sources remain unchanged. Stop for visual approval before refining other skins.

![Four-way comparison](evidence/PP-SPHERE-005/four-way.jpg)

[Horizontal rotation](evidence/PP-SPHERE-005/horizontal.jpg),
[vertical rotation](evidence/PP-SPHERE-005/vertical.jpg),
[circular rotation](evidence/PP-SPHERE-005/circular.jpg),
[rear detail](evidence/PP-SPHERE-005/rear.jpg),
[mobile control](evidence/PP-SPHERE-005/mobile.jpg),
[six-second recording](evidence/PP-SPHERE-005/rotation.mp4).
The comparison combines identically scaled crops of the captured reference,
original model, version 463 and final model; it does not rescale individual bodies.
Gallery images labelled Before show version 463. Rotation recording uses scripted
presentation frames on horizontal, vertical and roll axes, not physical touch.

## Rendering changes

- Camera distance returns to 6. A passive viewport grows to 140%, centred over the
  unchanged control. Its FOV expands using `2*atan(1.4*tan(12 degrees))`, preserving
  the original projection exactly. Desktop host stays 94px; simulated mobile is
  84px. Calculated equatorial body diameter is 71.13px at 94px and 63.56px at 84px,
  using the original 1.93-unit body and camera projection. This is the projected
  equatorial cross-section, not a segmented pixel measurement of the silhouette.
- Primary orbit and gemstone now belong to the rotating body. Crown stays upright;
  gloss remains view-relative; four-point gold/violet glints animate independently.
- Crown is 20% larger, with stronger gold edges, contrasted jewels and a deliberate
  gap. Its highest authored point is 1.432 units, plus at most .016 float.
- Curved gold flourishes repeat around four sides, giving side and rear rotation
  visible detail. Purple albedo gains restrained tonal variation; gold shading
  uses stronger midtone/edge separation. Glints are larger with a broader pulse.
- The expanded viewport remains Active=false and Selectable=false. No interaction
  target grows. Body and accessory frame policies remain independently reusable.

The crown fits the expanded vertical frustum: a conservative crown top of 1.448
and depth .516 projects to less than .89 of its half-height. A radius-1.57 bound
on the rotating orbit/jewel projects to less than .92. These normalized bounds are
size-independent. The landscape mobile screenshot shows full crown/orbit visibility
and separation from the native joystick/jump controls. Physical devices and every
possible aspect ratio are not certified by these checks.

Cached vertex colours, curved relief, authored normals and dimensional meshes are
retained. A texture approach was considered for flourishes; at 84–94px, existing
curved geometry keeps these details dimensional without an additional image asset
or download. No EditableImage reconstruction, baked reflection or transient sparkle
texture was introduced. No mesh/image IDs were fabricated or uploaded.

## Verification and costs

[Raw results](evidence/PP-SPHERE-005/results.json) include successful checks for
unchanged other definitions, restored optical projection, orbit/body rotation on
three axes, upright crown, fixed reflections, static Low Effects/Reduced Motion,
and nonphysical decorations. All 69 existing gesture assertions passed. Simulated
mesh failure retained its static crown and functional circular feedback.
All 117 mapped runtime sources match Studio; Rojo build succeeds.

Compared with 463, one model uses 12 versus 9 mesh parts and 11,180 versus 10,709
triangles. The three additional cached relief meshes account for the increase.
No geometry or images rebuild during animation; retained editable mesh count was 0.

Sequential 180-frame desktop samples at 94px:

| Metric | Version 463 | Final |
| --- | ---: | ---: |
| Graphics 10 median / P95 | 16.52 / 18.46ms | 16.66 / 20.20ms |
| Graphics 1 median / P95 | 16.62 / 18.28ms | 18.56 / 67.85ms |
| Warm create/paint/destroy median | .737ms | .858ms |

The low-graphics tail regression is unresolved; this is not a performance pass on
low-end hardware. A fresh live iPhone 17 Pro landscape Studio simulation at
749×381 measured 21.95ms median / 27.98ms P95 over 180 frames. These samples include
the running game and Studio overhead and do not establish hardware GPU performance.

## Files and remaining limitations

Modified runtime files: `RoyalSphere.luau`, `Renderer.luau`, `ToonSphere.luau`.
Evidence preserves their pre-polish sources. `AGENTS.md` records the new frame and
optical-size rules. The Rojo artifact is `artifacts/royal-amethyst-polish.rbxlx`.

The gold flourishes remain simpler than the painted icon, and the crown is an
adapted floating six-point form. Shared generic sphere lighting is still part of
the viewport response. No claim of pixel-identical illustration fidelity is made.
Mobile input, gamepad feel and two-client Sync/Duo were not physically retested.
Studio was reset to the default viewport, Manual mode and automatic graphics;
comparison fixtures were removed. No publication or production data change.

Saved to main development place as **cloud version 465**, unpublished.
