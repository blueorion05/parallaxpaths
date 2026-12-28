# PP-SPHERE-021 — Icon-accurate orientation and ring fit

Saved main development **version 574**, unpublished. Studio is stopped in **Manual** mode with Automatic graphics for inspection.

SolidSphere now authors explicit per-skin local body/orbit frames. Starter Blue retains its cobalt body and −22° ring inclination; Amber uses −18°, a modest local material-pattern yaw and a front-left ornament position. Its gemstone center is approximately **(−0.1747, −0.3840, 1.1125)** in the neutral cosmetic frame, with its broad face toward the viewer. The diamond/frame geometry is unchanged. The small forward offset clears the rear bezel from the sphere while the ribbon ends remain inside the attachment.

Both ring centerline radii decrease from **1.23 to 1.12**, reducing the minimum body clearance from **0.163 to 0.053**. Smooth elliptical sections, radial width 0.204 and balanced axial thickness are preserved. Sampled Amber gemstone surface clearance is **0.0273**. Bodies and rings remain separate throughout rotation.

These frames are baked into cosmetic geometry shared by gameplay and collection; they do not write gameplay rotation, camera, gravity or controls. Existing player rotation still applies without restrictions. Opening either skin's collection artwork resets only that preview's drag angles, providing the authored initial pose; other skins' preview behavior is unchanged.

Amber gains subtle warm golden veins and inner honey pattern variation without new geometry, lights or emissive material. Existing warm colors, shell/core spacing and halo treatment remain. View reflections, sparkles, motion/preferences and cache/loading behavior are unchanged. Approved Singularity and other skin authoring are untouched.

Verified native collection opening, preview dragging and reopening to the neutral authored pose; actual default gameplay views at 94px and Amber at an 84px host; 600 all-axis/preference/bounds frames; closed gemstone and sampled surface clearance; 69 input regressions; 145-source Studio parity. [Results](evidence/PP-SPHERE-021/results.json). Geometry costs remain Blue 7,872/3,432 and Amber 9,000/3,520 Full/Low material triangles, with unchanged part counts and asset requirements.

Runtime fixtures were discarded and cosmetic testing disabled before saving. No recording, comparison board, separate place or publish. Shading is authored, and physical-device/GPU performance remains unmeasured.
