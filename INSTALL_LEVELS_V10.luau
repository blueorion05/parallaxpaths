-- Run in Studio Edit mode after backing up the existing Parallax Paths place.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing.")
local stages = game:GetService("ServerStorage"):FindFirstChild("ParallaxStages")
assert(stages, "Open the existing Parallax Paths place.")
for id = 1, 12 do
    assert(stages:FindFirstChild("Stage" .. id), "Missing Stage" .. id)
end

local stone = Color3.fromRGB(205, 191, 173)
local slate = Color3.fromRGB(59, 62, 90)
local cyan = Color3.fromRGB(99, 240, 224)
local violet = Color3.fromRGB(177, 142, 255)
local gold = Color3.fromRGB(255, 195, 109)

local function part(parent, name, position, size, color, solid, neon)
    local block = Instance.new("Part")
    block.Name, block.Position, block.Size, block.Color = name, position, size, color
    block.Anchored, block.CanCollide, block.CanTouch, block.CanQuery = true, solid, false, solid
    block.Material = neon and Enum.Material.Neon or Enum.Material.Limestone
    block.CastShadow = solid
    block.Parent = parent
    return block
end

local function marker(room, name, position, size)
    local block = part(room, name, position, size, slate, false, false)
    block.Transparency = 1
    return block
end

local function textMarker(room, position, title, color)
    local anchor = marker(room, "Sign", position, Vector3.one)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(120, 28)
    gui.MaxDistance = 95
    gui.Parent = anchor
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = slate
    label.BackgroundTransparency = 0.17
    label.TextColor3, label.Text = color, title
    label.TextScaled, label.Font = true, Enum.Font.GothamBold
    label.Parent = gui
end

local function platform(room, name, x, z, width, depth)
    part(room, name, Vector3.new(x, -1, z), Vector3.new(width, 2, depth), stone, true)
    part(room, "Foundation", Vector3.new(x, -2.6, z), Vector3.new(width - 2, 1.2, depth - 2), slate, false)
end

local function build(id)
    local room = Instance.new("Model")
    room.Name = "Stage" .. id
    room:SetAttribute("ParallaxGravityTemplate", 1)
    local ceiling, exit, bridge = id == 15, id == 14 or id == 16, id == 16
    local startZ = bridge and 37 or 17
    platform(room, "Entry", 0, startZ, 18, bridge and 14 or 28)
    part(room, "StartPad", Vector3.new(0, 0.12, startZ + 4), Vector3.new(7, 0.24, 6), cyan, true, true)
    marker(room, "CameraFocus", Vector3.new(3, 7, bridge and 0 or -5), Vector3.one)
    marker(room, "FallZone", Vector3.new(0, -34, 0), Vector3.new(220, 3, 220)).CanTouch = true

    if bridge then
        local path = part(room, "FoldBridge", Vector3.new(0, -1, 21.5), Vector3.new(11, 2, 17), slate, true)
        path:SetAttribute("RequiredView", 1)
        platform(room, "ShiftTerrace", 0, 8, 18, 10)
    end
    part(room, "TiltInlay", Vector3.new(2, 0.03, 9), Vector3.new(8, 0.06, 6), cyan, false, true)
    textMarker(room, Vector3.new(-2.5, 6.5, 9), ceiling and "180°  ROOF ROUTE" or "R  TILT TO WALL", cyan)
    local surfaceName = ceiling and "CeilingPath" or "WallPath"
    local surfacePosition = ceiling and Vector3.new(1, 16, -11) or Vector3.new(13, 5, -11)
    local surfaceSize = ceiling and Vector3.new(22, 2, 58) or Vector3.new(2, 18, 58)
    part(room, surfaceName, surfacePosition, surfaceSize, stone, true)
    for z = -35, 14, 5 do
        for _, edge in { -1, 1 } do
            local position = ceiling and Vector3.new(1 + edge * 7, 14.97, z)
                or Vector3.new(11.97, 5 + edge * 5, z)
            part(room, "RouteInlay", position, ceiling and Vector3.new(0.4, 0.06, 2.5)
                or Vector3.new(0.06, 0.4, 2.5), cyan, false, true)
        end
    end
    marker(room, "Traverse", ceiling and Vector3.new(1, 12, -23) or Vector3.new(9, 5, -23),
        ceiling and Vector3.new(20, 8, 10) or Vector3.new(8, 16, 10))

    local goal
    if exit then
        part(room, "ReturnInlay", Vector3.new(11.96, 5, -32), Vector3.new(0.08, 10, 7), violet, false, true)
        textMarker(room, Vector3.new(6.5, 5, -33), "F  RETURN TO FLOOR", violet)
        platform(room, "Landing", 6, -39, 21, 30)
        goal = Vector3.new(6, 2.7, -48)
    elseif ceiling then
        goal = Vector3.new(1, 12.3, -34)
    else
        goal = Vector3.new(9.3, 5, -34)
    end

    marker(room, "GoalPad", goal, Vector3.new(9, 8, 7)).CanTouch = true
    local portalFrame = CFrame.new(goal) * CFrame.Angles(0, 0, ceiling and math.pi or exit and 0 or math.pi / 2)
    for side = -1, 1, 2 do
        local pier = part(room, "PortalPier", goal, Vector3.new(0.8, 6, 0.8), gold, false, true)
        pier.CFrame = portalFrame * CFrame.new(side * 4, 0, 0)
    end
    local lintel = part(room, "PortalLintel", portalFrame:PointToWorldSpace(Vector3.new(0, 3, 0)),
        Vector3.new(8.8, 0.8, 0.8), gold, false, true)
    lintel.CFrame = portalFrame * CFrame.new(0, 3, 0)
    return room
end

local function decorate(room)
    local decor = Instance.new("Folder")
    decor.Name = "GravityArchitecture"
    decor.Parent = room
    for _, name in { "Entry", "ShiftTerrace", "Landing" } do
        local platformPart = room:FindFirstChild(name)
        if not platformPart then continue end
        local center, size = platformPart.Position, platformPart.Size
        for tier = 1, 3 do
            part(decor, "FoundationCourse", center - Vector3.new(0, 1.75 + tier * 1.4, 0),
                Vector3.new(size.X - tier * 3, 1.25, size.Z - tier * 2.4),
                tier % 2 == 0 and stone or slate, false)
        end
        for side = -1, 1, 2 do
            part(decor, "TerraceBorder", center + Vector3.new(side * (size.X / 2 - 0.6), 1.03, 0),
                Vector3.new(0.35, 0.06, size.Z - 1), slate, false)
        end
    end

    local wall = room:FindFirstChild("WallPath")
    local roof = room:FindFirstChild("CeilingPath")
    for z = -36, 14, 10 do
        if wall then
            part(decor, "WallPier", Vector3.new(14.65, 5, z), Vector3.new(1.5, 18.4, 1.8), slate, false)
            for _, y in { -3.1, 13.1 } do
                part(decor, "WallCourse", Vector3.new(12, y, z), Vector3.new(0.09, 0.7, 7.5), slate, false)
            end
        elseif roof then
            part(decor, "RoofTruss", Vector3.new(1, 17.4, z), Vector3.new(23, 1, 1.4), slate, false)
            for _, x in { -9.1, 11.1 } do
                part(decor, "RoofInlay", Vector3.new(x, 14.98, z), Vector3.new(0.45, 0.08, 7.5), slate, false)
            end
        end
    end
end

local function addCycleSurfaces(room)
    if room:FindFirstChild("GravityRotationSurfaces") then return end
    local entry = room:FindFirstChild("Entry")
    local approach = room:FindFirstChild("ShiftTerrace") or entry
    local mainWall = room:FindFirstChild("WallPath")
    local mainRoof = room:FindFirstChild("CeilingPath")
    local originalRoute = mainWall or mainRoof
    assert(entry and approach and originalRoute, "Missing authored gravity surfaces in " .. room.Name)

    local ring = Instance.new("Folder")
    ring.Name = "GravityRotationSurfaces"
    local center, floorY = entry.Position.X, entry.Position.Y + entry.Size.Y / 2
    local front = approach.Position.Z + approach.Size.Z / 2
    local back = originalRoute.Position.Z - originalRoute.Size.Z / 2
    local length, middle = front - back, (front + back) / 2
    local sideX = center - 12
    part(ring, "OppositeWall", Vector3.new(sideX - 1, floorY + 5, middle), Vector3.new(2, 18, length), stone, true)

    if mainWall then
        local wallFront = mainWall.Position.Z + mainWall.Size.Z / 2
        if front > wallFront then
            local position = Vector3.new(mainWall.Position.X, mainWall.Position.Y, (front + wallFront) / 2)
            part(ring, "WallApproach", position, Vector3.new(mainWall.Size.X, mainWall.Size.Y, front - wallFront), stone, true)
        end
    else
        part(ring, "FirstWall", Vector3.new(center + 13, floorY + 5, middle), Vector3.new(2, 18, length), stone, true)
    end

    if mainRoof then
        local roofFront = mainRoof.Position.Z + mainRoof.Size.Z / 2
        if front > roofFront then
            local position = Vector3.new(mainRoof.Position.X, mainRoof.Position.Y, (front + roofFront) / 2)
            part(ring, "RoofApproach", position, Vector3.new(mainRoof.Size.X, mainRoof.Size.Y, front - roofFront), stone, true)
        end
    else
        part(ring, "Roof", Vector3.new(center, floorY + 16, middle), Vector3.new(24, 2, length), stone, true)
    end

    -- Extend only existing floor edges. The Level 16 bridge gap stays open.
    for _, name in { "Entry", "ShiftTerrace", "Landing" } do
        local floor = room:FindFirstChild(name)
        if not floor then continue end
        local left, right = floor.Position.X - floor.Size.X / 2, floor.Position.X + floor.Size.X / 2
        for index, edge in { math.min(left, sideX), math.max(right, center + 12) } do
            local oldEdge = index == 1 and left or right
            local width = math.abs(edge - oldEdge)
            if width > 0.01 then
                local position = Vector3.new((edge + oldEdge) / 2, floor.Position.Y, floor.Position.Z)
                part(ring, name .. "Side", position, Vector3.new(width, floor.Size.Y, floor.Size.Z), stone, true)
            end
        end
    end

    for z = back + 4, front - 3, 8 do
        for _, height in { 4, 11 } do
            part(ring, "OppositeWallInlay", Vector3.new(sideX + 0.03, floorY + height, z),
                Vector3.new(0.07, 0.5, 3), violet, false, true)
        end
        if not mainRoof then
            for _, edge in { -8, 8 } do
                part(ring, "RoofInlay", Vector3.new(center + edge, floorY + 14.97, z),
                    Vector3.new(0.45, 0.06, 3), violet, false, true)
            end
        end
    end
    ring.Parent = room

    if mainRoof then
        for _, sign in room:GetChildren() do
            local gui = sign.Name == "Sign" and sign:FindFirstChildWhichIsA("BillboardGui")
            local label = gui and gui:FindFirstChildWhichIsA("TextLabel")
            if label and label.Text == "R  TILT TO ROOF" then label.Text = "180°  ROOF ROUTE" end
        end
    end
end

for id = 13, 16 do
    local room = stages:FindFirstChild("Stage" .. id)
    if not room then
        room = build(id)
        room.Parent = stages
    end
    if room:GetAttribute("ParallaxGravityTemplate") == 1 then
        if not room:FindFirstChild("GravityArchitecture") then decorate(room) end
        addCycleSurfaces(room)
    end
end
