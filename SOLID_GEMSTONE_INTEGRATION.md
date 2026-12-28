# PP-SPHERE-015 — Starter Blue and Amber integration

Saved to the main development place **127176765363804, cloud version 565**, on 9 December 2026. Not published. Studio is stopped in **Manual** profile mode with Automatic graphics and its original edit camera restored, ready for manual inspection. Press Play and use the normal Spheres collection for previews and owned-skin switching.

Starter Blue and Amber now use the approved PP-SPHERE-013 materials, curved reflections and beveled orbital ribbons with PP-SPHERE-014 optical sparkles. Starter Blue has saturated cobalt enamel. Amber retains its honey resin depth, gentle warm color movement and complete physical star-shaped orbital gemstone. Surface sparkles are transient camera-relative bling, independent of shell rotation.

[SolidSphere](src/continuous/SolidSphere.luau) supplies material geometry through the existing ToonSphere builder and cache. [OpticalSparkle](src/continuous/OpticalSparkle.luau) supplies one shared eight-triangle four-point sprite, configurable per renderer. Existing asynchronous construction, stale-request cancellation, previous-renderer retention, shared mesh resources, four inactive cache entries and functional primitive fallback remain in use. Gameplay and collection use the same renderer. These two skins require **no uploaded images or new asset IDs**.

Full Effects uses irregular smooth sparkle pulses. Low Effects lowers geometry, sparkle frequency, size and intensity. Reduced Motion disables sparkle pulses and ambient color movement while preserving polished reflections and jewelry. Optional sparkle allocation failure retains the materials; a material mesh allocation failure uses the existing simpler sphere fallback.

| Visible material geometry | Full Effects | Low Effects |
| --- | ---: | ---: |
| Starter Blue | 3 parts / 4,544 triangles | 3 / 2,184 |
| Amber | 4 parts / 5,664 triangles | 3 / 2,280 |

Add one part/eight triangles during a sparkle pulse. Both quality tiers remain cached for immediate preference switching: resident material geometry totals 6 parts/6,728 triangles for Starter Blue and 7/7,944 for Amber. Low Effects cuts visible material triangles by approximately 52% and 60%, respectively; this is a geometry measurement, not a measured mobile GPU improvement.

**Verification passed:** 893 integration/preservation checks, 69 input checks and 41 ownership/collection policy checks; asynchronous and warm-cache collection lifecycle checks; all-axis immediate shell rotation and independent optical positioning; allocation-denial fallback; actual 94px gameplay HUD observations for both skins in the Celestial Nexus and Level 1. Naturally scheduled sparkles reached approximately 0.92 peak opacity without fixture timing overrides. An actual Low Effects run reached 0.598, switched to low geometry, and Reduced Motion hid the sparkle while retaining reflections. All 145 mapped sources match Studio. [Detailed results](evidence/PP-SPHERE-015/integration-results.json), [save receipt](evidence/PP-SPHERE-015/save.json).

Approved Singularity 562's source is unchanged, and all other 16 official skins match the pre-integration geometry/material checks. Official artwork, commerce, ownership rules, prices, controls, camera, gravity and gameplay sources were not changed by this task. Amber gameplay testing used temporary ownership only in the Ephemeral memory store, discarded on Stop. Test hooks and baseline copies were removed before saving; no persistent ownership grant was made.

Remaining limits: highlights and resin depth are authored approximations rather than physical reflections/refraction; Amber retains transparency-sorting trade-offs. Mesh-budget fallback simplifies appearance. Fresh physical-phone/touch, production networking and GPU/frame-time measurements were not performed. Existing avatar sound asset 203785492 still logs a type mismatch, unrelated to these renderers. Jade and Prismatic remain untouched pending manual approval.
