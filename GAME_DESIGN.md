# PARALLAX PATHS — Game Design Document v0.1

## Vision

A Roblox 3D puzzle obby built around **changing the viewpoint to change traversable geometry**. A player explores surreal floating islands, studies the scene, rotates the camera, forms new connections, and physically traverses the path. Each puzzle should produce an “aha!” moment rather than reward blind jumps.

Inspiration: impossible-geometry puzzle games such as *Monument Valley* (conceptual influence only, not a remake). Distinctive elements: controllable Roblox avatar, responsive obby movement, multiple environmental puzzle types, playful co-op later, collectible secrets, and an original visual identity.

## Core loop

Observe → predict which angle would connect the route → rotate POV → path changes/aligns → traverse with platforming → reach checkpoint/goal → unlock next chamber.

## Prototype rules

- 4 discrete viewpoints, 90 degrees apart, controlled with Q/E or touch buttons.
- Viewpoint is an **authoritative puzzle state** on the server, per player.
- A bridge is collidable only while the required viewpoint is active.
- After level completion, a new private chamber loads and progress is saved.
- Progress resets to Stage 1 only if it never saved; Stage 3 is currently the demo completion scene.

This initially teaches the viewpoint mechanic **without claiming actual screen-space impossible connections**. In production, pre-authored anchors in 3D will be projected through an isometric camera to test perceived adjacency and then enable physically safe transition geometry.

## First 12 target puzzle levels (design proposals)

| # | Concept | New insight |
|---|---|---|
| 1 | The Missing Bridge | The correct camera angle creates a route |
| 2 | Two Views, One Path | Switch viewpoints only from safe ground |
| 3 | Hidden Stair | A stepped path is visible from one diagonal |
| 4 | Twin Pillars | Two distant endpoints visually overlap |
| 5 | Rotating Tower | Rotate architecture to connect exits |
| 6 | Shadow Switch | Shadows point toward a hidden switch |
| 7 | False Floor | Distinguish visual overlap from safe geometry |
| 8 | Clockwork Bridge | A timed viewpoint and moving platforms |
| 9 | Mirror Rooms | Reflections indicate the correct orientation |
| 10 | Split Gravity | A rotating platform changes traversal direction |
| 11 | Cooperative Paradox | Two players control separate structures |
| 12 | Infinite Monument | Multi-stage finale combining earlier rules |

## Final architecture proposal

```
ReplicatedStorage/
  Shared/Constants, Types, LevelDefinitions
  Remotes/RotateRequest, CheckpointEvent, UIState
ServerScriptService/
  ServerBootstrap
  Services/PuzzleService, LevelService, ProgressService,
           CheckpointService, CommerceService, AnalyticsService
ServerStorage/
  LevelTemplates/Level01...Level12
StarterPlayer/StarterPlayerScripts/
  Controllers/CameraController, MovementController, PuzzleController
StarterGui/
  HUD, LevelSelector, Settings, Shop, Tutorial
SoundService/
  AmbientAudio, Interactions
```

## Critical technical rule: visual illusion vs physics

Roblox's rendered perspective does not automatically alter physics. We must explicitly construct puzzle transitions and validate them. Stage definitions specify e.g. `RequiredView = 1` or, later, `ConnectionA`, `ConnectionB` endpoints. `PuzzleService` receives a request to *rotate*, enforces rate limits and correct player/room ownership, and activates the bridge collision associated with the authorized view. The client can draw preview lines, glow effects, or screen-space highlights; it must **never** decide whether a checkpoint is passed. In real illusions, pre-authored view states make game logic deterministic and safely verifiable by the server.

## Art direction

Stylized floating ruins rather than close copies of other puzzle games: blue/indigo structural stone, warm gold portal markers, luminous turquoise traversal edges, vivid cinematic lighting, lightweight geometric shapes for mobile performance. Reserve cyan for view-created paths and gold for goals.

## Player experience

- Onboarding: Level 1 gives a single instruction and quick success.
- Difficulty: gradually introduce one new rule at a time; use varied timing but avoid obscure trial-and-error.
- Access: support keyboard, touch buttons, and later controllers; UI must adapt to small screens.
- Feedback: animate paths when activated; provide gentle hints after failed attempts, short failure recovery, optional reduced-motion mode.
- Replayability: hidden stars, par times, no-skip achievements, and collectibles that don't block core progression.

## Production milestones

1. **Core prototype:** 2 playable stage rooms, camera switching, collision, progress, simple UI (included).
2. **True illusion mechanic:** camera-space endpoint alignment, 4 refined spatial puzzles, polished transitions, robust respawn/checkpoints.
3. **Vertical slice:** 8–12 levels, level select, tutorial, audio/VFX, mobile and controller QA.
4. **Backend and retention:** robust DataStore migrations/retries/session handling, badges, achievements, analytics, privacy disclosures, opt-in settings.
5. **Economy:** cosmetic-only trail/aura/skin products, developer-product receipt validation if added; do not sell core puzzle solutions as a requirement.
6. **Publish and refine:** device tests, accessibility/age-audience review, community testing, icon/thumbnail A/B review where supported, updates.

## Success metrics (to instrument, not claimed results)

- Stage 1 completion rate; average time spent per chamber; attempt count per puzzle; drop-off points.
- Mobile UI errors; death/respawn loops; DataStore write failures; player retention and replay.

## Risks and mitigations

- **Camera perspective and physics desync:** server-sourced view and collidable bridges; private puzzle rooms.
- **Exploit attempts:** validate view change requests and goals on the server; add positional/sequence checks prior to release.
- **Performance:** keep per-stage models low part count; dispose rooms after exit; enable streaming only after testing.
- **Naming/IP:** original art, characters, writing and level layouts; no claim that the title is available or registered.
