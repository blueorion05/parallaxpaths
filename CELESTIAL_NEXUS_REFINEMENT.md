# PP-LOBBY-FIX-001 — The Celestial Nexus refinement

Saved to the main development place as version **377** on 30 November 2026. Unpublished. Manual Studio persistence is restored and ephemeral fixtures are removed. The prior lobby is retained in `ServerStorage.PP_LOBBY_FIX001_Recovery` with development-save reference368.

The ten surfaces now have distinct social identities: Crown Court, Moonwake Salon, Aurora Conservatory, Astral Archive, Sovereign Balcony, Prism Garden, Solstice Terrace, Starlight Promenade, Wisteria Gallery and Chartmaker’s Rest. Upholstered furniture, gold piping, rugs, branched sculptural trees, flowers, cascading foliage, an orrery, books and a telescope replace repeated generic arrangements. Framed navy/gold signboards use local surface orientation, vector icons and clear title/subtitle hierarchy. Continue shows the player's playable destination through the existing client state.

## Implementation

- `src/CelestialNexus.luau`: version2 architecture, recessed panels, column/window ornament and module assembly. Exact enclosure, canonical Gateway and Continue trigger preserved.
- `src/NexusInterior.luau`: ten areas,24 seated places, three optional recreational courses. Final model1507 BaseParts,120 colliders and174 cosmetic sphere meshes. Cosmetic geometry remains noncolliding.
- `src/NexusSignage.luau`: reusable dimensional signboards, vector icons and typography.
- `src/NexusPresentation.luau`: local prompt presentation and three distance/quality-limited shadowless accent lights.
- `src/SocialSeating.luau`: server occupancy, proximity, movement, gravity, animation and exit-clearance validation; lifecycle cleanup and native interaction prompts.
- `src/continuous/Physics.luau`: smooth constraints on the existing character body for sitting and reserved standing exits. No seating root CFrame writes, anchoring or gravity/frame reset. Collision is restored after the body reaches a clear standing apron.
- `src/continuous/Visibility.luau`: explicit occupied-furniture reference prevents that furniture from fading through the seated avatar. Other obstruction handling remains active.
- `src/GravityAnimation.client.luau`: retains the replicated avatar sit clip while suppressing locomotion during seating.
- `src/ServerMain.server.luau`: seating integration, jump exit and standing requirements before Watch/Guide.
- `src/ClientMain.client.luau`: seated gesture suppression and architectural Continue destination lettering.
- `src/Presentation.luau`, `default.project.json`: module lifecycle and source mapping.
- `AGENTS.md`: current implementation contract and saved version.

No level builders, registry, scoring, receipts, purchases or persistence schemas were changed for this refinement. All11 modified runtime sources were checksum-matched between repository and Studio. Rojo build and `git diff --check` passed.

## Actual gameplay verification

Native E interaction seated the avatar on the floor royal sofa and armchair, sideways Aurora bench, ceiling Moonwake bench and final sideways Wisteria bench. The existing R15 sit animation2506281703 reached weight1. Space and repeated interaction stood successfully, restoring spherical-body collision and the prior gravity frame. Measured seated displacement per sample was at most0.200043studs, with speed approximately6studs/second.

The two-client suite passed27 checks. These include simultaneous independent seats and views, peer seated animation on floor/wall/ceiling, exclusive occupancy, occupied furniture visibility, jump exits, sideways prompt exit, seated Watch rejection followed by standing Watch, standing Guide consent and Owner/Driver behavior, seated death/respawn, level selection cleanup, a friend remaining in the lobby and no IQ grants. These were actual Studio clients using native seat interaction, not a seating RPC.

A production-input jump physically landed on the diagonal-wall constellation course's StarLanding1. A full physical Level9 replay crossed all four hazards, crest and optical path, completed through the server and returned to Nexus context0. Continue then displayed Level9 / The Forbidden Causeway.

After the final Wisteria layout, native E seating again produced health100, up+X and animation weight1. Replacing that occupied character restored healthy floor spawn and body collision with no seating constraints on the new character. All24 standing aprons were geometrically clear at both tested body heights2.7 and3.2.

The preservation audit matched the original16 enclosure parts,274 canonical Gateway parts and Continue trigger, and passed1088 enclosure rays. All nine playable templates retained descendant counts509,583,1056,1120,1740,1308,741,710,1252. This refinement did not repeat physical traversal of all ten surfaces; their enclosure geometry is identical to PP-LOBBY-001, with current actual floor, wall, diagonal-wall and ceiling use verified.

## Visual evidence

- [Floor royal seating](evidence/PP-LOBBY-FIX-001/floor-seating.jpg)
- [Sideways conservatory seating](evidence/PP-LOBBY-FIX-001/wall-seating.jpg)
- [Ceiling salon seating](evidence/PP-LOBBY-FIX-001/ceiling-seating.jpg)
- [Final Wisteria tea garden seating](evidence/PP-LOBBY-FIX-001/wisteria-seating.jpg)
- [Machine-readable verification and file list](evidence/PP-LOBBY-FIX-001/verification.json)
- [Two-client results](evidence/PP-LOBBY-FIX-001/two-client-seating.json)

## Rendering comparison and limits

A matched spawn view sampled180 frames per previous/refined lobby at the same automatic quality, FOV and avatar view. The previous lobby used33 nonshadow draw calls and34823 triangles; the refined view used37 calls and33107 triangles. Mean frame times were66.6624/66.65655ms, p9568.1382/68.3272ms. The background Studio viewport was capped near15Hz, so those times do not establish mobile or uncapped GPU performance. The final four small Wisteria tea props are outside that comparison view. Lighting is limited to three additional shadowless local accents within55studs and above minimum quality; static decoration remains visible at low quality.

Physical phone/tablet/gamepad validation and uncapped device profiling remain outstanding. Sitting/replication used the present R15 avatar; unusual rigs/scales are not exhaustively tested. Seating fails closed for missing sit animation or blocked exits. All24 anchor/exit structures passed clearance checks, but not every individual slot was manually occupied. Stand before Watch/Guide; the sphere cannot manipulate gravity while seated. No assets were uploaded and nothing was published.
