-- Run in a local Studio copy after synchronizing the registry for this stage.
local INSTALL_LEVEL = 14
assert(game.PlaceId == 0 and not game:GetService("RunService"):IsRunning(), "Use a local place in Edit mode")
assert(INSTALL_LEVEL >= 14 and INSTALL_LEVEL <= 16)
local storage = game:GetService("ServerStorage")
local stages = storage.ParallaxStages
local registryCopy = game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
local config = require(registryCopy)[INSTALL_LEVEL].gravity
registryCopy:Destroy()
assert(config.axes and config.route, "Synchronize the matching Phase 4C registry first")
local name = "Stage" .. INSTALL_LEVEL
local original = assert(stages:FindFirstChild(name))
assert(original:GetAttribute("ParallaxGravityTemplate") == 1 and not original:GetAttribute("ParallaxPhase4C"))
local backups = storage:FindFirstChild("ParallaxBeforePhase4C")
assert(not backups or not backups:FindFirstChild(name), "Original template already backed up")

local stone = Color3.fromRGB(207, 194, 172)
local sandstone = Color3.fromRGB(169, 143, 111)
local bronze = Color3.fromRGB(143, 111, 76)
local teal = Color3.fromRGB(64, 126, 120)
local function part(parent, name, position, size, color, solid)
    local p = Instance.new("Part")
    p.Name, p.Position, p.Size = name, position, size
    p.Color, p.Material = color, Enum.Material.Limestone
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, solid, false, solid
    p.CastShadow = solid
    p.Parent = parent
    return p
end
local function box(parent, name, min, max, color, solid)
    return part(parent, name, (min + max)/2, max - min, color, solid)
end
local room = Instance.new("Model")
room.Name = name
room:SetAttribute("ParallaxGravityTemplate", 1)
room:SetAttribute("ParallaxPhase4C", true)
local architecture = Instance.new("Folder")
architecture.Name, architecture.Parent = "Architecture", room
local function marker(name, position, size)
    local p = part(room, name, position, size, stone, false)
    p.Transparency = 1
    return p
end
local function preserve(partName)
    local clone = assert(original:FindFirstChild(partName), partName):Clone()
    clone.Parent = room
end
preserve("StartPad")
preserve("FallZone")
if INSTALL_LEVEL == 16 then
    preserve("Entry")
    preserve("FoldBridge")
    preserve("ShiftTerrace")
    assert(room.FoldBridge:GetAttribute("RequiredView") == 1)
else
    box(room, "Entry", Vector3.new(-11,-2,14), Vector3.new(12,0,29), stone, true)
    box(room, "TurnTerrace", Vector3.new(0,-2,-12), Vector3.new(12,0,1), stone, true)
end
marker("CameraFocus", Vector3.new(-5,6, INSTALL_LEVEL == 16 and 7 or 3), Vector3.one)
box(room, "EastWall", Vector3.new(12,-5,-11), Vector3.new(14,17,29), stone, true)
box(room, "DepthWall", Vector3.new(-32,-5,-19), Vector3.new(12,21,-17), stone, true)
box(architecture, "WestReturn", Vector3.new(-34,-4,-17), Vector3.new(-32,18,2), sandstone, true)
local front = INSTALL_LEVEL == 16 and 48 or 30
box(architecture, "EntryButtress", Vector3.new(-10,-4,front), Vector3.new(13,6,front+2), sandstone, true)
box(room, "Canopy", Vector3.new(-32,17,-17), Vector3.new(-3,19,1), stone, true)
marker("EastCourse", Vector3.new(9,4,INSTALL_LEVEL == 16 and 0 or 6), Vector3.new(7,17,9))
marker("DepthCourse", Vector3.new(-9,5,-14), Vector3.new(9,18,7))
marker("CanopyCourse", Vector3.new(-17,14,-9), Vector3.new(8,7,13))
local floorExit = INSTALL_LEVEL == 14
if floorExit then
    box(room, "Landing", Vector3.new(-32,-2,-17), Vector3.new(-15,0,-5), stone, true)
end
local goal = Vector3.new(-26, floorExit and 2.8 or 14.2, -9)
marker("GoalPad", goal, Vector3.new(7,7,7)).CanTouch = true

-- Inlaid rails follow each walkable face. Pilasters and soffit coffers carry
-- the same sandstone masonry along the outside of the structure.
for z = -8, 24, 4 do
    part(architecture, "WallCourse", Vector3.new(11.97,3,z), Vector3.new(0.08,0.55,2.7), teal, false)
    part(architecture, "EastPilaster", Vector3.new(14.2,6,z), Vector3.new(1,20,0.95), sandstone, false)
end
for x = -28, 10, 4 do
    part(architecture, "CrossCourse", Vector3.new(x,3,-16.97), Vector3.new(2.7,0.55,0.08), teal, false)
    part(architecture, "DepthPier", Vector3.new(x,7,-19.2), Vector3.new(1,22,0.95), sandstone, false)
end
for x = -29, -5, 4 do
    for _, z in { -13, -5 } do
        part(architecture, "SoffitCoffer", Vector3.new(x,16.95,z), Vector3.new(2.7,0.12,5.6), sandstone, false)
    end
    part(architecture, "SoffitInlay", Vector3.new(x,16.91,-9), Vector3.new(2.8,0.08,0.48), teal, false)
end
for _, z in { -12.5, -5.5 } do
    part(architecture, "PortalJamb", goal + Vector3.new(0,0,z+9), Vector3.new(0.9,5.6,0.9), bronze, false)
end
part(architecture, "PortalLintel", goal + Vector3.new(0, floorExit and 2.75 or -2.75, 0),
    Vector3.new(0.9,0.75,8), bronze, false)
for _, checkpoint in config.route do
    assert(room[checkpoint.surface].CanCollide and not room[checkpoint.zone].CanCollide)
end
assert(room[config.goalSurface].CanCollide and room.StartPad and room.FallZone)

if not backups then
    backups = Instance.new("Folder")
    backups.Name, backups.Parent = "ParallaxBeforePhase4C", storage
end
original.Parent = backups
room.Parent = stages
return "Installed " .. name .. " with its original retained"
