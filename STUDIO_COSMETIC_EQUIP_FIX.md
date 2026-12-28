# PP-DEV-003 — Cosmetic testing equip fix

Saved main development **version 567**, unpublished. Studio is stopped in **Manual** mode with Automatic graphics.

**Confirmed root cause:** the collection request, server catalogue validation, session selection, Player attribute and collection equipped indicator updated correctly. However, both the client State callback and per-frame update called Navigator.setSkin with only the legitimate ownership map. Skins.equip rejected temporary unowned selections and converted them to Starter Blue, preventing the async renderer from selecting the requested skin. PP-DEV-002's server-state tests missed this final client check.

**Fix:** both client update paths now pass the session testing flag. Navigator accepts it only when RunService:IsStudio() is true, authorizes the requested registered skin for that render call, and leaves the legitimate ownership map untouched. Existing asynchronous preparation, stale-request cancellation, previous-renderer retention and retry behavior remain unchanged. No sphere designs, commerce, IQ, ownership or gameplay mechanics were changed.

**End-to-end verification:** native mouse clicks on normal Sphere Collection Equip buttons switched the mounted gameplay geometry for Starter Blue, Royal Amethyst, Jade, Singularity and Amber. All five collection indicators updated correctly. The gameplay test compares authored part names and triangle counts in the mounted direct ViewportFrame against the requested renderer, excluding hidden staging and animated transient effects. Actual HUD captures also confirmed Amber and fully resolved Singularity in gameplay; no videos or comparison boards were produced.

Direct commands, five rapid switches ending in Singularity, reopening the collection, Nexus/targeted Level 1 transitions, actual server-side character death and respawn, and disabling testing all passed. Off restored the mounted legitimate Starter Blue. Saving while Singularity testing was active, stopping and restarting restored legitimate Starter Blue with testing disabled. A simulated non-Studio client rejected the override. All 145 mapped sources match Studio. Runtime QA helpers were discarded on Stop. [Results](evidence/PP-DEV-003/results.json), [gameplay assertion](tests/StudioCosmeticsGameplay.client.studio.luau).

Cold mesh/texture rendering can still require additional frames to resolve fully in Studio; the existing asset readiness, retention and fallback mechanisms are preserved. Physical devices and live production servers were not used for these Studio-command checks.
