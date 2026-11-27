-- Temporary onboarding destination. No puzzle, portal, rewards or successor.
local WelcomeIsland = {}
function WelcomeIsland.build()
    local room = Instance.new("Model")
    room.Name = "Stage4"
    room:SetAttribute("BuildId", "PP-TUTORIAL-001")
    room:SetAttribute("ParallaxPlaceholder", true)
    local function part(name, size, position, color, solid)
        local p = Instance.new("Part")
        p.Name, p.Size, p.Position = name, size, position
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, solid == true, solid == true, false
        p.Material, p.Color = Enum.Material.Sandstone, color or Color3.fromRGB(232,221,189)
        p.Parent = room
        return p
    end
    part("WelcomeTerrace", Vector3.new(48,4,44), Vector3.new(0,-2,0), nil, true)
    part("AzureInlay", Vector3.new(26,.04,26), Vector3.new(0,.03,0), Color3.fromRGB(51,113,168))
    for _, x in {-22,22} do
        part("LowParapet", Vector3.new(2,4,44), Vector3.new(x,2,0), nil, true)
    end
    for _, z in {-20,20} do
        part("LowParapet", Vector3.new(44,4,2), Vector3.new(0,2,z), nil, true)
        part("GoldTrim", Vector3.new(44,.14,.25), Vector3.new(0,4.1,z), Color3.fromRGB(244,184,51))
    end
    local function marker(name, position, size)
        local p = part(name, size or Vector3.one, position)
        p.Transparency = 1
        return p
    end
    marker("StartPad", Vector3.new(0,.3,-8), Vector3.new(6,.5,6))
    marker("CameraFocus", Vector3.new(0,2,0))
    -- Inert compatibility marker for the shared room loader. Server rejects clears.
    marker("GoalPad", Vector3.new(0,-80,0))
    marker("FallZone", Vector3.new(0,-45,0), Vector3.new(240,3,240)).CanTouch = true
    return room
end
return WelcomeIsland
