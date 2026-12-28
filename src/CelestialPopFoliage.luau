-- Reusable static hanging sprays. Every instance is cosmetic and nonqueryable.
local Palette = require(script.Parent.ParallaxCelestialPopPalette)
local Foliage = {}

local function part(parent, name, size, frame, color, shape)
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame = name, size, frame
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
    p.Material, p.Color = Enum.Material.SmoothPlastic, color
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Shape = shape or Enum.PartType.Block
    -- Tiny central veins need a ridge, not a full ellipsoid. Leaves, blossoms
    -- and curved stems retain their exact authored silhouettes and positions.
    if not shape and name~="LeafVein" then
        local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=p
    end
    p.Parent = parent
    return p
end

function Foliage.hanging(parent, frame, length, seed, flowers)
    local spray = Instance.new("Model")
    spray.Name = "HangingSpray"
    local function point(t)
        return Vector3.new(math.sin(t * math.pi * 1.3 + seed) * .9 - math.sin(seed) * .9,
            -t * length, .25 + math.sin(t * math.pi) * .45)
    end
    for i = 1, 7 do
        local a, b = frame * point((i-1)/7), frame * point(i/7)
        -- Cylinders' long axis is local X.
        part(spray, "CurvedStem", Vector3.new((b-a).Magnitude+.06, .16, .16),
            CFrame.lookAt((a+b)/2, b) * CFrame.Angles(0, math.pi/2, 0), Palette.stem, Enum.PartType.Cylinder)
    end
    for i = 0, 5 do
        local t = .06 + i * .16
        for _, side in {-1, 1} do
            local s = (1-t*.36) * (1 + .08 * math.sin(seed+i))
            local pose = frame * CFrame.new(point(t) + Vector3.new(side*.49*s, -.10, .13))
                * CFrame.Angles(math.rad(-22), side*.52, side*math.rad(-24))
            local color = if (i+seed)%3 == 0 then Palette.pale else Palette.leaf
            part(spray, "PlumpLeaf", Vector3.new(1.34, .36, 1.95)*s, pose, color)
            -- A restrained raised central vein catches directional light.
            part(spray, "LeafVein", Vector3.new(.035, .04, .96)*s,
                pose*CFrame.new(0, .145*s, 0), color:Lerp(Palette.ivory,.23))
        end
    end
    if flowers then
        local center = frame * CFrame.new(point(.38) + Vector3.new(.64,-.05,.48))
        for i=0,4 do
            local a=i*math.pi*2/5
            part(spray,"BlossomPetal",Vector3.new(.42,.19,.65),
                center*CFrame.Angles(0,a,0)*CFrame.new(0,0,.28),Palette.blossom)
        end
        part(spray,"BlossomHeart",Vector3.one*.24,center*CFrame.new(0,.12,0),Palette.gold)
    end
    spray.Parent = parent
    return spray
end

function Foliage.firstAlignment(room)
    local old = room:FindFirstChild("CelestialFoliage")
    if old then old:Destroy() end
    -- Retire only the original passive stick/leaf decoration.
    for _, p in room.CelestialRuins:GetChildren() do
        if p.Name == "HangingVine" or p.Name == "VineLeaf" then p:Destroy() end
    end
    local model = Instance.new("Model")
    model.Name = "CelestialFoliage"
    local basis = room.StartTerrace.CFrame * CFrame.new(0, 1.5, 25)
    for island, z in {-25,25} do
        for _, side in {-1,1} do
            for i=1,3 do
                local seed=island*7+i*3+(side+1)
                -- Outboard roots and leaves never enter the original solid envelope.
                local frame=basis*CFrame.new(side*12.25,-.8,z-7+i*4.2)*CFrame.Angles(0,side*math.pi/2,0)
                Foliage.hanging(model,frame,5.2+i*.65,seed,i==2)
            end
        end
    end
    model.Parent = room
    return model
end

return table.freeze(Foliage)
