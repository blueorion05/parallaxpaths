# PP-SPHERE-004 — Royal Amethyst visual benchmark

Implemented only Royal Amethyst and the reusable rendering support it needs.
The other **17 official sphere definitions are unchanged**. This milestone stops
for visual approval before any collection-wide redesign. Main development place:
**127176765363804**, universe **10772215833**. Nothing was published.

## Visual review

![Official icon, previous model and refined model at preview and control sizes](evidence/PP-SPHERE-004/front.jpg)

[Full screenshot index](evidence/PP-SPHERE-004/SCREENSHOTS.md) ·
[Six-second rotation comparison](evidence/PP-SPHERE-004/rotation.mp4) ·
[Actual gameplay control](evidence/PP-SPHERE-004/gameplay-control.jpg) ·
[Actual collection preview](evidence/PP-SPHERE-004/collection-preview.jpg)

The body uses saturated amethyst, stronger violet shadows, a clean dark outline,
subtle attached gold flourishes and broad soft gloss. The gold orbit has a smooth
dimensional cross-section, warm shaded edges and a raised faceted purple jewel.
Its front and rear sections use real viewport depth occlusion.

The crown is a complete open three-dimensional crown with six rounded points,
inner and outer walls, a top lip, rolled base band and three gemstone details.
It floats above the sphere, stays upright in the presentation view, and bobs by
at most **0.012 world units** when Effects Quality and motion preferences permit.
Gold and violet glints pulse independently at selected positions. There are no
particle emitters, scene lights, bloom effects or Neon surfaces in the benchmark.

The existing **94×94 logical-pixel** gameplay control stays at its original desktop
position **(782, 196.432)**. Input geometry and host placement are unchanged. The
internal Royal camera distance changes from **6 to 6.9**, keeping the sphere
centred while reserving space for the floating crown. This makes the body about
13% smaller inside that same control. Accessories fit inside its viewport: the
sampled maximum projected half-extent is **0.9613**, below the clipping boundary 1.
Studio's screenshots are 1110×734 at a 125% display scale; logical 94px slots appear
larger in exported pixels. No gameplay control was enlarged or repositioned.

## Construction and rendering architecture

| Layer | Geometry and behavior |
| --- | --- |
| Rotating body | Smooth vertex-coloured body, inverted silhouette and curved gold relief follow the existing player-controlled body pivot. |
| Presentation orbit | Gold ribbon, inverted outline and purple gemstone share one cached mesh. It keeps an authored presentation tilt with a very small independent rock. |
| Floating accessory | Crown walls, lip, band and jewels share one cached mesh in `FloatingAccessories`; its absolute frame stays upright regardless of body rotation. |
| Reflection | A separate curved mesh combines the broad lavender gloss and smaller white highlight through vertex alpha. It stays in the presentation frame. |
| Independent effects | The shared effect pool provides restrained gold/violet glints. Two are visible at most; animation does not inherit the body pivot. |
| Interaction feedback | Existing circular stroke is distinct cyan for Royal; it remains separate from the diagonal gold cosmetic orbit. Gesture classification is unchanged. |

All mesh creation happens through the existing yielded `EditableMesh` factory and
bounded content cache. Meshes have authored UV coordinates, normals and vertex
colours. No image textures or baked specular highlights are used. Successful
construction converts editable meshes into shared DataModel-scoped content;
the final isolated QA cache retained **zero editable meshes**. Animation changes
pivots, effect opacity and presentation state, never mesh topology or texture data.

The existing loader retains the working control while a replacement loads and
coalesces stale requests. Preview workers still release closed previews and keep
only the latest requested result. A simulated allocation failure produced a
functional purple fallback body/orbit plus a static seven-part rounded crown,
with the existing diagnostic attribute and usable circular feedback.

**Additional uploaded assets required: none.** No asset was uploaded, no mesh ID
was invented and no ownership/commerce mapping was changed. The original approved
Royal Amethyst icon remains `rbxassetid://131892422424115`.

## Modified files

| File | Change |
| --- | --- |
| [RoyalSphere.luau](src/continuous/RoyalSphere.luau) | New cached crown/orbit/jewel/gloss authoring, independent choreography and primitive fallback crown. |
| [ToonSphere.luau](src/continuous/ToonSphere.luau) | Explicit frame-policy mounting, Royal factory delegation, attached flourish and per-skin presentation/fallback hooks. |
| [Renderer.luau](src/continuous/Renderer.luau) | Royal-only viewport lighting/framing and cyan circular feedback. Other skins retain their existing settings. |
| [SphereVisuals.luau](src/continuous/SphereVisuals.luau) | Only Royal Amethyst's visual data changes. |
| [default.project.json](default.project.json) | Maps RoyalSphere into the existing replicated Continuous folder. |
| [RoyalBenchmark.client.studio.luau](tests/RoyalBenchmark.client.studio.luau) | Temporary icon/before/after art gallery at 224px and 94px. |
| [RoyalBenchmark.validation.client.studio.luau](tests/RoyalBenchmark.validation.client.studio.luau) | Layer, motion preference, envelope and failure-path QA. |
| [RoyalBenchmark.performance.client.studio.luau](tests/RoyalBenchmark.performance.client.studio.luau) | Matched control rendering and warm construction measurements. |
| [AGENTS.md](AGENTS.md) | Records the benchmark, preservation rules and visual approval checkpoint. |

[The scope audit](evidence/PP-SPHERE-004/scope-check.json) hashes every pre-existing
runtime source and the Rojo mapping against the start of this task. Exactly the
three listed existing rendering sources and the mapping changed. RoyalSphere is
the only new runtime file. All lobby, playable-level, input, physics, server,
networking, scoring, ownership, persistence, UI and commerce sources are preserved,
including all pre-existing working changes.

## Validation

[Raw results](evidence/PP-SPHERE-004/results.json) ·
[Source parity](evidence/PP-SPHERE-004/source-check.json)

- **71 focused assertions passed:** all 17 other official definitions unchanged;
  front/side/rear/oblique body rotation; independent upright crown and orbit;
  fixed reflection; independent glints; Low Effects and Reduced Motion identity;
  unchanged cached topology; nonphysical/noninteractive decorations; viewport
  envelope; and simulated editable-allocation failure with a static crown.
- **69 existing gesture assertions passed:** mouse/touch inward and outward
  thresholds, horizontal/vertical/circular math, gesture locking, Begin/End
  packets, removed captions and uniform regions for all 25 retained definitions.
  Touch flags are simulated, not physical touchscreen input.
- **41 existing server policy assertions passed:** 900-IQ capacity, unchanged
  Verdant/Aurora keys and thresholds, verified/idempotent VIP grants, ownership
  serialization/equip checks and unavailable ID-0 passes. These use isolated
  memory-profile transactions and test stubs, with no real purchases or live data.
- **Native mouse:** live horizontal, vertical and circular drags changed the
  accepted body pose while crown up stayed `(0,1,0)` and reflection CFrame stayed
  fixed. Circular feedback was cyan at the existing 0.12 active opacity setting.
  A native collection preview drag independently verified the same layering.
- **Actual equip and respawn:** Royal Amethyst equipped through the existing
  Operations request. Ordinary death/character replacement retained the skin;
  health returned to 100, IQ stayed zero, and the live control stayed 94×94.
  Screenshots cover the bright Nexus and existing Level 1 tutorial environment.
- **Preview lifecycle:** closing during construction, rapid latest-request
  selection and closed-preview release passed. The existing lifecycle fixture
  returned in approximately 74.48ms while construction continued asynchronously.
  After destroying the art gallery, the isolated QA factory had zero active
  references, three unused cached skins and zero retained editable meshes.
- **117 mapped sources match Studio**, the Rojo build succeeds and changed-file
  whitespace checks pass. No ephemeral fixture is included in the saved place.

The angle gallery rotates the body using the actual presentation contract. The
crown and orbit intentionally keep their presentation reference rather than
tumbling to the back with the body. The recording shows this distinction and the
independent glints; capture status is `completed`, with no capture warnings.

## Performance

Final sequential Studio desktop samples: one additional 94px renderer, matched
camera/environment, the live control temporarily hidden, 180 frames per case.
These are short observations rather than physical-device performance guarantees.

| Metric | Before | Royal benchmark |
| --- | ---: | ---: |
| Mesh parts, including pooled effects | 10 | 9 |
| Triangles, including pooled effects | 10,896 | 10,709 |
| One cold yielded factory build | 1,504.95ms | 1,432.58ms |
| Warm create/paint/destroy median, 30 runs | 0.674ms | 0.662ms |
| Warm create/paint/destroy P95 | 0.928ms | 0.775ms |
| Graphics 10 frame median / P95 | 16.67 / 17.78ms | 16.51 / 18.57ms |
| Graphics 10 paint median / P95 | 0.063 / 0.112ms | 0.089 / 0.237ms |
| Graphics 1 frame median / P95 | 16.46 / 18.67ms | 16.67 / 18.13ms |
| Graphics 1 paint median / P95 | 0.070 / 0.117ms | 0.065 / 0.091ms |

The final mesh consolidation keeps the extra crown and gloss within a smaller
part/triangle budget than the old model. Two independent pivots add a small amount
of paint work at high effects quality. Whole-scene non-shadow draw calls were 66
in both graphics-10 samples; SceneAnalysisService does not isolate the internal
ViewportFrame mesh passes in that figure. Particle counts and shadow caching can
vary between samples. No stronger GPU draw-call or memory claim is made.

## Deviations and approval checkpoint

The floating crown intentionally replaces the illustration's body-mounted crown.
The six-point open crown is adapted for real volume and a stable gameplay
silhouette. The orbit gem remains at the lower-right presentation position rather
than exactly reproducing the illustration's front-centred jewel. Surface flourishes
are simpler, the body is less elaborately painted, and the gold/reflection response
is an interactive 3D adaptation rather than a pixel-identical illustration.
The rear body is comparatively plain; the upright crown and gold orbit retain
the Royal identity from every player-controlled body angle.

The benchmark establishes independent frame policies, dimensional geometry,
material-specific colour/normal treatments, reusable glints and preference-aware
static identities. Future skins should choose their own balance of body relief,
orbiting pieces, floating accessories and themed effects. No blanket crown or
effect treatment has been applied to the rest of the collection. Earnable skins
must receive the same visual care when their individual refinements are approved.

Physical phone/tablet touch, analog gamepad feel/activation, two-client Sync/Duo
traversal, low-end mobile GPU/memory and published Mesh/Image API eligibility were
not revalidated in this milestone. Their source implementations are unchanged.

Manual profile, automatic graphics and the original edit camera/FOV are restored.
Saved to Roblox as **cloud development version 463**, unpublished. Studio returned
`Saved` in Team Create; see [save-result.json](evidence/PP-SPHERE-004/save-result.json).
**Stop here for visual approval. Do not publish or redesign the remaining spheres.**
