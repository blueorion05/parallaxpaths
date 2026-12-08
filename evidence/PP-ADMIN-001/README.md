# PP-ADMIN-001 evidence

- [Final isolated admin checks](isolated-final.json): 49/49.
- [Final actual three-client checks](multiplayer-final.json): 44/44.
- [Real isolated DataStore durability](durable.json): 4 writes + 8 fresh-server checks.
- [Existing regression results](regressions.json): Duo 30, sphere policy 41;
  historical gesture catalogue mismatch and initial pass-test prerequisite included.
- [Pass integration after required isolated opt-in](pass-integration-final.json): 73/73.
- [Source parity script](check-sources.luau): 127 mapped sources.
- [Final source parity result](source-parity.json): no mismatches.
- [Final modal and Manual guards](modal-manual-final.json): busy teardown and protected Manual writes.

Actual native-window captures (unmodified Studio screenshots):

- [Desktop player search](desktop-players.jpg).
- [Live player inspector](desktop-inspector.jpg).
- [Narrow landscape overview](narrow-landscape-overview.jpg).
- [Compact section navigation](narrow-landscape-sections.jpg).
- [Narrow landscape player search](narrow-landscape-players.jpg).
- [Reverse landscape inset clearance](narrow-landscape-right.jpg).
- [Earlier desktop view before Backpack clearance](desktop-before-clearance.jpg).

The Studio MCP screenshot endpoint failed to reach its focused DataModel;
captures used the Computer Use skill's native window screenshots. The main
Studio output includes pre-existing plugin-version and asset-type warnings.
Phone images are device emulation, not physical-device evidence.

Real durability namespace: `ParallaxPaths_QA_Admin001_Profiles_v1` and
`ParallaxPaths_QA_Admin001_Journal_v1`, unique scope recorded in durable.json.
Only a synthetic account record was written. No production player store was
reset or edited. QA data remains retained rather than deleting any DataStore.

Complete behavior, retention policy, partial-commit recovery, and limitations:
[ADMIN_CONTROL_CENTER.md](../../ADMIN_CONTROL_CENTER.md).
