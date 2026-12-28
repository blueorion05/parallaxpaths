local Skins = require(script.Parent.Skins)
local Hit=require(game.ReplicatedStorage.ParallaxGravityNavigator)
local Input = game:GetService("UserInputService")
local Gui = game:GetService("GuiService")
local Toon=require(script.Parent.ToonSphere)
local Player=game:GetService("Players").LocalPlayer
local Renderer = {}
Renderer.__index = Renderer
local white = Color3.new(1,1,1)
local gripLight = Color3.fromRGB(225,245,255)

function Renderer.new(parent, id, appearance)
    local skin = appearance or Skins.definitions[id] or Skins.definitions[Skins.defaultId]
    local blue=not appearance and (id==Skins.defaultId or not Skins.definitions[id])
    local viewport = Instance.new("ViewportFrame")
    viewport.Size, viewport.BackgroundTransparency = UDim2.fromScale(1,1), 1
    viewport.Active, viewport.Selectable = false, false
    viewport.Ambient, viewport.LightColor = blue and Color3.fromRGB(120,140,180)or Color3.fromRGB(95,110,145), Color3.new(1,1,1)
    viewport.LightDirection = Vector3.new(-1,-1,-2)
    viewport.Parent = parent
    local camera = Instance.new("Camera")
    camera.CFrame, camera.FieldOfView = CFrame.new(0,0,6), 24
    camera.Parent, viewport.CurrentCamera = viewport, camera
    local model = Instance.new("Model")
    model.Name="RotatingBodyAndOrbits"
    model.Parent = viewport
    local independent=Instance.new("Model");independent.Name="ViewRelativeEffects";independent.Parent=viewport
    local function part(size, cf, color, ball)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
        p.Size, p.CFrame, p.Color, p.Material = size, cf, color, skin.material
        if ball then p.Shape = Enum.PartType.Ball end
        p.Parent = model
        return p
    end
    local sculpted,meshError
    if skin.visual then sculpted,meshError=Toon.mount(model,skin.visual,independent)end
    if sculpted then
        model.PrimaryPart=sculpted.parts.ToonBody
        viewport.Ambient,viewport.LightColor=Color3.fromRGB(180,180,200),Color3.fromRGB(100,100,110)
    else
        model.PrimaryPart=part(Vector3.one*2,CFrame.identity,skin.color,true)
    end
    local presentation=skin.visual and Toon.presentation(skin.visual)
    if presentation then
        camera.CFrame=CFrame.new(0,0,presentation.distance)
        local scale=presentation.viewportScale or 1
        viewport.Size=UDim2.fromScale(scale,scale)
        viewport.Position=UDim2.fromScale((1-scale)/2,(1-scale)/2)
        camera.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(12))*scale))
        viewport.Ambient,viewport.LightColor,viewport.LightDirection=presentation.ambient,presentation.light,presentation.direction
        if not sculpted then Toon.fallback(independent,skin.visual)end
        if not sculpted and presentation.encapsulated then model.PrimaryPart.Transparency=.90 end
    end
    parent:SetAttribute("SphereMeshFallback",meshError)
    if skin.bands and not sculpted then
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
    if skin.ringColor and not sculpted and not (presentation and presentation.encapsulated) then
        local segments = presentation and 24 or 64
        for orbit=1,(skin.twinOrbit and 2 or 1)do
        local tilt = CFrame.Angles(0, 0, (skin.ringTilt or 0)*(orbit==2 and -1 or 1)) * CFrame.Angles(math.rad(orbit==2 and -40 or 68), 0, 0)
        local radius = skin.ringRadius or 1.12
        local previous = tilt * Vector3.new(radius, 0, 0)
        for i = 1, segments do
            local angle = i * (2 * math.pi / segments)
            local point = tilt * Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, 0)
            local segment = part(Vector3.new(0.075, 0.075, (point-previous).Magnitude + 0.012),
                CFrame.lookAt((point+previous)/2,point), blue and skin.ringColor:Lerp((point.Z+previous.Z)>0 and Color3.new(1,1,1)or Color3.fromRGB(25,94,185),.22)or skin.ringColor, false)
            segment.Material = (blue or presentation)and Enum.Material.SmoothPlastic or (skin.twinOrbit and Enum.Material.Metal or Enum.Material.Neon)
            previous = point
        end
        end
    end
    local rim=Instance.new("Frame")
    rim.Name,rim.AnchorPoint,rim.Position="RollRim",Vector2.one/2,UDim2.fromScale(0.5,0.5)
    rim.Size,rim.BackgroundTransparency,rim.Parent=UDim2.fromScale(.84,.84),1,parent
    local corner=Instance.new("UICorner");corner.CornerRadius,corner.Parent=UDim.new(0.5,0),rim
    local stroke=Instance.new("UIStroke")
    stroke.Color,stroke.Thickness,stroke.Transparency,stroke.Parent=skin.visual=="RoyalAmethyst" and Color3.fromRGB(130,235,255)or skin.guides,1.5,1,rim
    model.WorldPivot=CFrame.identity
    return setmetatable({sculpted=sculpted,presentation=presentation,blue=blue,ambient=viewport.Ambient,
        degraded=(skin.visual=="Singularity" or skin.visual=="Jade" or skin.visual=="Prismatic" or skin.visual=="Frostbite" or skin.visual=="Magma" or skin.visual=="Aurora" or skin.visual=="OceanHeart") and not sculpted,loadError=meshError,
        activeAmbient=viewport.Ambient:Lerp(white,.14),model=model,viewport=viewport,rim=rim,stroke=stroke,parent=parent,independent=independent},Renderer)
end

function Renderer:paint(frame,dragging,freeGrab,enabled)
    if self.paintedFrame~=frame then
        self.model:PivotTo(frame)
        self.paintedFrame=frame
    end
    local hover
    if not dragging and enabled~=false and Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse then
        local size=self.parent.AbsoluteSize
        if size.X>0 then
            local pointer=Input:GetMouseLocation()-Gui:GetGuiInset()
            hover=Hit.classify((pointer-self.parent.AbsolutePosition-size/2)/(size.X/2),false)
        end
    end
    local mode=if dragging then (freeGrab and "Rim"or "Center")elseif hover then hover else "Idle"
    if self.mode~=mode or self.dragging~=dragging then
        self.stroke.Transparency=mode=="Rim" and (dragging and .12 or .3) or 1
        self.stroke.Thickness=dragging and 2 or 1.5
        if not self.presentation then self.viewport.LightColor=mode=="Center" and gripLight or white end
        self.viewport.Ambient=mode=="Center" and self.activeAmbient or self.ambient
        self.parent:SetAttribute("SphereGripMode",mode)
        self.mode,self.dragging=mode,dragging
    end
    if self.sculpted then
        local quality=self.quality or (Player and Player:GetAttribute("ParallaxSphereEffectsQuality")) or 2
        local reduced=self.reduceMotion
        if reduced==nil then reduced=Player and Player:GetAttribute("ParallaxJoinReduceMotion")==true end
        Toon.animate(self.sculpted,frame,os.clock(),quality,reduced)
    end
end
function Renderer:destroy()
    if self.destroyed then return end
    self.destroyed=true
    if self.sculpted then Toon.release(self.sculpted)end
    self.viewport:Destroy();self.rim:Destroy()
end
return Renderer
