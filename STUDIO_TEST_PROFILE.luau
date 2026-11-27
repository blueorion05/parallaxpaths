-- Run in the main place's Edit-mode Command Bar (or through Studio MCP).
-- Explore is a repeatable development baseline, not a live save or autosave.
local MODE = "Explore" -- "Explore" or "Fresh"
local START_LEVEL = nil -- optional numeric override, e.g. 2 for its tutorial
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),"Edit only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong development place")
assert(MODE=="Explore" or MODE=="Fresh","Unknown preset")
local storage=game:GetService("ServerStorage")
storage:SetAttribute("ParallaxStudioProfile",MODE=="Explore" and "Explore" or nil)
storage:SetAttribute("ParallaxTestStage",MODE=="Explore" and START_LEVEL or nil)
return MODE=="Explore" and "Next Play uses an isolated memory baseline: latest playable level, earlier levels cleared and earlier tutorials dismissed."
    or "Next Play is a fresh memory profile. No live player data changed."
