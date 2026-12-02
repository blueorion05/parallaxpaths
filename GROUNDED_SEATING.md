# PP-LOBBY-FIX-004

Saved development version **417**, unpublished. Manual restored and temporary probe/client scripts removed.

Only src/SocialSeating.luau changed at runtime. Suppression is now per furniture, survives airborne region exit and rearms only when the existing gravity controller reports stable supported contact outside that furniture's seating regions. The outbound contact sample is cleared when rearming so walking away cannot replay its own exit sweep as a new entry. Other furniture remains eligible immediately. Existing lifecycle cleanup destroys every tracked guard.

Collision restoration is separate from seating rearm: exact sphere/solid contact checks retain exclusions only while overlap remains. Once clear, normal furniture collision returns even while the seating guard remains active. No timer, forced movement, launch steering, prompt, new animation or physics/controller change was added.

Actual native Space input performed two successive vertical jumps on each of floor, sideways wall and ceiling furniture. All six landings remained unseated, health100, collider enabled, with no remaining furniture collision exclusions. Measured gravity-relative jump rises were5.59?5.90studs. Native W walking away left the character unseated; native S returning seated successfully on all three surfaces. These checks began from staged furniture contact setups.

An additional staged contact with a different floor sofa immediately seated after a native jump from ceiling furniture, showing that suppression is scoped to the former furniture. This was an eligibility probe, not a full native route between furniture. Seated death/respawn restored health100, no seating and zero collision exclusions. The final Rojo build and diff whitespace checks passed. Instant placement, normal jump, free movement and short blends are unchanged from415.

Two-client replication, physical mobile/gamepad, unusual avatars and full unrelated Solo/Duo traversals were not rerun. No decorations, Gateway, progression, commerce or persistence sources were edited. Prior working changes remain preserved.

[Actual results](evidence/PP-LOBBY-FIX-004/verification.json)
