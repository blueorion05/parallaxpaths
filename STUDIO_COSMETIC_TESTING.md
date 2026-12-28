# PP-DEV-002 — Studio cosmetic testing

Saved to main development cloud **version 566**, unpublished. Studio is stopped in **Manual** profile mode with Automatic graphics.

- `/pp spheres on` enables session-only access in the normal Sphere Collection.
- `/pp sphere Royal Amethyst` equips by case-insensitive registered name, including spaces. Registered keys also work.
- `/pp spheres off` restores legitimate access and the underlying legitimate equipped sphere.

A small bottom-right Studio indicator marks testing mode. All registered catalogue entries are supported automatically, including retained legacy skins. Repeating `on` preserves the underlying legitimate selection. Stop/Play clears the override.

The existing server command binding is retained. The server requires Studio and a Manual or Ephemeral development profile. LiveOperations keeps the override on session data, outside the wallet, and intercepts cosmetic equip requests before persistent transactions. The collection receives temporary accessibility flags; legitimate ownership maps, IQ, receipts, pass entitlements and saved equipped-sphere fields remain unchanged. Existing Manual persistence and other `/pp` commands are retained. No sphere rendering changes were made.

Verified in Studio: all 18 official names via direct commands with uppercase/multiword names; all 25 registered collection equip paths in isolated session data with **zero persistence calls**, including tutorial/read-only sessions; normal collection remote switching; indicator visibility; off restoration and disabled-command rejection; unchanged legitimate ownership and IQ; `/pp save` while enabled; Stop/Play reset to the legitimate sphere. Explore profile rejection and a simulated non-Studio server guard also passed. All 145 mapped sources match Studio. No production server was modified or used for testing.

No publishing, recordings or comparison boards.
