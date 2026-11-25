-- Run in Studio Edit mode with the Phase 2B templates installed.
local replicated = game:GetService("ReplicatedStorage")
local server = game:GetService("ServerScriptService")
local templates = game:GetService("ServerStorage").ParallaxStages
local function fresh(module)
    local copy = module:Clone()
    local value = require(copy)
    copy:Destroy()
    return value
end
local camera = fresh(replicated.ParallaxCameraProfile)
local levels = fresh(replicated.ParallaxLevelRegistry)
local rules = fresh(server.ParallaxPuzzleRules)
local guard = fresh(server.ParallaxMovementGuard)
local expected = {
    [5] = { 1, 2, 3 },
    [6] = { 2 },
    [7] = { 1 },
    [8] = { 1, 2 },
}

for id = 5, 8 do
    local level = levels[id]
    local room = templates[level.template]:Clone()
    room:PivotTo(room:GetPivot() + Vector3.new(0, 1000, 0))
    room.Parent = workspace
    local ok, problem = pcall(function()
        local focus = room.CameraFocus.Position
        local assigned = rules.bridgeViews(room, level)
        local stage, attempt = { bridgeParts = {} }, { crossedBridges = {} }
        assert(room:GetAttribute("ParallaxPhase2B") and #level.opticalBridges == #expected[id])
        for index, config in level.opticalBridges do
            local solved = expected[id][index]
            local puzzle = rules.compile(room, config, true)
            local deck = puzzle.route.StoneDeck
            stage.bridgeParts[deck] = true
            assert(deck.CanCollide and deck.Size.Z > 18 and deck.Size.X >= 10, "Expected a wide, walkable span")
            for _, part in puzzle.route:GetChildren() do
                assert(assigned[part] == solved and part:GetAttribute("RequiredView") == nil)
                assert(part.CanCollide == (part == deck), "Decoration must never count as support")
            end
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Include
            params.FilterDescendantsInstances = puzzle.boxes or {}
            for view = 0, 3 do
                local pose = camera.endpoint(level, focus, view)
                assert(rules.matches(puzzle, level, pose) == (view == solved), "Expected exactly one geometric solution")
                if puzzle.boxes then
                    local visible = true
                    for _, socket in puzzle.probes do
                        visible = visible and not workspace:Raycast(pose.Position, socket.Position - pose.Position, params)
                    end
                    assert(visible == (view == solved), "Occluder boxes must match actual Studio raycasts")
                end
            end
            local solution = camera.endpoint(level, focus, solved)
            local features = puzzle.probes or { table.unpack(puzzle.pairs[1]) }
            if puzzle.pairs then
                for _, part in puzzle.pairs[2] do table.insert(features, part) end
            end
            for _, fraction in { -0.46, 0, 0.46 } do
                local avatar = deck.CFrame:PointToWorldSpace(Vector3.new(0, 3, deck.Size.Z * fraction))
                local aim = camera.followTarget(level, focus, avatar, CFrame.identity, true)
                local pan = camera.followPose(level, focus, aim, camera.angle(level, solved), CFrame.identity, true)
                assert((pan.Position - solution.Position).Magnitude < 0.001 and rules.matches(puzzle, level, pan))
                for _, aspect in { 4 / 3, 16 / 9, 19.5 / 9 } do
                    for _, part in features do
                        local p = camera.project(pan, part.Position, camera.fov(level, aspect))
                        assert(p and math.abs(p.X) < aspect and math.abs(p.Y) < 1, "Clue left landscape framing")
                    end
                end
            end
            if puzzle.pairs then
                puzzle.pairs[1][2].Position += solution.RightVector * 8
            else
                puzzle.boxes[1].Position = solution.Position:Lerp(puzzle.probes[1].Position, 0.5)
            end
            assert(not rules.matches(puzzle, level, solution), "Moving an authored clue must invalidate the solution")
        end
        for deck in stage.bridgeParts do
            assert(not guard.crossed(attempt, stage), "A clear must require every deck")
            attempt.crossedBridges[deck] = true
        end
        assert(guard.crossed(attempt, stage))
    end)
    room:Destroy()
    assert(ok, "Level " .. id .. ": " .. tostring(problem))
end
return "Seven derived routes passed alignment, occlusion, landscape framing, and traversal evidence checks"
