-- Deterministic edit-time geometry. No camera callback moves any part of this model.
local FirstAlignment = {}
local ivory = Color3.fromRGB(232, 221, 189)
local sand = Color3.fromRGB(198, 158, 103)
local azure = Color3.fromRGB(51, 113, 168)
local gold = Color3.fromRGB(244, 184, 51)
local cyan = Color3.fromRGB(97, 225, 242)
local leaf = Color3.fromRGB(104, 144, 53)

function FirstAlignment.build()
    local room = Instance.new("Model")
    room.Name = "Stage1"
    room:SetAttribute("BuildId", "PP-LV01-BUILD-001")
    -- Local Z runs from the starting island to the exit. Island centers differ
    -- on BOTH horizontal world axes; every walkable top is at world Y=0.
    local basis = CFrame.lookAt(Vector3.zero, Vector3.new(-0.92, 0, 0.392))
    local function part(parent, name, size, position, color, solid, rotation)
        local p = Instance.new("Part")
        p.Name, p.Anchored, p.Size = name, true, size
        p.CFrame = basis * CFrame.new(position) * (rotation or CFrame.identity)
        p.Color, p.Material = color or ivory, Enum.Material.Sandstone
        p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
        p.CanCollide, p.CanTouch, p.CanQuery = solid == true, false, solid == true
        p.CastShadow = solid == true
        p.Parent = parent
        return p
    end
    local function marker(name, position, size)
        local p = part(room, name, size or Vector3.one * 0.1, position, ivory, false)
        p.Transparency = 1
        return p
    end
    local decor = Instance.new("Folder")
    decor.Name, decor.Parent = "CelestialRuins", room
    local function diamond(parent, center, radius, color, vertical)
        for i = 0, 3 do
            local angle = i * math.pi / 2
            local a = Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius
            local b = Vector3.new(math.cos(angle + math.pi / 2), 0, math.sin(angle + math.pi / 2)) * radius
            if vertical then a = Vector3.new(a.X, a.Z, 0); b = Vector3.new(b.X, b.Z, 0) end
            local mid = center + (a + b) / 2
            local rotation = CFrame.lookAt(Vector3.zero, b - a)
            part(parent, "DiamondInlay", Vector3.new(0.18, 0.12, (b-a).Magnitude), mid, color, false, rotation)
        end
    end
    for _, z in { -25, 25 } do
        local isExit = z > 0
        local terrace = part(room, isExit and "ExitTerrace" or "StartTerrace", Vector3.new(23, 3, 22), Vector3.new(0, -1.5, z), ivory, true)
        terrace.Material = Enum.Material.Limestone
        -- Low-cost block strata make the islands read as suspended ruins.
        for row = 1, 3 do
            part(decor, "FloatingStratum", Vector3.new(24-row*4, 3.5, 23-row*4), Vector3.new(row%2-0.5, -3-row*3, z), sand, false)
        end
        for x = -9, 9, 6 do
            for dz = -9, 9, 6 do
                part(decor, "LimestoneTile", Vector3.new(5.9, 0.08, 5.9), Vector3.new(x, 0.025, z+dz),
                    Color3.fromRGB(226+(x+9)/3, 209+(dz+9)/3, 173), false)
            end
        end
        -- The fragments have identical widths, thickness, cut edges and insignia.
        local fragmentZ = isExit and 11.5 or -11.5
        part(room, isExit and "FarFragment" or "NearFragment", Vector3.new(8, 2, 11), Vector3.new(0, -1, fragmentZ), azure, true).Material = Enum.Material.Slate
        for lane = -1, 1 do
            for segment = -1, 1 do
                part(decor, "AzureTile", Vector3.new(2.61, 0.07, 3.59), Vector3.new(lane*2.67, 0.035, fragmentZ+segment*3.66),
                    Color3.fromRGB(53+segment*3, 112+lane*4, 165+segment*3), false)
            end
        end
        for _, x in {-3.9, 3.9} do
            part(decor, "GoldenPathEdge", Vector3.new(0.12, 0.1, 11), Vector3.new(x, 0.08, fragmentZ), gold, false)
        end
        diamond(decor, Vector3.new(0, 0.13, isExit and 9 or -9), 2.3, gold, false)
        for _, x in {-9, 9} do
            local columnZ = z + (isExit and 4 or -4)
            part(decor, "ColumnFoot", Vector3.new(3.4, 1, 3.4), Vector3.new(x, 0.5, columnZ), sand, false)
            for row = 1, (x < 0 and 3 or 2) do
                part(decor, "IvoryColumn", Vector3.new(2.4, 2.8, 2.4), Vector3.new(x, 1+row*2.8-1.4, columnZ), ivory, false)
            end
            part(decor, "Capital", Vector3.new(3.1, 0.7, 3.1), Vector3.new(x, x<0 and 9.1 or 6.3, columnZ), sand, false)
            -- Flat golden banners and matching diamond insignias.
            if x < 0 then
                part(decor, "GoldenBanner", Vector3.new(2, 4.8, 0.16), Vector3.new(x, 5.2, columnZ-1.3), gold, false)
                diamond(decor, Vector3.new(x, 5.2, columnZ-1.41), 0.85, ivory, true)
            end
        end
        for i = 1, 9 do
            local x = if i%2==0 then -11.6 else 11.6
            local vineZ = z-8+(i%5)*3.5
            part(decor, "HangingVine", Vector3.new(0.22, 5+i%3, 0.28), Vector3.new(x, -2.2, vineZ), leaf, false)
            for j = 1, 3 do
                part(decor, "VineLeaf", Vector3.new(0.9, 0.2, 0.8), Vector3.new(x+(j%2-0.5)*0.6, -j*1.5, vineZ), leaf, false, CFrame.Angles(0, j, 0.4))
            end
        end
    end
    local route = Instance.new("Folder")
    route.Name, route.Parent = "AlignmentRoute", room
    local deck = part(route, "AlignmentDeck", Vector3.new(8, 2, 12), Vector3.new(0, -1, 0), azure, true)
    deck.Material = Enum.Material.Slate
    for _, x in {-3.9, 3.9} do
        local highlight = part(route, "AlignmentLight", Vector3.new(0.13, 0.1, 12), Vector3.new(x, 0.08, 0), cyan, false)
        highlight.Material = Enum.Material.Neon
    end
    -- Markers coincide with the actual two end-cap corners, not a detached frame.
    for _, edge in {{"Left",-4}, {"Right",4}} do
        marker("Near"..edge[1], Vector3.new(edge[2], 0, -6))
        marker("Far"..edge[1], Vector3.new(edge[2], 0, 6))
    end
    marker("CrossingEntry", Vector3.new(0, 3, -3.5), Vector3.new(8, 6, 5))
    marker("CrossingExit", Vector3.new(0, 3, 3.5), Vector3.new(8, 6, 5))
    local observation = marker("ObservationZone", Vector3.new(0, 3, -20), Vector3.new(28, 8, 34))
    observation.CanTouch = true
    marker("CameraFocus", Vector3.new(0, 2, 0))
    local start = marker("StartPad", Vector3.new(0, 0.3, -24), Vector3.new(6, 0.5, 6))
    start.CFrame *= CFrame.Angles(0, math.pi, 0)
    local goal = marker("GoalPad", Vector3.new(0, 3, 29), Vector3.new(7, 6, 3))
    goal.CanTouch = true
    local fall = marker("FallZone", Vector3.new(0, -42, 0), Vector3.new(240, 3, 240))
    fall.CanTouch = true
    -- Recognizable golden portal, with a clear, unobstructed walking opening.
    for _, x in {-4.5, 4.5} do
        part(decor, "PortalBase", Vector3.new(3.5, 1, 3), Vector3.new(x, 0.5, 30), sand, false)
        part(decor, "PortalPillar", Vector3.new(2.5, 10, 2.3), Vector3.new(x, 5.7, 30), ivory, false)
        part(decor, "PortalGold", Vector3.new(0.28, 9, 0.3), Vector3.new(x+(x<0 and 1.3 or -1.3), 5.7, 28.8), gold, false)
    end
    for i = -2, 2 do
        local x = i * 1.75
        local y = 11.4 + (2-math.abs(i))*0.95
        part(decor, "PortalArch", Vector3.new(2.2, 2.1, 2.6), Vector3.new(x, y, 30), ivory, false, CFrame.Angles(0, 0, -i*0.23))
        part(decor, "PortalArchGold", Vector3.new(1.8, 0.3, 0.15), Vector3.new(x, y-0.8, 28.65), gold, false, CFrame.Angles(0, 0, -i*0.23))
    end
    diamond(decor, Vector3.new(0, 7, 29), 2.1, gold, true)
    local glow = part(decor, "PortalThreshold", Vector3.new(7, 0.09, 3), Vector3.new(0, 0.08, 29), gold, false)
    glow.Material = Enum.Material.Neon
    -- Sparse distant ruins: no collision, queries, shadows, scripts or emitters.
    for i, pos in {Vector3.new(-155, -9, 160), Vector3.new(130, 8, 190), Vector3.new(-135, 13, -172), Vector3.new(170, -12, -146)} do
        part(decor, "DistantIsland", Vector3.new(16, 5, 14), pos, sand, false)
        part(decor, "DistantRoot", Vector3.new(9, 8, 8), pos-Vector3.yAxis*5, sand, false)
        for _, dx in {-5, 5} do
            part(decor, "DistantColumn", Vector3.new(2, 10+i, 2), pos+Vector3.new(dx, 7, 0), ivory, false)
        end
        part(decor, "DistantLintel", Vector3.new(13, 2, 3), pos+Vector3.new(0, 12+i/2, 0), ivory, false)
    end
    for _, center in {Vector3.new(-65,-32,80),Vector3.new(75,-36,100),Vector3.new(-100,-40,-75),Vector3.new(95,-35,-90)} do
        for i=-1,1 do
            local cloud=part(decor,"Cloudbank",Vector3.new(37,10+i%2*4,24),center+Vector3.new(i*20,0,i%2*5),Color3.fromRGB(244,248,255),false)
            cloud.Material,cloud.Transparency=Enum.Material.SmoothPlastic,0.18
            local mesh=Instance.new("SpecialMesh")
            mesh.MeshType,mesh.Parent=Enum.MeshType.Sphere,cloud
        end
    end
    return room
end
return FirstAlignment
