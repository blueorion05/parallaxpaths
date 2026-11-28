local Coils = {}
local Assets = require(game:GetService("ReplicatedStorage").ParallaxUIAssets)
Coils.keys = { "Speed", "Jump", "Dual" }

local colors = {
    Speed = Color3.fromRGB(255, 154, 59),
    Jump = Color3.fromRGB(74, 222, 241),
    Dual = Color3.fromRGB(183, 143, 255),
}

local function create(key, backpack)
    local tool = Instance.new("Tool")
    tool.Name = key .. " Coil"
    tool.TextureId = Assets.slot(key .. "Coil").image
    tool.ToolTip = "Equip one coil for a gravity-aware boost. Coil effects do not stack."
    tool.CanBeDropped = false
    tool.Grip = CFrame.new(0, -0.3, 0)
    local handle = Instance.new("Part")
    handle.Name, handle.Size = "Handle", Vector3.new(0.48, 1.85, 0.48)
    handle.Color, handle.Material = Color3.fromRGB(31, 45, 68), Enum.Material.Metal
    handle.Massless, handle.CanCollide, handle.CanTouch, handle.CanQuery = true, false, false, false
    handle.Parent = tool
    local radius = 0.39
    for index = 0, 23 do
        local angle = index * math.pi / 4
        local a = Vector3.new(radius * math.cos(angle), -0.82 + index * 0.071, radius * math.sin(angle))
        local b = Vector3.new(radius * math.cos(angle + math.pi / 4), a.Y + 0.071, radius * math.sin(angle + math.pi / 4))
        local piece = Instance.new("Part")
        piece.Name, piece.Size = "Inlay", Vector3.new(0.14, 0.14, (b - a).Magnitude + 0.045)
        piece.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
        piece.Color, piece.Material = colors[key], Enum.Material.Neon
        piece.Massless, piece.CanCollide, piece.CanTouch, piece.CanQuery = true, false, false, false
        piece.CastShadow, piece.Parent = false, tool
        local weld = Instance.new("WeldConstraint")
        weld.Part0, weld.Part1, weld.Parent = handle, piece, piece
    end
    tool.Parent = backpack
    return tool
end

function Coils.reconcile(player, state, eligible, usable)
    local backpack = player:FindFirstChildOfClass("Backpack")
    local character = player.Character
    if not backpack or not character then return end
    local equipped
    for _, key in Coils.keys do
        local tool = state[key]
        local valid = tool and (tool.Parent == backpack or tool.Parent == character)
        if tool and (not valid or not eligible[key]) then
            tool:Destroy()
            state[key], tool = nil, nil
        end
        if eligible[key] and not tool then
            tool = create(key, backpack)
            state[key] = tool
        end
        if tool then
            tool.Enabled = usable
            if tool.Parent == character then
                if not usable or equipped then tool.Parent = backpack else equipped = key end
            end
        end
    end
    return equipped
end

return Coils
