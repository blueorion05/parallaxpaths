# PP-LV08-BUILD-001 — The Fractured Stairway

Built on 29 November 2026 in development place 127176765363804. Saved development
version **319** to Roblox; not published. Test fixtures and results were removed.
Levels 1–7 retain their source and installed geometry. IDs 9–16 remain reserved.

## Authored level

A sandstone starting island, azure paving, entrance lintel, banners, hanging vines
and the established golden pedestal lead to a monumental 17-tread suspended stair.
Two gold pivot hubs and stationary decorated piers emphasize its physical axis.
The stair begins at local pitch55; pitch0 provides the walkable ascent. The existing
golden sphere is configured for pitch0–55 only, at the established 90 degrees/second
rate, 14-stud interaction radius and shared sensitivity/rendering/input adapters.

The ascent rises from8 to24 studs. An upper landing precedes exactly three
16×16-stud floating platforms at26/28/30 studs. The destination is at32 studs,
with an exposed reused golden portal and no enclosure, kill parts or moving hazards.
The four jumps have approximately4.5/5/5/6-stud forward edge gaps, two-stud rises
and overlapping lateral landing corridors. Foundations are physical, tapered and
offset; spawn-to-goal separation is approximately170 studs. Gravity alternatives
remain available under existing server movement/goal checks, without an angle gate.

Small rotation-clearance seams at the terraces are crossed by normal walking;
no jump is needed between the start, staircase and upper landing. The whole
authored pitch sweep is clear of static colliders. Piers stay outside its width.
The source model remains initially misaligned; each player receives the existing
server-owned private model and colliders. Released pose/reset behavior is inherited.

## Physics finding

The first discrete solid-tread trial caught the existing spherical gravity body
on a one-stud riser. This was resolved in Level8 geometry with one invisible,
continuous inclined support plane under the visible treads. The shared gravity,
jump, camera, object-control and blue sphere modules were not changed. The next
actual ascent passed without jumping. This is an authored collision treatment,
not a new movement mechanic. Visible treads and ornaments are noncolliding.

The first automated route also overshot a small intermediate movement target;
the fixture now uses the existing slower production packet cadence and generous
arrival tolerance. This did not require a gameplay change.

## Verification

Native E opened the golden panel from the real pedestal. Native vertical mouse
drags changed physical pitch55→44.589 and44.589→52.269. A measured downward drag
from52.269→15.149 compared the actual rendered sphere delta with the server model
delta in camera space: signed-axis dot1, approximately0.64787/0.64792 radians.
Further native dragging reached pitch0 and Done released control. Personal
navigation remained identity throughout. This validates desktop native input;
physical touch/gamepad QA remains outstanding.

The final continuous-support physical route used the real ProximityPrompt and
normal validated object/movement/jump packets. It walked up the staircase,
completed four unboosted jumps, reached the portal, received server-confirmed
Level8 completion and transferred to the existing context0 waiting platform.
Measured jump rises were about5.57–5.59 studs. No avatar teleport, velocity write,
model alignment, completion injection or production data access was used.
This automated physics run is not a full native keyboard/device playthrough.

Multiplayer automation initially timed out before assertions because the fixture
started before its runtime remotes were ready. Startup now waits for remotes and
uses an explicit two-client readiness handshake. A subsequent early visibility
assertion caught one client before foreign rendering settled (modifier0 rather
than1); waiting for render readiness resolved it without changing runtime code.
The final two-client run passed all seven checks: independent actual pitch,
hidden foreign stairs/shadows, retained personal frames, physical traversal and
completion for A while B retained pitch55/Level8/no IQ, then B's independent
physical clear and waiting transfer. Both used the complete four-jump route.

ObjectDirection also passed144 signed-axis comparisons and48 live navigator
adapter cases covering both signs of pitch/yaw/roll, view/pivot bases, rebasing
and acknowledgements. Shared renderer and gesture source remains unchanged.

Installed-content regressions for all eight levels passed. Level7 retained138
aligned-floor samples; its successor fixture now expects Level8. The Level8
geometry contract checked221 poses over pitch0–55 at quarter-degree intervals.
ObjectMath, ObjectSafety, ObjectProtocol and StudioProgress contracts passed.
Rojo build and diff whitespace checks passed. Source synchronization used targeted
Studio writes matching the Rojo mapping, without exercising Rojo plugin transport.

Manual persistence remains configured. Test fixtures override it with memory-only
profiles. Developer command and persistence code is unchanged; no default Manual
record was reset or written during the fixture tests. Level8 uses existing default
reward metadata; scoring and season rules were not altered.

A separate physical Level7 clear advanced safely into Level8. The Studio-only
command handler accepted level8 targeting, set its no-grant target flag, resumed
normal play and reported status. Save correctly returned false in the Ephemeral
fixture. The save/restore policy contracts passed; this task did not create a new
Manual DataStore validation slot. Final descendant counts for Levels1–7 matched
the baseline exactly:253/321/794/862/1486/1054/486. Stage8 has451 descendants.
All six checked shared runtime sources matched the repository unchanged.

## Files and repeat workflow

`src/levels/FracturedStairway.luau`, its Rojo mapping, LevelRegistry entry and
`INSTALL_LEVEL8_FRACTURED_STAIRWAY.luau` implement the content. The installer is
Edit/Studio/place guarded and refuses to overwrite an existing Stage8.
The previous registry is retained in ServerStorage.PP_LV08_BUILD001_Recovery.

Run `tests/FracturedStairway.studio.luau` in Edit. For the physical route set the
temporary ParallaxTestStage=8, Play, then run the client fixture. Two-client QA
uses the temporary RemoteFunction and client/server fixtures. Remove runners,
RPC, preview models, result attributes and ParallaxTestStage before saving.
For personal testing use `/pp level 8` without granting completion or IQ, then
`/pp resume` to restore normal progression. Keep Manual enabled. Do not publish.
