-- PP-LV01-VISUAL-002. Opt-in finishes for existing geometry; no global restyle.
local Palette = require(script.Parent.ParallaxCelestialPopPalette)
local Style = {}
local roles = table.freeze({
    cream = { color = Palette.cream },
    ivory = { color = Palette.ivory },
    path = { color = Palette.sky },
    royal = { color = Palette.royal },
    gold = { color = Palette.gold, material = Enum.Material.Metal, reflectance = 0.025 },
    pink = { color = Palette.pink },
    leaf = { color = Palette.leaf },
    paleLeaf = { color = Palette.pale },
})

function Style.finish(part, role)
    local finish = assert(roles[role], "Unknown Celestial Pop finish")
    -- A material change must not change friction, bounce or density.
    if part.CanCollide and not part.CustomPhysicalProperties then
        part.CustomPhysicalProperties = part.CurrentPhysicalProperties
    end
    part.Material = finish.material or Enum.Material.SmoothPlastic
    part.MaterialVariant = ""
    part.Color = finish.color
    part.Reflectance = finish.reflectance or 0
end

local firstAlignmentRoles = table.freeze({
    StartTerrace = "ivory", ExitTerrace = "ivory",
    LimestoneTile = "path", AzureTile = "path",
    NearFragment = "path", FarFragment = "path", AlignmentDeck = "path",
    IvoryColumn = "ivory", ColumnFoot = "gold", Capital = "gold",
    GoldenBanner = "pink", GoldenPathEdge = "gold",
    HangingVine = "leaf", VineLeaf = "paleLeaf",
    DistantIsland = "cream", DistantRoot = "ivory",
    DistantColumn = "ivory", DistantLintel = "royal",
})

function Style.firstAlignment(room)
    local gateway = room:FindFirstChild("ParallaxGateway")
    for _, part in room:GetDescendants() do
        if not part:IsA("BasePart") or part.Transparency == 1
            or (gateway and part:IsDescendantOf(gateway)) then continue end
        local role = firstAlignmentRoles[part.Name]
        if part.Name == "FloatingStratum" then
            role = if part.Size.X == 20 then "royal" else "cream"
        elseif part.Name == "DiamondInlay" then
            -- Raised banner insignias and horizontal route insignias stay gold.
            role = "gold"
        end
        if role then Style.finish(part, role) end
        if part.Name == "IvoryColumn" or part.Name == "ColumnFoot" or part.Name == "Capital" then
            part.CastShadow = true
        end
        -- AlignmentLight retains its original cyan Neon and private-route owner.
    end
    room:SetAttribute("LevelVisualIdentity", "Celestial Pop")
    room:SetAttribute("LevelVisualRevision", "PP-LV01-VISUAL-002")
end

return table.freeze(Style)
