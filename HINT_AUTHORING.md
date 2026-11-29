# Hint authoring contract — PP-HINT-FIX-002

Levels 1–3 use the existing free interactive tutorials. From Level 4 onward,
every new tier costs one Hint Ticket; reopening an owned tier is free. The
existing product 3737296272 grants one saved ticket through verified receipts.
Hint purchases and reveals never deduct Puzzle IQ or change scoring eligibility.

Before enabling guidance for a new level:

- Inspect the installed development puzzle and verify a working solution. Record
  the geometry build ID, landmarks, orientation conventions and traversal evidence.
- Add one to three distinct tiers in server-only `src/PuzzleHints.luau`. Identify
  the objective, explain the mechanism, then give a concrete working route when
  three tiers are justified. Use recognizable landmarks and define the viewpoint
  for left/right directions. A working route must not imply other valid routes
  are forbidden. Do not pad short guidance with generic sphere/exploration advice.
- Set `verified=true` only after the installed puzzle supports the instructions.
  Missing/unverified/invalid entries expose no tiers and disable ticket spending
  and checkout. Registration alone never generates guidance. Flag uncertainty and
  leave guidance unavailable rather than guessing.
- Keep existing tier numbers and their meaning stable: ownership is the highest
  revealed tier in the existing `rewards.hints[levelId]` field. Append new tiers;
  correct inaccurate text in place so its owners receive the correction free.
  Do not recycle paid tiers or silently substitute another puzzle's guidance.
- Verify price/tier confirmation, cancel, free rereading, receipt retries,
  serialization, and scrollable text at desktop and landscape phone sizes.

Content validation rejects empty, duplicate, sparse and placeholder tiers. The
verified flag is an author review assertion, not an automated proof of usefulness.
Use `Hints.get(id)` for all charging/eligibility paths; never trust a client count.
All future IDs inherit the paid policy but remain unavailable until verified
authored content is supplied. No geometry changes are needed to enable hints.

Purchase confirmation names the level and next tier and displays the current
Roblox quote. The server rechecks eligibility and that quote after pricing yields.
A receipt adds a ticket only; the player separately confirms spending it. Failed
or cancelled checkout has no grant/reveal/spend path. Outstanding verified receipts
remain fulfillable even when the current level cannot offer hints.
