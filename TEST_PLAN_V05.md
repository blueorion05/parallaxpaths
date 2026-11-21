# Parallax Paths v0.5 test plan

Run in an isolated copy of the Studio place. Use a separate published test experience for DataStore cases.

## Installation and build

- [ ] Run the installer twice in Edit mode. The first run creates missing Stage 5 and Stage 6 templates. The second preserves every existing stage, including any customized Stage 5 or Stage 6.
- [ ] Verify the Stage 3 goal and Stage 4 seam parts exist. Sync with Rojo and check all four mapped scripts and modules. Start Play and check Output.
- [ ] In a scratch copy, temporarily rename Stage 5, then start a fresh server. Check that Levels 1–4 remain available, the server reports the missing template, and neither Level 5 nor Level 6 can be loaded.

## Solo and selector

- [ ] Start with a clean test profile. Spawn at Level 1. Open and close Levels using mouse and touch. Check narrow portrait and landscape safe areas, scrolling, and access to Close and Continue.
- [ ] Check current, completed, unlocked and locked states. Select an unlocked level and confirm the selector closes. Check that locked, unregistered, fractional and invalid level IDs are rejected by the server. Rapid repeated selection should not move the player more than once in the rate-limit window.
- [ ] Clear Stages 1–4 with their original geometry. Test Q/E and touch arrows, private bridge visibility, Level 3's portal, Stage 4's seam HUD and transfer, and a fall and respawn. The Level 4 goal should unlock and enter Level 5 after a valid seam crossing.
- [ ] At Level 5, follow the View 2, View 3, View 1 arch cues in order. Cross on foot and rotate from safe ground. Check that Show Hint helps and that the goal unlocks Level 6.
- [ ] At Level 6, use View 3 to reveal the ledge. Verify a comfortable camera angle, simple walkable route, optional hint, fall recovery, and the available-levels completion message.
- [ ] Replay Level 1 after unlocking Level 6. Check that a replay clear stays at Level 1, preserves Continue at Level 6, and shows completion. Select Continue and verify that the selector closes and returns the player to their furthest available unlock.
- [ ] In a development copy with a catalogue exceeding 20 entries, check page navigation, the page containing the current level, and Continue across pages.

## DataStore

- [ ] Use `luau tests/Progression.test.luau` to check migration, concurrent merging, replays, unavailable content, and a newly published successor. Run this from the repository root with the standalone Luau CLI.
- [ ] In the published test experience, start with a legacy Stage 4 record and an unrelated metadata field. Verify Levels 1–3 are completed, Level 4 is current, and Levels 5–6 are locked. Clear Level 4 and confirm the field survives a save.
- [ ] Clear Levels 5 and 6, replay Level 1, leave, then rejoin. Verify the saved completions and furthest unlocked level. Repeat with a test rejoin after shutdown.
- [ ] Test a failed, disabled DataStore load. Verify that the selector shows the save warning, session gameplay works, and test progress does not overwrite the stored record.
- [ ] In a development copy, enable a successor with a higher, nonconsecutive ID. A returning profile that completed the old last level should unlock it. A profile that only reached that level should still need to clear it.

## Multiplayer

- [ ] Use a three-client Studio test. Have two players occupy the same room in different views. Verify avatar visibility, independent bridge collision and visibility, and independent progression. Move one player to a different level and back. Confirm the other player stays in place and their room remains usable.
- [ ] Test accepted, declined, and expired Control Sync requests. During accepted Sync verify owner movement, shared rotation for the pair, and independent POV for the third player. Test Stop from both sides and check restored input and helper view.
- [ ] During Sync, have either participant select a different unlocked level. Verify the session ends and the other participant remains in their original room. Repeat with death, disconnect and progression through a goal.
- [ ] Watch a teammate, then enter another level and check that Watch exits. Confirm exit also works when the watched teammate leaves the chamber.
- [ ] Verify pings reach the current chamber and that their positions follow the sender. Compare room counts before and after players move or leave. Empty rooms should be released without disrupting any occupied room.
