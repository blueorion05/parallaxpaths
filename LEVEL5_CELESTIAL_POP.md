# PP-LV05-VISUAL-001 — Sealed Observatory

Saved to Roblox as development **version 540**, unpublished, on 8 December 2026.

Installed Stage5 remains the geometry authority. SealedObservatoryStyle applies
warm ivory, sky blue, royal blue, polished gold and selective pink finishes to
the existing exterior and enclosed passages. Native floor, roof and plain interior
walls retain their geometry and camera boundaries. Forty separately bounded,
cached client-local shells dress the approach, facade, dome, recessed arch and
blue lanes. The two front shoulders remain separate across the entrance. No
shell spans an optical gap or replaces the enclosure with a single fade box.

CelestialPopBevel reuses Level 4's closed 44-triangle bevel algorithm without
subdivision on flat faces. It is a new reusable helper; Level 4's code is unchanged.
Continuous strips replace repeated masonry/tile seams. A closed stepped sanctuary
mosaic replaces the two overlapping cosmetic tile layers, removing their small
height conflict while retaining the footprint and original gold rings. It adds
no support, query geometry or collision. Low-quality per-vertex lamp shading can
still reveal broad lighting facets; it does not create cracks or physical seams.

Four optimized shared sprays root inside existing outer capitals. Four shared
clouds and two garden islets form distant, passive scenery, with a measured
minimum **30.722-stud** separating gap between cloud/garden bounds. All new
cosmetics are anchored, noncolliding, nontouching, nonqueryable and shadowless.

The corrected mesh center placement/cache, transactional mounting, shared source
visibility leases, late horizon/obsolete decoration hiding, descendant readiness
and stale-job cancellation are reused. The existing camera alone owns LTM.
LightingStandard remains the sole global surface-lighting owner. GlobalShadows
stays false; ambient/outdoor ambient 145/145/151, brightness 1.8, exposure -.10,
diffuse .35, specular .42, top shift 8/6/2 and black bottom shift remain intact.
The six original observatory lamps, their Neon surfaces and PointLight properties,
and the entire Gateway lighting/effects are preserved. No lights were added.

## Preservation and gameplay

- All **1,717 original parts and 42 colliders** retain dimensions, transforms,
  hierarchy, collision/query/touch flags, CastShadow and effective physical
  properties, including acoustic absorption. The entire canonical Gateway is exact.
- Installed Levels 1–4 and 6–9 pass exact snapshot comparisons. Their builders,
  layouts and presentation definitions are unchanged. Shared camera, gravity,
  optical evaluator, movement guard, tutorial, UI, progression and commerce code
  are unchanged by this task.
- Focused installed geometry checks pass **301 floor/roof samples**, **32 exterior
  shortcut rays**, bounded optical alignment (43 accepted half-degree samples),
  reversed-depth rejection, passage-barrier obstruction and both-span evidence.
  Decoration cannot provide support or a shortcut.
- Final code completed the full intended solution through actual physics and
  production input packets: align both private optical spans, cross each required
  deck, reach the apron, rotate onto the exterior wall, enter the elevated recess,
  restore floor gravity, traverse both perpendicular passage turns and clear the
  sanctuary Gateway. The server confirmed completion and normal Level 6 advancement.
  No teleports, completion injection or controller/progression mutation were used.
- Extra gravity releases reached original physical support on all six principal
  axes at graphics **1 and 21**, retaining the same character. Twelve gameplay
  screenshots record those views. The camera retains its existing near-wall
  dolly/fade behavior; no camera override was used for these captures.

## Lifecycle and runtime stability

Final-code observations: normal entry **65.014 s**, replay **65.002 s**, and
character respawn **65.006 s**. All recorded zero presentation violations and
zero mesh displacement. They include rotation and native mouse-wheel zoom.
The respawn window starts from CharacterAdded after a staged server Humanoid
death through the normal production lifecycle. A separate actual unaligned gap
test recovered the same character with a fresh epoch and no completion; that
recovery is not presented as character replacement.

Original architecture stays visible during asynchronous cosmetic construction.
The observer first sampled the initial craft at 2.018 s, replay at .054 s and
the retained craft after respawn at .007 s. These one-second samples are not
precise build-time benchmarks. There were no later displaced meshes, duplicate
mounts, obsolete scenery, source overlap or CelestialPresentationError records.

Ten exact lighting/sky/visibility restoration cycles, nine-second late readiness,
reversed child order, rotated/translated room cache reuse, single-author concurrent
mesh requests, overlapping visibility leases, late horizon/property updates,
cancellation during construction, rapid reentry and missing-mesh fallbacks pass.
Level 4's environment regression also passes ten cycles and fallback checks.

The final envelope audit covers all **121 original lane tiles**, **405 hidden
original sources**, forty shells and four attached roots. Maximum outward envelope
error is **0.0000335 studs**. Bevelled rotated corners may inset within that
envelope; they do not expand it into openings or passages.

All **138 mapped sources** match Studio. Rojo build and Git whitespace checks pass.
Sources were synchronized with targeted Studio writes following the Rojo mapping;
Rojo's plugin transport was not exercised. Existing unrelated working changes
were retained.

## Rendering costs

| Matched gameplay view | Graphics | Before opaque triangles / draws | After opaque triangles / draws |
|---|---:|---:|---:|
| Exterior apron | 1 | 21,734 / 15 | 33,869 / 34 |
| Exterior apron | 21 | 21,734 / 15 | 34,301 / 34 |
| Sanctuary | 1 | 22,746 / 16 | 23,154 / 31 |
| Sanctuary | 21 | 22,746 / 16 | 23,154 / 31 |

Architecture authors **4,080 triangles in 40 meshes**; scenery authors **5,136
triangles in six shared mesh instances**, plus four shared foliage sprays with
136 primitive parts. The first pass used 48 architecture / nine scenery meshes
and 12,368 combined authored triangles; final combined mesh triangles are 9,216.
Redundant plain-wall shells and background instances were removed, and the
sanctuary mosaic was simplified.

This still **adds rendering work relative to the original level**. Samples are
view-dependent Studio counts, not frame-time or device performance benchmarks.
Matched before/after gameplay camera positions differ by less than .05 studs and
use the same FOV of 75. Avatar and particle animations remain live. Physical devices,
multiplayer and production performance remain unverified. The full native
mouse/touch/gamepad sphere-gesture route was not repeated; sphere and movement
tests used the production packet protocol, while zoom used the native wheel.

## Test-harness notes and restoration

The historical geometry suite reached an obsolete waiting-platform assertion:
CompletionWaiting now adapts the Nexus. The focused Level 5 suite excludes that
unrelated section; its generated temporary Nexus was removed. An initial axis
probe sampled before physical contact; settle-aware checks passed. The final
restoration check uses 1e-6 tolerance for Roblox's stored floats (for example,
exposure is -0.10000000149). Exact geometry/other-level comparisons completed before
that initial strict lighting comparison failed. These harness errors are not
claimed as passing checks or production gameplay failures. Existing plugin-version,
Animation Spoofer and asset-type warning 203785492 messages remained.

Manual profile, Automatic play/edit graphics and the original edit camera are
restored. Test-stage attributes and fixtures are removed. **Do not publish.**

## Files and evidence

SealedObservatoryStyle owns the Level 5 opt-in treatment; CelestialPopBevel is the
reusable geometry helper. CelestialPopEnvironment adds only its layout branch,
LevelRegistry enables only Level 5, SealedObservatory's builder applies the same
finishes, and default.project.json maps the two new modules.

`evidence/PP-LV05-VISUAL-001/summary.json` contains measured results. Four matched
before/after pairs cover the exterior and sanctuary at low/high graphics. The
folder also contains twelve six-axis gameplay views, overview captures, rendering
samples, preservation, source parity, geometry, lifecycle, ownership, solution,
unaligned-fall and continuous observation evidence. Reusable checks are the new
`tests/SealedObservatoryBounds`, `Environment`, `Ownership`, `GeometryVisual`,
`Continuous.client` and `VisualRoute.client` Studio scripts. The gated visual route
driver pauses at Exterior and Interior for capture; it resumes when the matching
`_G.LV05Continue` label is set in the tool's persistent Client execution context.
