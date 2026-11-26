# PP-LV02-BUILD-001 — The Rising Path

Built 27 November 2026 in main development place 127176765363804, universe
10772215833. Installed in Edit using targeted Studio MCP source synchronization
following default.project.json. No publish performed. Team Create owns autosaving;
a later cloud version was not reopened or verified. Level 1 is preserved.

## Construction

One connected sandstone L: a 30 × 40 stud horizontal platform, four studs thick,
and a 30 × 40 stud perpendicular wall, also four studs thick. The inside corner
meets at world Y=0, Z=4. The azure lane is 14 studs wide; the full 30-stud surface
is walkable. The two structural parts are the only colliders. There are no gaps,
additional obstacles, bridges or required jumps.

Spawn is at Z=-25. Walk toward the wall, stop near Z=0, rotate vertically by
90 degrees and release, then walk upward toward Y=31. Wall-relative up is -Z.
The portal's opening faces -Y toward the approaching walker, with its columns
extending outward from the wall. Nine studs of wall remain beyond the goal.
The portal's orientation deliberately differs from the upright-world artwork.

Reuses Level 1's native sandstone, limestone and slate material textures, palette,
gold trim, diamond insignias, portal architecture, banners, columns, distant ruins,
cloud meshes and vines. Uses the identical per-player environment configuration.
Level 2's fixed camera orbit frames the whole structure and follows rotation
through existing camera settings. No gameplay system or shared UI was modified.

## Files and installation

- `src/levels/RisingPath.luau`: deterministic builder; imports Level 1's builder
  to reuse decorative architecture. Keep both mapped builder modules installed.
- `INSTALL_LEVEL2_RISING_PATH.luau`: Edit installer; validates markers/orientation
  and archives any previous Stage2 under ServerStorage.ParallaxLevel2Backups.
- `default.project.json`: adds the builder mapping.
- `src/LevelRegistry.luau`: registers ID 2, camera and tutorial/environment metadata.
  Existing saves, stable IDs and progression schema are preserved; IDs 3–16 remain
  absent. Existing successor logic now makes Level 2 follow Level 1.
- `tests/RisingPath.studio.luau` and `tests/RisingPath.client.studio.luau`: installed
  geometry and production traversal checks. FirstAlignment's installed test now
  expects the authorized two-level catalogue.
- `AGENTS.md`: records the new authorized scope.

Sync the Rojo project, then run the installer in Edit. Rojo build contains the
scripts/builders, not automatically installed Studio geometry. Studio MCP writes
were used for this installation; the Rojo plugin transport was not exercised.

## Verification

- Rojo build and Git whitespace check passed.
- Installed content test passed: only IDs 1/2; flush corner; generous clearance;
  correct portal up/approach direction; anchored geometry; exactly two colliders.
- Level 1 installed-template regression and the continuous SO(3)/protocol and
  optical evaluator suites passed against the installed production modules.
- Real production-client traversal passed repeatedly, including final geometry
  and camera: spawn to wall, sphere Begin/Update/End with vertical 90-degree
  rotation, wall landing, supported walk to server-confirmed completion. No jumps,
  teleports, injected completion or server progression mutation. Stationary hold
  drift was about 0.320 studs in the final run. Geometry remained stationary.
- All Play sessions used Studio memory profiles and a temporary Stage2 fixture.
  Fixture removed after Stop. No purchases or live profile writes were tested.
- Visual checks inspected the starting view, wall-relative portal and full L.
  Camera cropping and coplanar azure surface flicker were corrected.

The automated client test submits production sphere/movement remotes; it does not
simulate native pointer/touch gestures. Stop/restart or respawn after direct sphere
packet tests before using the navigator, to renew its protocol epoch.

## Mechanics-related blockers and remaining checks

No mechanics blocker was observed for the intended traversal. Existing continuous
gravity successfully transfers the avatar from the floor to the wall. Generic
non-optical goal validation is reused unchanged; this level adds no ordered route
evidence or new surface/orientation enforcement to that shared validator.

Pending manual checks: native mouse/touch vertical sphere gestures, physical phones
and tablets in both landscape orientations, gamepad, low-end rendering, Level 1
clear/auto-advance/Level 2 replay flow, two-client independent gravity/POV and consent
Sync. Reopen a later cloud autosave before a release milestone. Do not publish.
Studio emitted existing plugin/Animation Spoofer messages and asset-type warning
203785492; no new game-script error was observed in the successful traversal runs.
