-- Apply in Studio Edit mode to a local copy after syncing the Phase 2A scripts.
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and not RunService:IsRunning() and game.PlaceId == 0,
    "Install Phase 2A in an unpublished local Studio copy")
local root = ServerStorage:WaitForChild("ParallaxStages")
local registry = require(game.ReplicatedStorage.ParallaxLevelRegistry)
local camera = require(game.ReplicatedStorage.ParallaxCameraProfile)
local rules = require(game.ServerScriptService.ParallaxPuzzleRules)
assert(registry[1].opticalBridges and registry[2].opticalBridges, "Sync Phase 2A source before installation")

local limestone = Color3.fromRGB(211, 190, 154)
local shade = Color3.fromRGB(137, 129, 113)
local cream = Color3.fromRGB(245, 226, 183)
local ochre = Color3.fromRGB(168, 114, 68)
local bronze = Color3.fromRGB(195, 140, 66)
local sage = Color3.fromRGB(101, 119, 79)

local function folder(parent, class, name)
    local item = Instance.new(class)
    item.Name, item.Parent = name, parent
    return item
end

local function stone(parent, name, size, pose, color, solid, material)
    local part = Instance.new("Part")
    part.Name, part.Size, part.CFrame = name, size, pose
    part.Material, part.Color = material or Enum.Material.Limestone, color
    part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, solid == true, false, solid == true
    part.Parent = parent
    return part
end

local function box(parent, name, size, point, color, solid, material)
    return stone(parent, name, size, CFrame.new(point), color, solid, material)
end

local function deck(parent, name, center, width, depth)
    box(parent, name, Vector3.new(width, 1.6, depth), center - Vector3.yAxis * 0.8, limestone, true)
    box(parent, name .. "Cornice", Vector3.new(width + 0.5, 0.3, depth + 0.45),
        center - Vector3.yAxis * 1.14, cream)
    box(parent, name .. "Foundation", Vector3.new(width - 1.2, 2.8, depth - 1.2),
        center - Vector3.yAxis * 2.8, shade, false, Enum.Material.Sandstone)
    for i = -1, 1 do
        box(parent, name .. "Buttress", Vector3.new(2.4, 4.1, depth - 2),
            center + Vector3.new(i * (width - 4) / 2.5, -3.75, 0), shade)
        box(parent, name .. "Footing", Vector3.new(1.8, 0.7, depth - 4),
            center + Vector3.new(i * (width - 4) / 2.5, -5.94, 0), ochre,
            false, Enum.Material.Sandstone)
    end
end

local function band(parent, name, start, finish, width, depth, color, solid)
    local axis = (finish - start).Unit
    local pose = CFrame.lookAt((start + finish) / 2, (start + finish) / 2 + axis)
    return stone(parent, name, Vector3.new(width, depth, (finish - start).Magnitude + 0.08),
        pose * CFrame.new(0, -depth / 2, 0), color, solid)
end

local function planting(parent, point)
    box(parent, "Planter", Vector3.new(3, 0.8, 2), point + Vector3.yAxis * 0.4, shade)
    for i = -1, 1 do
        local stem = point + Vector3.new(i * 0.75, 1.17, 0)
        stone(parent, "Sage", Vector3.new(0.48, 1.3, 0.46), CFrame.new(stem) * CFrame.Angles(0, 0, i * 0.28), sage,
            false, Enum.Material.Grass)
    end
end

local function portal(parent, base, yaw, style)
    local pose = CFrame.new(base) * CFrame.Angles(0, yaw, 0)
    for _, side in { -1, 1 } do
        stone(parent, "PortalFoot", Vector3.new(2.8, 0.5, 2.25), pose * CFrame.new(side * 3.4, 0.25, 0), shade)
        stone(parent, "PortalPier", Vector3.new(1.7, 6.3, 1.65), pose * CFrame.new(side * 3.4, 3.4, 0), limestone)
        stone(parent, "PortalCapital", Vector3.new(2.2, 0.42, 2), pose * CFrame.new(side * 3.4, 6.55, 0), cream)
    end
    stone(parent, "Lintel", Vector3.new(8.5, 1.05, 1.95), pose * CFrame.new(0, 7.18, 0), style)
    stone(parent, "Crown", Vector3.new(9.2, 0.4, 2.15), pose * CFrame.new(0, 7.91, 0), cream)
    stone(parent, "Keystone", Vector3.new(1.25, 1.25, 2.12),
        pose * CFrame.new(0, 7.2, 0) * CFrame.Angles(0, 0, math.rad(45)), bronze)
end

local function common(name, focus)
    local model = Instance.new("Model")
    model.Name = name
    model:SetAttribute("ParallaxPhase2A", true)
    box(model, "CameraFocus", Vector3.one, focus, shade).Transparency = 1
    local fall = box(model, "FallZone", Vector3.new(260, 4, 220), focus - Vector3.yAxis * 32, shade)
    fall.Transparency, fall.CanTouch = 1, true
    return model
end

local function pads(model, spawn, finish)
    local start = box(model, "StartPad", Vector3.new(6, 0.22, 6), spawn + Vector3.yAxis * 0.11, cream)
    start.Transparency = 1
    local goal = box(model, "GoalPad", Vector3.new(7, 0.35, 6), finish + Vector3.yAxis * 0.175, bronze)
    goal.CanTouch = true
    box(model, "Threshold", Vector3.new(8, 0.1, 7), finish + Vector3.yAxis * 0.04, ochre)
end

local function joinStone(model, id, nearZ, farZ, routeName)
    local focus = model.CameraFocus.Position
    local lens = camera.endpoint(registry[id], focus, 1).Position
    local near = Vector3.new(0, 2, nearZ)
    local ratio = (lens.Z - farZ) / (lens.Z - nearZ)
    local far = lens + (near - lens) * ratio
    local route = folder(model, "Folder", routeName)
    band(route, "StoneSpan", near, far, 10, 0.8, limestone, true)
    for sign, side in { [-1] = "West", [1] = "East" } do
        local nearMark = near + Vector3.new(sign * 3.2, 0.08, 0)
        local farMark = lens + (nearMark - lens) * ratio
        band(route, "JoinedBorder", nearMark, farMark, 0.44, 0.04, cream)
        box(model, "Near" .. side, Vector3.new(0.44, 0.10, 0.18), nearMark, bronze)
        box(model, "Far" .. side, Vector3.new(0.44, 0.10, 0.18) * ratio, farMark, bronze)
        band(model, "NearCarvedBorder", nearMark + Vector3.zAxis * 7, nearMark, 0.44, 0.05, cream)
        band(model, "FarCarvedBorder", farMark, farMark - Vector3.zAxis * 7, 0.44 * ratio, 0.05, cream)
        local nearRail = near + Vector3.new(sign * 5.35, 0.45, 0)
        local farRail = lens + (nearRail - lens) * ratio
        box(model, "NearParapet", Vector3.new(0.65, 0.9, 3.8),
            nearRail + Vector3.zAxis * 1.9, ochre, false, Enum.Material.Sandstone)
        box(model, "FarParapet", Vector3.new(0.65, 0.9, 3.8) * ratio,
            farRail - Vector3.zAxis * (1.9 * ratio), ochre, false, Enum.Material.Sandstone)
        for step = 1, 3 do
            local nearTile = nearMark + Vector3.zAxis * (step * 1.35)
            local farTile = farMark - Vector3.zAxis * (step * 1.35)
            box(model, "InlaidChevron", Vector3.new(0.52, 0.045, 0.52), nearTile, ochre)
            box(model, "InlaidChevron", Vector3.new(0.52, 0.045, 0.52) * ratio, farTile, ochre)
        end
    end
    return far
end

local a = common("Stage1", Vector3.zero)
local far = joinStone(a, 1, 9, -9, "StoneConnection")
deck(a, "EntryWalk", Vector3.new(0, 2, 17), 18, 16)
deck(a, "PortalWalk", far - Vector3.zAxis * 8, 19, 16)
pads(a, Vector3.new(0, 2, 21), far - Vector3.zAxis * 11)
portal(a, far - Vector3.zAxis * 10, 0, ochre)
planting(a, Vector3.new(6.2, 2, 20))
planting(a, far + Vector3.new(-6.8, 0, -11))

local b = common("Stage2", Vector3.new(0, 0, -4))
local court = joinStone(b, 2, 12, -4, "AqueductConnection")
deck(b, "AqueductEntry", Vector3.new(0, 2, 20), 21, 16)
deck(b, "TurningCourt", court + Vector3.new(-0.5, 0, -10), 25, 20)
deck(b, "ArchGallery", Vector3.new(37, court.Y, -13), 18, 18)
pads(b, Vector3.new(0, 2, 24), Vector3.new(40, court.Y, -12))
portal(b, Vector3.new(40, court.Y, -12), math.pi / 2, ochre)
planting(b, court + Vector3.new(-9, 0, -8))
planting(b, Vector3.new(42, court.Y, -18))

local route = folder(b, "Folder", "ArchConnection")
local start, finish = Vector3.new(12, court.Y, -12), Vector3.new(28, court.Y, -12)
band(route, "GallerySpan", start, finish, 8, 0.8, limestone, true)
for _, side in { -1, 1 } do
    local offset = Vector3.new(0, 0.06, side * 3.15)
    band(route, "GalleryBorder", start + offset, finish + offset, 0.36, 0.04, cream)
    band(b, "CourtBorder", start + offset - Vector3.xAxis * 7, start + offset, 0.36, 0.04, cream)
    band(b, "GalleryInlay", finish + offset, finish + offset + Vector3.xAxis * 6, 0.36, 0.04, cream)
end

local arch = folder(b, "Folder", "ArchOccluders")
local function screen(name, size, x, y, z)
    local part = box(arch, name, size, Vector3.new(x, court.Y + y, z), shade)
    part.CanQuery = true
end
for _, side in { -1, 1 } do
    local wing = -12 + side * 4.5
    screen("RecessWing", Vector3.new(3.6, 6.15, 1), 29.1, 3.075, wing)
    box(b, "RecessCapital", Vector3.new(3.9, 0.42, 1.6), Vector3.new(29.1, court.Y + 5.9, wing), cream)
    local socket = Vector3.new(29.3, court.Y + 2.5, -12 + side * 1.9)
    box(b, side == -1 and "NorthSocket" or "SouthSocket", Vector3.new(0.24, 0.84, 0.84), socket, bronze)
    box(b, "SocketPost", Vector3.new(0.8, 2.15, 0.7), socket - Vector3.yAxis * 1.38, limestone)
end
screen("RecessRoof", Vector3.new(3.6, 0.75, 10), 29.1, 6.45, -12)
-- From the rear the raised gallery lintel masks the sockets. The corridor is
-- still visually open below it at avatar height.
screen("GalleryLintel", Vector3.new(1.5, 2.4, 10.5), 38, 7.35, -12)
for _, side in { -1, 1 } do
    box(b, "GalleryPier", Vector3.new(1.4, 6.2, 1.2),
        Vector3.new(38, court.Y + 3.1, -12 + side * 4.8), limestone)
end
box(b, "RecessCornice", Vector3.new(4.3, 0.3, 10.6), Vector3.new(29.1, court.Y + 6.94, -12), cream)

local previous = ServerStorage:FindFirstChild("ParallaxBeforePhase2A")
assert(not previous, "This place already contains a Phase 2A backup")
for id, model in { a, b } do
    assert(root:FindFirstChild(model.Name), "Missing existing template " .. model.Name)
    rules.bridgeViews(model, registry[id])
end
previous = folder(ServerStorage, "Folder", "ParallaxBeforePhase2A")
for _, model in { a, b } do
    root[model.Name].Parent = previous
    model.Parent = root
end
return "Installed Phase 2A Stage1 and Stage2; original models preserved in ServerStorage.ParallaxBeforePhase2A"
