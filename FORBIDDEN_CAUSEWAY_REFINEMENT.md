# PP-LV09-FIX-001 — Forbidden Causeway visual refinement

Continues the installed development357 content in place127176765363804.
Saved to Roblox as development version **362** after source synchronization and
fixture cleanup. **Not published. Do not publish.**

## Portal finding and correction

Direct comparison found no Level9 gateway variant or theme override. Its274
static Parts already matched the approved Level8 Parallax Gateway V2 in local
position, orientation, dimensions, materials, colors and transparency:178
architectural/foundation/emblem Parts plus96 full-opening luminous-field strips.
Both use the same builder and GatewayEffects initializer. Their actual gameplay
effects counts also match:144 Beams,165 Attachments,28 ParticleEmitters and two
PointLights, with the same animations, ribbons, halo and sparkle sources.

The cause of the apparent discrepancy was the cosmetic distance cutoff. Level9
uses a fixed optical origin; lens zoom can make its portal look close while the
camera remains about195 studs away. The old110/65-stud cutoffs disabled ribbons,
halo, local illumination and continuous particles despite the large image.
An actual195.164-stud view at FOV9.1578 reproduced this: frame light disabled,
continuous particle sources disabled, and no visible ribbons. The full luminous
opening remained present.

`VisualDistance.fromCamera` now supplies a shared cosmetic distance based on
vertical apparent size at a55-degree reference lens. Narrow lenses discount
distance; lenses55 degrees and wider retain the original physical-distance
budget. The same195.164-stud zoomed view measures30.025 cosmetic studs and retains
the canonical visual effects. This applies to the shared controller for every
gateway, without selecting level numbers or creating an alternate gateway.

Gateway architecture, its foundation disk, crown, field, materials, trigger,
position and orientation were preserved. The original audio distance remains
physical: lens zoom never extends the42-stud ambience radius. Completion cue,
deduplication, effect duration, reward and transition logic are unchanged.

## Matched gameplay comparison

Compared the actual loaded Level8 and Level9 gateways at identical gateway-local
camera offsets **(0,8,−30)** and **(0,8,−75)**, aimed at **(0,6,0)**, FOV55 and
native **graphics quality10**. Actual origin distances are31.048 and75.425 studs.
The same game effects preference applied to both. The close views show matching
architecture, crown, full golden-white field, ribbons, sparkles and foundation
halo. Distant views retain the same luminous silhouette and canonical culling.
Level-specific surrounding columns/paving remain authored level geometry.

Graphics quality was set through the native Roblox settings UI because script
access cannot change that protected setting. The original **Automatic** mode
was restored and read back afterward. Inspection cameras existed only in Play.

- [Level8 close](evidence/PP-LV09-FIX-001/level8-close.png)
- [Level9 close](evidence/PP-LV09-FIX-001/level9-close.png)
- [Level8 distant](evidence/PP-LV09-FIX-001/level8-distant.png)
- [Level9 distant](evidence/PP-LV09-FIX-001/level9-distant.png)

## Reusable corruption visual standard

`HazardVisuals.build(room,hazard,surfaceFrame)` authors version1 cosmetics for a
stationary `ParallaxHazard=true` box. Future builders reuse this function. The
Level9 builder now calls it for all four existing contact regions.

Each strip has a broad opaque red-orange Neon molten surface, fractured dark
Basalt crust, brighter molten fissures and a complete luminous border. One steady
shadowless orange PointLight (range11, brightness0.7) provides localized glow.
Embers drift outward along the surface's own up axis, including on the wall.
There are no flashes, light pulses, global Lighting changes or moving obstacles.

The Presentation-owned local controller updates at most10Hz and discovers rooms
at2Hz. Each strip emits six embers/second at standard effects quality or eight
at high quality:24/32 total if all four are nearby. Lifetime is1.1–1.7 seconds.
Particles cull beyond70 cosmetic studs; lights beyond90. Reduced motion disables
drifting embers. Low effects quality disables particles and lights while retaining
the static emissive danger pattern. There are four emitters and four shadowless
lights total, and88 additional static cosmetic Parts relative to357. There are
no new asset uploads or remotes in the retained implementation.

All decorative Parts are anchored, noncolliding, nontouching and nonquerying.
They do not add support or enlarge kill regions. The server's original four
hazard boxes, including their transforms and dimensions, remain unchanged.

Inspected CorruptedStrip1,2,3 and SidewaysCorruption separately in actual gameplay.
All four had active local embers/glow and Neon surfaces. Additional diagonal and
inverted camera-roll inspections retained clear red-orange boundaries. The wall
view used its actual authored surface basis. These visual inspections are distinct
from a physical inverted-gravity playthrough.

- [All three floor strips](evidence/PP-LV09-FIX-001/hazards-floor.png)
- [Sideways strip detail](evidence/PP-LV09-FIX-001/hazard-sideways.png)

## Focused validation and preservation

- All1002 non-hazard-visual Parts match the actual357 recovery snapshot exactly
  in position, size, material/color/transparency and collision/touch/query flags.
  This includes every collider, all four hazard regions, optical landmarks,
  gateway Parts and the unchanged GoalPad frame/size.
- Level8/9 parity checks match all274 gateway Parts, including rotations. The
  canonical96-strip luminous opening is retained.
- All20 hazard geometric checks still pass across normal, sideways, inverted
  and diagonal frames. HazardService and server/physics code were not changed.
- The actual Level9 player route cleared three floor jumps and the sideways
  jump, crossed the supported crest and private optical deck, received server-
  confirmed completion and transferred to the existing waiting platform.
  It used validated production packets and real physics, without avatar
  teleport, velocity writes, completion injection or support-evidence changes.
- A separate walk onto CorruptedStrip1 reached Health0 and respawned through the
  existing lifecycle with Health100. The visual surface did not become support.
- Gateway effects pass animation, completion-ring expiry, low quality, reduced
  motion, physical-distance culling, optical lens zoom, cleanup and preservation
  of the physical ambience radius. Hazard visual checks pass settings, near/far
  culling, lens zoom, static danger retention and room-removal cleanup.
- Rojo build and Git whitespace checks pass. The full catalogue was not replayed:
  Level8 served as the requested visual reference; physical testing focused on9.

Manual progression and developer commands retain their implementation. All Play
tests used ephemeral Studio fixtures; no Manual/production record was reset or
written. Gameplay, jump spacing, optical alignment, gravity, scoring, audio,
progression and completion contracts are unchanged.

## Modified files and limits

New shared modules: `src/HazardVisuals.luau`, `src/VisualDistance.luau`.
Updated: `src/GatewayEffects.luau`, `src/Presentation.luau`,
`src/levels/ForbiddenCauseway.luau`, `default.project.json`.
Focused QA: `tests/ForbiddenCausewayRefinement.studio.luau`,
`tests/HazardVisuals.client.studio.luau`, `tests/ForbiddenCauseway.studio.luau`,
`tests/GatewayEffects.client.studio.luau`.
Documentation: `AGENTS.md`, `FORBIDDEN_CAUSEWAY.md`, this report and
`evidence/PP-LV09-FIX-001/verification.json`.

Physical phone/tablet/gamepad viewing and low-end GPU/frame-time profiling remain
outstanding. Fixed-quality desktop screenshots establish consistency on this
Studio machine; device tone mapping, automatic graphics quality and viewing
distance can affect perceived glow. No subjective audio certification was made.
Keep the357 recovery snapshot in `ServerStorage.PP_LV09_FIX001_Recovery`.
