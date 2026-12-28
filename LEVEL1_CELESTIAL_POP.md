# PP-LV01-VISUAL-001 — Level 1 Celestial Pop

Completed 8 December 2026 in development place **127176765363804**, universe
**10772215833**. Saved to Roblox as **development version 503**, unpublished.

Level 1 now uses the Celestial Nexus palette: smooth cream/ivory architecture,
sky-blue walkable tiles and fragments, royal-blue upper island strata and distant
lintels, soft pink existing banners, bright green/mint vegetation and polished
gold caps, feet, path borders and insignias. The reference image informed the
finishes; its additional arches, structures and ornaments were not added.

The canonical Gateway is deliberately unchanged, including its plinths, activation
platform, gold, stone, light and effect inputs. The existing cyan Neon alignment
rails retain their exact appearance and private-route lifecycle. Decoration uses
SmoothPlastic, with no added decorative Neon. Gameplay still provides the distinct
alignment status panel, private bridge visibility and server-authorized collision.

## Matched visual evidence

Both pairs use the same 1110 × 734 Studio viewport, FOV, lighting and explicit
camera coordinates. Only one temporary template clone was visible at a time.
The edit-time comparison shows the full authored deck; its private runtime
visibility is demonstrated separately in gameplay. Captures use Studio's existing
graphics setting; forcing Level10 through MCP was rejected, leaving it unchanged.

| View | Before | After |
| --- | --- | --- |
| Overview: camera (-55,38,70), target (0,0,0) | [Before](evidence/PP-LV01-VISUAL-001/before-overview.jpg) | [After](evidence/PP-LV01-VISUAL-001/after-overview.jpg) |
| Detail: camera (-45,13,38), target (-10,1,4) | [Before](evidence/PP-LV01-VISUAL-001/before-detail.jpg) | [After](evidence/PP-LV01-VISUAL-001/after-detail.jpg) |

![Celestial Pop overview](evidence/PP-LV01-VISUAL-001/after-overview.jpg)

[Aligned gameplay](evidence/PP-LV01-VISUAL-001/gameplay-aligned.jpg) shows the
original yaw-only solution and “Path aligned” panel.
[Native W traversal completion](evidence/PP-LV01-VISUAL-001/native-crossing.jpg)
shows the server-confirmed clear at the unchanged Gateway.

## Modified files

| File | Change |
| --- | --- |
| `src/CelestialPopStyle.luau` | Reusable, opt-in finish roles derived from the unchanged `NexusPalette`; explicit Level 1 name mapping and Gateway exclusion. Preserves effective collider properties before material changes. |
| `src/levels/FirstAlignment.luau` | One call applies the finish pass after canonical Gateway installation. Geometry construction is unchanged. |
| `default.project.json` | Maps `ParallaxCelestialPopStyle` into ReplicatedStorage. |
| `tests/FirstAlignmentVisual.studio.luau` | Pre/post installed-template preservation audit. |
| `AGENTS.md` | Records this milestone and future preservation requirements. |
| This report and `evidence/PP-LV01-VISUAL-001/` | Baseline builder source, four matched images, two gameplay images and verification results. |

The installed `ServerStorage.ParallaxStages.Stage1` was styled in place. Sources
were synchronized through targeted MCP Source writes following the Rojo mapping;
the Rojo live-sync plugin was not exercised. No other builder opts into the style.
The unchanged lobby palette remains the single color source.

## Verification

- [Eight final preservation checks](evidence/PP-LV01-VISUAL-001/preservation-final.json)
  passed against the actual pre-change template clone. All **492 parts, five
  colliders, 12 meshes, one light, zero particles, 119 Neon parts and 509 descendants**
  remain. Exact CFrames, dimensions, shapes, anchoring, collision/query/touch flags,
  groups, transparency, shadows and descendant metadata are unchanged. Density,
  friction, elasticity, both weights and acoustic absorption are retained.
- The entire Gateway and original alignment rails retain their appearance.
  Existing build metadata is retained; only two root visual metadata fields are added.
- A fresh revised builder reproduces all 492 installed parts' finishes and geometry
  within 0.0001 studs/components; child serialization order is ignored in this check.
- [Existing FirstAlignment optical/guard suite](evidence/PP-LV01-VISUAL-001/optics.json)
  passed: the original **24°** horizontal window and **0.78135597** best score remain;
  spawn is unaligned, walking preserves alignment, geometry stays stationary,
  perturbed landmarks fail, and unsupported/inverted/inactive crossings are rejected.
- [Existing production-client acceptance suite](evidence/PP-LV01-VISUAL-001/client.json)
  passed all six result groups, including horizontal alignment, supported traversal
  without jumps or teleports, server-confirmed completion, tutorial dismissal,
  replay, arbitrary gravity/cancellation, misalignment, fall/respawn and private
  collision masks. This suite sends production input packets; it does not simulate
  physical mouse gestures.
- An additional released -27° yaw solution followed by native **W** for 2.5 + 0.9
  seconds reached the Gateway with **health 100** and server `completed=true`.
- Levels 2–9 were compared with independent pre-play clones: geometry, finishes,
  collision properties and hierarchy remained unchanged. No gameplay, camera,
  tutorial, gravity, progression, Gateway or effects source was edited.
- [All 128 mapped runtime sources match Studio](evidence/PP-LV01-VISUAL-001/sources.json).
  `rojo build -o artifacts/level1-celestial-pop.rbxlx` and `git diff --check` passed.
  The Rojo artifact contains mapped code, not the installed Studio-only templates.

All gameplay checks ran with `ParallaxStudioProfile=Ephemeral` and test stage 1.
Any displayed test IQ/rewards were memory-only and discarded on Stop. No live or
Manual profile writes were made. Physical phones/tablets, gamepads, multiplayer
and production rendering/performance were not retested for this material pass.

Manual profile, default viewport, original edit camera/FOV and test player setting
were retained/restored; the stage fixture and visible comparison clone were removed.
[Save confirmation](evidence/PP-LV01-VISUAL-001/save-result.txt): **503**, Team Create,
`Saved`. Studio initially reported place version 488 despite the supplied version
500 notes; source parity was verified and unrelated sources were preserved.
**Nothing was published.**
