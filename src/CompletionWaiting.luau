-- Unnumbered destination; never included in the progression registry.
local Waiting = {}
Waiting.profile = {
    id = 0, name = "Waiting", chapter = "Celestial Ruins", mechanic = "Walk",
    radius = 85, height = 55, yaw = 65, fov = 55,
    hint = "All available paths explored. Replay a level from the level menu.", optionalHint = true,
}
function Waiting.create(parent)
    local room = Instance.new("Model")
    room.Name = "SharedStage0"
    room:SetAttribute("ParallaxWaitingPlatform", true)
    room:SetAttribute("ParallaxLevelId", 0)
    local origin = Vector3.new(-720, 0, 0)
    local function part(name, size, position, color, solid)
        local p = Instance.new("Part")
        p.Name, p.Size, p.Position = name, size, origin + position
        p.Anchored, p.Material, p.Color = true, Enum.Material.Sandstone, color
        p.CanCollide, p.CanQuery, p.CanTouch = solid, solid, false
        p.Parent = room
        return p
    end
    part("Platform", Vector3.new(88, 5, 88), Vector3.new(0,-2.5,0), Color3.fromRGB(232,221,189), true)
    part("AzureCenter", Vector3.new(44,.08,44), Vector3.new(0,.04,0), Color3.fromRGB(51,113,168), false)
    for _, name in {"StartPad", "CameraFocus"} do
        local p = part(name, Vector3.one, Vector3.new(0, name == "StartPad" and .3 or 4,0), Color3.new(), false)
        p.Transparency = 1
    end
    for _, x in {-43,43} do
        part("SafetyRim",Vector3.new(2,3,88),Vector3.new(x,1.5,0),Color3.fromRGB(198,158,103),true)
        part("SafetyRim",Vector3.new(84,3,2),Vector3.new(0,1.5,x),Color3.fromRGB(198,158,103),true)
    end
    room.Parent = parent
    return room
end
return Waiting
