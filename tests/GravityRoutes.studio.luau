-- Run in Edit mode against the installed Phase 4C templates.
local registryCopy = game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
local levels = require(registryCopy)
registryCopy:Destroy()
local storage = game:GetService("ServerStorage")
local templates = storage.ParallaxStages
-- Reproducible preservation fixture from INSTALL_LEVELS_V10.luau at 0a7ffdf.
-- Both verified local backups retain the originals in ParallaxStages_PrePhase5.
-- Preserve that provenance instead of fabricating a ParallaxBeforePhase4C folder.
-- The immutable checks supplement, rather than replace, archive comparisons.
local preserved = {
    FoldBridge = { position=Vector3.new(0,-1,21.5), size=Vector3.new(11,2,17), view=1 },
    ShiftTerrace = { position=Vector3.new(0,-1,8), size=Vector3.new(18,2,10) },
}
local function preservedPart(part,expected,offset)
    assert((part.Position-expected.position-offset).Magnitude<0.01,"Preserved position: "..part.Name)
    assert((part.Size-expected.size).Magnitude<0.01,"Preserved size: "..part.Name)
    assert(part.CFrame.RightVector:Dot(Vector3.xAxis)>.99999 and part.CFrame.UpVector:Dot(Vector3.yAxis)>.99999,
        "Preserved orientation: "..part.Name)
    assert(part.Anchored and part.CanCollide and part.CanQuery and not part.CanTouch,"Preserved physics: "..part.Name)
    assert(part:GetAttribute("RequiredView")==expected.view,"Preserved view metadata: "..part.Name)
end
local function inspect(room, zone, surface, up)
    local support, volume = room[surface], room[zone]
    assert(support.CanCollide and support.Anchored and not volume.CanCollide and not volume.CanQuery)
    local query = RaycastParams.new()
    query.FilterType = Enum.RaycastFilterType.Include
    query.FilterDescendantsInstances = { support }
    query.RespectCanCollide = true
    local result = workspace:Raycast(volume.Position, -up * 10, query)
    assert(result and result.Instance == support and result.Normal:Dot(up) > 0.99, zone)
end
for id = 14, 16 do
    local name = "Stage" .. id
    local archive=storage:FindFirstChild("ParallaxBeforePhase4C") or storage:FindFirstChild("ParallaxStages_PrePhase5")
    assert(archive,"Missing verified historical route archive")
    local original=archive:FindFirstChild(name)
    assert(original and original:GetAttribute("ParallaxPhase4C")==nil
        and original:GetAttribute("ParallaxGravityTemplate")==1,"Invalid historical archive")
    local room = templates[name]:Clone()
    assert(room:GetAttribute("ParallaxPhase4C"))
    room:PivotTo(room:GetPivot() + Vector3.new(0, 1500, 0))
    room.Parent = workspace
    local ok, problem = pcall(function()
        local config = levels[id].gravity
        for _, checkpoint in config.route do inspect(room, checkpoint.zone, checkpoint.surface, checkpoint.up) end
        inspect(room, "GoalPad", config.goalSurface, config.goalUp)
        if id == 16 then
            for _, key in { "FoldBridge", "ShiftTerrace" } do
                preservedPart(room[key],preserved[key],Vector3.new(0,1500,0))
                local mutant=room[key]:Clone()
                mutant.Position+=Vector3.xAxis*0.1
                assert(not pcall(preservedPart,mutant,preserved[key],Vector3.new(0,1500,0)),"Fixture missed moved geometry")
                mutant.CFrame=room[key].CFrame*CFrame.Angles(0,0.1,0)
                assert(not pcall(preservedPart,mutant,preserved[key],Vector3.new(0,1500,0)),"Fixture missed rotated geometry")
                mutant.CFrame=room[key].CFrame; mutant.CanCollide=false
                assert(not pcall(preservedPart,mutant,preserved[key],Vector3.new(0,1500,0)),"Fixture missed non-solid geometry")
                mutant.CanCollide=true; mutant.Size+=Vector3.xAxis*0.1
                assert(not pcall(preservedPart,mutant,preserved[key],Vector3.new(0,1500,0)),"Fixture missed resized geometry")
                mutant.Size=room[key].Size; mutant:SetAttribute("RequiredView",99)
                assert(not pcall(preservedPart,mutant,preserved[key],Vector3.new(0,1500,0)),"Fixture missed changed metadata")
                mutant:Destroy()
                if original then
                    preservedPart(original[key],preserved[key],Vector3.zero)
                    assert((room[key].Position-original[key].Position-Vector3.new(0,1500,0)).Magnitude<0.01)
                    assert(room[key].Size==original[key].Size)
                end
            end
            assert(room.FoldBridge:GetAttribute("RequiredView") == 1)
        end
        for _, item in room.Architecture:GetChildren() do
            if item.Name ~= "EntryButtress" and item.Name ~= "WestReturn" then
                assert(not item.CanCollide and not item.CanQuery and not item.CanTouch)
            end
        end
    end)
    room:Destroy()
    assert(ok, problem)
end
return "Level 14–16 course and goal normals, unchanged Fold Bridge and terrace, and non-solid trim passed"
