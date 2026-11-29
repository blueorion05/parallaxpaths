# PP-DEV-001 — Persistent manual Studio progression

Implemented on 29 November 2026 in development place **127176765363804**.
Saved as **development version 296**, unpublished.
Manual persistence is intentionally enabled in the saved development place.
No production player records were accessed or modified. Nothing was published.

## Use

Studio API access was already enabled and was verified with isolated development
reads and writes. The required setting is **Experience/Game Settings → Security →
Enable Studio Access to API Services**. No additional Studio setting is required.
See [Roblox's DataStore documentation](https://create.roblox.com/docs/cloud-services/data-stores).

In Edit, run `STUDIO_TEST_PROFILE.luau` with `MODE="Manual"`, or use:

```luau
game.ServerStorage:SetAttribute("ParallaxStudioProfile", "Manual")
game.ServerStorage:SetAttribute("ParallaxTestStage", nil)
```

Press Play. Normal clears, unlocks, tutorial status and the normal active level
are saved automatically. Stop, then Play again to resume. The active replay
level is stored separately from the legacy `stage`/highest-unlock field.
An unnumbered waiting destination is restored only while all current registered
levels are complete. A newly registered successor follows normal progression.

Type these Studio-only commands in Roblox chat:

| Command | Effect |
| --- | --- |
| `/pp level 7` | Load any valid registered level as a targeted test. No clear, unlock or IQ reward is granted by completing that target. |
| `/pp resume` | Return to the normal active level and progression. |
| `/pp save` | Finish the current development progress write. |
| `/pp reset` | Reset this development profile and return to Level1. Production records are never involved. |
| `/pp status` | Show Manual/Ephemeral mode, current level, target status and save status. |

When chat is unavailable, use the **Server** Command Bar during Play:

```luau
game.ServerStorage.ParallaxStudioCommand:Invoke(game.Players:GetPlayers()[1], "level", 7)
-- Other verbs: "resume", "save", "reset", "status".
```

A new development profile starts fresh. Previous ephemeral test sessions cannot
be recovered retroactively. Use the target command to inspect new content without
replaying earlier levels. Stopping inside a target restores the previous normal
active level on the next Play. Target tutorial changes are also isolated.

The wallet, test grants and receipt journal retain the existing Studio memory
path. This feature persists progression, not simulated purchases or IQ balances.

## Storage and safeguards

`src/StudioProgress.luau` uses one fixed name,
**`ParallaxPaths_STUDIO_Progress_v1`**, with scope
**`place_127176765363804`** and keys **`manual/user_<UserId>`**. It never accepts
a configurable DataStore name. The optional `ParallaxStudioProfileSlot` attribute
selects an isolated key prefix (1–16 letters, digits, underscores or hyphens).
Validation used `ppdev001`, leaving the default `manual` profile untouched.

The development-only envelope contains `schema`, a session owner, reset generation,
`progress` using the existing serialization, and `active`. Progress saves include
completed/skipped levels, highest unlock and tutorial status. Rewards and receipts
are absent. `UpdateAsync` provides atomic writes; a session fence prevents an
older Studio session from overwriting a newer session for the same profile.
Reset waits for the current worker, discards queued old payloads and advances the
generation. Writes are coalesced, with explicit save and bounded shutdown flushes.

Manual persistence requires all of:

- `RunService:IsStudio()`.
- The exact main development place ID.
- `ServerStorage.ParallaxStudioProfile="Manual"`.
- No `ParallaxTest*` attribute and no `ParallaxMonetizationTest` attribute.

Published servers cannot enable persistence or developer commands by copying
these attributes. Every development I/O method also checks `IsStudio()`. Commands
are registered only in Studio: a server-only BindableFunction and TextChatCommand,
with no client-writable development RemoteEvent. Target state is server-owned.

The original production DataStore branch and production receipt/audit mappings
remain unchanged. Studio commerce still receives the original memory-fixture
context, even in Manual mode, so it cannot fall through to production ledgers.
A failed development load leaves a fresh ephemeral profile and disables writes
to the unread development record. It never falls back to production records.

## Automated tests and modes

- `MODE="Fresh"` (or no profile attribute) retains fresh ephemeral profiles.
- `MODE="Explore"` retains the earlier repeatable memory baseline.
- Any `ParallaxTest*` fixture overrides Manual and forces ephemeral operation.
  Presence of a fixture attribute is sufficient, including a false-valued one.
- `ParallaxMonetizationTest` also forces ephemeral operation.
- `/pp reset` in an ephemeral session resets only that session; it cannot reset
  or overwrite the saved manual profile.

Remove fixture attributes when returning to manual testing, then check `/pp status`.
Local place-ID-zero copies remain ephemeral. No Studio API setting was changed by
this task; the setting was already enabled, as the user confirmed.

## Actual validation

Separate Play/Stop sessions verified:

1. A fresh isolated Manual profile completed Level1 through the real sphere,
   optical crossing and server goal check. Level2 became unlocked and active.
   An explicit save and Stop wrote active=2, highest=2 and completion1, without a
   rewards field.
2. The next Play restored Level2 with Level1 completed and the Studio wallet fresh.
   Ordinary selection replayed Level1. `/pp level 7` then loaded an unearned target.
   Its temporarily aligned geometry cleared on the server without granting
   completion7 or IQ. Saving and stopping while targeted retained normal active=1
   and highest=2, with no Level7 completion.
3. Manual remained configured while fixture6 forced an Ephemeral session. A real
   Level6 run cleared in 25.70s and advanced into Level7. Ephemeral reset returned
   to Level1. After Stop, the saved Manual envelope was unchanged, including owner,
   generation, active level and progress.
4. Manual restored the Level1 replay. Ordinary selection of Level2 succeeded,
   proving the unlock survived. Development reset and save returned to Level1.
5. Another Play restored the reset profile: active=1, highest=1, no completions.
   Ordinary Level2 selection was refused.

The native `/pp status` command fired its server handler. Automation's
`TextChannel:SendAsync` response stalled after dispatch; its server-side effect
was confirmed, and the same handler was exercised through the Command Bar for
the remaining commands.
The chat binding uses [TextChatCommand](https://create.roblox.com/docs/reference/engine/classes/TextChatCommand).

`tests/StudioProgress.studio.luau` passed fake-store contracts for production,
wrong-place and default-mode gates; fixture precedence; progress/active restore;
session fencing; target isolation; reset generation; and progression-only storage.
Production guards were tested through policy contracts and source inspection,
not by publishing or running a live production server.

Existing Levels1–6 installed-content suites, tutorial/save compatibility,
continuous SO(3)/protocol and optics checks passed. Rojo build and diff checks
passed. The server source in Studio matched the UTF-8 workspace source.

## Files and repeat checks

- `src/StudioProgress.luau`: isolated progress persistence and write lifecycle.
- `src/ServerMain.server.luau`: Studio load, capture, restore, commands, target
  isolation and shutdown integration. Shared physics and camera were not changed.
- `STUDIO_TEST_PROFILE.luau`: explicit Manual/Explore/Fresh selection.
- `default.project.json`: new server module mapping.
- `tests/StudioProgress.studio.luau`: fake-store contracts, no network access.
- `tests/StudioManualClear.client.studio.luau`: real Level1 validation on a fresh
  Manual validation slot; run only when a deliberate development clear is wanted.
- `evidence/PP-DEV-001-LV07/validation-results.json`: saved validation results.

To repeat persistence QA, choose a separate slot in Edit, enable Manual, clear
a level normally, save, Stop/Play and check both ordinary replay and successor
access. Run a fixture session between manual sessions and compare the isolated
record. Reset that validation slot, then Stop/Play once more. Remove the slot and
fixture attributes afterwards. Use `/pp save` to confirm a write before abruptly
closing Studio; forced process termination cannot guarantee shutdown callbacks.

No publishing, production data access or production reset is part of this workflow.
