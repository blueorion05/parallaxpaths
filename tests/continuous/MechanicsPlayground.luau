-- Reversible local Edit-mode launcher; mechanics live in the existing prototype.
local Playground = {}

function Playground.configure(enabled: boolean)
    assert(type(enabled) == "boolean", "Pass true for Playground or false for game runtime")
    local run = game:GetService("RunService")
    assert(run:IsStudio() and not run:IsRunning() and game.PlaceId == 0,
        "Mechanics Playground requires the unpublished local development place in Edit mode")
    local server = game:GetService("ServerScriptService")
    local client = game:GetService("StarterPlayer").StarterPlayerScripts
    local originals = {server:FindFirstChild("ParallaxServer"), client:FindFirstChild("ParallaxClient")}
    local prototypes = {server:FindFirstChild("ContinuousPrototype"), client:FindFirstChild("ContinuousPrototype")}
    assert(originals[1] and originals[2] and prototypes[1] and prototypes[2],
        "Sync mechanics.project.json first")
    assert(server.Continuous:FindFirstChild("Physics"), "Missing existing continuous Physics adapter")
    local stages = game:GetService("ServerStorage"):FindFirstChild("ParallaxStages")
    assert(stages, "Use the full canonical development place")
    for id = 1, 16 do assert(stages:FindFirstChild("Stage" .. id), "Missing preserved Stage" .. id) end
    for _, original in originals do
        if enabled then
            if original:GetAttribute("MechanicsOriginalEnabled") == nil then
                original:SetAttribute("MechanicsOriginalEnabled", original.Enabled)
            end
            original.Enabled = false
        else
            local previous = original:GetAttribute("MechanicsOriginalEnabled")
            if previous ~= nil then original.Enabled = previous end
            original:SetAttribute("MechanicsOriginalEnabled", nil)
        end
    end
    for _, prototype in prototypes do prototype.Enabled = enabled end
    -- Never clone a catalogue room into the mechanics chamber.
    workspace:SetAttribute("ContinuousPilotLevel", nil)
    workspace:SetAttribute("ParallaxTraceInput", nil)
    game.ServerStorage:SetAttribute("ParallaxTestStage", nil)
    workspace:SetAttribute("ParallaxMechanicsPlayground", if enabled then true else nil)
    return if enabled then "Mechanics Playground ready: Play to create the reusable chamber"
        else "Integrated game runtime restored; all 16 templates retained"
end

return Playground
