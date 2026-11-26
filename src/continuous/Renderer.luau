local Skins = require(script.Parent.Skins)
local Renderer = {}
Renderer.__index = Renderer

function Renderer.new(parent, id)
    local skin = Skins.definitions[id] or Skins.definitions[Skins.defaultId]
    local viewport = Instance.new("ViewportFrame")
    viewport.Size, viewport.BackgroundTransparency = UDim2.fromScale(1,1), 1
    viewport.Ambient, viewport.LightColor = Color3.fromRGB(95,110,145), Color3.new(1,1,1)
    viewport.LightDirection = Vector3.new(-1,-1,-2)
    viewport.Parent = parent
    local camera = Instance.new("Camera")
    camera.CFrame, camera.FieldOfView = CFrame.new(0,0,6), 24
    camera.Parent, viewport.CurrentCamera = viewport, camera
    local model = Instance.new("Model")
    model.Parent = viewport
    local function part(size, cf, color, ball)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
        p.Size, p.CFrame, p.Color, p.Material = size, cf, color, skin.material
        if ball then p.Shape = Enum.PartType.Ball end
        p.Parent = model
        return p
    end
    model.PrimaryPart = part(Vector3.one*2, CFrame.identity, skin.color, true)
    local function ring(sample)
        local a = sample(0)
        for i=1,48 do
            local b = sample(i*math.pi/24)
            part(Vector3.new(0.012,0.012,(b-a).Magnitude+0.003), CFrame.lookAt((a+b)/2,b),skin.guides)
            a=b
        end
    end
    for _, latitude in {-0.6,0,0.6} do
        ring(function(t) return Vector3.new(math.cos(t)*math.cos(latitude),math.sin(latitude),math.sin(t)*math.cos(latitude))*1.006 end)
    end
    for i=0,2 do
        local turn = CFrame.fromAxisAngle(Vector3.yAxis,i*math.pi/3)
        ring(function(t) return turn*Vector3.new(math.cos(t),math.sin(t),0)*1.006 end)
    end
    part(Vector3.one*0.09,CFrame.new(0,0,1.01),Color3.new(0.85,0.95,1),true)
    return setmetatable({model=model,viewport=viewport},Renderer)
end

function Renderer:paint(frame) self.model:PivotTo(frame) end
function Renderer:destroy() self.viewport:Destroy() end
return Renderer
