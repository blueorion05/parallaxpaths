# Reusable object sphere controls — PP-LV07-FINISH-002

Object controls operate on authored geometry independently of the personal blue
sphere. They use server-owned, per-player model copies with actual colliders.
The blue sphere remains the sole personal gravity/perspective control.

## Authoring an object

Create a Model with its intended authored pivot and a separate stationary control
BasePart, normally a golden sphere on a pedestal. Put both in the level template.
Add an entry to that level's `objects` array:

```luau
objects = {
    {
        id="TurningGate", label="Turning Gate",
        model="TurningMonument", control="GoldenObjectSphere",
        actionText="Turn gate", instruction="Match the golden entrance edges",
        axes={yaw={min=-180,max=180}},
        initial={pitch=0,yaw=90,roll=0},
        rate=90, radius=14,
        connectedYaw={0,180}, tolerance=3,
        seams={"ApproachWalkway","DestinationWalkway","DestinationApron"},
    },
}
```

Angles and limits are in degrees. `pitch`, `yaw` and `roll` are object-local axes;
enable only the needed axes. Initial values for disabled axes must be zero.
Pitch/roll limits can be supplied in the same format. The current controller
supports limits within -360…360, a maximum configured rate of 180 degrees/second
per axis, and an interaction radius up to 32 studs. The Level7 preset uses yaw
only, at 90 degrees/second. There is no automatic snap to solution angles.

The service derives the aligned reference from the actual authored Model pivot
and its initial rotation. Room translation is retained; world coordinates are
not submitted by clients. Changes to future layouts do not require a second
camera, gravity controller or input protocol.

`connectedYaw` is optional feedback for a horizontal passage, not a completion
requirement. The supplied preset recognizes zero and 180 degrees with a forgiving
three-degree cue window. MatchingEntranceEdge parts turn mint when connected.
Future object types can use the same rotation service without this yaw cue.

## Interaction and input

The service adds a native ProximityPrompt. Mouse/keyboard players can click it or
press E, touch users can tap it, and gamepad users use Button X. A separate golden
sphere panel opens. The personal sphere and camera zoom inputs are suspended for
the duration of that object interaction; their preferences and frames are retained.

The navigator reuses the blue continuous sphere's 3D Renderer, begin/drag/release,
center/rim gesture math and smoothing, plus GravityNavigator's mouse/touch capture,
window/text focus cancellation and gamepad bindings. It uses the same responsive
diameter and camera-speed sensitivity preference. A gold appearance override
does not add a purchasable/equippable skin or change the player's blue skin.

Shared Camera.drag calculates the center or rim navigation frame. ObjectMath
converts its inverse through the actual camera and authored pivot bases before
projecting onto enabled object-local axes and authored limits. This matters:
the blue sphere renders an inverse navigation frame, while objects rotate directly.
Acknowledgements use the exact reverse conversion. Camera/gravity view changes
rebase the control without changing physical angles or targets. See
OBJECT_ROTATION_DIRECTION.md for the formula and signed native drag measurements.

Level7 remains yaw-only. In the normal view, vertical center motion is inert;
other camera rolls can change which screen motion contributes to local yaw.
Rim gestures contribute only their permitted component. A rim gesture cannot bypass
axis restrictions. On gamepad, the right stick turns the object; Y focuses and B exits.
Mouse/touch users have Done and Cancel buttons.

The shared sphere body and orbit visibly spin via Renderer:paint and
Orientation.sphere. Continuous prediction supplies the same immediate response
as blue; acknowledgements settle it to the accepted geometry. A blocked response
immediately clears capture and restores the accepted pose, without continued spin.
Object messages contain bounded angles, never personal camera/gravity frames.

Release retains the accepted orientation. Done closes control at the last
server-accepted pose. Cancel, focus loss, menu opening, range loss, death or timeout
stop rotation at that safe pose rather than rewinding through an avatar. Object
control never suspends gravity, anchors the character or submits personal sphere
frames. Character movement input is held at zero while the panel is active.

## Isolation and authority

`ObjectService` prepares each room's source model as a hidden, noncolliding
template. Each player gets a private server-owned model in
`Workspace.ParallaxObjectInstances`. Its anchored parts and colliders rotate
together through Model:PivotTo during PreSimulation.

NoCollisionConstraints prevent foreign characters from colliding with an owner's
copy. ObjectIsolation also excludes foreign copies from server support casts and
includes only the appropriate copy in client camera clearance and visibility.
This is necessary because pairwise collision constraints do not filter spatial
queries. Client rendering hides foreign copies and their shadows. Watch uses the
viewed avatar's copy; active object interaction is denied during Watch/Guide.
Independent normal POV is preserved.

The server resolves the calling player, current room, object ID and proximity.
Each interaction has a new owner-specific epoch and increasing sequence numbers.
It rejects foreign/stale tickets, replayed packets, invalid actions, nonfinite
angles, disabled axes and out-of-range angles. A token budget bounds message
processing; actual geometry approaches targets at the configured server rate.
Client angle targets never teleport geometry or change the pivot.

The implementation uses
[NoCollisionConstraint](https://create.roblox.com/docs/reference/engine/classes/NoCollisionConstraint)
and the standard
[ProximityPrompt input API](https://create.roblox.com/docs/reference/engine/classes/ProximityPrompt).

## Collision and occupancy policy

The current policy rotates empty objects. It does not transport riders. The
owner's position is tested against the object's volume, expanded by the actual
gravity collider radius and a margin. Occupied or swept-occupied poses stop
rotation. Other players use their own copies and cannot block one another's
independent puzzles.

Candidate poses are subdivided into at most two degrees of summed axis change.
Room obstacles and other objects owned by the same player are checked with
spatial broad-phase queries and oriented-box separating-axis tests. A blocked
target stops at the preceding safe pose, with brief feedback in the object panel.
Authored `seams` permit overlapping floor foundations only when their top planes
are coplanar and normals match. They do not permit walls to pass through floors.

Use a small number of simple solid colliders and separate noncolliding decoration.
The collision guard is conservative for meshes or irregular shapes: bounding
boxes can stop a turn before visible surfaces touch. Complex future objects need
their own clearance/performance QA, especially at larger radii or with thin parts.
NoCollisionConstraint cost also scales with foreign characters and solid parts.

## Lifecycle

Released orientation survives respawn and Return to Start within the same visit.
The active input session is cancelled, and the normal personal gravity respawn
policy still applies. Leaving the level removes the owner's models and collision
exclusions. Re-entering creates a fresh model at its authored initial orientation.
Dynamic object poses are not serialized into progression or commerce records.

## Modules and checks

- `ObjectService.luau`: authority, private geometry, collisions and lifecycle.
- `ObjectMath.luau`: bounded/nearest equivalent angle projection, rate steps and OBB overlap.
- `ObjectIsolation.luau`: ownership-aware query roots and streamed-part revisions.
- `ObjectNavigator.luau`: reusable golden sphere input, using existing bindings.
- `ObjectControl.client.luau`: panel, rendering ownership and focus cleanup.

Run ObjectMath, ObjectSafety and ObjectProtocol Studio contracts; then run the
TurningGate real-prompt traversal and the two-client ObjectControlMultiplayer
fixtures. ObjectInput checks actual action registration, selection, stick-driven
navigation and cleanup, but is not a physical gamepad/touch test.
ObjectSphereParity compares blue/gold rendering geometry, center/rim sensitivity,
smoothing, disabled axes, configured limits, idle acquisition and blocked feedback.

Keep automated runs ephemeral. Do not add target-angle checks to goal completion:
legitimate alternative physical routes remain governed by the normal server goal
and movement checks.
