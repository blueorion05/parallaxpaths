# PP-LV03-BUILD-002 — The Celestial Ring

Built 27 November 2026 in main development place 127176765363804, universe
10772215833. This supersedes Sideways Sanctuary. Levels 1 and 2 remain intact.
No publish performed. Studio reports version 136; a later Team Create autosave
was not reopened or verified. Existing external recovery files were not changed.

## Construction

A vertical rectangular sandstone ring with a clear 52 × 48 stud opening and
28-stud surface depth. Bottom/top slabs are 60 × 4 × 28; side slabs are
4 × 48 × 28. Inside faces meet flush at X=±26, Y=0/48. The continuous azure
lane is 20 studs deep, with limestone shoulders, gold edging and diamond inlays.
Only the four structural slabs collide. No jumps, gaps, bridges or obstacles.

Spawn is on the bottom face at (-12,0.3,0). Roll +90° around world Z using
the sphere, release, land on the right face, then walk along +Y to the goal
at (23,34,0). Right-face up is -X. The reused golden portal stands on that
surface with its opening facing -Y toward the approach. Fourteen studs of
surface remain beyond its threshold. Its world orientation deliberately follows
the required post-roll walking direction rather than the upright portal in the art.

The front camera faces -Z, with the ring normal along Z. A fixed authored orbit
and existing modest follow weight frame the full structure. Native sandstone,
limestone and slate textures, palette, portal architecture, diamond insignias,
vines, distant ruins and cloud meshes reuse Level 1's Celestial Ruins vocabulary.
Large nested gold ornaments mark all four corners on both rims; broad pointed
gold banners and block masonry decorate the facade. The opening has no crossbars.
This is a native block-built interpretation of the reference, not its cinematic render.

## Files and installation

- `src/levels/CelestialRing.luau`: deterministic edit-time builder, reuses FirstAlignment.
- `INSTALL_LEVEL3_CELESTIAL_RING.luau`: validates markers and portal up before
  installing; archives previous Stage3 under ServerStorage.ParallaxLevel3Backups.
- `default.project.json`: builder mapping.
- `src/LevelRegistry.luau`: ID 3 metadata; existing successor logic links Level 2.
- `tests/CelestialRing.studio.luau`: installed geometry/clearance checks.
- `tests/CelestialRing.client.studio.luau`: production roll, landing and clear.
- Level 1/2 installed tests now expect the authorized three-level catalogue.
- `AGENTS.md`: current authorized content scope.

Build/sync default.project.json, then run the installer in Edit. This task used
targeted Studio MCP source writes following the Rojo mapping. Rojo build passed;
the Rojo plugin transport was not exercised. Geometry lives in the Studio template,
while the repository builder provides deterministic reconstruction. Shared mechanics,
controls, physics, UI, datastore keys and save schemas were not modified.

## Verification

- Installed Level 3 geometry checks passed: three registered levels; four connected
  deep faces; wraparound azure lane; correctly oriented portal; four colliders;
  eight corner ornaments; no required-view bridge geometry.
- Installed First Alignment and Rising Path geometry regressions passed.
- Continuous SO(3)/protocol and optical evaluator suites passed.
- Production-client Stage3 route passed twice, including final decoration:
  Begin/Update/End sphere roll, right-face landing, supported walk, server-confirmed
  clear, no jumps, teleports, injected completion or moving geometry. Hold drift
  was approximately 0.313 studs. An additional final run checks right-face support
  with a raycast and settled normal velocity.
- Production-client Level 2 traversal passed; server-confirmed clear automatically
  advanced the owner to Level 3. The Stage3 route then passed in the same session.
- Visual inspection covered front, oblique architecture and real spawn/completion views.
- All Play sessions used the production Studio memory-profile path. Temporary stage
  fixture and visual preview were removed after Stop; Studio was left in Edit.
- Existing plugin/Animation Spoofer and asset-type warning 203785492 appeared.
  No new game-script error was observed in successful runs.

## Mechanics blockers and remaining checklist

No mechanics-related blocker was observed for the intended route. The unchanged
generic goal validator is reused; this construction adds no new server orientation
restriction or ordered route evidence. Sphere automation submits production packets;
it does not simulate physical mouse/touch circular gestures.

- [ ] Native mouse/touch circular sphere gestures; physical phones/tablets in both landscapes.
- [ ] Physical gamepad and low-end rendering review.
- [ ] Two-client independent POV/gravity, avatar pass-through, Watch and consent Sync.
- [ ] Replay/menu flow and wider arbitrary-angle exploration around all four faces.
- [ ] Reopen a later Team Create cloud autosave before a release milestone.

Do not publish without a new request. Historical IDs 4–16 remain unregistered and
their saved completion records remain reserved.
