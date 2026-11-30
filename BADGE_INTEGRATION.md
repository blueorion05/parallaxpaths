# PP-BADGE-001 — Badge integration and verification

Verified 28 November 2026 in development place **127176765363804**, universe
**10772215833**. Code/configuration is ready for an authorized live deployment
and native award test. Real awarding and notification remain unverified.
No publishing, restart of live servers, badge creation, real award, purchase,
catalogue write or production player DataStore access occurred.

`purchasesEnabled` was already **true** in the workspace and Studio at task entry
and was preserved. Earlier PP-MON checkout=false reports describe an older state.

## Implementation and configuration

- `src/WelcomeBadge.luau` is unchanged. ServerMain calls `welcomeBadge:join` before
  `loadProgress`; BadgeService work runs in a separate spawned job. Ownership,
  metadata and award calls are protected. Only confirmed nonownership proceeds
  to an enabled badge's AwardBadgeAsync. Three attempts use two/four second waits
  and recheck ownership after uncertain results. Exhaustion logs a server warning
  without interrupting player initialization.
- Every new Player session checks eligibility, including returning nonowners.
  Existing owners stop after ownership lookup. The weak-key session guard prevents
  duplicate join/respawn jobs; departure checks prevent subsequent service calls.
  Studio's default guard exits before any badge service work. Tests inject fake
  services only. No client event, custom popup or saved badge flag was added.
- `src/BadgeRegistry.luau` is the frozen server-only configuration source, mapped
  as `ServerScriptService.ParallaxBadgeRegistry` in `default.project.json`.
  ProductRegistry retains `welcomeBadgeId` and `currentBadgeId` compatibility aliases.
  Welcome is the only enabled entry: **1732062848702578**, icon **136551625143194**.
- SolveTwelve, DailyStreak, Gameplay, Discovery and LimitedTime entries are disabled
  with ID 0. These reserve categories, not actual Roblox badge assets. Adding an
  entry does not install an awarding hook. No additional badges were activated.
- `LiveOperations:badge` delegates its historical, fixed Levels 1–12 requirement
  to `BadgeRegistry.hasRequiredSolves`. It requires exact true values in trusted
  server completion data; unlocks and skips do not count. ServerMain writes a solve
  and removes skipped status after existing goal/evidence validation. No remote
  accepts a badge achievement claim. Only Levels 1–5 are currently playable;
  SolveTwelve remains unconfigured.

Future activation requires an approved ID, explicit enabling, server validation
and targeted tests. Streak evidence must follow a committed daily transaction;
discoveries require server-observed conditions; limited events also require a
server UTC window. Client claims are not evidence. Historical progress migration
is unchanged: a future badge requiring newly observed clears needs its own evidence
policy. The dormant legacy milestone retains its original one-shot service behavior;
registry membership does not give it WelcomeBadge's retry handling.

## Actual tests and evidence

- Rojo build succeeded. Studio matched the new registry and ProductRegistry,
  contained the milestone delegation, and retained the unchanged WelcomeBadge.
- **14/14 regression groups passed in Studio Edit and again in Server Play** using
  `tests/Badges.studio.luau`: asynchronous scheduling, duplicate joins, owners,
  returning nonowners, ownership/metadata/award failures, transient recovery,
  disabled badges, uncertain/false award results, two/four second retry timing,
  departure during service calls, default Studio exclusion, disabled future entries,
  compatibility IDs, and rejection of unlock/skip/truthy completion claims.
- Default Play created a character at Level 1 with the Studio badge guard enabled,
  milestone ID 0, checkout still true and no ServerStorage test attributes. The
  existing IsStudio memory-profile path remained in effect. Studio returned to Edit;
  temporary regression modules were destroyed. No badge/initialization errors were
  observed; unrelated plugin and asset 203785492 warnings appeared in the console.
- Fresh BadgeService:GetBadgeInfoAsync reported Welcome!, enabled=true, expected
  description and icon. Public badge metadata independently confirmed the universe
  and root place. The Completed public thumbnail visually matched approved
  `assets/badges/Welcome.png`. No artwork change was needed.
- `evidence/PP-BADGE-001/` contains public metadata, thumbnail response, downloaded
  artwork and regression results. `git diff --check` passed. Receipt processing,
  monetization values, progression storage, gameplay and UI were not changed.

## Remaining live verification

In a separately authorized deployment/test phase, verify the intended revision is
running in a new server of this universe. Join with a real nonowner, confirm badge
ownership and Roblox's native notification, then rejoin as an owner and confirm no
repeat award. Also join with a returning account that lacks the badge. An outage
may exhaust session retries; a later join retries. Studio cannot prove live awards,
notification visibility or live API availability. No live operations are authorized
by this report.
