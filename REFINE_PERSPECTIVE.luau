-- Run in Studio Edit mode on existing templates after syncing Rojo.
-- The additions are decorative. The Level 10 light positions are adjusted so
-- the actual visible lights are the same parts checked by the occlusion puzzle.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
assert(not RunService:IsRunning(), "Stop the playtest before refining the templates")
local stages = ServerStorage:FindFirstChild("ParallaxStages")
assert(stages, "Missing ParallaxStages")
local camera = require(ReplicatedStorage.ParallaxCameraProfile)
local registry = require(ReplicatedStorage.ParallaxLevelRegistry)
local amber = Color3.fromRGB(241, 174, 94)
local teal = Color3.fromRGB(115, 203, 189)
local slate = Color3.fromRGB(51, 65, 91)
local bronze = Color3.fromRGB(126, 95, 64)

local function block(parent, name, size, pose, color, material)
    local part = Instance.new("Part")
    part.Name, part.Size, part.CFrame, part.Color = name, size, pose, color
    part.Material = material
    part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
    part.CastShadow = false
    part.Parent = parent
    return part
end

local function stroke(parent, name, a, b, width, color, material)
    return block(parent, name, Vector3.new(width, 0.08, (b - a).Magnitude),
        CFrame.lookAt(a:Lerp(b, 0.5), b), color, material)
end

local function refineSeam(room, decor)
    local level = registry[4]
    local near, far = room.SeamStart, room.SeamEnd
    local origin
    for view = 0, 3 do
        local eye = camera.endpoint(level, room.CameraFocus.Position, view).Position
        if (near.Position - eye).Unit:Dot((far.Position - eye).Unit) >= math.cos(math.rad(0.8)) then
            assert(not origin, "The two seam slabs have more than one solution")
            origin = eye
        end
    end
    assert(origin, "The seam slabs have no matching viewpoint")
    local nearTop, farTop = near.Size.Y / 2 + 0.045, far.Position.Y + far.Size.Y / 2 + 0.045
    local function nearPoint(x, z)
        return near.CFrame:PointToWorldSpace(Vector3.new(x, nearTop, z))
    end
    local function farPoint(x, z)
        local point = nearPoint(x, z)
        return origin + (point - origin) * ((farTop - origin.Y) / (point.Y - origin.Y))
    end
    for _, side in { -1, 1 } do
        local z = side * 1.05
        stroke(decor, "NearSeamTrack", nearPoint(-2.5, z), nearPoint(0, z), 0.28, slate, Enum.Material.Cobblestone)
        local a, b = farPoint(0, z), farPoint(2.1, z)
        stroke(decor, "FarSeamTrack", a, b, 0.28, slate, Enum.Material.Cobblestone)
    end
end

local function edgeGuides(room, decor, trim, color)
    local segments = room.PuzzleRoute:GetChildren()
    table.sort(segments, function(a, b) return a.Position.X < b.Position.X end)
    assert(#segments > 0, "Missing route segments")
    local function point(segment, x, z)
        return segment.CFrame:PointToWorldSpace(Vector3.new(x, segment.Size.Y / 2 + 0.045, z))
    end
    for _, segment in segments do
        for _, side in { -1, 1 } do
            local x = segment.Size.X / 2 - 0.025
            local z = side * segment.Size.Z * 0.31
            local stripe = stroke(trim, "RouteGuide", point(segment, -x, z), point(segment, x, z),
                0.34, color, Enum.Material.Neon)
            stripe.Transparency = 1
        end
    end
    for _, index in { 1, #segments } do
        local segment = segments[index]
        local direction = index == 1 and -1 or 1
        for _, side in { -1, 1 } do
            local endX = direction * segment.Size.X / 2
            local z = side * segment.Size.Z * 0.31
            stroke(decor, "CourtChannel", point(segment, endX, z), point(segment, endX + direction * 4.5, z),
                0.34, color, Enum.Material.Neon)
            local center = point(segment, endX + direction * 0.7, z) - Vector3.new(0, 0.055, 0)
            block(decor, "BridgeSocket", Vector3.new(1.4, 0.10, 0.82), CFrame.new(center),
                slate, Enum.Material.Limestone)
        end
    end
end

local function refineArch(room, decor, trim)
    local arch = room.Decor.FramingArch
    local crest = arch.Lintel.Position.Y + arch.Lintel.Size.Y / 2
    local lights = { room.Decor.AmberInlayA, room.Decor.AmberInlayB }
    for _, existing in lights do
        local seat = Vector3.new(existing.Position.X, crest + 0.0875, existing.Position.Z)
        block(decor, "ArchLampSeat", Vector3.new(2.65, 0.175, 2.35), CFrame.new(seat),
            bronze, Enum.Material.Metal)
    end
    edgeGuides(room, decor, trim, amber)
    -- The old light centers intersect the arch itself. Mount them on its crest
    -- so the winning unobstructed sightline is also visible to the player.
    for _, existing in lights do
        existing.Position = Vector3.new(existing.Position.X, crest + 0.175 + existing.Size.Y / 2, existing.Position.Z)
    end
end

local function refinePool(room, decor, trim)
    local pool = room.Decor.MirrorPool
    local basin = pool.Basin
    local a = pool.PoolEmblem.ReflectionTipA.Position
    local b = pool.PoolEmblem.ReflectionTipB.Position
    local midpoint = a:Lerp(b, 0.5)
    local top = basin.Position.Y + basin.Size.Y / 2
    local rippleColor = Color3.fromRGB(80, 149, 160)
    for i = 1, 3 do
        local z = midpoint.Z + 0.65 + i * 0.75
        local x = midpoint.X - i * 0.42
        local length = 1.3 + i * 0.28
        stroke(decor, "WaterRipple", Vector3.new(x - length / 2, top + 0.052, z),
            Vector3.new(x + length / 2, top + 0.052, z), 0.10, rippleColor, Enum.Material.SmoothPlastic)
    end
    edgeGuides(room, decor, trim, teal)
end

local function apply(id, build, routeTrim)
    local room = stages:FindFirstChild("Stage" .. id)
    assert(room, "Missing Stage" .. id)
    if room:FindFirstChild("PerspectiveRefinement") then return "Already refined Stage" .. id end
    assert(not room:FindFirstChild("PerspectiveRouteTrim"), "Unexpected existing perspective trim")
    local decor = Instance.new("Folder")
    decor.Name = "PerspectiveRefinement"
    local trim
    if routeTrim then
        trim = Instance.new("Folder")
        trim.Name = "PerspectiveRouteTrim"
    end
    build(room, decor, trim)
    decor.Parent = room
    if trim then trim.Parent = room end
    return "Refined Stage" .. id
end

return table.concat({ apply(4, refineSeam, false), apply(10, refineArch, true), apply(12, refinePool, true) }, ", ")
