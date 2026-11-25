-- Run in Edit mode against the installed Phase 4C templates.
local registryCopy = game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
local levels = require(registryCopy)
registryCopy:Destroy()
local storage = game:GetService("ServerStorage")
local templates = storage.ParallaxStages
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
    assert(storage.ParallaxBeforePhase4C[name]:GetAttribute("ParallaxPhase4C") == nil)
    local room = templates[name]:Clone()
    assert(room:GetAttribute("ParallaxPhase4C"))
    room:PivotTo(room:GetPivot() + Vector3.new(0, 1500, 0))
    room.Parent = workspace
    local ok, problem = pcall(function()
        local config = levels[id].gravity
        for _, checkpoint in config.route do inspect(room, checkpoint.zone, checkpoint.surface, checkpoint.up) end
        inspect(room, "GoalPad", config.goalSurface, config.goalUp)
        if id == 16 then
            local original = storage.ParallaxBeforePhase4C[name]
            for _, key in { "FoldBridge", "ShiftTerrace" } do
                assert((room[key].Position - original[key].Position - Vector3.new(0, 1500, 0)).Magnitude < 0.01)
                assert(room[key].Size == original[key].Size)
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
