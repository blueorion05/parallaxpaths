# PP-SPHERE-014 — Dynamic sparkle correction

Updated the existing [local review place](artifacts/solid-gemstone-review.rbxlx). Open it and press Play. **S** switches Starter Blue/Amber, **B** changes the background, **L** toggles Low Effects, **R** toggles Reduced Motion, and **M** runs continuous X/Y/Z rotation. Leave it idle to inspect the irregular bling. No videos were recorded.

The PP-SPHERE-013 permanent surface stars are removed. They are now optical effects, independent of shell rotation. **Amber's physical star-shaped orbital gemstone is unchanged**, including its front, sides, rear pavilion and ribbon attachment. The polished materials and reflection geometry are preserved.

The reusable [Sparkle component](prototypes/solid-gemstone/Sparkle.luau) uses one shared, crisp eight-triangle four-point sprite and one passive MeshPart per preview. It has configurable color, size, frequency (appearances per second), intensity, duration, placement list and random seed. No emitter, light, bloom, image upload or new texture is required. It is enabled only by these two local prototypes.

Each pulse smoothly changes opacity, scale and color brightness over 0.85 seconds. Full mode waits a randomized 3.9–8.7 seconds after each pulse. New appearances choose nearby positions in the upper-right visible hemisphere, avoiding immediate repeats. The sprite is placed in the viewport camera's frame, independently of the body's CFrame. It is not raised surface relief or a persistent decal.

Low Effects multiplies quiet gaps by 2.4, reduces peak opacity to 65% and scale to 84%. Reduced Motion hides the effect and disables pulse scheduling; polished reflections remain. Re-enabling animation starts with a quiet interval. Preference changes may stop an active pulse immediately.

| Verification still | Starter Blue | Amber |
| --- | --- | --- |
| Peak/readability, including 94px and 84px hosts | [View](evidence/PP-SPHERE-014/StarterBlue-full-peak.jpg) | [View](evidence/PP-SPHERE-014/Amber-full-peak.jpg) |
| Low Effects peak | [View](evidence/PP-SPHERE-014/StarterBlue-low-peak.jpg) | [View](evidence/PP-SPHERE-014/Amber-low-peak.jpg) |
| Reduced Motion / polished appearance | [View](evidence/PP-SPHERE-014/StarterBlue-reduced.jpg) | [View](evidence/PP-SPHERE-014/Amber-reduced.jpg) |

Peak stills temporarily hold the pulse midpoint to make its silhouette inspectable. Normal manual playback does not hold it. The board shows the official icon, unchanged production renderer and corrected local prototype. Its 94/84px hosts reproduce gameplay projection; they are not physical-phone test results.

**1,465 checks passed** for continuous complete X/Y/Z turns, immediate shell response, camera-relative sparkle independence, removal of physical surface stars, preserved Amber jewelry geometry, Reduced Motion behavior, changing placement, smooth opacity and frame-rate independence. A 180-second simulated idle run produced **24 Full pulses versus 11 Low pulses**. Separate 30/60/144Hz runs each produced eight pulses over 60 seconds. [Results](evidence/PP-SPHERE-014/validation.json).

Removing the old surface star saves 48 triangles per prototype. The optical sprite adds eight triangles only when visible. Material geometry is now 4,544/2,184 triangles for Starter Full/Low and 5,664/2,280 for Amber Full/Low; add eight during a pulse. There is one additional shared-template effect instance per preview, hidden between pulses and throughout Reduced Motion. Physical-device GPU performance was not measured.

Only local prototype files and their review artifact were updated. Fourteen main renderer/catalogue dependencies still match their prior hashes, including approved Singularity. [Preservation check](evidence/PP-SPHERE-014/preservation.json). Both Studio sessions are stopped; the main development place was not modified or saved. No upload, integration, new cloud version, publish or global sparkle rollout occurred. The PP-SPHERE-013 report and images are historical and their permanent-star interpretation is superseded by this correction.

Await visual approval before integration.
