-- Unregistered neutral test area. ID zero is session context, never progression.
local Development = {}
Development.profile = {
    id = 0, name = "Mechanics", chapter = "Development", mechanic = "Walk",
    radius = math.sqrt(20 * 20 + 25 * 25), height = 15,
    yaw = math.deg(math.atan2(25, 20)), fov = 55,
    hint = "", optionalHint = true, development = true,
}

function Development.create(parent)
    local room = Instance.new("Model")
    room.Name = "SharedStage0"
    room:SetAttribute("ParallaxDevelopmentArea", true)
    room:SetAttribute("ParallaxLevelId", 0)
    local function part(name, size, pose)
        local p = Instance.new("Part")
        p.Name, p.Anchored, p.Size, p.CFrame = name, true, size, pose
        p.Color, p.Material = Color3.fromRGB(170, 178, 188), Enum.Material.SmoothPlastic
        p.Parent = room
        return p
    end
    -- Reuse the verified PP003 chamber dimensions and diagonal contact surface.
    part("Floor", Vector3.new(80, 2, 80), CFrame.new(0, -1, 0))
    part("Ceiling", Vector3.new(80, 2, 80), CFrame.new(0, 39, 0))
    part("East", Vector3.new(2, 40, 80), CFrame.new(39, 19, 0))
    part("West", Vector3.new(2, 40, 80), CFrame.new(-39, 19, 0))
    part("North", Vector3.new(80, 40, 2), CFrame.new(0, 19, -39))
    part("South", Vector3.new(80, 40, 2), CFrame.new(0, 19, 39))
    part("Slope", Vector3.new(18, 2, 20), CFrame.new(20, 6, 0) * CFrame.Angles(0, 0, math.rad(35)))
    local spawn = Instance.new("SpawnLocation")
    spawn.Name, spawn.Anchored, spawn.Neutral = "StartPad", true, true
    spawn.Transparency, spawn.CanCollide, spawn.CanTouch, spawn.CanQuery = 1, false, false, false
    spawn.Size, spawn.CFrame, spawn.Duration = Vector3.new(6, 1, 6), CFrame.new(0, 1, 0), 0
    spawn.Parent = room
    local focus = part("CameraFocus", Vector3.one, CFrame.new(0, 18, 0))
    focus.Transparency, focus.CanCollide, focus.CanTouch, focus.CanQuery = 1, false, false, false
    room.Parent = parent
    return room
end

return Development
