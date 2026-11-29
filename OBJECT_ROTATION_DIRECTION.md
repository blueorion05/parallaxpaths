# PP-LV07-FIX-003 — Golden sphere/object direction

Corrected the object mapping following development version311. The gold renderer,
appearance, sensitivity, smoothing and input components are retained. The original
blue sphere source, Level7 geometry and progression logic are unchanged.
Saved development version **315** to Roblox. Not published. The four changed
runtime sources match Studio; five unchanged blue-control modules also match.

## Cause and correction

The blue sphere is a camera/navigation control. For navigation frame `F` and
authored camera basis `B`, it renders `B^-1 F^-1 B`. FIX-002 reused that renderer
but sent `F` directly as the physical object's rotation. Its visible spin and
physical rotation therefore had opposite signs. The earlier tests verified visible
spin and completion, without comparing the signed sphere/object motion.

Object rotation `A` is local to authored pivot basis `P`. With actual camera
rotation `C`, its rotation as perceived on screen is `C^-1 P A P^-1 C`.
The corrected conversion is:

```text
T = P^-1 C B^-1
A = T F^-1 T^-1                 control -> physical object
F = T^-1 A^-1 T                 accepted object -> control
```

This is a complete rotation-space conversion, not independent negation of Euler
angles. It handles yaw, pitch and roll together, including noncommuting rotations,
nonidentity pivots and rolled/tilted personal views. ObjectMath projects the
result into configured local axes/limits. Level7 remains yaw-only.

The server supplies its authored aligned pivot rotation as read-only `basis`
metadata. Clients still submit only bounded angles through the existing validated
protocol. Actual colliders, rate/epoch validation, occupancy checks, collision
guard and per-player isolation remain owned by ObjectService.

The golden client reads the actual camera rotation. When that view changes,
ObjectNavigator rebases its control/display while retaining the same physical
angles and target. Accepted, released and blocked states pass through the inverse
conversion exactly once, avoiding reversed corrections.

## Native mouse verification

The character physically approached the existing pedestal and opened gold with
native E. Real mouse center drags were performed in both directions. Each sample
compared the rendered sphere's signed rotation delta with the actual server-owned
model's rotation delta expressed in camera space.

| View | Drag | Physical yaw before -> after | Signed-axis agreement |
| --- | --- | --- | --- |
| Normal gravity/camera | Right |90 ->100.0264 degrees |dot approximately1 |
| Normal gravity/camera | Left |100.0264 ->90.0000 degrees |dot approximately1 |
| Tilted gravity and rotated camera | Right |90.0000 ->99.5778 degrees |dot1 |
| Tilted gravity and rotated camera | Left |99.5778 ->90.8862 degrees |dot1 |

Normal-view sphere and physical deltas were approximately0.175 radians in each
direction. All four comparisons reported zero angular disagreement at measurement
precision after release. This checks direction directly, rather than inferring
correctness from an aligned passage or a successful clear.

Tilted personal up was approximately `(-0.272214, 0.927411, 0.256530)`.
Object manipulation preserved the personal frame exactly; measured up drift was
at most3e-8. The normal view also preserved both. Personal camera/gravity changes
were test setup through the existing blue protocol before reopening gold.

A temporary real solid blocker stopped a native drag in the tilted view. The
sphere reconciled exactly to the accepted object pose, holding ended, and the
physical object and personal frame did not change. The blocker was removed.

## Adapter and regression checks

`tests/ObjectDirection.client.studio.luau` passed144 signed comparisons covering
both signs of yaw/pitch/roll, three initial object orientations, two pivot bases
and four camera orientations (including inverted and strongly tilted views).
Its48 live navigator adapter cases verified actual rendered matrices, rebasing
while held without physical target changes, normal release acknowledgements and
blocked acknowledgements. Matrix bases are compared directly near identity to
avoid the engine's small-angle ToAxisAngle precision floor.

ObjectSphereParity and ObjectInput passed with corrected physical expectations;
blue visible gesture math and shared renderer are unchanged. ObjectMath,
ObjectSafety and ObjectProtocol passed. Rojo build passed.

The final two-client run passed all ten checks: independent actual gates,
unchanged personal frames/gravity, hidden foreign geometry/shadows, rejected
foreign tickets, physical crossings at0/180 and separate completions/waiting
transfers. Earlier automation retries hit pedestal-range and reverse-turn timing
failures. The fixture now keeps blue setup below its existing hold budget,
re-approaches the pedestal if needed and reports detailed turn diagnostics.
The final instrumented run passed without changing production safety rules.

Level7's138 aligned-floor checks passed, and all seven template descendant
counts remained unchanged. Temporary runners, RPC and fixture attributes were
removed. Manual Studio persistence remains enabled. The Studio connection was
re-established after the main place reopened; sources were checked and the
client contracts rerun before the final save.

## Files and repeat checklist

- `src/ObjectMath.luau`: forward/reverse rotation-space conversion.
- `src/ObjectNavigator.luau`: physical-angle projection, camera rebasing and
  accepted-pose conversion.
- `src/ObjectControl.client.luau`: actual camera orientation in object context.
- `src/ObjectService.luau`: read-only authored pivot basis in acknowledgements.
- ObjectDirection plus updated ObjectSphereParity/ObjectInput tests and docs.
- The multiplayer client fixture contains the bounded setup/range checks and
  diagnostics described above; it is never installed in the saved development build.

Run the three client contracts and ObjectMath/Safety/Protocol. In an ephemeral
Level7 session, open the native pedestal, drag right then left, repeat after a
personal camera/gravity rotation, and compare physical and rendered signed deltas.
Test blocked and release acknowledgements; use the two-client regression runners
for private colliders and independent completions. Remove all fixtures before save.

Physical touch/gamepad QA remains outstanding; their capture, sensitivity and
bindings were not changed. Pitch/roll use matrix and live navigator adapter tests;
the authored Level7 object remains yaw-only. Network prediction can still settle
to a server-accepted pose, as before; a genuine blocked correction is intentional.
Evidence and the final saved development version are recorded under
`evidence/PP-LV07-FIX-003/`. No production player data was used.
