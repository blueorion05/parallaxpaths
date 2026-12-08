# PP-ADMIN-001 — Secure Admin Control Center

Development place: `127176765363804`; universe: `10772215833`.
Baseline: cloud version 488, all 120 mapped sources matched before edits.
Saved cloud development version: **500**, unpublished (reported by Studio Save).
The loaded DataModel still identifies its original baseline as version 488;
the save response is the evidence for version 500. Git checkpoint is recorded in
the completion report. Do not publish.

## Authorization and access

`AdminConfig`, `AdminPolicy`, `AdminService`, `AdminActions`, `AdminState` and
`AdminTransactions` are server-only. `AdminPanel` is the presentation module.
One dedicated `AdminControl` RemoteFunction accepts an enumerated protocol;
the old Operations `Admin` remote path is inert and its Creator entry is hidden.

The group-owned experience resolves `GroupService:GetGroupInfoAsync(game.CreatorId).Owner.Id`.
It also supports an optional immutable server configuration UserId. Neither a
display name nor a group rank grants access. Group ownership is reverified on
requests after 60 seconds; verification failure removes authority. The actual
signed-in owner account received access without an override during testing.

The optional immutable Moderator UserId list is empty by default. Moderators see
server/player identity and progression, current Duo sessions, and their own kick
history. They may kick ordinary players. They cannot change IQ, inventory,
progression, competition, permissions, or purchased ownership. The owner and
equally privileged administrators are protected. Owner access can moderate a
lower-privileged moderator, but cannot kick the owner.

Every request checks authority and a per-user request budget. Mutations also
check the connected target, profile availability, whitelisted arguments, reason,
preview expiry, current wallet revision, and authoritative before-state. A
confirmation ID belongs to the administrator who requested it. Operational
actions revalidate their target/session after audit preparation yields.

## Dashboard and inspector

Eight sections cover Overview, Players, IQ & Progress, Inventory & Rewards,
Duo Management, Developer Tools, Moderation, and Audit Logs. Short landscape
screens use a Sections menu; taller screens use scrolling navigation. Controls
use the existing typography with the brief's navy, limestone, cyan and gold.
There are no animated transitions. All actions use `Activated` and selectable
controls; F8 toggles the panel and controller Back closes it.

The panel joins the existing Solo/Duo modal input owner, cancels sphere gestures,
pauses movement/holds, and blocks automatic pod capture. Closing restores the
current context. Teardown can release its pod guard even while another admin
request is busy. CoreGui remains available; the layout reserves Backpack space.
The native Roblox menu closes the panel normally.

Overview reports this server's JobId, uptime, players, Solo contexts, queued
players, pairs, audit reachability, persistence/competition modes and recent
actions. Polling is bounded to 15 seconds while open. There is no fabricated
universe-wide activity feed. Ordinary users receive no admin GUI.

Connected-player search accepts username or immutable UserId. The owner can
inspect current mode/level, highest access, completed/skipped levels, earned and
effective IQ, per-level bests, sphere/title ownership and equipment, tickets,
trial expiry timestamps, verified pass cache, Duo role/partner/checkpoint/time,
and earned Duo achievements. Snapshot timestamps and refresh actions make
staleness explicit. Raw receipts and storage credentials are never sent.

## IQ, rewards and progression

Earned Solo IQ remains `wallet.performance.total` / `wallet.gleams` internally.
`wallet.admin.adjustment` is separate. Public IQ and the player-list IQ value
display `max(0, earned + adjustment)`. Mastery, efficiency, per-level bests, and
IQ-milestone skins continue to use earned performance exclusively. The collection
summary distinguishes earned and displayed IQ when an adjustment exists.

Add, deduct, set and exact compensating reversal use integer limits in
`AdminConfig`: effective IQ 0–100,000; single delta at most 10,000. Set calculates
the adjustment from authoritative current earned IQ. A concurrent earned-IQ
change invalidates the preview instead of overwriting performance evidence.

Sphere and supported Title grants add a promotional source under
`wallet.admin.grants[transactionId]`. Existing earned/purchased maps remain
separate. Normal equip and title rendering accept the ownership projection.
Grants never automatically equip. Reversal removes only that source; independent
purchase, achievement, or other grant ownership survives. Reversing the last
source of an equipped item restores a valid default or unequips the title.
An admin Twin Orbit/Linked Minds grant does not fabricate achievement proof.

Hint Ticket grants use a separate per-grant pool. Hints consume that pool before
the existing paid/free wallet balance. The original receipt journal and paid
balance remain unchanged. Full reversal is allowed only while the entire grant
is unspent. Consumed grants return an explicit unsafe-reversal result; there is
no paid-ticket deduction. A separate reasoned grant is available for compensation.
Levels 1–3 retain their free tutorials and later levels retain authored paid tiers.

Progress repair is additive: it raises released-level access and marks an
unsolved repaired destination replayable through the existing skipped/access
model. It never invents a completion, time or IQ, changes the current live level,
or modifies geometry. Existing tutorial prerequisites remain enforced. Downgrade,
reset and completion-proof fabrication are excluded.

## Transactions, audit and recovery

The sequence is: durable monthly journal Prepared entry, existing profile
`UpdateAsync` mutation with an idempotency proof in that same profile, then durable
journal result. `LiveOperations:change` merges current progression, earned clears,
and Duo rewards; admin code never replaces an entire stale profile or edits an
offline account. The existing architecture uses merged profile updates, not a
new claim of globally leased profiles. There is no new offline writer.

There is **no cross-key atomicity**. A profile write failure returns Pending,
because its remote commit might have succeeded. A confirmed profile commit with
failed journal finalization returns CommittedAuditPending. Retry the same ID;
the profile proof prevents duplication. Prepared profile transactions can also
be reviewed and resumed from Audit Logs after reconnecting. A recovering owner's
identity is recorded separately from the original actor. Status events append to
each immutable transaction identity and do not regress Committed to Prepared.

Operational kick/announcement/end-session actions execute at most once per live
confirmation. If final audit delivery fails, the result says it completed with
audit pending; do not repeat it blindly. A crash between operational preparation
and outcome logging leaves an explicitly uncertain Prepared entry. Those entries
require inspection, and cannot be automatically replayed from another server.

Retention is indefinite: no automatic deletion of audit entries or profile
idempotency proofs. Journal storage is partitioned by UTC month, capped at 2,000
transactions per month. Retrieval is 50 entries per page with a continuation ID
and month selector. Profiles admit at most 1,000 administrative transactions.
Capacity exhaustion fails closed; it requires a deliberate schema/archive
migration, rather than pruning proofs and risking duplicate application.
Reasons are limited to 180 bytes; receipts/secrets are excluded from audit data.

## Duo, diagnostics and moderation

Current pairs expose Pilot, Pathfinder, state, checkpoint, server-derived elapsed
time, deaths, recovery and competitive delivery status. End Session Safely binds
its confirmation to the current GUID and invokes `DuoService:finish`, preserving
the existing grant revocation, camera/body restoration, Nexus return and valid
completed-record delivery. No artificial checkpoint/completion or role transfer
is exposed. Competition inspection is read-only: existing All-Time/Weekly
readers, canonical pair best, current-server delivery jobs and a bounded five-row
durable outbox sample. Empty/repairing/unavailable states remain explicit.

Diagnostics show server gravity/frame, hold/protocol state, active context,
support, velocity, optical route state, recovery and camera context. The camera
label describes the server's context; it is not a claim to know another client's
exact local free-look pose. Optional character outlines are local and removable.

Studio test writes require explicit Ephemeral mode. Manual mode rejects them.
IQ/ticket/skin/title test grants use memory profiles, mark the affected Solo
attempt non-scoring, clear pending test performance, and invalidate a live Duo
rank attempt. Level navigation reuses `/pp level` safeguards. Recovery debugging
uses the existing death/checkpoint lifecycle, with reason and confirmation.
These capabilities never obtain production player stores in Studio.

Kicks require a reason and confirmation. Announcements are owner-only,
current-server only, Roblox-filtered, and limited to one per 60 seconds. They use
the existing short notification presentation. No bans, mass moderation,
cross-server broadcast or leaderboard editing is exposed.

## Verification and limits

See [the evidence index](evidence/PP-ADMIN-001/README.md).

- 49 isolated admin reducer, policy, transaction, audit and entitlement checks.
- Three additional isolated modal checks confirmed teardown during a busy request;
  an actual Manual-mode grant preview was rejected as required.
- 44 actual three-client checks, including real filtered kick/announcement,
  physical pod launch, recovery, safe Duo ending, and Guide/Watch restoration.
- 12 real isolated DataStore checks across two fresh Run servers. Four synthetic
  grants/corrections persisted, restored, and retried without duplication.
- Existing suites: 30 Duo competition, 41 sphere policy and 73 sphere pass
  integration checks passed. Native purchases were not made.
- Native owner access, pointer navigation, controller Back, native system-menu
  preservation, desktop and emulated narrow landscape layouts were observed.
- All 127 mapped sources matched Studio after fixture cleanup.

The old SphereGesture suite stops at its missing Level 16 fixture. The released
registry still has nine Solo levels and was not modified. Its full historical
pass is not claimed. The pass integration suite initially refused its missing
Studio opt-in, then passed all 73 checks with the required isolated opt-in.

Production load, real-player reconnects, storage throttling at scale, ownership
transfer during live service outages, physical phones/controllers, and full
competitive course replay are not verified here. Real durability used synthetic
QA stores and a unique scope, never production player records. The actual three
clients used Ephemeral profiles. Existing completed Duo records were covered by
isolated backend regressions; a new legitimate ten-section competitive clear was
not performed for this milestone. Offline editing and the excluded high-risk
features remain deferred.

Final state: Manual profile mode, default viewport, no temporary fixtures,
unpublished development save. Marketplace settings and all four unrelated
untracked place snapshots were preserved.
