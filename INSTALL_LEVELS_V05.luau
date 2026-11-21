-- Run in Roblox Studio's Command Bar in Edit mode. Existing models are preserved.
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
assert(not RunService:IsRunning(), "[PARALLAX] Stop playtesting before installing levels.")

local stages = ServerStorage:FindFirstChild("ParallaxStages")
assert(stages and stages:IsA("Folder"),
    "[PARALLAX] Open the existing v0.4.1 place with ServerStorage/ParallaxStages.")
local remotes = ReplicatedStorage:FindFirstChild("ParallaxRemotes")
for _, name in ipairs({"Action", "State"}) do
    local remote = remotes and remotes:FindFirstChild(name)
    if not remote or not remote:IsA("RemoteEvent") then
        warn("[PARALLAX] Missing ReplicatedStorage/ParallaxRemotes/" .. name)
    end
end
if not workspace:FindFirstChild("ParallaxRooms") then warn("[PARALLAX] Missing Workspace/ParallaxRooms") end
for id = 1, 4 do
    local model = stages:FindFirstChild("Stage" .. id)
    if not model or not model:IsA("Model") then
        warn("[PARALLAX] Missing legacy Stage" .. id .. ". Use your existing v0.4.1 place.")
    else
        local required = {"StartPad", "GoalPad", "CameraFocus", "FallZone"}
        if id == 4 then
            table.insert(required, "SeamStart")
            table.insert(required, "SeamEnd")
            table.insert(required, "SeamTrigger")
        end
        for _, name in ipairs(required) do
            local item = model:FindFirstChild(name)
            if not item or not item:IsA("BasePart") then
                warn("[PARALLAX] Stage" .. id .. " needs a BasePart named " .. name)
            end
        end
    end
end

local stone = Color3.fromRGB(236, 225, 203)
local indigo = Color3.fromRGB(62, 74, 118)
local mint = Color3.fromRGB(104, 252, 235)
local gold = Color3.fromRGB(255, 193, 102)
local accents = { Color3.fromRGB(124, 214, 255), Color3.fromRGB(245, 175, 135), Color3.fromRGB(162, 231, 178) }

local function part(model, name, size, position, color, solid, transparency, material)
    local item = Instance.new("Part")
    item.Name = name
    item.Size = size
    item.Position = position
    item.Color = color
    item.Anchored = true
    item.CanCollide = solid
    item.CanTouch = false
    item.CanQuery = solid
    item.Transparency = transparency or 0
    item.Material = material or Enum.Material.SmoothPlastic
    item.TopSurface = Enum.SurfaceType.Smooth
    item.BottomSurface = Enum.SurfaceType.Smooth
    item.Parent = model
    return item
end

local function basics(model)
    part(model, "CameraFocus", Vector3.one, Vector3.new(0, 14, 0), stone, false, 1)
    local fall = part(model, "FallZone", Vector3.new(310, 5, 220), Vector3.new(0, -28, 0), stone, false, 1)
    fall.CanTouch = true
end

local function pads(model, start, goal)
    part(model, "StartPad", Vector3.new(9, 0.4, 9), start, mint, true, 0, Enum.Material.Neon)
    local pad = part(model, "GoalPad", Vector3.new(10, 0.4, 10), goal, gold, true, 0, Enum.Material.Neon)
    pad.CanTouch = true
    for _, side in ipairs({-1, 1}) do
        part(model, "GoalPillar", Vector3.new(1.4, 7, 1.4), goal + Vector3.new(0, 3.7, side * 5.5), gold, false)
    end
    part(model, "GoalLintel", Vector3.new(1.4, 1.4, 12.4), goal + Vector3.new(0, 7.5, 0), gold, false)
end

local function bridge(model, name, size, position, view)
    local item = part(model, name, size, position, mint, true, 0, Enum.Material.Neon)
    item:SetAttribute("RequiredView", view - 1)
end

local function viewArch(model, position, view, color)
    for _, side in ipairs({-1, 1}) do
        part(model, "ViewPost", Vector3.new(1.35, 7, 1.35), position + Vector3.new(0, 3.5, side * 5.5), color, false)
    end
    local lintel = part(model, "ViewArch", Vector3.new(1.8, 1.4, 12.5),
        position + Vector3.new(0, 7.1, 0), color, false)
    local marker = Instance.new("BillboardGui")
    marker.Name = "ViewCue"
    marker.Size = UDim2.fromOffset(76, 24)
    marker.StudsOffsetWorldSpace = Vector3.new(0, 1.4, 0)
    marker.MaxDistance = 155
    marker.Parent = lintel
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundColor3 = indigo
    text.TextColor3 = Color3.new(1, 1, 1)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 13
    text.Text = "VIEW " .. view
    text.Parent = marker
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = text
end

local function threeAngles(model)
    basics(model)
    local centers = {-57, -19, 19, 57}
    for index, x in ipairs(centers) do
        local accent = accents[index] or gold
        part(model, "Terrace" .. index, Vector3.new(22, 2, 26), Vector3.new(x, 10, 0), stone, true, 0, Enum.Material.Limestone)
        part(model, "TerraceBase", Vector3.new(20, 5, 24), Vector3.new(x, 6.5, 0), indigo, false)
        for _, side in ipairs({-1, 1}) do
            part(model, "TerraceTrim", Vector3.new(21, 0.35, 1.5), Vector3.new(x, 11.15, side * 11), accent, false)
        end
        if index < #centers then
            local view = index % 3 + 1
            viewArch(model, Vector3.new(x + 7, 11, 0), view, accent)
            bridge(model, "PracticeBridge" .. index, Vector3.new(16.4, 2, 10),
                Vector3.new((x + centers[index + 1]) / 2, 10, 0), view)
        end
    end
    pads(model, Vector3.new(-62, 11.2, 0), Vector3.new(62, 11.2, 0))
end

local function rotatingTower(model)
    basics(model)
    for _, x in ipairs({-29, 29}) do
        part(model, "Lookout", Vector3.new(26, 2, 29), Vector3.new(x, 10, -4), stone, true, 0, Enum.Material.Limestone)
        part(model, "LookoutBase", Vector3.new(24, 6, 26), Vector3.new(x, 6, -4), indigo, false)
    end
    part(model, "TowerPlinth", Vector3.new(21, 9, 19), Vector3.new(0, 5, 13), indigo, true)
    part(model, "TowerShaft", Vector3.new(14, 27, 14), Vector3.new(0, 20, 13), stone, true, 0, Enum.Material.Limestone)
    for _, y in ipairs({13, 23, 33}) do
        part(model, "TowerCornice", Vector3.new(17.5, 1.25, 17.5), Vector3.new(0, y, 13), indigo, false)
        part(model, "TowerInlay", Vector3.new(4, 4.6, 0.2), Vector3.new(0, y - 3.1, 5.95), accents[1], false, 0, Enum.Material.Neon)
    end
    part(model, "TowerCrown", Vector3.new(10, 3.5, 10), Vector3.new(0, 35, 13), gold, false, 0, Enum.Material.Metal)
    part(model, "TowerLantern", Vector3.new(5, 4, 5), Vector3.new(0, 38, 13), mint, false, 0, Enum.Material.Neon)
    viewArch(model, Vector3.new(-19, 11, -7), 3, accents[1])
    bridge(model, "TowerLedge", Vector3.new(32.4, 2, 11), Vector3.new(0, 10, -7), 3)
    pads(model, Vector3.new(-32, 11.2, -7), Vector3.new(32, 11.2, -7))
end

local function install(id, builder)
    local name = "Stage" .. id
    if stages:FindFirstChild(name) then
        print("[PARALLAX] Preserved existing " .. name .. ".")
        return
    end
    local model = Instance.new("Model")
    model.Name = name
    local ok, problem = pcall(builder, model)
    if not ok then
        model:Destroy()
        warn("[PARALLAX] Could not build " .. name .. ": " .. tostring(problem))
        return
    end
    model.Parent = stages
    print("[PARALLAX] Installed ServerStorage/ParallaxStages/" .. name)
end

install(5, threeAngles)
install(6, rotatingTower)
print("[PARALLAX] Installation check finished. Save the place and run the v0.5 test plan.")
