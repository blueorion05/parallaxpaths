# PP-DUO-004 — Twin Paths competition

Development place 127176765363804, universe 10772215833. Permanent Duo competition is independent of Solo IQ, unlocks, receipts and commerce. Never publish as part of this task. Studio uses an isolated memory adapter even when the normal Studio profile is Manual.

## Identity and schema

`DuoRecords.team(a,b)` uses positive integer immutable UserIds, sorted and formatted as `<lower>_<higher>`. Roles and changing display names cannot create another team. Durations are positive integer milliseconds, ordered ascending without a packed floating-point tie-breaker. Equal times use the ordered store's key ordering for display; canonical equal-time metadata chooses a deterministic GUID.

All names below have the `PP_Duo1_` prefix:

| Store | Key | Value / responsibility |
| --- | --- | --- |
| Teams (standard) | canonical team | schema, sorted users, best and latest immutable completion metadata |
| Teams (standard) | `w<weekStart>/<team>` | independent weekly canonical best/latest |
| Runs (standard) | server GUID | immutable verified run, known previous best, delivered flag |
| Pending (ordered) | server GUID | finish/retry timestamp; durable delivery discovery |
| All (ordered) | team | minimum canonical all-time milliseconds |
| W&lt;weekStart&gt; (ordered) | team | minimum canonical weekly milliseconds |
| U&lt;UserId&gt; (ordered) | team | that account's fastest partner records |
| Rewards (standard) | UserId | orbit, Pilot/Pathfinder completion flags, linked, perfect, first granting GUIDs, last eligible timestamp, optional external badge delivery |

Run metadata contains GUID, team, both role UserIds, milliseconds, server UTC finish timestamp, team deaths, week and course season. Best metadata includes its finish timestamp and role assignment. Latest metadata can represent a slower replay. An aggregate completion counter is deliberately omitted; the permanent GUID receipts provide duplicate protection without an ever-growing receipt array inside one team value.

Monday 00:00 UTC begins a week. The exclusive end is the following Monday. Partition selection uses the verified server finish timestamp, so delayed prior-week writes cannot enter the next week. The UI displays inclusive calendar dates and UTC. Old partitions and achievements are retained; no mass deletion/reset or rank reward exists.

## Transaction, concurrency and repair

The server first synchronously freezes eligibility and the completion packet. It queues the GUID before committing the immutable run receipt, then merges canonical records with `UpdateAsync`, projects their minimum times into ordered stores, merges both independent reward accounts and partner indexes, and marks the receipt delivered before removing the pending key. Every effect is an idempotent minimum, maximum or permanent boolean union. A reused GUID with different immutable metadata is rejected. Transform callbacks do not yield or perform service calls.

Two servers can deliver the same receipt, different improvements, opposite roles or reordered results safely. Neither an older writer nor a slower completion can worsen a best. Reward delivery uses UserIds and separate records, so it does not depend on either participant remaining connected or acquiring a Solo profile lease.

The outbox worker processes five pending entries every 20 seconds and continues across servers/restarts. Missing-journal queue entries and failed deliveries move behind other work rather than blocking the queue. Queue-only orphan entries are retained; operational cleanup would need an explicit maintenance policy, not an unsafe automatic expiry racing a delayed journal write. A receipt committed before shutdown remains eligible for repair. A complete storage outage before the first durable receipt cannot promise recovery after process loss: the UI explicitly says the permanent record is unconfirmed. Six foreground attempts use capped backoff; shutdown waits up to 25 seconds for active submissions.

Canonical reads validate each displayed ordered row. A contradictory row is suppressed with a repair status; a stale slower projection is reconciled from canonical data. Missing projections remain discoverable through the durable outbox. The system intentionally permits visible eventual consistency, rather than claiming cross-key atomicity. Previous best means the best known when this receipt was first committed; a concurrent faster result can supersede the finishing team's result. Receipt retry preserves that known comparison and first reward GUIDs.

## Ranking queries and budgets

All-Time and Weekly return bounded Top 50 results. Each cold query uses one ordered read plus up to 50 canonical reads; server responses cache for two minutes. Player requests require a nearby Nexus body, no active pod/Duo session, a recognized view, one in-flight request and a three-second minimum interval. There is no arbitrary client DataStore key query and no save on timer ticks.

Friends is explicitly a **sample**, ranked only within that sample: the viewer's best 20 teams plus each of up to eight friends' best three teams. Friends are the lowest UserIds among at most 100 entries from the first friendship API page. It needs at most nine ordered reads and 44 canonical reads before deduplication. It never filters only the global Top 50, scans all teams, enumerates possible pairs or saves friendship lists. Friendship API failure produces an unavailable state. It does not claim a complete friends ranking.

My teams returns the viewer's fastest 50 partner teams. Exact partner lookup takes a numeric partner UserId and computes only the viewer's own pair key, including pairs outside Top 50. Rows show the latest completion date/time, duration and deaths independently of the best. UserService resolves current usernames in batches; online names take precedence, caches expire after ten minutes, and failures fall back to immutable `User <id>` labels. Roblox's native avatar inspection opens from either username.

These bounds control per-query work, not total universe load. Cold servers and many distinct Friends queries can still exhaust Roblox budgets. Calls fail visibly and retry through bounded request/backoff paths; no production capacity or latency claim is established by memory tests. Receipt, weekly and per-user index growth needs monitoring before release. No production DataStore was read or written for verification.

## Ranked integrity and rewards

Only the server's checkpoint-10 callback invokes the competition service. It requires the current GUID, current epoch, both live authorized participant/character references and memberships, the parked Pilot state, all ten ordered proof entries, normal movement limits, no equipped coil, and no flagged authorization. Existing movement, supported traversal, private optical crossing, real-jump evidence and recovery validation remain in force. A paid benefit seen during traversal latches the run unranked. No client sends a duration, run-valid flag, checkpoint proof or reward request.

Ordinary deaths/recovery retain GUID, clock and completed proof and increment one team death before respawn. Repeated callbacks join the same recovery. The finish duration and death count remain finalized after completion; later recovery cannot change its deathless eligibility. New mutually consented replay receives a fresh GUID and checkpoint zero. Studio completions exit before constructing/submitting production transactions or granting permanent rewards.

Twin Orbit is an added Sphere Collection key, `sphere.twinorbit.v1`: blue material, two restrained gold interlocking orbital paths, no particles or physical benefits. Existing Solo/premium entries keep their keys and ownership. The existing renderer handles the cosmetic in Solo and shared Pilot sphere presentation.

Linked Minds is `title.linkedminds`, earned after completing both roles, possibly with different partners. It reuses the existing title catalogue, equip/unequip and nearby nameplate presentation; it is also directly selectable from Sphere Collection. Perfect Synchrony is a permanent internal flag for a verified zero-team-death finish. Both participants receive their appropriate independent flags. Solo profile refreshes and commerce mutations overlay verified Duo ownership without replacing prior inventory, tickets or receipts.

`DuoCompetitionService.perfectSynchronyBadgeId = 0` is deliberately disabled. External awarding requires an approved, enabled Perfect Synchrony badge belonging to universe 10772215833 and its real ID in that slot. No badge was invented, created or borrowed. Online/rejoin delivery retries external failures while preserving the internal achievement. Sphere and title artwork use native geometry/text and require no uploaded asset.

## Presentation and verification

A limestone/sandstone/gold board sits beside the pods at Nexus-local (74, 7.5, 30), outside both pod entry aprons. It is noncolliding and adds no lights. The in-world face presents top teams with three tab actions. Nearby players can explicitly open the compact, scrollable records reader; no screen panel auto-opens. The reader participates in the existing modal/gameplay exclusion, keeps native Backpack policy and closes on leaving the area or entering a pod.

Victory retains Return to Nexus and two-party Replay Together, adding both usernames, final milliseconds, known previous pair best, actual improvement, deathless status, personal newly unlocked rewards and explicit Saving/Pending/Unsaved/Studio states. The final reader is at most 580×440 and victory 460×230 logical pixels, bounded by the safe area. Fast tab changes queue the latest requested view behind the server query rate limit. The gameplay HUD remains minimal.

Unmapped `tests/Duo004*` fixtures and the existing production-input Duo driver exercise isolated storage and real clients. Test-only seeded rankings/victory previews are display fixtures, not earned records. See `evidence/PP-DUO-004` for actual results, preservation checks, cleanup and final saved state. Live rankings, real DataStore contention/budgets, badge delivery, physical touch/gamepad comfort and unaided cooperative balance require separate release QA.
