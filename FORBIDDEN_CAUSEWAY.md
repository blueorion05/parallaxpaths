# PP-LV09-BUILD-001 — The Forbidden Causeway

Current visual refinement: see [PP-LV09-FIX-001](FORBIDDEN_CAUSEWAY_REFINEMENT.md)
for the reusable molten hazard style and lens-aware canonical gateway effects.
The construction and357 validation record below remains historical evidence.

Built 29 November 2026 in main development place **127176765363804**.
Saved to Roblox as development version **357**, after fixture cleanup and source
synchronization checks. **Not published. Do not publish.**
Only Level 9 is newly registered; IDs 10–16 remain reserved.

## Construction

The supplied image is the primary visual reference: warm limestone and sandstone,
azure slate paving, gold edges and matching diamond inlays, broken columns,
banners, vines, suspended foundations and distant cloud ruins. There is no new
golden object sphere or tutorial overlay. The destination is open and uses the
unmodified canonical **Parallax Gateway V2** with its existing client effects.

The lower causeway has three fixed, two-stud-deep corrupted strips at local
Z −48/−24/0. The full-width contact regions are flush with the floor; the dark
basalt surface and red-orange crack/edge artwork are separate noncolliding
decoration. Twenty-two-stud clear intervals provide generous recovery/run-up
space. The safe causeway is twenty studs wide. Initial spawn is on a separate
broad terrace before the first strip.

The pathway continues onto the front of a perpendicular sandstone wall. The
intended wall gravity is local −Z up; a fourth strip crosses the wall at Y22.
The wall and landing are open. A fixed 45-degree crest bevel connects the wall
to the upper landing, allowing supported diagonal-gravity rebasing before
returning to floor gravity. It avoids a fragile airborne flip over a square lip.

Two stationary upper walkway fragments have an approximately 21.54-stud diagonal
gap, with endpoints differing by eight studs in X and twenty in Z. Both fragments
are physically oriented along this axis: optical landmarks coincide with their
actual gold pathway cut edges. The existing geometry-derived optical evaluator,
private collision mask and bridge-crossing evidence activate a single shared-
system optical deck for the aligned player. The fragments never move. The
ordinary jump range is insufficient to cross the inactive gap.

The goal is offset twelve studs from spawn and elevated forty-three studs, with
approximately 171 studs of forward separation. The intervening solid wall and
offset buttresses discourage a direct spawn-to-goal route. Existing movement,
supported-goal and optical crossing checks remain authoritative; no object-angle
gate or mandatory hazard-jump counter excludes legitimate gravity alternatives.

## Reusable hazard service

Inspection found only the existing `FallZone.Touched` death callback, with no
reusable arbitrary-gravity hazard detector. `src/HazardService.luau` therefore
compiles anchored box Parts with `ParallaxHazard=true` once per loaded room.
`ServerMain` samples the actual production `ParallaxGravityBody` at every server
PreSimulation step. It checks the sphere's complete segment between samples
against each oriented hazard box, with a 0.035-stud contact allowance.

The geometric test minimizes squared sphere/box distance exactly over the
piecewise quadratic intervals of that segment. It catches initial overlap and
fast crossings without relying on `Touched`, world Y, visible limbs, client hit
reports or expanded-box corner approximations. The previous sample is fenced by
body and stage identity, so respawn/entry does not sweep a teleport across hazards.
The existing Humanoid health/death/respawn lifecycle handles a confirmed hit.
Rooms without hazards and the context-0 waiting platform skip the detector.

Future builders can mark additional stationary boxes with the same attribute.
No remote, new movement mechanic, timer or moving obstacle is added. Four sparse
emitters total twelve embers per second; there are no per-hazard frame loops,
dynamic lights or new uploaded assets. Corruption uses red-orange basalt/cracks,
separate from the canonical white/gold gateway.

## Verification

- Installed Level 9 geometry, four hazard regions, stationary parts, actual cut-
  edge landmarks, V2 gateway and fail-closed missing paid hints pass contracts.
- Twenty geometric hazard checks cover normal, sideways, inverted and diagonal
  frames: overlap, normal falls, fast tangent crossings, clear jumps and safe
  corners. Four independent physical rigs using the production gravity assembly
  also fell into hazards and reached Health0 in all four orientations.
- A real player walking onto the first strip died and respawned through the
  existing lifecycle. The final single-player route completed three floor jumps
  and the sideways jump, crossed the supported crest, aligned and traversed the
  optical deck, received server-confirmed Level9 completion and transferred to
  the existing context0 waiting platform. Measured jump rises were about
  5.55–5.59 studs. Turning away disabled the optical bridge; realigning restored it.
- This automation uses validated production movement/jump/sphere packets and
  actual server physics. It does not teleport the player, assign velocity,
  inject completion or modify progression/support evidence. Fixture iterations
  corrected a gravity sign, replicated-position overshoot/reversal, and landing
  tolerances; the final geometry also uses narrower flush hazard regions.
- Installed-content regressions for Levels1–8 and Gateway V2 pass, including
  Level7's 138 aligned-floor samples and Level8's 221 staircase sweep poses.
- Studio persistence contracts pass with an isolated fake store. Actual Studio
  command-handler calls accepted `level 9`, set the no-reward target flag,
  reported status and resumed normal progression. `save` correctly refused an
  Ephemeral fixture. No default Manual record was reset or written by testing.
- Level8's client/multiplayer fixtures now expect successor Level9; its geometry
  contract accepts an extended catalogue. Production progression code is unchanged.

The final two-player run passed all seven checks: fresh inactive private bridges;
walking hazard death/respawn for A; B retaining health, frame and IQ; A's active
optical mask1 while B retained mask0; A's full physical clear and waiting transfer;
B retaining Level9 and its score; then B's independent full physical clear and
waiting transfer. Both crossed all four hazards. These tests use only ephemeral
profiles. An initial fixture assumed a fixed spawn offset and was corrected for
the existing per-player spawn spacing. A later repeated route exposed delayed
replicated positions; the final fixture uses a test-only server position probe.
These fixture corrections do not change game movement or networking.

Rojo build and Git whitespace checks pass. Final Stage9 has1159 descendants,
including1134 stationary Parts. Runtime source synchronization used focused Studio
writes matching the Rojo mapping; Rojo plugin transport was not separately tested.

## Preservation and limits

Levels1–8 retain installed descendant counts **509/583/1056/1120/1740/1308/741/710**
from the beginning of this task. Their installed geometry/builders were not
rewritten. Gravity, sphere gestures, camera modules, object control, audio,
gateway source, commerce, scoring, save schemas, developer command implementation
and authored paid hints are unchanged. The only shared server addition compiles
and samples the hazard service. The repository already contained unrelated dirty
changes; they are preserved.

Desktop automation and screenshots do not establish physical touch/gamepad feel,
low-end GPU performance, latency extremes or subjective audio/comfort. A complete
native-input human playthrough remains advisable. Audio was not redesigned or
subjectively certified in this task. New Level9 paid hints remain unavailable
until separately verified authored tiers exist.

## Files and evidence

New content/service: `src/levels/ForbiddenCauseway.luau`, `src/HazardService.luau`,
`INSTALL_LEVEL9_FORBIDDEN_CAUSEWAY.luau`. Integration: `src/LevelRegistry.luau`,
`src/ServerMain.server.luau`, `default.project.json`.

QA: `tests/ForbiddenCauseway.studio.luau`,
`tests/ForbiddenCauseway.client.studio.luau`,
`tests/ForbiddenCausewayMultiplayer.server.luau`,
`tests/HazardPhysical.server.studio.luau`, and the three updated Level8 fixtures.
Documentation: `AGENTS.md` and `FORBIDDEN_CAUSEWAY.md`.

Evidence: [final overview](evidence/PP-LV09-BUILD-001/overview.png),
[actual sideways clear](evidence/PP-LV09-BUILD-001/sideways-clear.png),
[actual optical alignment](evidence/PP-LV09-BUILD-001/optical-aligned.png),
and [verification records](evidence/PP-LV09-BUILD-001/verification.json).
The overview hides the preview optical deck to show the true disconnected gap;
the in-game alignment image shows the server-authorized private deck.

The installer is Studio/Edit/place guarded and refuses to overwrite Stage9.
Previous shared server/registry source is retained in
`ServerStorage.PP_LV09_BUILD001_Recovery`. Use `/pp level 9` for personal no-grant
testing and `/pp resume` afterward. Keep Manual mode enabled. Remove test runners,
RPC, preview models and result/test attributes before saving. Do not publish.

Final saved-state inspection found nine templates, no task QA runners/RPC/preview
models, and only `ParallaxStudioProfile="Manual"` in ServerStorage attributes.
The four changed/new runtime sources matched the repository after line-ending
normalization. The place save tool confirmed TeamCreate/Saved/version357.
