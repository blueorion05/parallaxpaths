-- Sync Rojo, then run in a backed-up local Studio copy. Install one stage at a time.
local INSTALL_LEVEL = 5
local storage = game:GetService("ServerStorage")
local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning() and game.PlaceId == 0, "Use a local Studio copy in Edit mode")
local models = storage:WaitForChild("ParallaxStages")
local function fresh(module)
    local copy = module:Clone()
    local value = require(copy)
    copy:Destroy()
    return value
end
local camera = fresh(game.ReplicatedStorage.ParallaxCameraProfile)
local rules = fresh(game.ServerScriptService.ParallaxPuzzleRules)
local level = fresh(game.ReplicatedStorage.ParallaxLevelRegistry)[INSTALL_LEVEL]
assert(level and level.opticalBridges, "Sync the matching optical registry first")

local limestone = Color3.fromRGB(218, 199, 162)
local cream = Color3.fromRGB(246, 230, 195)
local sandstone = Color3.fromRGB(155, 105, 66)
local dark = Color3.fromRGB(81, 68, 54)
local bronze = Color3.fromRGB(181, 130, 70)
local sage = Color3.fromRGB(99, 120, 81)
local up = Vector3.yAxis

local function make(parent, class, name)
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

local function band(parent, name, from, to, width, depth, color, solid)
    local delta = to - from
    return stone(parent, name, Vector3.new(width, depth, delta.Magnitude + (solid and 0.65 or 0.06)),
        CFrame.lookAt((from + to) / 2, to) * CFrame.new(0, -depth / 2, 0), color, solid)
end

local function terrace(parent, name, x1, x2, z1, z2, y)
    local center = Vector3.new((x1 + x2) / 2, y, (z1 + z2) / 2)
    local width, depth = x2 - x1, z2 - z1
    box(parent, name, Vector3.new(width, 1.55, depth), center - up * 0.775, limestone, true)
    box(parent, "CutStoneLip", Vector3.new(width + 0.4, 0.31, depth + 0.4), center - up * 1.48, cream)
    box(parent, "SandstoneBed", Vector3.new(width - 0.7, 2.8, depth - 0.8), center - up * 2.93,
        sandstone, false, Enum.Material.Sandstone)
    box(parent, "Abutment", Vector3.new(width * 0.6, 2.9, depth * 0.68), center - up * 5.55, limestone)
end

local function plant(parent, point)
    box(parent, "Planter", Vector3.new(2.6, 0.7, 1.8), point + up * 0.35, sandstone)
    for index = -1, 1 do
        stone(parent, "Sage", Vector3.new(0.46, 1, 0.46),
            CFrame.new(point + Vector3.new(index * 0.62, 1.1, 0)) * CFrame.Angles(0, 0, index * 0.26),
            sage, false, Enum.Material.Grass)
    end
end

local function pads(room, spawn, finish, direction)
    local start = box(room, "StartPad", Vector3.new(5, 0.2, 5), spawn + up * 0.1, cream)
    start.Transparency = 1
    local goal = box(room, "GoalPad", Vector3.new(7, 0.3, 7), finish + up * 0.15, bronze)
    goal.CanTouch = true
    local frame = CFrame.lookAt(finish, finish + direction)
    for _, side in { -1, 1 } do
        stone(room, "PortalPlinth", Vector3.new(2, 0.65, 2.2), frame * CFrame.new(side * 3.9, 0.325, 0), sandstone)
        stone(room, "PortalPier", Vector3.new(1.65, 6.1, 1.7), frame * CFrame.new(side * 3.9, 3.68, 0), limestone)
        stone(room, "PortalCapital", Vector3.new(2.4, 0.5, 2.3), frame * CFrame.new(side * 3.9, 6.95, 0), cream)
    end
    stone(room, "PortalCornice", Vector3.new(9.8, 0.95, 1.9), frame * CFrame.new(0, 7.52, 0), sandstone)
    stone(room, "PortalKey", Vector3.new(1.25, 1.25, 2), frame * CFrame.new(0, 7.55, 0)
        * CFrame.Angles(0, 0, math.rad(45)), bronze)
end

local function shell(focus, floor)
    local room = make(nil, "Model", level.template)
    room:SetAttribute("ParallaxPhase2B", true)
    box(room, "CameraFocus", Vector3.one, focus, sandstone).Transparency = 1
    local fall = box(room, "FallZone", Vector3.new(250, 4, 230), Vector3.new(focus.X, floor - 25, focus.Z), sandstone)
    fall.Transparency, fall.CanTouch = 1, true
    return room
end

local function join(room, routeName, prefix, view, lip, advance, gap, pattern)
    local lens = camera.endpoint(level, room.CameraFocus.Position, view).Position
    local ratio = 1 + gap / (lip - lens):Dot(advance)
    assert(ratio > 0, "The receiving lip must be in front of the lens")
    local function project(point)
        return lens + (point - lens) * ratio
    end
    local receiving = project(lip)
    local route = make(room, "Folder", routeName)
    band(route, "StoneDeck", lip, receiving, 11.8, 0.9, limestone, true)
    local across = advance:Cross(up)
    for index, mark in { "A", "B" } do
        local frieze = pattern == "frieze"
        local raised = pattern == "parapet" or pattern == "cornice" or frieze
        local height = frieze and (index == 1 and 1.55 or 0.85) or raised and 1.2 or 0.095
        local spread = pattern == "checker" and 1.1 or raised and 4.45 or 3.45
        local near = lip + across * ((index == 1 and -1 or 1) * spread) + up * height
        local far = project(near)
        local width = pattern == "checker" and 0.98 or raised and 0.82 or 0.52
        local depth = raised and 0.35 or 0.085
        local color = index == 1 and pattern ~= "cornice" and dark or cream
        local marker = Vector3.new(width, depth, 0.23)
        stone(room, prefix .. "Near" .. mark, marker, CFrame.lookAt(near, near + advance), color)
        stone(room, prefix .. "Far" .. mark, marker * ratio, CFrame.lookAt(far, far + advance), color)
        if pattern == "checker" or pattern == "mosaic" then
            for step = 1, 4 do
                local tile = Vector3.new(width, 0.055, 0.94)
                local tone = (step + index) % 2 == 0 and sandstone or dark
                stone(room, "InlaidTile", tile, CFrame.lookAt(near, near + advance)
                    * CFrame.new(0, -0.035, step * 1.04), tone)
                stone(room, "InlaidTile", tile * ratio, CFrame.lookAt(far, far + advance)
                    * CFrame.new(0, -0.035, -step * 1.04 * ratio), tone)
            end
        end
        band(room, "ContinuedCarving", near - advance * 6, near, width, depth, color)
        band(route, "JoinedCarving", near, far, width, depth, color)
        band(room, "ContinuedCarving", far, far + advance * 6, width * ratio, depth * ratio, color)
        if raised then
            band(room, "CarvedStonework", near - advance * 6, near, 1.03, height - 0.02, sandstone)
            band(route, "CarvedStonework", near, far, 1.03, height - 0.02, sandstone)
            band(room, "CarvedStonework", far, far + advance * 6, 1.03 * ratio, (height - 0.02) * ratio, sandstone)
        end
        if frieze then
            for _, side in { -1, 1 } do
                local endPoint = side == -1 and near or far
                local scale = side == -1 and 1 or ratio
                for repeatIndex = 0, 2 do
                    local center = endPoint + advance * (side * scale * (0.48 + repeatIndex * 1.82))
                    local pose = CFrame.lookAt(center, center + across)
                    for _, arm in { -1, 1 } do
                        stone(room, "FriezeRelief", Vector3.new(0.92, 0.17, 0.66) * scale,
                            pose * CFrame.new(0, arm * 0.29 * scale, 0)
                                * CFrame.Angles(0, 0, arm * side * math.rad(42)), cream)
                    end
                end
            end
        end
    end
    return receiving
end

local function brokenMosaic()
    local room = shell(Vector3.new(5, 2, 3), -16)
    local first = join(room, "MosaicBorders", "Mosaic", 1, Vector3.new(0, 2, 17), -Vector3.zAxis, 18, "mosaic")
    local second = join(room, "ParapetJoin", "Parapet", 2, Vector3.new(11, first.Y, -8), Vector3.xAxis, 18, "parapet")
    local third = join(room, "CheckerRibbon", "Checker", 3, Vector3.new(35, second.Y, 0), Vector3.zAxis, 18, "checker")
    terrace(room, "MosaicEntry", -10, 10, 17, 35, 2)
    terrace(room, "SculptureCourt", -13, 11, -19, first.Z, first.Y)
    terrace(room, "ParapetCourt", second.X, 44, -19, 0, second.Y)
    terrace(room, "PortalTerrace", third.X - 10, third.X + 10, third.Z, third.Z + 19, third.Y)
    local sculpture = Vector3.new(-7, first.Y, -12)
    box(room, "SculptureBase", Vector3.new(4.4, 0.75, 4.4), sculpture + up * 0.375, sandstone)
    for course = 1, 4 do
        stone(room, "TurnedStone", Vector3.new(3.4 - course * 0.22, 1.15, 3.4 - course * 0.22),
            CFrame.new(sculpture + up * (course * 1.1 + 0.15)) * CFrame.Angles(0, math.rad(course * 23), 0),
            course % 2 == 0 and cream or limestone)
    end
    plant(room, Vector3.new(7, 2, 31))
    plant(room, Vector3.new(41, second.Y, -15))
    pads(room, Vector3.new(0, 2, 28), third + Vector3.zAxis * 13, Vector3.zAxis)
    return room
end

local function spiralCornice()
    local room = shell(Vector3.new(0, 5, -3), -10)
    local lip = Vector3.new(-11, 2, 0)
    local far = join(room, "CorniceJoin", "Cornice", 2, lip, Vector3.xAxis, 19, "cornice")
    terrace(room, "TowerApproach", -29, lip.X, -12, 9, lip.Y)
    terrace(room, "ReceivingLedge", far.X, 32, -17, 10, far.Y)
    for index, base in { Vector3.new(-17, lip.Y, -8.7), Vector3.new(13, far.Y, -10.3) } do
        local height = index == 1 and 18 or 31
        box(room, "TowerPlinth", Vector3.new(10, 2.3, 7.6), base + up * 1.15, sandstone)
        box(room, "TowerShaft", Vector3.new(7.8, height, 6.4), base + up * (height / 2), limestone)
        for story = 1, 4 do
            local offset = story * 0.48 * (index == 1 and 1 or -1)
            local center = base + Vector3.new(offset, height * (0.18 + story * 0.19), 0)
            box(room, "ProjectingCornice", Vector3.new(9.5, 0.8, 8), center, sandstone)
            box(room, "CarvedCorniceCap", Vector3.new(10.1, 0.28, 8.5), center + up * 0.51, cream)
            box(room, "RecessedWindow", Vector3.new(0.8, 2, 0.12),
                center + Vector3.new(0, 1.62, 3.25), dark)
        end
        for side = -1, 1, 2 do
            box(room, "OpenCrownPier", Vector3.new(1.2, 3.3, 4.8),
                base + Vector3.new(side * 3, height + 1.45, 0), limestone)
        end
        box(room, "CrownHeader", Vector3.new(8.8, 0.8, 5.2), base + up * (height + 3.25), cream)
    end
    plant(room, Vector3.new(-25, lip.Y, 6.5))
    plant(room, Vector3.new(28, far.Y, 6))
    pads(room, Vector3.new(-24, lip.Y, 0), Vector3.new(25, far.Y, far.Z), Vector3.xAxis)
    return room
end

local function layeredSilhouettes()
    local room = shell(Vector3.new(0, 0, 0), 0)
    local from, to = Vector3.new(0, 0, 10), Vector3.new(0, 0, -10)
    terrace(room, "Forecourt", -12, 12, from.Z, 33, 0)
    terrace(room, "ArchCourt", -12, 12, -36, to.Z, 0)
    local route = make(room, "Folder", "SilhouettePassage")
    band(route, "StoneDeck", from, to, 10, 0.9, limestone, true)
    local screens = make(room, "Folder", "ArchScreens")
    local function screen(name, size, position)
        local part = box(screens, name, size, position, sandstone)
        part.CanQuery = true
        return part
    end
    for _, side in { -1, 1 } do
        local margin = Vector3.xAxis * (side * 3.75) + up * 0.08
        band(room, "ThresholdMargin", from + margin + Vector3.zAxis * 8, from + margin, 0.42, 0.06, cream)
        band(route, "ThresholdMargin", from + margin, to + margin, 0.42, 0.06, cream)
        band(room, "ThresholdMargin", to + margin, to + margin - Vector3.zAxis * 13, 0.42, 0.06, cream)
        box(room, "ForegroundPier", Vector3.new(2.65, 10.8, 2.0),
            Vector3.new(side * 6.75, 5.4, 16), limestone)
        stone(room, "ForegroundHaunch", Vector3.new(3.4, 1.4, 2.05),
            CFrame.new(side * 5.76, 11.1, 16) * CFrame.Angles(0, 0, side * -0.38), cream)
        screen("RecessWing", Vector3.new(2.6, 5.8, 4.4), Vector3.new(side * 5, 2.9, -11))
        box(room, "RecessCapital", Vector3.new(3, 0.45, 4.65), Vector3.new(side * 5, 5.75, -11), cream)
        local socket = Vector3.new(side * 2.3, 1.8, -11)
        stone(room, side < 0 and "LeftThresholdSocket" or "RightThresholdSocket",
            Vector3.new(0.78, 0.78, 0.26), CFrame.new(socket) * CFrame.Angles(0, 0, math.rad(45)), bronze)
        box(room, "SocketPedestal", Vector3.new(1, 1.35, 0.85), socket - up * 1.1, limestone)
        box(room, "RearPier", Vector3.new(1.9, 5.65, 1.4), Vector3.new(side * 4.6, 2.83, -23), limestone)
    end
    screen("ForegroundHeader", Vector3.new(14.6, 0.85, 2.1), Vector3.new(0, 12.5, 16))
    box(room, "ForegroundCap", Vector3.new(16.2, 0.35, 2.5), Vector3.new(0, 13.05, 16), cream)
    screen("InnerHeader", Vector3.new(13.0, 0.9, 3.4), Vector3.new(0, 6.2, -11))
    screen("RearLintel", Vector3.new(11, 2.4, 1.5), Vector3.new(0, 7.25, -23))
    box(room, "RearCap", Vector3.new(11.5, 0.35, 1.85), Vector3.new(0, 8.6, -23), cream)
    plant(room, Vector3.new(-8.5, 0, 23))
    plant(room, Vector3.new(8.6, 0, -24))
    pads(room, Vector3.new(0, 0, 27), Vector3.new(0, 0, -30), -Vector3.zAxis)
    return room
end

local function foldedFrieze()
    local room = shell(Vector3.new(4, 2, 0), -13)
    local entry = Vector3.new(0, 2, 17)
    local corner = join(room, "FacingFrieze", "Facing", 1, entry, -Vector3.zAxis, 19, "frieze")
    local turn = Vector3.new(11, corner.Y, -12)
    local final = join(room, "ReturnedFrieze", "Return", 2, turn, Vector3.xAxis, 19, "frieze")
    terrace(room, "PatternEntry", -10, 10, entry.Z, 34, entry.Y)
    terrace(room, "CornerCourt", -13, turn.X, -25, corner.Z, corner.Y)
    terrace(room, "ReturnedCourt", final.X, 48, final.Z - 10, final.Z + 10, final.Y)
    local vertex = Vector3.new(-7, corner.Y, -19)
    box(room, "FriezeMonumentPlinth", Vector3.new(6.2, 0.8, 5), vertex + up * 0.4, sandstone)
    local wingA, wingB = vertex + Vector3.new(0, 0, -1.78), vertex + Vector3.new(-2, 0, 0)
    box(room, "ReliefWall", Vector3.new(5.3, 5.8, 1.05), wingA + up * 3.55, limestone)
    box(room, "ReturnedWall", Vector3.new(1.05, 5.8, 3.8), wingB + up * 3.55, limestone)
    for rise = 1, 3 do
        local height = 1 + rise * 1.47
        band(room, "MonumentReturn", wingA + Vector3.new(-1.9, height, 0.59),
            wingA + Vector3.new(2.4, height, 0.59), 0.37, 0.38, rise == 2 and cream or sandstone)
        band(room, "MonumentReturn", wingB + Vector3.new(0.59, height, -1.2),
            wingB + Vector3.new(0.59, height, 1.75), 0.37, 0.38, rise == 2 and cream or sandstone)
    end
    plant(room, Vector3.new(-7, entry.Y, 29))
    plant(room, Vector3.new(45, final.Y, final.Z + 6))
    pads(room, Vector3.new(0, entry.Y, 28), Vector3.new(42, final.Y, final.Z), Vector3.xAxis)
    return room
end

local builders = { [5] = brokenMosaic, [6] = spiralCornice, [7] = layeredSilhouettes, [8] = foldedFrieze }
local room = assert(builders[INSTALL_LEVEL], "Stage builder is unavailable")()
local assigned = rules.bridgeViews(room, level)
local views = {}
for _, config in level.opticalBridges do
    local route = room[config.route]
    table.insert(views, config.route .. "=" .. tostring(assert(assigned[route.StoneDeck]) + 1))
end
local original = assert(models:FindFirstChild(level.template), "Original stage is missing")
local oldParts = 0
for _, item in original:GetDescendants() do
    if item:IsA("BasePart") then oldParts += 1 end
end
local newParts = 0
for _, item in room:GetDescendants() do
    if item:IsA("BasePart") then newParts += 1 end
end
-- The original remains in the external Phase 2A backup.
original.Parent = nil
room.Parent = models
return {stage = level.id, views = views, oldParts = oldParts, newParts = newParts}
