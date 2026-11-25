-- Apply after the atmosphere pass in a backed-up local Studio copy.
local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning() and game.PlaceId == 0, "Work in a local Studio copy")
assert(workspace:FindFirstChild("ParallaxHorizon"), "Install the atmosphere first")
local templates = game:GetService("ServerStorage"):WaitForChild("ParallaxStages")
local material = Enum.Material
local function tone(surface, r, g, b)
    return { material = surface, color = Color3.fromRGB(r, g, b) }
end

local limestone = tone(material.Limestone, 221, 203, 168)
local paleCut = tone(material.Limestone, 245, 229, 192)
local sandstone = tone(material.Sandstone, 172, 124, 83)
local softBronze = tone(material.Metal, 183, 135, 73)
local green = tone(material.Grass, 112, 133, 79)
local creamRelief = tone(material.Limestone, 249, 229, 183)
local darkTile = tone(material.Slate, 82, 73, 62)
local warmTile = tone(material.Sandstone, 178, 121, 79)
local portalMetal = tone(material.Metal, 211, 166, 95)

local opening = {
    [1] = { EntryWalk = limestone, PortalWalk = limestone, Footing = sandstone,
        NearCarvedBorder = paleCut, FarCarvedBorder = paleCut, JoinedBorder = paleCut, Sage = green },
    [2] = { AqueductEntry = limestone, TurningCourt = limestone, ArchGallery = limestone,
        RecessCapital = paleCut, RecessCornice = paleCut, NorthSocket = softBronze, SouthSocket = softBronze },
    [3] = { GoldenMonument = tone(material.Sandstone, 213, 162, 102),
        GoldEdge = softBronze, GoalPad = tone(material.Metal, 221, 168, 87),
        FloatingSign = sandstone, StartPad = limestone },
    [4] = { ObeliskCap = sandstone, GoldEdge = softBronze,
        GoalPad = tone(material.Metal, 221, 168, 87), StartPad = limestone },
    [5] = { TurnedStone = tone(material.Limestone, 201, 169, 129), SculptureBase = sandstone,
        CutStoneLip = paleCut, SandstoneBed = tone(material.Sandstone, 165, 117, 83), Sage = green },
    [6] = { TowerShaft = tone(material.Limestone, 212, 192, 156), RecessedWindow = darkTile,
        ProjectingCornice = tone(material.Sandstone, 185, 135, 88), CarvedCorniceCap = paleCut,
        CrownHeader = creamRelief },
    [7] = { ForegroundPier = tone(material.Limestone, 229, 207, 166), ForegroundCap = paleCut,
        RearCap = paleCut, RecessWing = tone(material.Sandstone, 150, 101, 70),
        LeftThresholdSocket = softBronze, RightThresholdSocket = softBronze },
    [8] = { FriezeRelief = creamRelief, ReliefWall = tone(material.Limestone, 211, 186, 153),
        ReturnedWall = tone(material.Limestone, 211, 186, 153), FriezeMonumentPlinth = sandstone,
        SandstoneBed = tone(material.Sandstone, 155, 113, 94) },
}

local finish = {}
for id = 1, 16 do
    local room = assert(templates:FindFirstChild("Stage" .. id))
    local changed, shadows, neonBefore, neonAfter = 0, 0, 0, 0
    for _, part in room:GetDescendants() do
        if not part:IsA("BasePart") then continue end
        if part.Material == material.Neon and part.Transparency < 1 then neonBefore += 1 end
        local style
        if opening[id] then
            style = opening[id][part.Name]
            if id == 5 and part.Name == "InlaidTile" then
                style = part.Color.R < 0.45 and darkTile or warmTile
            end
        elseif id <= 12 and part.Material == material.Neon then
            if part.Name == "BorderTile" then style = softBronze end
            if part.Name == "LintelInlay" then style = sandstone end
        elseif id >= 13 and part.Material == material.Neon and part.Name == "PortalPier" then
            style = portalMetal
        end
        if style and (part.Material ~= style.material or part.Color ~= style.color) then
            -- Preserve surface friction and elasticity when a walkable piece changes material.
            if part.CanCollide and part.Material ~= style.material and not part.CustomPhysicalProperties then
                part.CustomPhysicalProperties = part.CurrentPhysicalProperties
            end
            part.Material, part.Color = style.material, style.color
            changed += 1
        end
        local size = part.Size
        if part.CastShadow and part.Transparency < 1 and not (part.CanCollide or part.CanQuery or part.CanTouch)
            and math.min(size.X, size.Y, size.Z) <= 0.42 then
            part.CastShadow = false
            shadows += 1
        end
        if part.Material == material.Neon and part.Transparency < 1 then neonAfter += 1 end
    end
    finish[tostring(id)] = { materials = changed, thinShadows = shadows, neonBefore = neonBefore, neonAfter = neonAfter }
end
return finish
