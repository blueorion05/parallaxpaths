-- Run in Edit mode on an external local copy of the canonical place, AFTER
-- syncing pilots.project.json. Never run against the cloud-backed place.
local PILOT_LEVEL=2 -- 1, 2, 7, 10 or 13
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio()
    and not game:GetService("RunService"):IsRunning(),"Use a local copy in Edit mode")
assert(table.find({1,2,7,10,13},PILOT_LEVEL))
assert(game.ServerStorage.ParallaxStages:FindFirstChild("Stage"..PILOT_LEVEL))
assert(game.ReplicatedStorage:FindFirstChild("Continuous"),"Sync the pilot project first")
local originals={game.ServerScriptService.ParallaxServer,game.StarterPlayer.StarterPlayerScripts.ParallaxClient}
for _,original in originals do
    if original:GetAttribute("ContinuousOriginalEnabled")==nil then
        original:SetAttribute("ContinuousOriginalEnabled",original.Enabled)
    end
    original.Enabled=false
end
game.ServerScriptService.ContinuousPrototype.Enabled=true
game.StarterPlayer.StarterPlayerScripts.ContinuousPrototype.Enabled=true
workspace:SetAttribute("ContinuousPilotLevel",PILOT_LEVEL)
return "Prepared isolated pilot "..PILOT_LEVEL.."; original scripts and templates retained"
