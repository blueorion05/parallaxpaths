# PP-SPHERE-003 — Official sphere collection

Saved to main development place **127176765363804**, universe **10772215833**, as **cloud version 454**, **unpublished**. Studio is stopped in Edit mode, the default viewport is restored, and `ServerStorage.ParallaxStudioProfile` is **Manual**. No ephemeral fixtures remain. All **115 Rojo-mapped runtime sources** match Studio after newline normalization. Prior seating, HUD and recovery working changes were preserved.

## Catalogue and ownership

The official collection contains 18 entries. Seven legacy definitions remain valid, giving 25 stable ownership keys. The collection displays official entries and previously owned legacy entries.

| Sphere | Actual acquisition | Description |
|---|---|---|
| Starter Blue | Free upon joining | Every great journey begins with a shift in perspective. |
| Amber | 500 lifetime IQ | A warm golden crystal that captures the glow of discovery. |
| Jade | 1,500 lifetime IQ | A vibrant emerald sphere inspired by the energy of nature. |
| Frostbite | 3,000 lifetime IQ | A frozen crystal that carries the calm beauty of winter. |
| Magma | 5,000 lifetime IQ | A fiery core hidden beneath powerful volcanic stone. |
| Twin Orbit | Existing verified Twin Paths completion | Two paths, one connection. A symbol of perfect teamwork. |
| Aurora | 3,000 lifetime IQ (established requirement) | A brilliant display of shifting colors inspired by the northern lights. |
| Ocean Heart | 20,000 lifetime IQ | Carry the peaceful rhythm of the ocean wherever your path leads. |
| Royal Amethyst | Included with verified VIP | A magnificent royal crystal reserved for distinguished explorers. |
| Celestial Royal | Included with verified VIP | Command the beauty of the night sky with an orbit of pure gold. |
| Royal Blossom | Included with verified VIP | A graceful royal treasure blooming with elegance. |
| Imperial Pearl | Included with verified VIP | A timeless pearl adorned with the elegance of imperial gold. |
| Cyber Core | Unavailable; 79 Robux proposed | An advanced energy core powered by brilliant circuitry. |
| Prismatic | Unavailable; 129 Robux proposed | Every angle reveals a different color. |
| Mastermind | Unavailable; 149 Robux proposed | A cosmic tribute to curiosity, intelligence and creative thinking. |
| Singularity | Unavailable; 199 Robux proposed | Bend the beauty of space into a mysterious cosmic vortex. |
| Sakura | Unavailable; 99 Robux proposed | A beautiful spring blossom captured inside a sphere. |
| Candy Pop | Unavailable; 49 Robux proposed | A colorful swirl of sweetness for a playful adventure. |

The current nine released Solo levels each allow 100 eligible IQ: **900 IQ maximum**. Amber is the only reachable IQ milestone today. Jade, Frostbite, Magma, Aurora and Ocean Heart remain locked for new owners; their cards disclose the current 900-IQ capacity. Scoring, season rules, level progression and replay rewards were not changed. No future levels are counted. At the unchanged 100-IQ cap, 1,500/3,000/5,000/20,000 would require 15/30/50/200 released levels; that is arithmetic, not an approved expansion plan.

Two conflicts were reported before implementation: **Verdant already owns `sphere.verdant.v1` at 1,000 IQ**, and **Aurora already owns `sphere.aurora.v1` at 3,000 IQ**. Jade receives a separate key. Aurora retains 3,000 rather than migrating to the proposed 10,000. No ownership keys or existing earned entitlements were renamed or revoked.

Retained definitions: Verdant (1,000), Starlight (2,000), Ruins Master (maximum eligible IQ on Levels 1–10), Horizon Master (11–20), Parallax Master (21–30), Solar and Lunar premium placeholders. Missing mastery levels still fail closed. Twin Orbit uses its existing Duo achievement grant.

VIP verification flows through the existing server Marketplace pass cache and wallet transaction. Verified VIP grants the four included skins together, once. Client equip requests still require server-owned inventory. VIP never changes IQ or movement. Production reward-map serialization retains the new keys; actual memory-profile equip and death/respawn retention were verified. Studio Manual intentionally persists development progression only; wallets and receipts remain memory-only. No production player records or real purchases were used.

## Official artwork mappings

All icons are original-color **512×512 RGBA PNGs**, with a common **344px target body diameter**, complete ornaments and real alpha. The sheets are extracted row-major. Overlapping crop windows select complete connected silhouettes where neighboring orbits interleave across nominal columns. Eleven unchanged uploads were reused after the edge audit; seven clipped/contaminated edge extractions were repaired and replaced.

Every final ID below is an **Image content asset**, approved by moderation and subsequently observed with **AssetFetchStatus.Success**. These are not guessed IDs or Decal IDs. The Studio upload tool used authenticated creator user **3165332375**; the experience remains owned by group **33848393**. Image loading in this experience was verified.

| Sphere | Stable ownership key | Verified Image content ID |
|---|---|---:|
| Starter Blue | `sphere.blue.v1` | `78906462204101` |
| Amber | `sphere.amber.v1` | `119971134194051` |
| Jade | `sphere.jade.v1` | `89722294945767` |
| Frostbite | `sphere.frostbite.v1` | `84893525549260` |
| Magma | `sphere.magma.v1` | `91913820463149` |
| Twin Orbit | `sphere.twinorbit.v1` | `85562278220212` |
| Aurora | `sphere.aurora.v1` | `78136967356206` |
| Ocean Heart | `sphere.oceanheart.v1` | `77047063150709` |
| Royal Amethyst | `sphere.royalamethyst.v1` | `131892422424115` |
| Celestial Royal | `sphere.celestialroyal.v1` | `138766257852671` |
| Royal Blossom | `sphere.royalblossom.v1` | `97670049788749` |
| Imperial Pearl | `sphere.imperialpearl.v1` | `125867547013012` |
| Cyber Core | `sphere.cybercore.v1` | `102427855751138` |
| Prismatic | `sphere.prismatic.v1` | `122031872570019` |
| Mastermind | `sphere.mastermind.v1` | `132817755579250` |
| Singularity | `sphere.singularity.v1` | `92893595575665` |
| Sakura | `sphere.sakura.v1` | `82209629539899` |
| Candy Pop | `sphere.candypop.v1` | `92441067198248` |

The central runtime mapping is [UIAssets](src/UIAssets.luau), synchronized into ReplicatedStorage and ReplicatedFirst. [Manifest](assets/sphere-collection/manifest.json) records source cells, measured body centers/diameters, SHA256, alpha bounds, repair counts and final loading status. [Contact sheet](assets/sphere-collection/contact-sheet.png). Re-run [the extractor](scripts/extract_sphere_collection.py) with the verified metadata alongside it to retain unchanged uploads.

**Mesh asset IDs: none configured or fabricated.** Current 3D meshes are authored at runtime and converted to ephemeral DataModel-scoped opaque content. That content has no permanent Marketplace asset ID.

## Renderer and effects

[SphereVisuals](src/continuous/SphereVisuals.luau) contains immutable skin definitions. [ToonSphere](src/continuous/ToonSphere.luau) builds cached native MeshParts; [Renderer](src/continuous/Renderer.luau) presents them through the existing ViewportFrame and rotation frame.

The layers are separate:

1. Rotating smooth sphere or faceted icosphere, with explicit UVs and material vertex colors.
2. Curved body-attached relief for leaves, snowflakes, crowns, flowers, circuitry, constellations and engravings.
3. Smooth torus/wave orbits, intersecting Twin Orbit geometry and raised faceted jewels.
4. An independent curved, alpha-faded view-relative reflection. Prismatic and Pearl tint it according to view/body orientation. It is outside the rotating model.
5. Pooled independent stars, leaves/petals, snowflakes, bubbles and traveling light accents.
6. Existing Center/Rim interaction feedback, driven by the shared classifier.

Starter Blue no longer has a painted body highlight or permanent surface sparkle. Material patterns turn with the body; the shine stays view-relative. Native preview dragging and all 18 factory poses verified this separation. The default body, hull and two orbit meshes total 8,448 triangles, plus 384 reflection triangles and up to three eight-triangle sparkles.

Effects by skin:

| Skin | Surface/orbit identity and independent effect |
|---|---|
| Starter Blue | Saturated blue body, cyan orbit, soft reflection and occasional white twinkle |
| Amber | Triangular crystal facets, raised gold star jewel, gold glints |
| Jade | Green facets, curved leaf relief, emerald jewel, drifting leaf accents |
| Frostbite | Ice facets, six-arm snowflake relief, crystal jewel, snowflake shimmer |
| Magma | Volcanic Voronoi crack network, orange orbit, slow molten tint pulse and embers |
| Twin Orbit | Cyan/pink crossing orbits, alternating highlights and two paired sparkles |
| Aurora | Green/cyan aurora bands on violet-blue, slow color modulation and starlight |
| Ocean Heart | Water bands, raised heart, scalloped orbit/curls, slow orbit flow and bubbles |
| Royal Amethyst | Purple body, curved gold crown, purple jewel and gold/violet glints |
| Celestial Royal | Dark blue cosmic surface, engraved shooting star, gold jewel and moving starlight |
| Royal Blossom | Pink body, curled tiara, layered rose relief, pink jewel and petals |
| Imperial Pearl | Cream/lavender pearl, gold filigree, iridescent jewel and view-dependent pearlescence |
| Cyber Core | Cyan circuit paths and core ring, technological jewel, traveling energy accents |
| Prismatic | Multicolored triangular facets, diamond jewel and view-dependent rainbow shine |
| Mastermind | Mind profile/constellation relief, star jewel and constellation pulses |
| Singularity | Dark body, elliptical luminous vortex with dark center, circular jewel and orbiting light |
| Sakura | Peach/pink material, raised five-petal blossoms, flower ornament and drifting petals |
| Candy Pop | Pink/yellow/cyan/lavender swirl, sprinkles, star jewel and candy-colored sparkles |

Low Effects and Reduced Motion hide independent cosmetic motion and retain the complete body, material pattern, orbit and ornament. They do not change player rotation. No EditableMesh or EditableImage edits occur per animation frame; animation changes only transforms, colors and transparency. Cosmetics add no remotes or server traffic.

### API evaluation and bake contract

EditableMesh produced the custom geometry successfully. Finished meshes use `CreateDataModelContentAsync` and release their editable copies; live native preview meshes reported **ContentSourceType.Opaque**. EditableImage was evaluated but is unnecessary for static inventory images or these procedural material patterns, and would consume additional editable memory. ViewportFrame lacks ordinary post-processing and full default environment specular behavior, so the cartoon reflection is explicitly view-relative geometry.

Optional verified `bodyMeshUri`, `orbitMeshUri`, `bodyTextureUri`, `orbitTextureUri` and `bodyMaterial` mappings are supported. All are currently nil. Invalid/unloadable authored meshes retain the procedural form. Actual external baked-mesh and UV-texture mappings remain unconfigured and have not been validated.

**Fidelity limits:** these are distinct procedural 3D interpretations, not replicas of the painted illustrations. Fine petal sculpture, crown/filigree depth, optical refraction and painted iridescent detail remain simpler than the reference. Singularity uses layered vortex geometry and moving light, without screen-space distortion or physics changes.

For closer authored fidelity or faster predictable cold loading, supply approved skin bundles: centered body mesh at colored diameter **1.93**, separate silhouette at diameter **2.0** with reversed winding, UVs/normals, clean **1024×1024 body albedo** without baked shine or transient sparkles, and separate orbit meshes around centerline radius **1.14** with nominal tube radius **.095** (ink envelope **.116**). Custom orbit bakes include their own outline. Provide separate ornaments and clean **512×512 orbit maps** where needed. Keep transient FX separate. Upload under the experience owner, resolve actual content IDs, and validate permissions/moderation/loading before populating optional mappings. No missing texture or mesh ID was invented.

API references: [EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh), [AssetService](https://create.roblox.com/docs/reference/engine/classes/AssetService), [MeshPart](https://create.roblox.com/docs/reference/engine/classes/MeshPart), [ViewportFrame](https://create.roblox.com/docs/reference/engine/classes/ViewportFrame), [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage).

## Collection and loading behavior

The existing Spheres shortcut opens Sphere Collection. Shop's Collection tab opens the same dedicated page. All, Earnable, VIP, Premium and Owned filters return 18/8/4/6/5 cards respectively for the verified VIP test owner. Cards use official images, descriptions, acquisition text, ownership and equipment state. Unconfigured premium entries read **Unavailable** and cannot start checkout.

Selecting artwork opens one real 3D preview, with mouse/touch rotation and a gamepad activation handler. Cards remain static images; only the selected preview mounts geometry. Close/filter/reselect operations cancel stale preview requests. A serialized worker builds outside the rendered tree and installs only the latest valid result. An unavailable image retains a preview action. Failed mesh creation retains the functional control and exposes a diagnostic attribute.

Navigator cosmetic swaps keep the existing working renderer while a replacement loads. Repeated requests coalesce to the latest skin without changing a held gesture or sending cosmetic input packets. Mesh construction yields in 256-face batches. Up to four unused skins are retained; active instances share template content. No geometry is rebuilt every frame.

## Marketplace configuration

Existing VIP pass **2100337602** was authenticated in universe 10772215833, with the existing 299-Robux listing observed. Its four included cosmetics need no separate purchases. Its current Marketplace description still advertises retired Gleams multiplier/daily benefits; correct that copy before release. This task did not change it or any sale settings.

Six permanent-entitlement passes must be created/configured only after explicit authorization:

| Registry key | Included skin | Proposed price |
|---|---|---:|
| SphereCyberCore | Cyber Core | 79 |
| SpherePrismatic | Prismatic | 129 |
| SphereMastermind | Mastermind | 149 |
| SphereSingularity | Singularity | 199 |
| SphereSakura | Sakura | 99 |
| SphereCandyPop | Candy Pop | 49 |

Their IDs remain **0**. Proposed prices never appear as verified checkout quotes. Existing Solar/Lunar mappings remain untouched. Once approved passes exist, authenticate universe/contents, populate mappings, verify sale/price through Marketplace and exercise cancellation, ownership refresh and rejoin in an authorized test environment. The existing purchase and entitlement pipeline is reused. No randomized purchases, scarce offers, discounts, new currencies or Daily Rewards were introduced.

## Verification and performance

[Raw results](evidence/PP-SPHERE-003/results.json) · [Screenshot index](evidence/PP-SPHERE-003/SCREENSHOTS.md) · [Save result](evidence/PP-SPHERE-003/save-result.json).

- **41 server policy assertions:** current capacity, stable keys, no score-based VIP/premium grants, unowned VIP rejection, verified/idempotent four-skin VIP grant, serialization, owned equip, locked equip, ID-0 purchase rejection and unreachable-threshold disclosure.
- **396 gallery checks:** all 18 official skins at enlarged **176px** and gameplay-control **94px** logical sizes, three body rotations, custom geometry, nonphysical parts and independent reflection frames; image loading independently settled to Success for every final mapping.
- **144 Low Effects/Reduced Motion checks:** all 18 bodies remain visible; their independent FX are hidden in each mode.
- **69 interaction checks:** mouse/touch boundaries, horizontal/vertical/circular math, mode locking, Begin/End lifecycle, removed captions and common regions across all 25 definitions. Touch flags are simulated, not physical touchscreen events.
- **Native desktop:** filter counts and text fitting; verified VIP equip retained through actual death/respawn; real preview drag rotates the body while the reflection stays fixed. Native join remained state/camera/preferences gated and completed in about **5.23s**.
- **Lifecycle/failure:** close/reopen during cold preview generation, latest-request selection, release on close, rapid control changes during a hold, bounded unused cache and simulated editable-allocation failure retained a functional model. UI preview setup measured about **63ms** in the isolated cold lifecycle test; mesh generation continues asynchronously.
- **Simulator layouts:** desktop 888×587, both phone landscapes 749×381, tablet 1375×1031 and Xbox layout 1920×1078. Text-fit checks passed; phone joystick/jump areas remain clear. Phone menus deliberately scroll within the established native-control exclusion area. Permanent control placement was not moved.
- **Gamepad limit:** the Studio keyboard tool's ButtonA injection did not activate the selected UI or establish gamepad preferred input. No native gamepad activation or analog-feel pass is claimed.
- Rojo build and whitespace checks for changed runtime files pass. All 115 mapped runtime sources match Studio. Existing unrelated trailing whitespace in SPHERE_CONTROL_REFINEMENT.md was left untouched. Existing plugin/legacy asset warnings remain; no new production script error was observed.

Recorded Studio desktop timings, not physical-device guarantees:

| Case | Median | P95 |
|---|---:|---:|
| Nexus baseline | 16.66ms/frame | 17.85ms/frame |
| One actual live collection preview | 16.56ms/frame | 18.97ms/frame |
| Twelve-view steady stress sample | 26.13ms/frame | 29.76ms/frame |
| Final gallery sample across full pages | 28.48ms/frame | 35.38ms/frame |
| Warm cosmetic create/paint/destroy, 30 changes | .87ms/change | 1.78ms/change |

Final cold factory builds ranged from **.70s to 3.86s per skin**, including yielded construction. Ornate relief is the slowest; this is why control swaps and preview loading now retain responsiveness and discard stale requests. Twelve-view paint work measured about .73ms median / 1.13ms P95 in the gallery. The final resource test left **zero active instances, four unused cached skins, and zero retained editable meshes** in the QA factory. These are reference counts, not a claim of measured device RAM or GPU memory.

Physical touch/multitouch, analog gamepad activation/feel, low-end mobile CPU/GPU/memory, published Mesh/Image API eligibility and real network latency remain unvalidated. External artist-authored mesh/UV mappings and exact illustrated ornament fidelity remain open. No publication or live-data test was performed.
