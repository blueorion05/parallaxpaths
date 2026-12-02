-- PP-LOBBY-VISUAL-001: Celestial Pop. Presentation only, derived from the UI.
local UI=require(game:GetService("ReplicatedStorage").ParallaxTheme).colors
return table.freeze({
    cream=UI.cream,
    ivory=UI.cream:Lerp(Color3.new(1,1,1),.5),
    gold=UI.reward,
    royal=UI.cyan,
    blue=UI.blue,
    sky=UI.sky,
    cyan=UI.sky:Lerp(Color3.new(1,1,1),.25),
    pink=UI.pink:Lerp(UI.cream,.6),
    rose=UI.pink,
    lavender=UI.lavender,
    leaf=UI.primary:Lerp(UI.sky,.35),
    pale=UI.primary:Lerp(UI.cream,.65),
})
