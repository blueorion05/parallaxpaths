# PP-LV04-BUILD-001 — The Broken Aqueduct

Built and tested 27 November 2026 in main place **127176765363804**, universe
10772215833. Saved to Roblox as development **version 211**, not published.
Studio is in Edit with no test-stage, trace or preview fixture. Version 211 has
not been reopened. Levels 1–3 templates were preserved.

## Construction and installation

The attached Broken Aqueduct reference guided a stationary sandstone aqueduct:
a starting terrace, two intermediate walkway islands, and a destination tower.
Four 24 × 20 stud terraces share top elevation Y=0, at local Z=-48,-16,16,48.
The authored horizontal basis places every fragment at different world X/Z depths.
All four have matching 12-stud azure lanes, gold edges and diamond inlays.
Three private 12 × 12 stud optical decks fill the intervening gaps only while
the server validates the geometry-derived alignment. Permanent structures never move.

Each island has tall segmented sandstone pillars and two decorative arches,
with 72 voussoirs overall. Limestone cornices, hanging vines, native material
textures, distant ruins, cloud meshes and the exact Level 1 golden portal
architecture preserve the Celestial Ruins vocabulary. This is a native Part-built
interpretation of the artwork rather than a reproduction of its cinematic rendering.

The destination terrace meets the 44-stud tower wall at local Z=58. The azure
lane continues vertically. The portal stands on that wall at Y=34, with its up
vector pointing out of the walking face and its opening facing the ascending
avatar. Ten studs of wall remain beyond its threshold. Only the four terraces,
three optical decks and tower wall collide. All decoration is noncolliding,
nontouchable and nonqueryable, preventing pillar/arch/trim support shortcuts.

- `src/levels/BrokenAqueduct.luau`: deterministic builder, reuses FirstAlignment assets.
- `INSTALL_LEVEL4_BROKEN_AQUEDUCT.luau`: validates and installs Stage4; archives
  the former template under `ServerStorage.ParallaxLevel4Backups`.
- `default.project.json`: additive builder mapping.
- `src/LevelRegistry.luau`: replaces ID 4 placeholder metadata with the playable
  puzzle and one optical route containing all three required support decks.
  Existing successor logic connects Level 3 to Level 4.
- `src/Tutorial.luau`: removes only the old Level 4 menu-tour step table. No new
  instruction cards, arrows or gesture restrictions are added.
- `tests/BrokenAqueduct.studio.luau` and `.client.studio.luau`: geometry, optical,
  support evidence and complete production-route checks. Existing level and
  tutorial tests now expect a playable fourth level rather than a placeholder.
- `AGENTS.md`: records the superseding content authorization.

Rojo build passed. Sources were installed through targeted Studio MCP Source
writes following the Rojo mapping; normalized source equality was verified.
Rojo plugin transport was not exercised. The builder reconstructs Studio-owned
geometry. No shared movement, optical evaluator, gravity, camera, UI layout,
progression, reward, remote protocol or save-schema implementation was changed.

## Actual Studio verification

- Full Level 4 route passed twice using production sphere and GravityMove packets:
  horizontal yaw alignment, three supported gap crossings, arrival on permanent
  destination ground, wall-relative gravity release, supported ascent and
  server-confirmed completion. No jumps, teleports, injected completion, server
  progression edits or moving level geometry were used.
- The second route turned the view from the destination terrace before pitching,
  confirming the spans deactivate when misaligned and are no longer needed there.
- A separate unaligned walking check fell through the first gap and recovered to
  spawn with a new attempt epoch and no clear. The initial negative test expected
  Humanoid death; the runtime instead recovered the same character. The corrected
  fall/recovery assertion passed.
- Installed geometry checks passed: 8 colliders, 72 arch stones, matched end-cap
  landmarks, bounded 25.5-degree horizontal activation window, reverse-depth
  rejection, stable optical origin during walking, wall-relative portal and no
  decorative support. The existing crossing guard rejects missing-deck evidence.
- Production Level 3 traversal passed and automatically advanced to Level 4;
  no Level 4 tutorial appeared. Geometry regressions for Levels 1, 2 and 3 passed.
- Continuous SO(3)/protocol and optical evaluator suites passed. Updated tutorial
  suite passed returning-status serialization, save preservation, normal successor
  rules, Levels 1–3 guidance, and absence of automatic/manual Level 4 guidance.
- Visual checks covered oblique architecture, real spawn with all gaps visible,
  tower/portal orientation and completion. Rojo build and Git whitespace checks
  passed. All Play sessions used the production Studio memory-profile path.
- Existing built-in plugin, Animation Spoofer and asset-type warning 203785492
  remained. No new game-script exception occurred in the successful final runs.

## Mechanics limitation and remaining checks

There is no traversal blocker in the tested route. The existing fixed optical
camera orbit swings below the aqueduct when pitched directly from its end-on
alignment view, which can obscure the tower approach. That direct route still
completed. Turning horizontally on the destination terrace before pitching gives
a clearer tower view and also completed. The shared camera was left unchanged
under this construction-only authorization; the direct-pitch view needs separate
camera work if it must remain unobstructed without a view adjustment.

The unchanged server requires observed support on all three optical decks,
movement validation and goal proximity. It does not add ordered crossing evidence
or a new tower-normal/support gate at the goal. The intended route was physically
verified on the tower wall; comprehensive arbitrary-gravity exploits were not tested.
Historical saves and reserved IDs remain intact, including pre-existing ID 4
completion records. ID 4 now uses normal puzzle completion/reward rules.

- [ ] Native mouse/touch/gamepad gestures through the entire Level 4 route.
  Automated sphere checks submit the production protocol rather than physical drags.
- [ ] Physical phones/tablets in both landscapes and physical gamepad.
- [ ] Two-client private bridge/POV/gravity independence, Watch and consent Sync.
- [ ] Broader arbitrary-gravity shortcut exploration and replay/device visual review.
- [ ] Reopen development version 211 before a release milestone.

No publish or further level construction is authorized.
