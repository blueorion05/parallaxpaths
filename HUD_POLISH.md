# HUD optical refinement — 27 November 2026

Main development place **127176765363804** saved as cloud version **178**.
Nothing was published. All four changed Studio sources match the repository.
No icon assets were edited, recoloured, stretched, cropped, clipped or uploaded.
The approved image IDs and asset manifest are unchanged.

## Optical presentation

`src/UIAssets.luau` centralizes the following overrides. Scale is relative to the
existing square icon slot. Offsets are percentages of the slot, with positive X
rightward and positive Y downward. Transparent image padding remains intact.

| Icon | Scale | X offset | Y offset | Optical reference |
|---|---:|---:|---:|---|
| Daily Rewards | 1.04 | +1% | 0 | Calendar body |
| Shop | 1.10 | +1% | +2% | Storefront body |
| Sync | 1.14 | 0 | -2% | Figures, retaining readable arrows |
| Previous Level | 1.02 | 0 | 0 | Chevron |
| Next Level | 1.02 | 0 | 0 | Chevron |
| Settings | 0.96 | 0 | 0 | Gear body |
| Hint | 1.16 | 0 | -2.5% | Bulb and base, excluding rays/glow |
| Skip | 0.98 | 0 | 0 | Double-chevron and stop bar |
| Gleams | 1.18 | 0 | -2.5% | Gemstone, excluding orbit/sparkles |
| Starter Sphere | 1.12 | +3.5% | +2.5% | Sphere body, excluding orbit |

`src/Interface.luau` now returns a fixed-size icon slot containing the optically
scaled, aspect-preserving `Artwork` ImageLabel. Button dimensions and hit targets
are unchanged. Transparency feedback targets the actual artwork child. Lock
badges render above the enlarged artwork. Toolbar shortcuts, current-level button
and currency chip share subtle background feedback and the existing 10px corners.

The effects are baked into each approved raster. They cannot be independently
dimmed without changing the artwork. These overrides balance the primary objects
and surrounding space while retaining every orbit, arrow and sparkle.

## Currency and sphere

`src/ClientMain.client.luau` reserves measured currency width at the far-right
edge of the TopbarSafeInsets row when the entire row fits. Its gem and bold 14px
number share a vertical centre with the adjacent controls. Width grows with the
rendered string; existing balance abbreviation remains in use. The chip contains
no currency label.

When the primary row cannot accommodate the chip, it moves to a compact
CoreUISafeInsets position at the top right. Shortcut overflow reserves its width.
Desktop fallback retains player-list clearance. Phone and narrow checks confirmed
separation from the sphere. Current-level navigation remains centred where safe
space permits, otherwise shifts within the available row to reserve currency space.

`src/GravityNavigator.luau` hides the caption when mouse/touch input is idle.
Rotating/settling feedback, gamepad Y focus and right-stick/B instructions remain.
The top-left onboarding UI, sphere renderer, skin definitions, gestures, gravity,
native touch controls, keyboard/gamepad mappings, progression and Sync code were
not changed. Tutorial references still point to the same live button instances.

## Verification and captures

All Play sessions used the main place's Studio memory profiles.

| Check | Observed result |
|---|---|
| Desktop, 828.8×587.2 runtime viewport | Primary-row chip; correct original artwork; idle sphere caption hidden |
| iPhone 17 Pro, LandscapeLeft, 748×381 | Secondary-right chip; eight 44×44 navigation buttons; native jump visible |
| iPhone 17 Pro, LandscapeRight, 748×381 | Large chip clear of sphere and adjacent controls |
| iPad Pro M5 (13in), 1375×1031 | Primary-row chip; currency/control centre alignment within 1px |
| Narrow, 479×319 | Secondary-right chip, scrolling shortcuts with reserved width; no chip/sphere overlap |
| Xbox preset / emulated gamepad | Sphere Y focus and B exit; necessary focus caption remains visible |
| Small/large balance strings | `0`: 72px chip; `9.9T`: 73px; `999999999`: 113px; unavailable state: 120px; no text truncation or primary-row overlap |
| Interaction states | Disabled image alpha 0.56; locked alpha 0.30; lock above artwork; shared existing hover/press/selection animation path retained |
| Cosmetics modal | Currency opened Cosmetics; starter image loaded with 1.12 optical scale; top HUD hidden behind modal |
| Build / source review | Rojo build and diff whitespace checks passed; only presentation sources changed |

The balance stress tests changed client TextLabel text only; they did not alter
currency, profiles or rewards. All ten existing image IDs loaded in the HUD or
cosmetics panel. Existing plugin/animation/asset warnings remain; no new game-script
exception was observed in final verification. The simulator was reset to default,
Play stopped and fixture/trace attributes verified absent before saving.

Captured evidence in `artifacts/hud-polish/`:

- [Desktop before/after comparison](artifacts/hud-polish/desktop-comparison.jpg)
- [Desktop before](artifacts/hud-polish/before-desktop.jpg) and [after](artifacts/hud-polish/after-desktop.jpg)
- [Phone left](artifacts/hud-polish/after-phone-left.jpg) and [phone right, large balance](artifacts/hud-polish/after-phone-right-large.jpg)
- [Tablet](artifacts/hud-polish/after-tablet.jpg), [narrow](artifacts/hud-polish/after-narrow.jpg), [gamepad](artifacts/hud-polish/after-gamepad.jpg)
- [Large desktop balance](artifacts/hud-polish/after-large-balance.jpg) and [starter cosmetic](artifacts/hud-polish/after-starter-card.jpg)
- The supplemental `before-phone.jpg` includes the existing onboarding spotlight;
  use the clean desktop pair for a direct visual comparison.

Remaining: physical phone/tablet and controller checks, full native chat/menu/
Backpack interaction regression, full Level 4 menu-tour repetition, and two-client
Watch/Drive. Gameplay/physics/progression suites were not rerun for this presentation
change; their implementations were untouched. No upload or asset-loading blocker
remains. The unrelated modified `.rbxl` recovery file is excluded from the checkpoint.
