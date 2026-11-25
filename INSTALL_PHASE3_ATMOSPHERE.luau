-- Apply in Edit mode to a backed-up, unpublished Studio copy.
local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning() and game.PlaceId == 0, "Work in a local Studio copy")
local lighting = game:GetService("Lighting")
local atmosphere = assert(lighting:FindFirstChildOfClass("Atmosphere"), "Missing Phase 2B Atmosphere")
local bloom = assert(lighting:FindFirstChildOfClass("BloomEffect"), "Missing Phase 2B Bloom")
local rays = assert(lighting:FindFirstChildOfClass("SunRaysEffect"), "Missing Phase 2B SunRays")
local grade = assert(lighting:FindFirstChild("ParallaxColor"), "Missing Phase 2B grade")
assert(lighting:FindFirstChildOfClass("Sky"), "The existing sky is needed as the texture fallback")
assert(not workspace:FindFirstChild("ParallaxHorizon") and not workspace.Terrain:FindFirstChildOfClass("Clouds"),
    "Phase 3 atmosphere requires the Phase 2B baseline")

local horizon = Instance.new("Folder")
horizon.Name = "ParallaxHorizon"
local coolStone = Color3.fromRGB(129, 151, 163)
local blueStone = Color3.fromRGB(117, 142, 158)
local paleStone = Color3.fromRGB(140, 155, 160)

local function silhouette(parent, class, name, pose, size, color)
    local part = Instance.new(class)
    part.Name, part.CFrame, part.Size, part.Color = name, pose, size, color
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored, part.CastShadow = true, false
    part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
    part.Parent = parent
end

local islands = {
    { -287, -155, -135, 0.7, 30 },
    { 121, -134, 248, 1.05, -40 },
    { 431, -170, -240, 0.88, 19 },
    { 747, -148, 259, 1.15, 64 },
    { 1090, -148, -208, 1.25, -25 },
    { 1365, -155, 247, 0.82, -17 },
    { 1300, -142, -248, 0.95, 27 },
    { 1760, -162, 202, 1.15, 38 },
    { 1918, -142, -170, 1.1, -32 },
}
for index, island in islands do
    local x, y, z, scale, yaw = table.unpack(island)
    local model = Instance.new("Model")
    model.Name = "Distant Ruin " .. index
    local base = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)
    local function shape(class, name, offset, size, color, rotation)
        silhouette(model, class, name, base * CFrame.new(offset * scale) * (rotation or CFrame.identity),
            size * scale, color)
    end
    shape("Part", "Weathered Shelf", Vector3.zero, Vector3.new(55, 5, 28), coolStone)
    shape("WedgePart", "Long Eroded Face", Vector3.new(-9, -15, 0), Vector3.new(37, 25, 26),
        blueStone, CFrame.Angles(math.pi, 0, 0))
    shape("WedgePart", "Broken Eroded Face", Vector3.new(14, -13, 1), Vector3.new(23, 21, 24),
        coolStone, CFrame.Angles(math.pi, math.pi, 0))
    local columnHeight = index % 3 == 0 and 11 or 18
    for _, side in { -1, 1 } do
        shape("Part", "Ruined Pier", Vector3.new(side * 8, 2.5 + columnHeight / 2, 0),
            Vector3.new(3.8, columnHeight, 4.2), paleStone)
    end
    if index % 3 ~= 0 then
        shape("Part", "Ruined Lintel", Vector3.new(0, columnHeight + 3, 0), Vector3.new(24, 2.2, 5.4), paleStone)
    end
    model.Parent = horizon
end

local clouds = Instance.new("Clouds")
clouds.Name = "ParallaxClouds"
clouds.Color = Color3.fromRGB(248, 242, 227)
clouds.Cover, clouds.Density = 0.46, 0.21
clouds.Enabled = false

lighting.ClockTime = 15.7
lighting.Brightness = 2.2
lighting.ExposureCompensation = 0.05
lighting.Ambient = Color3.fromRGB(115, 135, 164)
lighting.OutdoorAmbient = Color3.fromRGB(151, 171, 192)
lighting.ColorShift_Top = Color3.fromRGB(26, 16, 4)
lighting.ShadowSoftness = 0.43
atmosphere.Color = Color3.fromRGB(207, 225, 242)
atmosphere.Decay = Color3.fromRGB(144, 169, 197)
atmosphere.Density, atmosphere.Offset = 0.23, 0.08
atmosphere.Haze, atmosphere.Glare = 1.4, 0.025
bloom.Intensity, bloom.Size, bloom.Threshold = 0.14, 15, 2.15
rays.Intensity, rays.Spread = 0.024, 0.68
grade.TintColor = Color3.fromRGB(255, 252, 245)
grade.Brightness, grade.Contrast, grade.Saturation = 0, 0.025, 0.015

clouds.Parent = workspace.Terrain
horizon.Parent = workspace
return { islands = #horizon:GetChildren(), parts = #horizon:GetDescendants() - #horizon:GetChildren() }
