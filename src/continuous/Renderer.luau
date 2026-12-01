local Skins = require(script.Parent.Skins)
local Input = game:GetService("UserInputService")
local Renderer = {}
Renderer.__index = Renderer

function Renderer.new(parent, id, appearance)
    local skin = appearance or Skins.definitions[id] or Skins.definitions[Skins.defaultId]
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
    -- The official artwork's blue body, pearl highlights and cyan tilted orbit.
    -- All visual geometry remains noninteractive; input still uses the same grip.
    part(Vector3.one*0.065,CFrame.new(0,0,1.01),Color3.new(0.85,0.95,1),true)
    if skin.bands then
        for index, color in skin.bands do
            local tilt = CFrame.Angles(0, 0, math.rad(-32))
            local y = (index - 3) * 0.12
            local r = math.sqrt(1 - y * y) + 0.005
            for step = 1, 32 do
                local a, b = (step - 1) * math.pi / 16, step * math.pi / 16
                local from = tilt * Vector3.new(math.cos(a)*r, y, math.sin(a)*r)
                local to = tilt * Vector3.new(math.cos(b)*r, y, math.sin(b)*r)
                part(Vector3.new(0.027, 0.09, (to - from).Magnitude + 0.008),
                    CFrame.lookAt((from + to) / 2, to), color, false)
            end
        end
    end
    if skin.ringColor then
        for orbit=1,(skin.twinOrbit and 2 or 1)do
        local tilt = CFrame.Angles(0, 0, (skin.ringTilt or 0)*(orbit==2 and -1 or 1)) * CFrame.Angles(math.rad(orbit==2 and -40 or 68), 0, 0)
        local radius = skin.ringRadius or 1.12
        local previous = tilt * Vector3.new(radius, 0, 0)
        for i = 1, 64 do
            local angle = i * math.pi / 32
            local point = tilt * Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, 0)
            local segment = part(Vector3.new(0.075, 0.075, (point-previous).Magnitude + 0.012),
                CFrame.lookAt((point+previous)/2,point), skin.ringColor, false)
            segment.Material = skin.twinOrbit and Enum.Material.Metal or Enum.Material.Neon
            previous = point
        end
        end
    end
    local rim=Instance.new("Frame")
    rim.Name,rim.AnchorPoint,rim.Position="RollRim",Vector2.one/2,UDim2.fromScale(0.5,0.5)
    rim.Size,rim.BackgroundTransparency,rim.Parent=UDim2.fromScale(0.7,0.7),1,parent
    local corner=Instance.new("UICorner");corner.CornerRadius,corner.Parent=UDim.new(0.5,0),rim
    local stroke=Instance.new("UIStroke")
    stroke.Color,stroke.Thickness,stroke.Transparency,stroke.Parent=skin.guides,1,0.86,rim
    return setmetatable({model=model,viewport=viewport,rim=rim,stroke=stroke,parent=parent},Renderer)
end

function Renderer:paint(frame,dragging,freeGrab)
    self.model:PivotTo(frame)
    local pointer=Input:GetMouseLocation()-game:GetService("GuiService"):GetGuiInset()
    local p=(pointer-self.parent.AbsolutePosition-self.parent.AbsoluteSize/2)/(self.parent.AbsoluteSize.X/2)
    local hover=p.Magnitude<=0.84 and p.Magnitude>=0.7
    local mode=if dragging then (freeGrab and "Rim" or "Center") elseif hover then "Rim" else "Idle"
    self.stroke.Transparency=if mode=="Rim" then 0.32 elseif mode=="Center" then 0.72 else 0.86
    self.parent:SetAttribute("SphereGripMode",mode)
end
function Renderer:destroy() self.viewport:Destroy();self.rim:Destroy() end
return Renderer
