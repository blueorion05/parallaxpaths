local Camera = require(game:GetService("ReplicatedStorage"):WaitForChild("ParallaxCameraProfile"))

local PuzzleRules = {}

local function findPart(parent, name)
    local part = parent:FindFirstChild(name, true)
    return part and part:IsA("BasePart") and part or nil
end

function PuzzleRules.compile(room, config, bridge)
    local puzzle = { kind = config.kind, tolerance = config.tolerance }
    local function resolve(name)
        local part = findPart(room, name)
        assert(part, "Missing puzzle part " .. name)
        return part
    end

    if not bridge then
        puzzle.observation = resolve(config.observation)
        assert(puzzle.observation.CanTouch, "Observation zone must detect touches")
    end
    puzzle.route = room:FindFirstChild(config.route)
    assert(puzzle.route and puzzle.route:IsA("Folder") and #puzzle.route:GetChildren() > 0,
        "Missing puzzle route folder or geometry")
    for _, part in puzzle.route:GetChildren() do
        assert(part:IsA("BasePart") and part.Anchored and part:GetAttribute("RequiredView") == nil,
            "Puzzle route must contain anchored parts without RequiredView")
    end
    if config.dial then
        puzzle.dial = resolve(config.dial)
        puzzle.rotor = room:FindFirstChild(config.rotor)
        assert(puzzle.rotor and puzzle.rotor:IsA("Model") and puzzle.rotor.PrimaryPart
            and type(config.turn) == "number" and math.abs(config.turn) <= 360 and config.turn ~= 0,
            "Dial needs a stable PrimaryPart and authored turn")
        assert(type(config.interactionDistance) == "number" and config.interactionDistance > 0
            and config.interactionDistance <= 32 and type(config.turnDuration) == "number"
            and config.turnDuration > 0 and config.turnDuration <= 2, "Invalid dial interaction settings")
        puzzle.interactionDistance = config.interactionDistance
        puzzle.turnDuration = config.turnDuration
        for _, part in puzzle.rotor:GetDescendants() do
            if part:IsA("BasePart") then
                assert(part.Anchored and not part.CanCollide and not part.CanTouch,
                    "Rotor must use anchored noncollidable decoration")
            end
        end
    end

    if config.kind == "Alignment" then
        assert(type(config.tolerance) == "number" and config.tolerance > 0 and config.tolerance < 1
            and #config.pairs >= 2, "Alignment needs paired feature points and a normalized tolerance")
        puzzle.pairs = {}
        for _, names in config.pairs do
            table.insert(puzzle.pairs, { resolve(names[1]), resolve(names[2]) })
        end
    elseif config.kind == "Occlusion" then
        local occluders = room:FindFirstChild(config.occluders)
        assert(occluders and occluders:IsA("Folder"), "Missing occlusion architecture")
        local queryable = false
        for _, descendant in occluders:GetDescendants() do
            if descendant:IsA("BasePart") and descendant.CanQuery then
                queryable = true
                break
            end
        end
        assert(queryable, "Occlusion architecture must contain a queryable part")
        if bridge then
            puzzle.boxes = {}
            for _, part in occluders:GetChildren() do
                assert(part:IsA("Part") and part.Shape == Enum.PartType.Block and part.Anchored and part.CanQuery,
                    "Optical bridge occluders must be anchored queryable blocks")
                table.insert(puzzle.boxes, part)
            end
        else
            puzzle.rayParams = RaycastParams.new()
            puzzle.rayParams.FilterType = Enum.RaycastFilterType.Include
            puzzle.rayParams.FilterDescendantsInstances = { occluders }
        end
        puzzle.probes = {}
        for _, name in config.probes do table.insert(puzzle.probes, resolve(name)) end
        assert(#puzzle.probes >= 2, "Occlusion needs multiple sight lines")
    else
        error("Unknown puzzle rule " .. tostring(config.kind))
    end
    return puzzle
end

-- Intersect the authored box in its own coordinate system. This also works
-- when validating the template in ServerStorage before a room is cloned.
local function hitsBox(part, from, to)
    local origin = part.CFrame:PointToObjectSpace(from)
    local ray = part.CFrame:VectorToObjectSpace(to - from)
    local half = part.Size / 2
    local enter, leave = 0, 1
    for _, axis in { "X", "Y", "Z" } do
        local o, d, h = origin[axis], ray[axis], half[axis]
        if math.abs(d) < 1e-6 then
            if math.abs(o) > h then return false end
        else
            local a, b = (-h - o) / d, (h - o) / d
            enter = math.max(enter, math.min(a, b))
            leave = math.min(leave, math.max(a, b))
            if enter > leave then return false end
        end
    end
    return true
end

function PuzzleRules.near(part, position, padding)
    local relative = part.CFrame:PointToObjectSpace(position)
    local half = part.Size / 2 + padding
    return math.abs(relative.X) <= half.X and math.abs(relative.Y) <= half.Y and math.abs(relative.Z) <= half.Z
end

local function markerPosition(puzzle, marker, turn)
    local rotor = puzzle.rotor
    if not rotor or not marker:IsDescendantOf(rotor) then return marker.Position end
    local base = rotor:GetPivot()
    return (base * CFrame.Angles(0, math.rad(turn), 0)):PointToWorldSpace(base:PointToObjectSpace(marker.Position))
end

function PuzzleRules.matches(puzzle, level, camera, dialTurned)
    if puzzle.dial and not dialTurned then return false end
    if puzzle.kind == "Occlusion" then
        for _, probe in puzzle.probes do
            if not Camera.project(camera, probe.Position, level.fov) then return false end
            if puzzle.boxes then
                for _, box in puzzle.boxes do
                    if hitsBox(box, camera.Position, probe.Position) then return false end
                end
            elseif workspace:Raycast(camera.Position, probe.Position - camera.Position, puzzle.rayParams) then
                return false
            end
        end
        return true
    end

    for _, pair in puzzle.pairs do
        local turn = level.puzzle and level.puzzle.turn or 0
        local a = Camera.project(camera, markerPosition(puzzle, pair[1], turn), level.fov)
        local b = Camera.project(camera, markerPosition(puzzle, pair[2], turn), level.fov)
        if not a or not b or (a - b).Magnitude > puzzle.tolerance then return false end
    end
    return true
end

function PuzzleRules.bridgeViews(room, level)
    local views, used = {}, {}
    for _, config in level.opticalBridges do
        local puzzle = PuzzleRules.compile(room, config, true)
        local match
        for view = 0, 3 do
            local camera = Camera.endpoint(level, room.CameraFocus.Position, view)
            if PuzzleRules.matches(puzzle, level, camera) then
                assert(match == nil, config.route .. " has multiple geometric solutions")
                match = view
            end
        end
        assert(match ~= nil and not used[match], config.route .. " needs a unique view")
        used[match] = true
        local hasDeck = false
        for _, part in puzzle.route:GetChildren() do
            hasDeck = hasDeck or part.CanCollide
            views[part] = match
        end
        assert(hasDeck, config.route .. " needs a traversable deck")
    end
    return views
end

return PuzzleRules
