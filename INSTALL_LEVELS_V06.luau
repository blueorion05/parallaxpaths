-- Edit-mode installer for the v0.6 Studio-owned models and presentation accents.
assert(not game:GetService("RunService"):IsRunning(), "Install v0.6 in Edit mode.")
local stages = game:GetService("ServerStorage"):FindFirstChild("ParallaxStages")
assert(stages and stages:IsA("Folder"), "Open the existing Parallax Paths place.")
for id = 1, 6 do
    local model = stages:FindFirstChild("Stage" .. id)
    assert(model and model:IsA("Model"), "Missing existing Stage" .. id)
end

local stone = Color3.fromRGB(226, 207, 178)
local slate = Color3.fromRGB(70, 83, 118)
local cyan = Color3.fromRGB(94, 241, 234)
local gold = Color3.fromRGB(255, 190, 104)

local function part(parent, name, size, pose, color, solid, material)
    local object = Instance.new("Part")
    object.Name, object.Size, object.CFrame, object.Color = name, size, pose, color
    object.Anchored, object.CanCollide, object.CanTouch, object.CanQuery = true, solid, false, solid
    object.CastShadow = solid
    object.Material = material or Enum.Material.Limestone
    object.TopSurface, object.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    object.Parent = parent
    return object
end

local function arch(parent, pose, color, view)
    for _, side in {-1, 1} do
        part(parent, "Pier", Vector3.new(2.3, 8, 2.3), pose * CFrame.new(0, 4, side * 6.3), stone, false)
        part(parent, "Capital", Vector3.new(3, 1, 3), pose * CFrame.new(0, 8.3, side * 6.3), slate, false)
    end
    local cap = part(parent, "Lintel", Vector3.new(2.2, 1.5, 15), pose * CFrame.new(0, 9.1, 0), stone, false)
    part(parent, "Inlay", Vector3.new(2.25, 0.25, 9), pose * CFrame.new(0, 9.2, 0), color, false,
        Enum.Material.Neon)
    if not view then return end
    local sign = Instance.new("BillboardGui")
    sign.Name, sign.Size = "ViewCue", UDim2.fromOffset(68, 23)
    sign.MaxDistance = 150
    sign.StudsOffsetWorldSpace = Vector3.new(0, 1.65, 0)
    sign.Parent = cap
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3, label.TextColor3 = slate, Color3.new(1, 1, 1)
    label.Font, label.TextSize, label.Text = Enum.Font.GothamBold, 12, "VIEW " .. view
    label.Parent = sign
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = label
end

local function platform(model, at, index)
    part(model, "Courtyard" .. index, Vector3.new(26, 2, 26), CFrame.new(at), stone, true)
    part(model, "FloatingFoundation", Vector3.new(23, 4, 23), CFrame.new(at - Vector3.new(0, 3, 0)), slate, false)
    for _, side in {-1, 1} do
        for _, endSide in {-1, 1} do
            local corner = at + Vector3.new(side * 10.7, 1.45, endSide * 10.7)
            part(model, "CornerInlay", Vector3.new(2.1, 0.85, 2.1), CFrame.new(corner), slate, false)
            part(model, "CornerLight", Vector3.new(0.85, 0.5, 0.85),
                CFrame.new(corner + Vector3.new(0, 0.6, 0)), cyan, false, Enum.Material.Neon)
        end
    end
end

local function build(id, points, views)
    local name = "Stage" .. id
    if stages:FindFirstChild(name) then return "Preserved " .. name end
    local model = Instance.new("Model")
    model.Name = name
    local middle = points[2]
    local focus = part(model, "CameraFocus", Vector3.one, CFrame.new(middle + Vector3.new(0, 5, 0)), stone, false)
    focus.Transparency = 1
    local fall = part(model, "FallZone", Vector3.new(210, 5, 210), CFrame.new(middle.X, -25, middle.Z),
        stone, false)
    fall.Transparency, fall.CanTouch = 1, true
    for i, at in points do platform(model, at, i) end
    local up = Vector3.new(0, 1, 0)
    for i, view in views do
        local from, to = points[i], points[i + 1]
        local direction = (to - from).Unit
        local angle = math.atan2(-direction.Z, direction.X)
        local facing = CFrame.Angles(0, angle, 0)
        arch(model, CFrame.new(from + direction * 9 + up) * facing, cyan, view)
        arch(model, CFrame.new(to - direction * 9 + up) * facing, cyan)
        local bridge = part(model, "ArchBridge" .. i, Vector3.new((to - from).Magnitude - 25.6, 2, 10),
            CFrame.new((from + to) / 2) * facing, cyan, true, Enum.Material.Neon)
        bridge:SetAttribute("RequiredView", view - 1)
    end
    part(model, "StartPad", Vector3.new(8, 0.4, 8), CFrame.new(points[1] + up * 1.2), cyan, true,
        Enum.Material.Neon)
    local goal = part(model, "GoalPad", Vector3.new(8, 0.4, 8), CFrame.new(points[3] + up * 1.2), gold, true,
        Enum.Material.Neon)
    goal.CanTouch = true
    local direction = (points[3] - points[2]).Unit
    arch(model, CFrame.new(points[3] + direction * 3.5 + up)
        * CFrame.Angles(0, math.atan2(-direction.Z, direction.X), 0), gold)
    model.Parent = stages
    return "Installed " .. name
end

local results = {
    build(7, { Vector3.new(-40, 10, 0), Vector3.new(0, 10, 0), Vector3.new(40, 10, 0) }, { 2, 4 }),
    build(8, { Vector3.new(-22, 10, 19), Vector3.new(20, 10, 19), Vector3.new(20, 10, -23) }, { 3, 1 }),
}

for id = 1, 6 do
    local model = stages:FindFirstChild("Stage" .. id)
    local goal = model:FindFirstChild("GoalPad")
    if goal and goal:IsA("BasePart") and not model:FindFirstChild("ParallaxPortalTrim") then
        local trim = Instance.new("Folder")
        trim.Name = "ParallaxPortalTrim"
        for _, side in {-1, 1} do
            part(trim, "GoldEdge", Vector3.new(goal.Size.X + 0.5, 0.12, 0.22),
                goal.CFrame * CFrame.new(0, goal.Size.Y / 2 + 0.075, side * goal.Size.Z / 2),
                gold, false, Enum.Material.Neon)
        end
        trim.Parent = model
    end
end

local lighting = game:GetService("Lighting")
if not lighting:FindFirstChild("ParallaxColor") then
    local grade = Instance.new("ColorCorrectionEffect")
    grade.Name = "ParallaxColor"
    grade.Contrast, grade.Saturation = 0.035, -0.035
    grade.TintColor = Color3.fromRGB(255, 247, 234)
    grade.Parent = lighting
end
return table.concat(results, "; ")
