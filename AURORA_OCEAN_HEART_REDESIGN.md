# PP-SPHERE-029 — Aurora and Ocean Heart

Baseline: main development version 604. Saved unpublished version: 614.

## Implementation

`AuroraOceanSphere` adds separate recipes for Aurora and Ocean Heart and is only selected for those two registered skins. The existing `ToonSphere` cache, async atlas readiness, stale renderer retention, allocation fallback, renderer replacement and collection preview path remain in use. Other sphere recipes are unchanged.

Aurora uses a deep blue-violet body map, three bounded spatial aurora ribbons (emerald, cyan and violet), curved reflection geometry, fitted lavender orbital ribbon and a closed elongated pink diamond. The ribbons have their own interior frame and use the established axis-angle damped-follow/recovery implementation. The shell follows the gameplay frame immediately; the interior continues its independent natural rotation and movement.

Ocean Heart uses a turquoise material map, closed raised heart with bright rim and recessed color inlay, plus a custom wavy orbital path with a continuous raised foam crest and four sculpted crest curls. Ocean wave jewelry is authored from vertex colors without the atlas overlay so the cyan body and white foam retain contrast. The ring is a separate orbit layer and moves only with a very small wave nod; the whole sphere is never deformed.

## Asset and geometry

- Group asset **77641084834325**, Approved/Active, 1024×1024 PNG, 222,367 source bytes. It contains separate stylized material charts and is not a whole-icon decal.
- Aurora Full: approximately **8,288 triangles / 10 meshes**; Low: **3,744 triangles**. Full and Low alternatives are resident in the shared renderer cache.
- Ocean Heart Full: approximately **7,220 triangles / 8 meshes**; Low: **3,524 triangles**. Full and Low alternatives are resident in the shared renderer cache.
- Low Effects hides optional curtain/foam layers, uses reduced-resolution orbit meshes and lowers ambient activity. Reduced Motion holds ambient phases while preserving static materials and jewelry.

## Verification

- Actual Celestial Nexus gameplay: normal collection menu previews and equip buttons selected both Aurora and Ocean Heart; the `Equipped` state and visible renderer parts changed to match each selection.
- Inspection at 94px and an 84px mobile-size emulation. Bright Nexus rendering was inspected at enlarged size and HUD size.
- Continuous mouse rotation produced changes in all three shell rotation axes. After release, the shell pivot stayed stable while the Aurora interior pivot continued its independent recovery/idle movement.
- Full and Low/Reduced Motion tier checks confirmed Aurora full curtains/orbit hide in Low and Low alternatives show; Ocean full wave ring/foam/curls hide and its Low ring shows. Full state was restored after checking.
- Studio returned to Edit mode after play. No publication occurred.

## Rendering limitations

ViewportFrame does not provide true refraction, volumetric caustics or fluid simulation. The aurora is represented with layered spatial ribbons and authored gradients; their color separation is subtle at 84px. The Ocean crest silhouette and foam are authored mesh shading, so small-size views simplify the sculpted wave detail. Performance was checked through geometry/tier counts, not on physical mobile GPUs.
