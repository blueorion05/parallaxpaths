# PP-LIGHTING-001 — Global shadow-free lighting

8 December 2026. Saved development version **531**, unpublished.

ParallaxLightingStandard centrally disables global cast shadows for all world
content, including future levels. It runs once in each server/client context and
guards its owned properties against later environment/restoration writes. The
Rojo Lighting defaults match it. There are no per-part shadow edits, added lights,
geometry changes or new frame loops.

| Property | Standard |
|---|---|
| GlobalShadows | false |
| Ambient / OutdoorAmbient | RGB 145,145,151 |
| Brightness / ExposureCompensation | 1.8 / -0.10 |
| EnvironmentDiffuseScale / EnvironmentSpecularScale | 0.35 / 0.42 |
| ColorShift_Top / ColorShift_Bottom | RGB 8,6,2 / black |

With GlobalShadows disabled, Roblox applies Ambient everywhere and ignores
OutdoorAmbient. Equal values document one neutral fill. Direct light remains
enabled, preserving face shading, curved/bevelled highlights and material depth.
The specular contribution is restrained rather than removed. The existing
clock, sky and fog profiles still distinguish rooms. CelestialPopEnvironment
retains sky/fog/post-effects ownership and exact cleanup; it no longer snapshots
or restores shared surface lighting. Presentation no longer applies per-level
ambient overrides, and the redundant registry fields were removed.

Portal glow, hazard Neon, intentional lamps/particles, bloom ownership and sphere
viewport Ambient/LightColor were preserved. No UI, optical, physics, commerce or
progression implementation changed.

## Visual evidence

[Low-quality comparisons](evidence/PP-LIGHTING-001/comparison-low.jpg) and
[high-quality comparisons](evidence/PP-LIGHTING-001/comparison-high.jpg) show the
Nexus and Levels 1, 2, 3, 5 and 9 at matched normal-view camera transforms/FOV.
The before views replay the captured original lighting values in a disposable
Ephemeral session with the standard temporarily disabled. The final module was
restored, checked against disk and fresh-start tested before saving. Tutorials
were dismissed for both sides. Animated avatar effects/particles and timers are
not synchronized. The Nexus low pair uses equivalent spawn framing rather than
an exactly matched pose; its camera height differs by about 0.023 studs.

The gravity sheets `gravity-{0,1,2,3,5,9}-{low,high}.jpg` show actual live avatars,
production camera ownership and acknowledged production Begin/Update/End sphere
packets. Each orientation starts from a fresh level entry. Normal, sideways and
inverted views retained visible blue paths, ivory architecture, gold edges,
cloud/islet volume and the sphere silhouette. No cast-shadow pass remained.
Low graphics is Studio Level01; high is Level21, selected through native Studio
UI and confirmed in telemetry. This is renderer-quality simulation, not a
physical device test. The input packets are scripted, not native mouse/touch
gesture acceptance. Arbitrary rotations sometimes caused normal falls/recovery;
captures record the current up vector and health rather than claiming settled
wall/ceiling traversal.

The `enclosed-{low,high}-{normal,sideways,inverted}.jpg` images inspect the Level 5
sanctuary from a staged camera inside the sealed enclosure, including camera roll.
This is an explicit camera fixture in an actual gameplay client, not proof of
native passage traversal. MovementGuard corrected attempted staged avatar
placement; it was not disabled. Walls, roof, floor, gold rings, columns and lamps
remain readable. Existing bright lamp/portal emissive cores remain intentionally
bright; ordinary materials retain texture and directional differences.

High-quality comparisons remove directional cast shadows from Level 1/3 paths
and the Nexus floor. The Nexus loses its blue shadow tint, while low-quality
Celestial Pop changes more subtly. Level 5/9 materials become less reflective
and less exposed, preserving the blue/gold route and red-orange danger contrast.
No palette, material or reflectance property was rewritten to obtain this result.

## Verification and rendering observations

- Exact initial-to-final audit: all 30,407 original BaseParts retain transforms,
  sizes, colors, materials, transparency, CastShadow, collision/touch/query flags
  and CustomPhysicalProperties. All retained template/Gateway geometry remains.
- FirstAlignment installed regression passed: 24-degree horizontal optical window,
  score 0.7813559736, walking stability, supported ordered crossing and goal checks,
  plus underside/air/hold/inactive rejection. In a fresh final client, acknowledged
  sphere packets activated the real server route and normal “Path aligned” UI.
  See `optical-active-final.jpg`. A complete native optical walk-through was not
  repeated for this lighting-only change.
- RisingPath and CelestialRing installed geometry/clearance suites passed.
- HazardPhysical passed four disposable physical rigs: normal, sideways, inverted
  and diagonal. HazardVisuals passed static danger at low effects, reduced motion,
  near lights/particles, distance/lens culling and removal cleanup.
- Final lighting lifecycle test passed ten cycles / 60 environment transitions.
  Repeated startup is idempotent. Attempts to enable GlobalShadows on the server
  and client, and a client ambient overwrite, were corrected. No per-frame guard.
- All 135 mapped sources match Studio after final configuration restoration.
- Rojo build succeeds: `artifacts/shadow-free-lighting.rbxlx`.

Matched high-quality normal views report the following shadow-map work before;
every corresponding after sample omits the Shadows pass (zero triangles/draws):

| View | Before shadow triangles | Before shadow draws | After |
|---|---:|---:|---|
| Nexus | 72,608 | 47 | 0 / 0 |
| Level 1 | 40,836 | 34 | 0 / 0 |
| Level 2 | 67,684 | 44 | 0 / 0 |
| Level 3 | 67,968 | 44 | 0 / 0 |
| Level 5 | 38,940 | 32 | 0 / 0 |
| Level 9 | 33,864 | 24 | 0 / 0 |

Matched high opaque counts are unchanged for Levels 1–3, 5 and 9: respectively
80,718 / 28 draws, 51,977 / 23, 30,773 / 27, 18,902 / 15, 21,106 / 18.
Nexus is 24,474 / 21. Low graphics already omitted Shadows before this change.
Avatar animation, particles, local mesh readiness and view-dependent batching
cause sample variation; early samples with transient higher draws remain in raw
telemetry. These are SceneAnalysisService observations, not CPU/GPU frame times
or measured FPS gains. Physical devices, multiplayer and production performance
remain unverified. No claim of identical material appearance at every quality.

The final save restores Manual profile, Automatic graphics and the original edit
camera; temporary test sessions, camera bindings and baseline replacement are
removed. See `evidence/PP-LIGHTING-001/summary.json` for the authoritative saved
development version and cleanup results. Do not publish.

API basis: [Roblox Lighting reference](https://create.roblox.com/docs/reference/engine/classes/Lighting),
especially Ambient, OutdoorAmbient, GlobalShadows and environment reflection scales.
