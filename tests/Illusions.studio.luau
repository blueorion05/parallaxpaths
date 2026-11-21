-- Run through Studio MCP in Edit mode after installing the templates and syncing Rojo.
local replicatedStorage = game:GetService("ReplicatedStorage")
local function fresh(module)
    local copy = module:Clone()
    local result = require(copy)
    copy:Destroy()
    return result
end
local levels = fresh(replicatedStorage.ParallaxLevelRegistry)
local camera = fresh(replicatedStorage.ParallaxCameraProfile)
local rules = fresh(game:GetService("ServerScriptService").ParallaxPuzzleRules)
local templates = game:GetService("ServerStorage").ParallaxStages
local expectedView = { [9] = 1, [10] = 3, [11] = 1, [12] = 2 }
local framingAspects = { 16 / 9, 9 / 16, 1 / 2 }
local checked = 0

for _, level in levels do
    local expected = expectedView[level.id]
    if expected == nil then continue end
    local room = templates[level.template]:Clone()
    room:PivotTo(room:GetPivot() + Vector3.new(0, 1500, 0))
    room.Parent = workspace
    local ok, problem = pcall(function()
        local puzzle = rules.compile(room, level.puzzle)
        local focus = room.CameraFocus.Position
        for view = 0, 3 do
            local endpoint = camera.endpoint(level, focus, view)
            assert(rules.matches(puzzle, level, endpoint, true) == (view == expected),
                string.format("Unexpected solution status for level %d, view %d", level.id, view + 1))
            if puzzle.dial then
                assert(not rules.matches(puzzle, level, endpoint, false), "An untouched dial exposed the route")
            end
            for _, aspect in framingAspects do
                local fov = camera.fov(level, aspect)
                for _, pad in { room.StartPad, room.GoalPad } do
                    local unit = camera.project(endpoint, pad.Position + Vector3.new(0, 3, 0), fov)
                    assert(unit and math.abs(unit.X) <= aspect and math.abs(unit.Y) <= 1,
                        string.format("Level %d view %d cropped %s at %.3f aspect", level.id, view + 1, pad.Name, aspect))
                end
            end
        end
    end)
    room:Destroy()
    assert(ok, problem)
    checked += 1
end

assert(checked == 4, "Expected all four illusion stages in the synced registry")
return "Level 9–12 view, dial and framing checks passed"
