-- Run in the main place's Edit-mode Command Bar (or through Studio MCP).
-- Manual persists isolated development progression; Explore/Fresh remain ephemeral.
local MODE = "Manual" -- "Manual", "Explore" or "Fresh"
local START_LEVEL = nil -- optional numeric override, e.g. 2 for its tutorial
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),"Edit only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong development place")
assert(MODE=="Manual" or MODE=="Explore" or MODE=="Fresh","Unknown preset")
assert(MODE~="Manual" or game.PlaceId==127176765363804,"Manual persistence requires the main development place")
local storage=game:GetService("ServerStorage")
storage:SetAttribute("ParallaxStudioProfile",MODE~="Fresh" and MODE or nil)
storage:SetAttribute("ParallaxTestStage",MODE=="Explore" and START_LEVEL or nil)
return MODE=="Manual" and "Next Play restores isolated Studio development progression. Requires Studio API access. /pp level 7 targets a level; /pp resume returns; /pp reset resets development only."
    or MODE=="Explore" and "Next Play uses an isolated memory baseline: latest registered level, earlier levels cleared and earlier tutorials dismissed."
    or "Next Play is a fresh memory profile. No live player data changed."
