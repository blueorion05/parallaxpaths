-- PP-LV01-VISUAL-002. Opt-in world finishes; the lobby/UI palette stays unchanged.
local UI = require(script.Parent.ParallaxNexusPalette)
return table.freeze({
    ivory = Color3.fromRGB(255, 241, 220), -- #FFF1DC
    cream = Color3.fromRGB(241, 217, 184),
    sky = Color3.fromRGB(72, 183, 244), -- #48B7F4
    royal = Color3.fromRGB(52, 93, 196), -- #345DC4
    gold = Color3.fromRGB(255, 195, 77), -- #FFC34D
    pink = UI.pink,
    blossom = Color3.fromRGB(255, 155, 190),
    leaf = Color3.fromRGB(79, 186, 120),
    pale = Color3.fromRGB(152, 219, 142),
    stem = Color3.fromRGB(48, 137, 94),
})
