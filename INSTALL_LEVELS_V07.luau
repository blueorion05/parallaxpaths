-- Add missing illusion chambers to the open place in Studio Edit mode.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing.")
local stages = game:GetService("ServerStorage"):FindFirstChild("ParallaxStages")
assert(stages and stages:IsA("Folder"), "Open the existing Parallax Paths place.")
for id = 1, 8 do
    local existing = stages:FindFirstChild("Stage" .. id)
    assert(existing and existing:IsA("Model"), "Missing legacy Stage" .. id)
end

local sand = Color3.fromRGB(220, 198, 160)
local cream = Color3.fromRGB(242, 226, 193)
local slate = Color3.fromRGB(65, 76, 111)
local cyan = Color3.fromRGB(103, 242, 233)
local amber = Color3.fromRGB(255, 186, 90)

local function block(parent, name, size, pose, color, solid, material)
    local part = Instance.new("Part")
    part.Name, part.Size, part.CFrame, part.Color = name, size, pose, color
    part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, solid, false, solid
    part.CastShadow = solid
    part.Material = material or Enum.Material.Limestone
    part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function group(parent, class, name)
    local instance = Instance.new(class)
    instance.Name, instance.Parent = name, parent
    return instance
end

local function stone(parent, name, x, y, z, w, h, d, color, solid)
    return block(parent, name, Vector3.new(w, h, d), CFrame.new(x, y, z), color or sand, solid == true)
end

local function inlay(parent, name, position, size, color, angle)
    return block(parent, name, size, CFrame.new(position) * (angle or CFrame.identity), color, false, Enum.Material.Neon)
end

local function invisible(parent, name, position, size, touch)
    local part = block(parent, name, size, CFrame.new(position), slate, false)
    part.Transparency, part.CanTouch = 1, touch == true
    return part
end

local function arch(parent, name, pose, width, height, color)
    local model = group(parent, "Model", name)
    for _, side in { -1, 1 } do
        local x = side * width / 2
        block(model, "Pier", Vector3.new(2.2, height, 2.7), pose * CFrame.new(x, height / 2, 0), sand, false)
        block(model, "Plinth", Vector3.new(3.8, 0.8, 3.8), pose * CFrame.new(x, 0.4, 0), slate, false)
        block(model, "Cap", Vector3.new(3.1, 0.8, 3.2), pose * CFrame.new(x, height - 0.6, 0), cream, false)
    end
    block(model, "Lintel", Vector3.new(width + 2.8, 1.9, 2.9), pose * CFrame.new(0, height, 0), sand, false)
    block(model, "LintelInlay", Vector3.new(width * 0.65, 0.22, 2.95), pose * CFrame.new(0, height, 0),
        color, false, Enum.Material.Neon)
    return model
end

local function terrace(room, name, center, width, depth, flavor)
    local y = center.Y
    stone(room, name, center.X, y - 1, center.Z, width, 2, depth, cream, true)
    local decor = room.Decor
    for i = 1, 3 do
        stone(decor, "DriftingFoundation", center.X, y - 2 - i * 2, center.Z,
            width - i * 3.6, 2.1, depth - i * 3.3, i == 2 and sand or slate)
    end
    for _, side in { -1, 1 } do
        local z = center.Z + side * (depth / 2 - 2.1)
        for _, edge in { -1, 1 } do
            stone(decor, "CornerStone", center.X + edge * (width / 2 - 2.2), y + 0.22, z, 2.6, 0.34, 2.6, slate)
        end
        for i = -2, 2 do
            inlay(decor, "BorderTile", Vector3.new(center.X + i * (width - 7) / 5, y + 0.04, z),
                Vector3.new(1.6, 0.08, 0.65), flavor)
        end
    end
end

local function basics(room, start, goal, focus, zoneSize)
    group(room, "Folder", "Decor")
    group(room, "Folder", "PuzzleRoute")
    invisible(room, "CameraFocus", focus, Vector3.one)
    invisible(room, "FallZone", Vector3.new(0, -26, 0), Vector3.new(210, 6, 210), true)
    invisible(room, "ObservationZone", start + Vector3.new(1, 4, 0), zoneSize or Vector3.new(26, 11, 30), true)
    block(room, "StartPad", Vector3.new(7, 0.24, 7), CFrame.new(start + Vector3.new(0, 0.12, 0)),
        cyan, true, Enum.Material.SmoothPlastic)
    local goalPart = block(room, "GoalPad", Vector3.new(7.6, 0.24, 7.6), CFrame.new(goal + Vector3.new(0, 0.12, 0)),
        amber, true, Enum.Material.Neon)
    goalPart.CanTouch = true
    arch(room.Decor, "GoalPortal", CFrame.new(goal + Vector3.new(3.6, 0, 0)) * CFrame.Angles(0, math.pi / 2, 0),
        9.5, 8.8, amber)
end

local function route(room, startX, endX, startTop, endTop, width, steps, z)
    local length = (endX - startX) / steps
    for i = 1, steps do
        local y = startTop + (endTop - startTop) * i / steps
        local segment = stone(room.PuzzleRoute, "Route" .. i, startX + length * (i - 0.5),
            y - 0.68, z or 0, length + 0.1, 1.36, width, i % 2 == 0 and cream or sand, true)
        -- Server replicas start hidden. The client reveals its own solved route.
        segment.Transparency = 1
    end
end

local function pointOnRay(camera, point, z)
    return camera + (point - camera) * ((z - camera.Z) / (point.Z - camera.Z))
end

local function fragment(room, markerFolder, name, edge, direction, depth)
    local model = group(room.Decor, "Model", name .. "Fragment")
    local tilt = direction > 0 and 1 or -1
    for i = 1, 4 do
        local x = edge.X + direction * (i - 0.5) * 4.4
        local y = edge.Y - 0.62 + tilt * (i - 1) * 0.94
        stone(model, "CarvedTread", x, y, edge.Z, 4.44, 1.2, depth, cream)
        stone(model, "BrokenKeel", x, y - 1.9, edge.Z, 3.9, 2.65, depth * 0.72, slate)
    end
    local rim = inlay(model, name .. "Edge", edge - Vector3.new(0, 0.8, 0), Vector3.new(0.25, 1.6, 0.45), cyan)
    invisible(markerFolder, name .. "High", edge, Vector3.one)
    invisible(markerFolder, name .. "Low", edge - Vector3.new(0, rim.Size.Y, 0), Vector3.one)
end

local function staircase(room)
    local start, goal, focus = Vector3.new(-30, 10, 0), Vector3.new(30, 15.4, 0), Vector3.new(0, 13, 0)
    basics(room, start, goal, focus)
    terrace(room, "LowerCourt", start, 27, 29, cyan)
    terrace(room, "UpperCourt", goal, 27, 29, amber)
    route(room, -16.6, 16.6, start.Y, goal.Y, 10, 12)
    local markers = group(room, "Folder", "AlignmentMarkers")
    local camera = focus + Vector3.new(0, 45, 63)
    local nearEdge = Vector3.new(0.1, 15.5, 8)
    local farEdge = pointOnRay(camera, nearEdge, -11)
    fragment(room, markers, "Near", nearEdge, -1, 4.8)
    fragment(room, markers, "Far", farEdge, 1, 5.8)
    markers.FarLow.Position = pointOnRay(camera, markers.NearLow.Position, -11)
    room.Decor.FarFragment.FarEdge.Size = Vector3.new(0.25, farEdge.Y - markers.FarLow.Position.Y, 0.45)
    room.Decor.FarFragment.FarEdge.Position = (farEdge + markers.FarLow.Position) / 2
    arch(room.Decor, "EntranceArch", CFrame.new(-34, 10, -8), 8, 7.4, cyan)
    for i = 1, 4 do
        stone(room.Decor, "FallenMasonry", -13 + i * 7, 3 + i * 1.7, -16 - i % 2 * 3, 4, 3, 3, slate)
    end
end

local function courtyard(room)
    local start, goal, focus = Vector3.new(-30, 10, 0), Vector3.new(30, 10, 0), Vector3.new(0, 15, 0)
    basics(room, start, goal, focus)
    terrace(room, "ShadowCourt", start, 28, 33, amber)
    terrace(room, "SunCourt", goal, 28, 34, amber)
    route(room, -16.1, 16.1, 10, 10, 11, 8)
    local archPose = CFrame.new(14.5, 9, 0) * CFrame.Angles(0, math.pi / 2, 0)
    arch(room.Decor, "FramingArch", archPose, 10.2, 7.2, amber)
    local a, b = Vector3.new(14.5, 14.8, -5.1), Vector3.new(14.5, 14.8, 5.1)
    inlay(room.Decor, "AmberInlayA", a, Vector3.new(2.85, 0.55, 2.5), amber)
    inlay(room.Decor, "AmberInlayB", b, Vector3.new(2.85, 0.55, 2.5), amber)

    local occluders = group(room, "Folder", "PuzzleOccluders")
    local center = (a + b) / 2
    for index, offset in { Vector3.new(64, 40, 0), Vector3.new(0, 40, 64), Vector3.new(-64, 40, 0) } do
        local eye = focus + offset
        local position = center:Lerp(eye, 0.32)
        local lintel = block(occluders, index == 1 and "FirstLintel" or "ShadowLintel", Vector3.new(15, 8, 3),
            CFrame.lookAt(position, eye, Vector3.yAxis), slate, false)
        lintel.CanQuery, lintel.CastShadow = true, true
        for _, side in { -1, 1 } do
            local pierPose = lintel.CFrame * CFrame.new(side * 6.7, -8, 0)
            block(room.Decor, "HangingPier", Vector3.new(2.5, 10, 3), pierPose, sand, false)
        end
        block(room.Decor, "SunlitCornice", Vector3.new(16, 0.75, 3.6),
            lintel.CFrame * CFrame.new(0, 4.25, 0), cream, false)
    end
    arch(room.Decor, "OuterArch", CFrame.new(-28, 10, -12), 12, 10.5, amber)
end

local function cylinder(parent, name, position, diameter, height, color, material)
    local part = block(parent, name, Vector3.new(height, diameter, diameter),
        CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2), color, false, material)
    part.Shape = Enum.PartType.Cylinder
    return part
end

local function dialTower(room)
    local start, goal, focus = Vector3.new(-31, 10, 0), Vector3.new(29, 10, 0), Vector3.new(0, 16, 0)
    basics(room, start, goal, focus, Vector3.new(34, 13, 37))
    terrace(room, "ObservatoryCourt", start + Vector3.new(2, 0, -2), 32, 39, amber)
    terrace(room, "MeridianCourt", goal, 26, 27, cyan)
    route(room, -13.1, 16.1, 10, 10, 10, 8)
    local decor = room.Decor
    local base = Vector3.new(-16, 14.6, -10)
    cylinder(decor, "TowerFoundation", Vector3.new(-16, 7, -10), 16, 5.5, slate)
    cylinder(decor, "TowerDrum", Vector3.new(-16, 11.8, -10), 12.8, 4, sand)
    cylinder(decor, "BronzeBearing", Vector3.new(-16, 13.9, -10), 12, 0.5, amber, Enum.Material.Metal)
    for index = 0, 7 do
        local heading = index * math.pi / 4
        local offset = Vector3.new(math.cos(heading) * 7, 0, math.sin(heading) * 7)
        stone(decor, "TowerRib", base.X + offset.X, 6.6, base.Z + offset.Z, 0.75, 13.2, 0.75, cream)
    end
    local dial = cylinder(room, "TowerDial", Vector3.new(-26, 11.55, -4.8), 3.8, 0.55, amber, Enum.Material.Metal)
    cylinder(decor, "DialPlinth", Vector3.new(dial.Position.X, 10.7, dial.Position.Z), 4.7, 1.3, slate)
    inlay(decor, "DialMark", dial.Position + Vector3.new(0, 0.32, 0), Vector3.new(1.9, 0.1, 0.55), cyan)

    local rotor = group(room, "Model", "DialRotor")
    rotor.PrimaryPart = invisible(rotor, "RotorPivot", base, Vector3.one)
    cylinder(rotor, "RotatingRing", base, 13, 0.42, slate)
    local turned = CFrame.new(base) * CFrame.Angles(0, math.pi / 2, 0)
    local a, b = Vector3.new(-15, 24.5, 3), Vector3.new(-10.8, 24.5, 3)
    local camera = focus + Vector3.new(0, 40, 60)
    local first = CFrame.new(base):PointToWorldSpace(turned:PointToObjectSpace(pointOnRay(camera, a, -10)))
    local second = CFrame.new(base):PointToWorldSpace(turned:PointToObjectSpace(pointOnRay(camera, b, -10)))
    stone(rotor, "RotorSpoke", first.X, first.Y - 0.38, (first.Z + second.Z) / 2, 1.6, 0.74,
        math.abs(first.Z - second.Z) + 1.5, amber)
    stone(rotor, "RotorMast", base.X, (base.Y + first.Y) / 2, base.Z, 0.9, first.Y - base.Y, 0.9, slate)
    for index, position in { first, second } do
        inlay(rotor, index == 1 and "RotorMarkA" or "RotorMarkB", position, Vector3.new(0.8, 0.7, 0.8), cyan)
    end
    stone(rotor, "Counterweight", base.X, base.Y + 0.8, base.Z - 4.4, 3, 1.65, 2, cream)
    arch(decor, "SightWindow", CFrame.new(-12.9, 18, 3), 5.8, 7.4, cyan)
    inlay(decor, "SightA", a, Vector3.new(0.6, 0.5, 0.55), cyan)
    inlay(decor, "SightB", b, Vector3.new(0.6, 0.5, 0.55), cyan)
end

local function refineDialTower(room)
    local rotor = room:FindFirstChild("DialRotor")
    local dial = room:FindFirstChild("TowerDial")
    local routeFolder = room:FindFirstChild("PuzzleRoute")
    local approach = routeFolder and routeFolder:FindFirstChild("Route1")
    local nextStep = routeFolder and routeFolder:FindFirstChild("Route2")
    local decor = room:FindFirstChild("Decor")
    if not (rotor and rotor:IsA("Model") and rotor.PrimaryPart and dial and dial:IsA("BasePart")
        and approach and approach:IsA("BasePart") and nextStep and nextStep:IsA("BasePart") and decor) then
        return "Skipped tower linkage; missing its authored parts"
    end
    if rotor:FindFirstChild("BridgeYoke") or decor:FindFirstChild("BridgeControls") then
        return "Preserved tower linkage"
    end

    local forward = nextStep.Position - approach.Position
    forward = Vector3.new(forward.X, 0, forward.Z)
    if forward.Magnitude < 0.01 then return "Skipped tower linkage; missing its bridge direction" end
    forward = forward.Unit
    local across = forward:Cross(Vector3.yAxis)
    local up = Vector3.yAxis
    local pivot = rotor:GetPivot()
    local quarterTurn = pivot * CFrame.Angles(0, math.pi / 2, 0)
    local mouth = approach.Position - forward * (approach.Size.X / 2) + up * (approach.Size.Y / 2)
    local bearing = Vector3.new(pivot.Position.X, mouth.Y + 0.22, pivot.Position.Z)
    local yoke = Instance.new("Model")
    yoke.Name = "BridgeYoke"
    local controls = Instance.new("Model")
    controls.Name = "BridgeControls"
    local function beam(parent, name, a, b, width, height, color, material, moving)
        local pose = CFrame.lookAt(a:Lerp(b, 0.5), b)
        if moving then pose = pivot * quarterTurn:ToObjectSpace(pose) end
        block(parent, name, Vector3.new(width, height, (b - a).Magnitude), pose, color, false, material)
    end

    for _, side in { -1, 1 } do
        local edge = across * (approach.Size.Z / 2 + 0.25) * side
        local receiver = mouth + edge - forward * 0.1 + up * 0.26
        local elbow = receiver - forward * 5.5
        beam(yoke, "BronzeLinkage", bearing, elbow, 0.52, 0.28, amber, Enum.Material.Metal, true)
        beam(yoke, "GuideArm", elbow, receiver, 0.56, 0.36, slate, Enum.Material.Metal, true)
        beam(yoke, "GuideInlay", elbow + up * 0.2, receiver + up * 0.2, 0.22, 0.06, cyan, Enum.Material.Neon, true)
        local socket = mouth + edge - forward * 0.95 + up * 0.05
        block(controls, "BridgeReceiver", Vector3.new(0.95, 0.12, 1.9),
            CFrame.lookAt(socket, socket + forward), amber, false, Enum.Material.Metal)
    end

    local controlPoint = Vector3.new(dial.Position.X, mouth.Y + 0.055, dial.Position.Z)
    local towerPoint = Vector3.new(bearing.X, controlPoint.Y, bearing.Z)
    if (towerPoint - controlPoint).Magnitude > 0.01 then
        beam(controls, "DialConduit", controlPoint, towerPoint, 0.29, 0.1, amber, Enum.Material.Metal)
    end
    controls.Parent = decor
    yoke.Parent = rotor
    return "Refined Stage11 tower linkage"
end

local function line(parent, name, a, b, width, color)
    return block(parent, name, Vector3.new(width, width, (b - a).Magnitude),
        CFrame.lookAt(a:Lerp(b, 0.5), b), color, false, Enum.Material.Neon)
end

local function garden(room)
    local start, goal, focus = Vector3.new(-31, 10, 0), Vector3.new(30, 10, 0), Vector3.new(0, 13, 2)
    local moss = Color3.fromRGB(104, 155, 127)
    local deepWater = Color3.fromRGB(44, 99, 118)
    basics(room, start, goal, focus, Vector3.new(33, 12, 41))
    terrace(room, "GardenCourt", start + Vector3.new(3, 0, 2), 33, 43, moss)
    terrace(room, "QuietCourt", goal, 27, 29, moss)
    route(room, -11.6, 16.6, 10, 10, 9, 9)
    local decor = room.Decor
    local pool = group(decor, "Model", "MirrorPool")
    stone(pool, "Basin", -24, 10.1, 12.8, 20.5, 0.2, 13.6, deepWater)
    for _, side in { -1, 1 } do
        stone(pool, "PoolRim", -24, 10.27, 12.8 + side * 6.8, 21.8, 0.54, 0.65, sand)
        stone(pool, "PoolRim", -24 + side * 10.4, 10.27, 12.8, 0.65, 0.54, 13.6, sand)
    end
    local a, b = Vector3.new(-23.6, 13.7, 7), Vector3.new(-20.3, 13.7, 7)
    local top = Vector3.new(-22, 17, 7)
    local emblem = group(decor, "Model", "GardenEmblem")
    line(emblem, "StoneSignLeft", a, top, 0.64, cyan)
    line(emblem, "StoneSignRight", b, top, 0.64, cyan)
    inlay(emblem, "GardenTipA", a, Vector3.new(0.72, 0.72, 0.72), cyan)
    inlay(emblem, "GardenTipB", b, Vector3.new(0.72, 0.72, 0.72), cyan)
    for _, x in { -25.3, -18.6 } do
        stone(decor, "BrokenEmblemSupport", x, 11.58, 7, 0.7, 3.15, 0.7, sand)
    end
    local theta = math.rad(205)
    local camera = focus + Vector3.new(math.cos(theta) * 63, 38, math.sin(theta) * 63)
    local surfaceY = 10.26
    local function paint(point)
        return camera + (point - camera) * ((surfaceY - camera.Y) / (point.Y - camera.Y))
    end
    local reflectedA, reflectedB = paint(a), paint(b)
    local tip = (reflectedA + reflectedB) / 2 + Vector3.new(1, 0, -2.35)
    local reflection = group(pool, "Model", "PoolEmblem")
    local reflectedColor = Color3.fromRGB(133, 225, 204)
    line(reflection, "WaterMarkLeft", reflectedA, tip, 0.27, reflectedColor)
    line(reflection, "WaterMarkRight", reflectedB, tip, 0.27, reflectedColor)
    inlay(reflection, "ReflectionTipA", reflectedA, Vector3.new(0.65, 0.18, 0.65), reflectedColor)
    inlay(reflection, "ReflectionTipB", reflectedB, Vector3.new(0.65, 0.18, 0.65), reflectedColor)
    for _, point in { Vector3.new(-33, 10.25, 9.7), Vector3.new(-17, 10.25, 16.2),
        Vector3.new(-29.6, 10.25, 16.4), Vector3.new(-27.8, 10.25, 16.3) } do
        cylinder(pool, "LilyPad", point, 1.3, 0.1, moss, Enum.Material.SmoothPlastic)
        cylinder(pool, "Lily", point + Vector3.new(0, 0.14, 0), 0.48, 0.18, amber, Enum.Material.SmoothPlastic)
    end
    for _, center in { Vector3.new(-37, 10, -8), Vector3.new(-20, 10, -10), Vector3.new(27, 10, 9),
        Vector3.new(33, 10, -10) } do
        cylinder(decor, "Planter", center + Vector3.new(0, 0.7, 0), 4.6, 1.4, slate)
        stone(decor, "CypressStem", center.X, 12.25, center.Z, 0.55, 3.3, 0.55, sand)
        local crown = stone(decor, "CypressCanopy", center.X, 14.5, center.Z, 3.4, 5.2, 3.4, moss)
        crown.Shape = Enum.PartType.Ball
    end
end

local function install(id, build)
    local name = "Stage" .. id
    if stages:FindFirstChild(name) then return "Preserved " .. name end
    local room = Instance.new("Model")
    room.Name = name
    local ok, problem = pcall(build, room)
    if not ok then
        room:Destroy()
        error(name .. ": " .. tostring(problem))
    end
    room.Parent = stages
    return "Installed " .. name
end

local results = { install(9, staircase), install(10, courtyard), install(11, dialTower), install(12, garden) }
table.insert(results, refineDialTower(stages.Stage11))
return table.concat(results, ", ")
