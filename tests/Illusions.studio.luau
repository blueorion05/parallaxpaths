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
local movement = fresh(game:GetService("ServerScriptService").ParallaxMovementGuard)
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
        local stage = { puzzle = puzzle }
        assert(not movement.crossed({ routeCrossed = true, routeActive = false }, stage),
            "An inactive route must not qualify as a valid clear")
        assert(not movement.crossed({ routeActive = true }, stage),
            "Alignment without crossing must not qualify as a valid clear")
        assert(movement.crossed({ routeActive = true, routeCrossed = true }, stage))
        for _, folderName in { "PerspectiveRefinement", "PerspectiveRouteTrim" } do
            local folder = room:FindFirstChild(folderName)
            if folder then
                for _, part in folder:GetDescendants() do
                    assert(part:IsA("BasePart") and part.Anchored and not part.CanCollide and not part.CanQuery,
                        "Visual cue introduced physical support or ray occlusion")
                    if folderName == "PerspectiveRouteTrim" then
                        assert(part.Transparency == 1, "Route cue is visible before the client receives a solve")
                    end
                end
            end
        end
        local focus = room.CameraFocus.Position
        for view = 0, 3 do
            local endpoint = camera.endpoint(level, focus, view)
            assert(rules.matches(puzzle, level, endpoint, true) == (view == expected),
                string.format("Unexpected solution status for level %d, view %d", level.id, view + 1))
            if puzzle.dial then
                assert(not rules.matches(puzzle, level, endpoint, false), "An untouched dial exposed the route")
                assert(puzzle.interactionDistance > 0 and puzzle.turnDuration > 0)
            end
            if level.id == 10 and view == expected and room:FindFirstChild("PerspectiveRefinement") then
                local arch = room.Decor.FramingArch
                local query = RaycastParams.new()
                query.FilterType, query.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { arch }
                for _, part in arch:GetDescendants() do
                    if part:IsA("BasePart") then part.CanQuery = true end
                end
                for _, probe in puzzle.probes do
                    assert(not workspace:Raycast(endpoint.Position, probe.Position - endpoint.Position, query),
                        "The arch hides its own inlay in the solved viewpoint")
                end
            end
            for _, anchor in { room.StartPad, puzzle.observation, room.GoalPad } do
                local playerPosition = anchor.Position + Vector3.new(0, 3, 0)
                local aim = camera.followTarget(level, focus, playerPosition, CFrame.identity, true)
                local panned = camera.followPose(level, focus, aim, camera.angle(level, view), CFrame.identity, true)
                assert((panned.Position - endpoint.Position).Magnitude < 0.001, "Following moved the optical origin")
                assert(rules.matches(puzzle, level, panned, true) == (view == expected),
                    string.format("Following changed the solution in level %d, view %d", level.id, view + 1))
                for _, aspect in framingAspects do
                    local playerPoint = camera.project(panned, playerPosition, camera.fov(level, aspect))
                    assert(playerPoint and math.abs(playerPoint.X) <= aspect and math.abs(playerPoint.Y) <= 1,
                        string.format("Following cropped the player in level %d, view %d", level.id, view + 1))
                end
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

local seam = templates.Stage4
local refinement = seam:FindFirstChild("PerspectiveRefinement")
local seamViews = 0
for view = 0, 3 do
    local endpoint = camera.endpoint(levels[4], seam.CameraFocus.Position, view)
    local a = (seam.SeamStart.Position - endpoint.Position).Unit
    local b = (seam.SeamEnd.Position - endpoint.Position).Unit
    if a:Dot(b) < math.cos(math.rad(0.8)) then continue end
    seamViews += 1
    if refinement then
        for _, near in refinement:GetChildren() do
            if near.Name ~= "NearSeamTrack" then continue end
            local nearPoint = near.Position + near.CFrame.LookVector * near.Size.Z / 2
            local projected = camera.project(endpoint, nearPoint, levels[4].fov)
            local matches = false
            for _, far in refinement:GetChildren() do
                if far.Name ~= "FarSeamTrack" then continue end
                local farPoint = far.Position - far.CFrame.LookVector * far.Size.Z / 2
                local other = camera.project(endpoint, farPoint, levels[4].fov)
                matches = matches or projected and other and (projected - other).Magnitude < 0.002
            end
            assert(matches, "The added seam track does not align")
        end
    end
end
assert(seamViews == 1, "The seam must have exactly one authored solution")
return "Seam, Levels 9–12 optical rules, dial, route cues and framing checks passed"
