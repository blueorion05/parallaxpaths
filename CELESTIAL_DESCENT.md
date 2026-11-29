# PP-LV06-BUILD-001 — The Celestial Descent

Built on 29 November 2026 in development place **127176765363804**, universe
10772215833. **Development version 290 saved, not published.** Levels 1–5 retain their existing templates, source
and metadata. IDs 7–16 and historical save records remain reserved.

## Construction and route

`src/levels/CelestialDescent.luau` deterministically builds Stage6 from static
native Parts, using the supplied image as the architectural reference. It has
four primary structures: a high starting island, an 88-stud vertical monolith,
a broad lower transfer terrace and a roofed destination monument. Azure slate
tiles, golden borders and diamonds identify the landing faces. Limestone and
sandstone masonry, pilasters, an azure pavilion crown, banners, hanging vines,
distant floating ruins and the existing First Alignment portal complete the
Celestial Ruins palette. This is a Part-built interpretation of the reference.

All coordinates below are template-local; the runtime supplies the room offset.

1. Start near **(-46, 55, -24)**. Release gravity toward **+X** to land on the
   west face of the monolith at X=-12. Its landing face is 88 high and 48 deep.
2. Walk down that face to approximately **(-15, 8, -14)**. Release normal
   downward gravity to land on the transfer terrace, whose top is Y=-8.
3. Walk around the monolith's forward edge via **(-18, -5, 14)**, then across
   to **(20, -5, 14)**. The terrace is 64×48; diamonds mark the broad turn.
4. Release gravity toward **+Z**. The 16-stud-wide recessed entrance admits the
   fall, and the destination's back wall catches it. Restore floor gravity,
   walk back to **(20, -5, 54)**, then left toward **(0, -5, 54)** and forward
   to the portal at Z=59.

Each transfer uses a complete sphere gesture while supported, then a passive
fall to a broad surface. No jumps or precise midair sphere correction are
required. The shell's roof, side walls, front screen, entrance overhang and
interior baffle provide physical shortcut protection. There is no prescribed
orientation sequence, new route gate or completion injection: legitimate
alternative solutions remain subject to the existing movement/goal validation.
No optical bridges, moving objects or new mechanics were introduced.

The room has 13 solid architectural parts and 1,054 total descendants. Decorative
parts are anchored, noncolliding, nonqueryable and nontouchable. Levels 1–5
retain their previous descendant counts: 253 / 321 / 794 / 862 / 1,486.

## Integration

- `src/LevelRegistry.luau` appends Level6 with the existing follow-camera mode.
  The prior five entries are unchanged. Existing successor discovery makes
  Level5 advance to Level6, then Level6 to the unnumbered waiting platform.
- `default.project.json` maps the new builder. `INSTALL_LEVEL6_CELESTIAL_DESCENT.luau`
  validates the model and registry before installation and archives earlier
  Stage6 drafts. It never replaces Stage1–Stage5.
- Source was synchronized by targeted Studio MCP Source writes according to
  the Rojo mapping; `rojo build` passed. The Rojo plugin transport was not used.
- No shared camera, sphere, gravity, traversal, physics, rewards, save schema,
  commerce or production settings were changed. Level6 uses the existing reward
  defaults (20–100 IQ, mastery 60s, standard 180s); these were not retuned.
- Previous registry source is retained in `ServerStorage.PP_LV06_SourceRecovery`;
  iteration geometry is retained in `ParallaxLevel6Backups`. The deterministic
  builder is also the repository recovery source.

## Actual Studio verification

- Two uninterrupted, unboosted intended-route runs cleared in **25.60s** and
  **24.77s**, using production Sphere/GravityMove remotes and real Roblox physics.
  The second used spawn Z=-32, wall descent Y=18/Z=-22 and entrance X=16,
  confirming broad landing tolerance rather than one exact trajectory.
- Additional camera-inspection traversals also cleared. Their elapsed times
  include deliberate observation pauses and are not timing benchmarks.
- After the final decorative roof, masonry and banner changes, the installed
  model passed the entire route again in **25.01s**, including safe waiting arrival.
- Every successful run received server-confirmed completion, then reached the
  safe waiting spawn with `leaderstats.Level=0`. Level6 completion remained in
  the memory profile; zero appeared in neither registered levels nor clears.
- A full physical Level5 replay crossed both optical spans, traversed the
  observatory and cleared on the server, then automatically spawned at Level6.
- Installed Level6 checks passed **24 landing rays** and **83 blocked direct
  shortcut rays**, sampling the starting footprint, goal volume, exterior,
  roof and underside. These are focused checks, not an exhaustive proof over
  arbitrary gravity trajectories.
- A direct gravity aim from spawn toward the goal did not complete the level.
  One run recovered automatically; another flew away from the goal. A distinct
  normal Return to Start request then reset the attempt successfully. This
  does not establish which obstacle stopped every possible physical shortcut.
- Levels 1–5 installed geometry/optical checks passed. Tutorial/save checks
  passed with historical records preserved. Shared continuous SO(3)/protocol
  and optical evaluator suites passed.
- Visual inspection covered the starting landing face, monolith traversal,
  transfer terrace, destination exterior, normal portal approach and actual
  waiting arrival. Architecture remained stationary throughout route runs.
- Existing Assistant plugin/Animation Spoofer warnings and the old asset-type
  warning for 203785492 remained. No new game runtime exception was observed.

An initial route script walked diagonally into the monolith base. The platform
was widened and its turn marked before successful runs. A waiting-spawn check
also ran before replication; it now waits for the StartPad before asserting.
Catalogue-count and latest-level expectations in the existing focused tests
were updated for six playable levels.

## Mechanics limitation and remaining checks

**Angle-dependent enclosed-camera obstruction remains.** The normal approach
can see the avatar and golden portal, but some sphere yaw angles inside the
recess can retract the existing camera into a close-up or leave portal masonry
across the view. This is a shared camera/presentation limitation observed during
automation, separate from successful physics and server completion. Shared
mechanics were not modified. Native-input camera QA is required before release;
the build should not be treated as fully device-validated.

- [ ] Full visually guided native mouse, touch and gamepad playthroughs.
- [ ] Physical phones/tablets in both landscape orientations; physical gamepad.
- [ ] Two-client independent POV/gravity, Watch and consent-based Sync.
- [ ] Wider arbitrary-angle shortcut exploration and off-axis portal camera QA.
- [ ] Cloud-version reopen and full release audit.

All Play sessions used the existing memory-profile path. Temporary fixture
attributes and previews were removed. No live player records, purchases,
publication or shared-mechanics changes were used.

Machine-readable route evidence and architecture screenshots are in
`evidence/PP-LV06-BUILD-001/`. The final installed route result is
`final-installed-route.json`; earlier iteration evidence is labeled separately.

## Re-run checklist

1. Synchronize the mapped builder and registry; run the Level6 installer in Edit.
2. Run `tests/CelestialDescent.studio.luau` and the existing Level1–5 content suites.
3. Set `ServerStorage.ParallaxTestStage=6`, Play, and run
   `tests/CelestialDescent.client.studio.luau` on Client. Repeat with wider
   supported positions as documented above.
4. In a fresh Level6 attempt, run `tests/CelestialDescentNegative.client.studio.luau`.
5. Replay Level5 with `tests/SealedObservatory.client.studio.luau` to verify its
   successor. `tests/HybridCameraRoute.client.studio.luau` now expects Level6 too.
6. Stop, remove `ParallaxTestStage` and any previews, then save development only.

Do not publish or build further levels without a new request.
