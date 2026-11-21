# Test checklist — prototype v0.1

## Installation

- [ ] Start from a new Roblox Studio Baseplate place; paste entire `INSTALL_IN_STUDIO.luau` in Command Bar.
- [ ] Confirm Output shows `[PARALLAX] Installation complete!`.
- [ ] Check scripts and folders in Explorer; stop if any Command Bar error appears.

## Gameplay (solo)

- [ ] Player spawns above the Stage 1 start platform and lands safely.
- [ ] Press E once: view changes from 1/4 to 2/4 and cyan bridge becomes collidable/visible.
- [ ] Press Q once: bridge disappears; crossing without a bridge causes fall and respawn.
- [ ] Cross bridge in view 2/4; touching gold goal loads Stage 2.
- [ ] Stage 2 Bridge One appears in view 2/4; cross it to the middle platform.
- [ ] Press E again to reach view 3/4; Bridge Two appears; reach the final gold goal.
- [ ] Finish area displays demo complete; leaderstats Stage = 3.
- [ ] Q/E and onscreen buttons work; keyboard button-spam is throttled.

## Persistence (requires published test place and Studio API access)

- [ ] Reach Stage 2 or 3, leave play mode, and rejoin; appropriate stage reloads.
- [ ] If DataStore is disabled, progress still works *within* the session; server logs a warning.
- [ ] Save failures do not overwrite loaded progress with Stage 1 after a failed read.

## Multiplayer

- [ ] Start 2-player Studio test; players spawn at separate puzzle-room coordinates.
- [ ] Rotating one player's view does not alter the other player's bridge collisions.
- [ ] One player's goal cannot advance another player's Stage.
- [ ] On player leave, their private room is destroyed.

## Edge cases and known production gaps

- [ ] Jump mid-bridge and rotate: bridge disappears; player can fall (intentional).
- [ ] Test 16:9 / portrait phone UIs; improve mobile layout if buttons overlap.
- [ ] Performance and accessibility QA still required; current HUD has fixed dimensions.
- [ ] Goal trigger currently checks player membership and stage, but not full path proof. Improve before monetization/rewards.
- [ ] Confirm no misleading thumbnail claims; only two puzzle levels exist in this prototype.
