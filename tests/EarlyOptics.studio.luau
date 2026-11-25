-- Run in Studio Edit mode after installing Phase 2A.
local replicated = game:GetService("ReplicatedStorage")
local templates = game:GetService("ServerStorage").ParallaxStages
local function fresh(module)
    local copy = module:Clone()
    local value = require(copy)
    copy:Destroy()
    return value
end
local Camera = fresh(replicated.ParallaxCameraProfile)
local Levels = fresh(replicated.ParallaxLevelRegistry)
local Rules = fresh(game:GetService("ServerScriptService").ParallaxPuzzleRules)
local Guard = fresh(game:GetService("ServerScriptService").ParallaxMovementGuard)

for id = 1, 2 do
    local level = Levels[id]
    local room = templates[level.template]:Clone()
    room:PivotTo(room:GetPivot() + Vector3.new(0, 1000, 0))
    room.Parent = workspace
    local ok, problem = pcall(function()
        local assigned = Rules.bridgeViews(room, level)
        local stage = { bridgeParts = {} }
        local earned = { crossedBridges = {} }
        for index, config in level.opticalBridges do
            local expected = index -- UI Views 2 and 3.
            local pose = Camera.endpoint(level, room.CameraFocus.Position, expected)
            local puzzle = Rules.compile(room, config, true)
            local deck
            for _, part in puzzle.route:GetChildren() do
                assert(assigned[part] == expected and part:GetAttribute("RequiredView") == nil,
                    "Runtime view must come from geometry")
                if part.CanCollide then
                    assert(not deck, "Each connection should have one traversal surface")
                    deck = part
                    stage.bridgeParts[part] = true
                end
            end
            assert(deck and deck.Size.Z > 14, "Gap should exceed an ordinary running jump")
            for view = 0, 3 do
                local from = Camera.endpoint(level, room.CameraFocus.Position, view)
                assert(Rules.matches(puzzle, level, from) == (view == expected), "Wrong view rule")
                if puzzle.boxes then
                    local params = RaycastParams.new()
                    params.FilterType = Enum.RaycastFilterType.Include
                    params.FilterDescendantsInstances = puzzle.boxes
                    local clear = true
                    for _, probe in puzzle.probes do
                        clear = clear and not workspace:Raycast(from.Position, probe.Position - from.Position, params)
                    end
                    assert(clear == (view == expected), "Box rules disagree with the authored arch raycast")
                end
            end
            local features = puzzle.pairs and { table.unpack(puzzle.pairs[1]) } or puzzle.probes
            for _, z in { -0.43, 0, 0.43 } do
                local avatar = deck.CFrame:PointToWorldSpace(Vector3.new(0, 3, deck.Size.Z * z))
                local aim = Camera.followTarget(level, room.CameraFocus.Position, avatar, CFrame.identity, true)
                local follow = Camera.followPose(level, room.CameraFocus.Position, aim,
                    Camera.angle(level, expected), CFrame.identity, true)
                assert((follow.Position - pose.Position).Magnitude < 0.001)
                assert(Rules.matches(puzzle, level, follow), "Follow pan broke the optical connection")
                for _, aspect in { 4 / 3, 16 / 9, 19.5 / 9 } do
                    local fov = Camera.fov(level, aspect)
                    for _, part in features do
                        local p = Camera.project(follow, part.Position, fov)
                        assert(p and math.abs(p.X) < aspect and math.abs(p.Y) < 1, "Clue left landscape framing")
                    end
                end
            end
            if puzzle.pairs then
                puzzle.pairs[1][2].Position += Vector3.xAxis * 9
                assert(not Rules.matches(puzzle, level, pose), "Altered lip still authorizes its old view")
            else
                local probe = puzzle.probes[1]
                local box = puzzle.boxes[1]
                box.Position = (probe.Position + pose.Position) / 2
                assert(not Rules.matches(puzzle, level, pose), "An occluded socket still authorizes traversal")
            end
        end
        assert(not Guard.crossed(earned, stage), "Goal accepted without traversal")
        for part in stage.bridgeParts do
            assert(not Guard.crossed(earned, stage), "Goal accepted with a missing crossing")
            earned.crossedBridges[part] = true
        end
        assert(Guard.crossed(earned, stage), "All observed stone connections should count")
    end)
    room:Destroy()
    assert(ok, problem)
end
return "Three geometry-derived views, following rays, arch occlusion, and required deck evidence passed"
