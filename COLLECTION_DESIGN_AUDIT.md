# PP-SPHERE-012 — Collection design audit

**Plan only. Singularity version 562 is officially approved and frozen. No sphere source was edited, no assets uploaded, and no cloud save or publish performed.**

[Complete 18-sphere comparison board](evidence/PP-SPHERE-012/collection-board.jpg)

The board uses the actual current production renderer source copied unchanged into an unsaved local Play client. Every row pairs the official icon with current 3D at **160px inspection, 94px desktop HUD and 84px mobile HUD** host sizes. Full Effects geometry is selected; Reduced Motion holds the reference pose and suppresses transient FX so permanent identity can be assessed. Capture scaling is separate from UI pixels. The displayed geometry is not a redesign mockup.

[1: Starter/Amber](evidence/PP-SPHERE-012/board-1.jpg) · [2: Jade/Frostbite](evidence/PP-SPHERE-012/board-2.jpg) · [3: Magma/Twin Orbit](evidence/PP-SPHERE-012/board-3.jpg) · [4: Aurora/Ocean Heart](evidence/PP-SPHERE-012/board-4.jpg) · [5: Royal Amethyst/Celestial Royal](evidence/PP-SPHERE-012/board-5.jpg) · [6: Royal Blossom/Imperial Pearl](evidence/PP-SPHERE-012/board-6.jpg) · [7: Cyber Core/Prismatic](evidence/PP-SPHERE-012/board-7.jpg) · [8: Mastermind/approved Singularity](evidence/PP-SPHERE-012/board-8.jpg) · [9: Sakura/Candy Pop](evidence/PP-SPHERE-012/board-9.jpg)

## Collection findings

Most current skins share an opaque vertex-colored shell, rounded orbital tube and shallow motif, with independent view highlights and small effect meshes. Their silhouettes are broadly recognizable, but ring profiles, complete ornament backs, saturated material contrast and large permanent motifs need the most attention. Fine decorative detail and transient sparkles cannot substitute for the defining feature at 84px. Several skins with modest triangle counts still need better art direction, while the royal/floral skins carry more geometry without matching their icon's visual richness.

Singularity sets a **craft and lifecycle benchmark**, not a required material or polygon budget. Glass, interior inertia, metallic fittings and floating accessories should be opt-in components. The audit's stills do not establish animation smoothness, load performance or physical-device GPU cost for the other skins; current motion descriptions below combine source review with the permanent-pose captures. Proposed motion remains a recommendation.

## Per-sphere recommendations

### Starter Blue — Polished solid / enamel

**Icon identity:** Cobalt-blue smooth globe, cyan ribbon, one prominent white four-point star.

**Current differences:** The body reads blue correctly, but the defining star disappears in the static 3D view; the ribbon is a rounded tube and highlights are soft.

**Material/rendering:** Opaque saturated enamel with a defined curved reflection and flat cyan crystal ribbon.

**Motion:** Body and star follow input; a restrained optional glint only. No interior frame.

**Visual/performance work:** Make the identifying star permanently visible; remove reliance on transient FX for identity. Simplify shared shell tessellation and suppress tiny FX at HUD size.

### Amber — Amber gemstone / resin cabochon

**Icon identity:** Warm honey-orange depth, broad golden reflections, gold ribbon and star-shaped node.

**Current differences:** The coarse triangular body looks like a cut orange crystal rather than the icon's smooth amber; star relief and node compete.

**Material/rendering:** Smooth amber resin/cabochon with shallow internal color depth, gold bevels and a finished star stone.

**Motion:** Slow internal light drift is optional; keep shell and star attached. Damped contents are unnecessary unless inclusions are approved.

**Visual/performance work:** Replace arbitrary facet shading with intentional amber depth; merge star bezel into ribbon, finish reverse faces and reduce redundant relief.

### Jade — Polished jade gemstone

**Icon identity:** Lush green stone, large leaf relief, mint ribbon and diamond node.

**Current differences:** Faceted green triangles and a pale white leaf replace the softer jade surface and green leaf; the node is small at 84px.

**Material/rendering:** Mostly opaque jade with authored subsurface color cues; smooth leaf relief and mint beveled jewelry.

**Motion:** Quiet leaf sheen and rare glint; keep relief attached. No floating interior.

**Visual/performance work:** Restore broad green tonal depth and legible leaf silhouette. Use few purposeful facets only on the diamond; simplify repeated leaf detail.

### Frostbite — Elemental / faceted ice

**Icon identity:** Blue crystalline body, clear large snowflake, pale icy ribbon and diamond.

**Current differences:** Identity is recognizable, but the snowflake is thin and wiry, small outboard ice chips clutter the silhouette and the ring feels rounded.

**Material/rendering:** Intentional larger ice facets, selective translucent ice accents, crisp snowflake relief and silver-blue beveled ribbon.

**Motion:** Subtle contained frost shimmer or slow color breathing; no spinning snowstorm or compulsory inertial core.

**Visual/performance work:** Give the snowflake robust branches at 84px; reduce tiny floating chips and overlapping translucent surfaces. Keep low mode's defining snowflake.

### Magma — Elemental / volcanic stone

**Icon identity:** Dark volcanic crust, bright orange branching fissures, molten ribbon and hexagonal ornament.

**Current differences:** Current fissures look like pale raised cords and the hex node is a hollow outline; the molten/crust contrast is weak.

**Material/rendering:** Opaque basalt/obsidian shell, authored hot fissure map plus minimal recessed geometry; solid dark hex stone with molten bezel.

**Motion:** Slow local heat pulses along cracks; an optional buried core only where visible through openings. Shell remains authoritative.

**Visual/performance work:** Use a small crack/energy atlas instead of many thin paths; strengthen orange-white hot centers without global bloom. Freeze pulses and remove extra embers in Low Effects.

### Twin Orbit — Polished solid / paired orbital jewelry

**Icon identity:** Indigo globe, crossing cyan and pink bands, paired jewels and white stars.

**Current differences:** The crossing bands survive, but they read as bulky tubes, the pink band hides the globe and stars are weak or absent in static views.

**Material/rendering:** Opaque glossy indigo enamel with two thin-but-broad crystal ribbons and complete paired gems.

**Motion:** Bounded phase-offset rocking can express the partnership; both bands still follow shell input. No interior lag.

**Visual/performance work:** Tune crossing clearance and band thickness at every angle; integrate both nodes, restore stable stars and share band mesh contents.

### Aurora — Elemental / auroral marble candidate

**Icon identity:** Purple-blue globe, bright green/cyan vertical curtains, lavender ribbon and pink diamond.

**Current differences:** The current cyan wave is a narrow surface belt rather than a rich auroral curtain; the ring/node are washed out.

**Material/rendering:** Saturated auroral albedo plus one or two shallow spatial curtains under a selectively translucent front; lavender jewelry.

**Motion:** Slow curtain undulation. Independent upright recovery is appropriate only if approved as contained curtains; otherwise use surface flow.

**Visual/performance work:** Prototype curtain depth against an opaque alternative before committing to glass. Limit alpha layers and preserve green/cyan contrast in Low Effects.

### Ocean Heart — Elemental / water

**Icon identity:** Deep turquoise body, bold heart, curling wave ribbon and soft aquatic highlights.

**Current differences:** The heart is a white outline with little volume; wave curls are thin angular spikes and translucent loops, less fluid than the icon.

**Material/rendering:** Translucent turquoise resin or controlled water-glass, a raised heart/cabochon and solid sculpted foam-wave rim.

**Motion:** Gentle local wave travel and restrained bubble motion; natural-up interior motion only for an explicitly approved liquid volume.

**Visual/performance work:** Replace many small curls with a few closed broad wave crests. Keep the heart and wave silhouette static in Low Effects; avoid a transparent sphere full of bubbles.

### Royal Amethyst — Royal / gemstone and gold

**Icon identity:** Purple amethyst, prominent crown emblem, gold ribbon, large diamond and lower filigree.

**Current differences:** The current floating crown changes the icon's front-emblem silhouette, while the front globe is relatively empty; filigree becomes very fine at HUD size.

**Material/rendering:** Rich polished amethyst with gold relief and a complete faceted central stone; retain useful existing royal craftsmanship.

**Motion:** Keep the established upright crown layer if retained by approval; only slight bobbing and restrained glints. No inertial galaxy-like contents.

**Visual/performance work:** Explicitly resolve crown placement during this group's review, respecting the earlier royal benchmark. Strengthen front identity and simplify fine gold relief; current geometry is among the largest.

### Celestial Royal — Royal / celestial enamel

**Icon identity:** Deep navy celestial globe, golden comet/stars, rich blue sweeps and gold star node.

**Current differences:** The comet is a broad flat gold slash with a thin blue line; cosmic depth, small star hierarchy and gold jewelry finish are reduced.

**Material/rendering:** Opaque midnight enamel with authored blue celestial depth, dimensional gold comet and star cabochon.

**Motion:** Slow contained starlight twinkle or a restrained traveling comet glint; keep primary comet attached to the shell.

**Visual/performance work:** Use one compact celestial albedo with a few raised gold features. Preserve a large permanent star; avoid rebuilding it as Singularity.

### Royal Blossom — Royal / sculpted floral gemstone

**Icon identity:** Pink globe with layered rose/petals, gold tiara motif, gold ribbon and pink diamond.

**Current differences:** A bright spiral replaces the layered rose and the tiara floats above the body; the flower reads less clearly at HUD size.

**Material/rendering:** Rose-quartz/enamel body, closed layered pink petals and polished gold fittings.

**Motion:** Very slight petal/tiara float if the icon silhouette permits; occasional soft glint. No automatic interior lag.

**Visual/performance work:** Author a recognizable broad rose with three to five petal tiers, not a luminous spiral. Consolidate high-cost floral/accessory geometry; keep one static rose in Low Effects.

### Imperial Pearl — Royal / pearlescent solid

**Icon identity:** Cream pearl with lavender-pink sheen, sweeping gold filigree, star motifs and diamond node.

**Current differences:** The body is largely lavender rather than creamy pearl; sparse thin gold curls do not match the full ornamental coverage.

**Material/rendering:** Opaque pearlescent enamel with authored view-relative iridescent tint and broad gold relief; polished jewel.

**Motion:** Slow view-dependent sheen, with static attached filigree. No internal swirling contents.

**Visual/performance work:** Restore the ivory highlight/pearl hierarchy; widen key gold shapes at 84px and share gold profiles rather than adding many fine strokes.

### Cyber Core — Mechanical / energy chassis

**Icon identity:** Dark technological shell, angular cyan circuitry, circular core and hexagonal mechanical node.

**Current differences:** The circuitry looks like radial spokes instead of angular traces; the central disk and hollow hex ornament lack mechanical depth.

**Material/rendering:** Opaque dark coated metal/enamel, recessed cyan light channels, layered core and a closed mechanical hex bezel.

**Motion:** Slow sequenced trace pulses and a small internal rotor only behind a defined window; no whole-interior upright return.

**Visual/performance work:** Use an authored circuit atlas plus a few depth-bearing panels. Replace spoke geometry and floating circuit debris; Low Effects keeps cyan identity with static emission cues.

### Prismatic — Faceted gemstone / crystal

**Icon identity:** Rainbow crystal with purposeful large facets, radiant central star, iridescent ribbon and diamond.

**Current differences:** The current triangular rainbow mosaic is recognizable but comparatively flat/noisy; the white star and ring lose the icon's spectral depth.

**Material/rendering:** Purposefully authored faceted crystal with vertex colors or a small albedo/normal set; selective transmission rather than a clear outer marble.

**Motion:** View-dependent hue shifts and occasional facet glints, not continuous rainbow spinning. No interior lag.

**Visual/performance work:** Design the facet layout and color clusters around HUD readability. Share gem profiles; retain a static spectral star without needing bright external FX.

### Mastermind — Cosmic resin / symbolic relief

**Icon identity:** Purple cosmic sphere, head-profile silhouette, atom-like orbit around a bright star, lavender band and star node.

**Current differences:** The head outline is stair-stepped and the atom becomes a sparse oval; the rich cosmic field is missing.

**Material/rendering:** Polished violet cosmic resin/enamel, clean head-profile relief and a spatial atom/star assembly; selective transparency is optional.

**Motion:** A slow atom orbit is appropriate. If contained, its assembly may use damped upright recovery; the head outline should remain attached.

**Visual/performance work:** Prioritize clean profile and central star at 84px. Use few real orbital paths and a compact starfield map; do not introduce a black hole or duplicate Singularity.

### Singularity — Approved midnight-violet glass / contained singularity

**Icon identity:** Black hole and violet-white accretion, four-point depth stars, polished glass, lavender ribbon and dark circular gemstone.

**Current differences:** Approved version 562 is the reference. Authored reflections and edge-on/occlusion limits remain, but are not redesign requests.

**Material/rendering:** Keep the accepted hybrid textured spatial volume and finished jewelry exactly.

**Motion:** Keep immediate shell, damped recovering interior, slow energy swirl and attached subtly moving orbit.

**Visual/performance work:** Freeze this skin. Reuse its ownership boundaries, loading safeguards and measured Full/Low geometry approach without changing its approved appearance.

### Sakura — Botanical / warm translucent resin

**Icon identity:** Peach-orange-pink globe, multiple cherry blossoms, fine branch/leaf cues and pink-peach floral ribbon.

**Current differences:** The current one bright flat flower and thin branch do not express the icon's layered blossom cluster; the orbit looks generic.

**Material/rendering:** Warm resin/cabochon with closed five-petal blossoms and a few branch accents; a selective interior blossom arrangement may be explored.

**Motion:** Slow minimal petal drift inside a contained arrangement if approved; otherwise keep blossoms attached and use only soft glints.

**Visual/performance work:** Make one hero blossom and two supporting blossoms legible at HUD size. Replace tiny scattered petals with closed shared flower geometry; restrict transparency and discard invisible veins.

### Candy Pop — Polished solid / confection

**Icon identity:** Bright pastel candy swirl, thick glossy pink icing, cyan-lavender waves, sprinkles and star-shaped candy node.

**Current differences:** The current swirl is a raised pastel spiral on a simpler globe; icing/wave richness and the node's star shape are weakened.

**Material/rendering:** Opaque glossy sugar/enamel, smooth broad swirl relief, dimensional icing and a finished star candy.

**Motion:** An occasional traveling shine or tiny slow candy accent is sufficient; the main swirl should not spin independently.

**Visual/performance work:** Use an authored swirl/icing map plus a few closed raised features. Preserve bright color separation, replace the jewel-like node with the icon's star silhouette, and reduce small floating sweets.

## Proposed implementation order and review groups

| Order | Group | Members | First review and dependency |
| --- | --- | --- | --- |
| 0 | Frozen reference | Singularity | No changes; compare approved 562 at every later gate. |
| 1 | Solid and gemstone foundations | Starter Blue, Amber, Jade, Prismatic | Review Starter + Amber first: permanent identity, polished highlight, solid vs cabochon vs cut-crystal material, complete ribbon/gem finish. Then Jade and Prismatic. |
| 2 | Elemental | Frostbite, Magma, Ocean Heart, Aurora | Review Frostbite + Magma as contrasting ice/stone pilots. Then water and aurora; approve selective transparency before adding interior layers. |
| 3 | Royal | Royal Amethyst, Celestial Royal, Imperial Pearl, Royal Blossom | Review crown placement and gold/pearl language first. Build on existing royal work, with no automatic move to glass or replacement of previously accepted crown behavior. |
| 4 | Mechanical and symbolic cosmic | Cyber Core, Mastermind, Twin Orbit | Review Cyber's angular circuit/core hierarchy, then Mastermind's profile/atom and Twin Orbit's connected jewelry. Reuse completed solid-material and jewelry components. |
| 5 | Botanical and playful | Sakura, Candy Pop | Review Sakura's cluster and Candy's swirl/icing at HUD size before adding microscopic petals/sprinkles. Reuse floral, relief and star-candy primitives. |

Each pilot needs official/current/proposed comparisons, front/back/edge views, actual HUD and collection preview, full rotation, Full/Low/Reduced Motion and failure/loading checks before the rest of its group. Do not implement the whole collection from this document without approval. Rank order reflects shared dependency and visual clarity, not entitlement tier or price.

## Reusable rendering components to approve

1. **Material presentation profiles:** saturated enamel, cabochon/jade, faceted crystal/ice, pearl, dark coated metal and controlled glass. Share projection and viewport lighting policy, but permit skin-specific tint/reflection response.
2. **Jewelry authoring:** flat/beveled ribbon profiles with optional center strip, closed front/back bezels, solid stones and deliberate ribbon termination. Share mesh contents and angular resolution; preserve each icon's star, diamond, flower, hex or circular node.
3. **Permanent identity relief:** clean star, leaf, snowflake, rose, heart, circuitry and head-profile silhouettes. Keep these attached to the body and visible in Low Effects/Reduced Motion.
4. **Optional EncapsulatedInterior:** reuse the existing bounded axis-angle spring for genuinely spatial contained contents only. Candidates are an approved auroral curtain, botanical contents or Mastermind atom; not crowns, enamel stars, stone crust or ordinary facets.
5. **Small local animation channels:** view-relative gloss, shell-bound relief, optional upright accessory, bounded orbital wobble and low-frequency local energy. Independent phases need clear ownership; identity must survive when all ambient motion stops.
6. **Asset readiness/cache/fallback:** preserve asynchronous staged mounting, previous-renderer retention, latest-request cancellation, bounded retries, shared templates and four inactive entries. Keep raw-image readiness distinct from processed SurfaceAppearance-pack readiness.
7. **Real Low Effects alternatives:** simplify geometry and remove nonessential alpha layers/FX, while retaining the identifying motif and ornament. Reduced Motion controls movement independently; neither preference should erase the skin's identity.
8. **Shared evaluation rig:** matched camera/projection, 160px inspection, 94/84px hosts, preview sizes, bright/dark contrasts, all-axis bounds and complete rear/side finishes. Reuse engine captures, not concept mockups, for approval.

## Geometry evidence and performance priorities

Counts below are visible authored mesh triangles/parts in the fixed Full Effects, Reduced Motion audit pose. Transient hidden FX and resident cached/alternative geometry are excluded. They are not draw calls or device timings.

| Sphere | Visible triangles | Visible parts |
| --- | ---: | ---: |
| Starter Blue | 4,544 | 4 |
| Amber | 3,304 | 5 |
| Jade | 3,760 | 6 |
| Frostbite | 3,880 | 6 |
| Magma | 6,500 | 6 |
| Twin Orbit | 5,920 | 6 |
| Aurora | 7,160 | 5 |
| Ocean Heart | 7,220 | 6 |
| Royal Amethyst | 11,156 | 9 |
| Celestial Royal | 5,648 | 6 |
| Royal Blossom | 10,876 | 6 |
| Imperial Pearl | 5,864 | 5 |
| Cyber Core | 6,620 | 6 |
| Prismatic | 3,112 | 5 |
| Mastermind | 5,912 | 6 |
| Singularity | 8,320 | 10 |
| Sakura | 8,060 | 6 |
| Candy Pop | 6,796 | 6 |

Prioritize Royal Amethyst (11,156), Royal Blossom (10,876), Sakura (8,060) and Ocean Heart's small curl geometry for authoring-efficiency review. Do not lower triangles by flattening important petals, facets or jewelry backs. Conversely, Prismatic's 3,112 triangles show why low count alone does not guarantee a premium material. Singularity remains exactly 8,320 visible Full / 5,072 Low triangles, with 12 resident mesh parts as approved.

Future texture candidates should be compared at actual HUD and preview sizes before upload: typically evaluate 256/512/768, use atlases where they reduce state/material cost, and retain high resolution only where it visibly helps. Do not assume one 512px texture replaces all useful geometry. Avoid layered alpha shells for opaque materials; consolidate small effects, cap ambient updates and measure per-group CPU, GPU fill, draw work, cold/warm loading and cache release on actual devices. Proposed budgets are hypotheses until a pilot is measured.

## Preservation and approval gate

The main development Studio stayed in Edit. Only unchanged module snapshots and temporary board instances were created in the separate local Play session, which was stopped afterward. Fourteen audited main renderer/catalogue dependencies still match their pre-audit source hashes. Existing ownership keys, thresholds, pass mappings, artwork and other game systems were not touched. Version **562** remains the approved saved reference; no new cloud version or publish was requested or performed.

[Geometry data](evidence/PP-SPHERE-012/geometry.json) · [Source preservation](evidence/PP-SPHERE-012/source-preservation.json) · [Temporary board script](evidence/PP-SPHERE-012/board.client.luau)

Approval is requested for the classification, group order and pilot scope above. Implementation, new texture generation/uploads and any other sphere redesign remain pending that approval.
