-- Apply through Studio MCP in an empty local Navigator Rojo place.
local run = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
assert(run:IsStudio() and not run:IsRunning() and game.PlaceId == 0)
assert(storage:FindFirstChild("NavigatorOrientation") and not game.ServerStorage:FindFirstChild("ParallaxStages"),
    "Use the dedicated Navigator place")
assert(not workspace:FindFirstChild("NavigatorChamber"), "The chamber is already installed")
local orientation = require(storage.NavigatorOrientation)
local rig = require(storage.NavigatorRig)

local chamber = Instance.new("Model")
chamber.Name = "NavigatorChamber"
local stone = Color3.fromRGB(218, 202, 172)
local lightStone = Color3.fromRGB(232, 220, 193)
local bronze = Color3.fromRGB(143, 104, 66)
local palette = {
    X = Color3.fromRGB(173, 109, 88),
    Y = Color3.fromRGB(177, 141, 77),
    Z = Color3.fromRGB(101, 140, 159),
}

local function block(parent, name, base, position, size, color, material, collidable)
    local part = Instance.new("Part")
    part.Name, part.CFrame, part.Size = name, base * CFrame.new(position), size
    part.Color, part.Material = color, material or Enum.Material.Limestone
    part.Anchored = true
    part.CanCollide, part.CanTouch, part.CanQuery = collidable == true, false, collidable == true
    part.CastShadow = collidable == true
    part.Parent = parent
    return part
end

local function inscription(part, text, color)
    local surface = Instance.new("SurfaceGui")
    surface.Face = Enum.NormalId.Top
    surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    surface.PixelsPerStud = 20
    surface.LightInfluence = 0.34
    surface.Parent = part
    local name = Instance.new("TextLabel")
    name.BackgroundTransparency = 1
    name.Text, name.TextColor3 = text, color
    name.TextScaled, name.TextWrapped = true, true
    name.Font = Enum.Font.GothamBold
    name.Size = UDim2.fromScale(0.94, 0.78)
    name.Position = UDim2.fromScale(0.03, 0.11)
    name.Parent = surface
end

local floors = { -Vector3.yAxis, Vector3.yAxis, Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }
for index, down in floors do
    local up = -down
    local forward = down.Z ~= 0 and -Vector3.xAxis or -Vector3.zAxis
    local base = CFrame.fromMatrix(down * rig.wall, forward:Cross(up), up, -forward)
    local face = Instance.new("Model")
    face.Name = orientation.describe(down)
    local axis = down.X ~= 0 and "X" or down.Y ~= 0 and "Y" or "Z"
    local accent = palette[axis]
    if index == 1 then
        block(face, "Main Floor", base, Vector3.new(5, -0.8, 0),
            Vector3.new(46, 1.6, 56), stone, nil, true)
        block(face, "Chute Apron", base, Vector3.new(-23, -0.8, 5),
            Vector3.new(10, 1.6, 46), stone, nil, true)
        block(face, "Chute Boundary", base, Vector3.new(-17.8, 0.03, -23),
            Vector3.new(0.25, 0.06, 9.5), bronze)
        local sign = block(face, "Recovery Chute", base, Vector3.new(-21.8, 0.035, -16.5),
            Vector3.new(8.8, 0.07, 1.35), lightStone)
        inscription(sign, "RECOVERY CHUTE", Color3.fromRGB(70, 48, 37))
    else
        block(face, "Walkable Face", base, Vector3.new(0, -0.8, 0),
            Vector3.new(56, 1.6, 56), index % 2 == 0 and lightStone or stone, nil, true)
    end
    local mark = block(face, "Orientation Inlay", base, Vector3.new(0, 0.035, -6),
        Vector3.new(15, 0.07, 4.7), accent, Enum.Material.Sandstone)
    inscription(mark, string.upper(orientation.describe(down)), Color3.fromRGB(29, 32, 40))
    for _, side in { -1, 1 } do
        block(face, "Inlaid Edge", base, Vector3.new(side * 15, 0.025, 0),
            Vector3.new(0.22, 0.05, 28), accent, Enum.Material.Slate)
        block(face, "Terrace Stripe", base, Vector3.new(side * 9, 0.025, 7),
            Vector3.new(6.8, 0.05, 0.3), bronze, Enum.Material.Sandstone)
    end
    block(face, "Practice Ledge", base, Vector3.new(0, 0.48, 18),
        Vector3.new(12, 0.96, 5), lightStone, nil, true)
    block(face, "Ledge Inlay", base, Vector3.new(0, 0.985, 18),
        Vector3.new(10.5, 0.05, 0.22), accent, Enum.Material.Sandstone)
    face.Parent = chamber
end
chamber.Parent = workspace

local lighting = game:GetService("Lighting")
lighting.ClockTime, lighting.Brightness = 15.7, 2.2
lighting.Ambient = Color3.fromRGB(129, 140, 157)
lighting.OutdoorAmbient = Color3.fromRGB(151, 171, 192)
lighting.ColorShift_Top = Color3.fromRGB(26, 16, 4)
lighting.ShadowSoftness = 0.43
return { surfaces = #chamber:GetChildren(), descendants = #chamber:GetDescendants() }
