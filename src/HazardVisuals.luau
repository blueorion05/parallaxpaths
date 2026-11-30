-- Reusable stationary corruption standard. Cosmetic geometry only; never hits.
local Run=game:GetService("RunService")
local Distance=require(script.Parent.ParallaxVisualDistance)
local Visuals={VERSION=1};Visuals.__index=Visuals
local molten=Color3.fromRGB(255,57,8)
local orange=Color3.fromRGB(255,111,15)
local hot=Color3.fromRGB(255,164,38)

function Visuals.build(room,hazard,frame)
    assert(hazard:GetAttribute("ParallaxHazard")==true and hazard.Anchored)
    frame=frame or hazard.CFrame*CFrame.new(0,hazard.Size.Y/2,0)
    local folder=room:FindFirstChild("HazardVisuals")
    if not folder then folder=Instance.new("Folder");folder.Name="HazardVisuals";folder.Parent=room end
    local old=folder:FindFirstChild(hazard.Name);if old then old:Destroy() end
    local model=Instance.new("Model");model.Name=hazard.Name
    model:SetAttribute("ParallaxHazardVisual",true);model:SetAttribute("HazardVisualVersion",Visuals.VERSION)
    local function part(name,size,cf,color,material)
        local p=Instance.new("Part");p.Name,p.Size,p.CFrame=name,size,frame*cf
        p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false
        p.Color,p.Material=color,material or Enum.Material.Neon
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.Parent=model;return p
    end
    local width,depth=hazard.Size.X,hazard.Size.Z
    local surface=part("MoltenSurface",Vector3.new(width,.06,depth),CFrame.new(0,.145,0),molten)
    model.PrimaryPart=surface
    -- Dark fractured crust leaves a broad, uninterrupted emissive fissure web.
    local cells=math.max(1,math.floor(width/2));local cell=width/cells
    for i=0,cells-1 do for _,sign in {-1,1} do
        local x=-width/2+cell*(i+.5)
        local angle=math.rad((i%3-1)*4)*sign
        part("CorruptedCrust",Vector3.new(cell*.76,.09,depth*.31),
            CFrame.new(x,.205,sign*depth*.25)*CFrame.Angles(0,angle,0),
            Color3.fromRGB(67+i%3*5,24+i%2*3,20),Enum.Material.Basalt)
    end end
    for _,sign in {-1,1} do
        part("LuminousBorder",Vector3.new(width,.1,.15),CFrame.new(0,.205,sign*(depth/2-.075)),orange)
        part("LuminousBorder",Vector3.new(.15,.1,depth),CFrame.new(sign*(width/2-.075),.205,0),orange)
    end
    local function crack(a,b,thickness)
        part("MoltenCrack",Vector3.new(thickness,.055,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),hot)
    end
    for i=0,cells-1 do
        local x=-width/2+cell*i
        local a=Vector3.new(x+.12,.266,-.16)
        local b=Vector3.new(x+cell*.54,.266,.18)
        crack(a,b,.13)
        crack(b,Vector3.new(math.min(width/2-.12,x+cell+.12),.266,-.16),.13)
        crack(b,Vector3.new(x+cell*.78,.266,(i%2==0 and -1 or 1)*depth*.42),.085)
    end
    local light=Instance.new("PointLight");light.Name="CorruptionGlow"
    light.Color=orange;light.Brightness=.7;light.Range=11;light.Shadows=false;light.Enabled=false;light.Parent=surface
    local embers=Instance.new("ParticleEmitter");embers.Name="CorruptionEmbers"
    embers.Texture="rbxasset://textures/particles/sparkles_main.dds"
    embers.Color=ColorSequence.new(orange,Color3.fromRGB(232,41,10))
    embers.LightEmission=1;embers.LightInfluence=0
    embers.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.22),NumberSequenceKeypoint.new(.6,.13),NumberSequenceKeypoint.new(1,0)})
    embers.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(.7,.3),NumberSequenceKeypoint.new(1,1)})
    embers.Lifetime=NumberRange.new(1.1,1.7);embers.Speed=NumberRange.new(1,2.2);embers.Drag=.5
    embers.EmissionDirection=Enum.NormalId.Top;embers.SpreadAngle=Vector2.new(18,18)
    embers.Rotation=NumberRange.new(0,360);embers.RotSpeed=NumberRange.new(-18,18)
    embers.Rate=6;embers.Enabled=false;embers.Parent=surface
    model.Parent=folder
    return model
end

function Visuals.new(preferences,rooms)
    local self=setmetatable({preferences=preferences,rooms=rooms,states={},clock=0,elapsed=0},Visuals)
    self.connection=Run.Heartbeat:Connect(function(dt)self:step(dt)end)
    return self
end
function Visuals:step(dt)
    self.clock+=dt;self.elapsed+=dt
    if self.elapsed<.1 then return end;self.elapsed=0
    local camera=workspace.CurrentCamera;if not camera then return end
    for model in self.states do if not model:IsDescendantOf(self.rooms) then self.states[model]=nil end end
    if not self.scanAt or self.clock>=self.scanAt then
        self.scanAt=self.clock+.5
        for _,room in self.rooms:GetChildren() do
            local folder=room:FindFirstChild("HazardVisuals")
            if folder then for _,model in folder:GetChildren() do
                if not self.states[model] and model:GetAttribute("ParallaxHazardVisual") and model.PrimaryPart then
                    local anchor=model.PrimaryPart
                    self.states[model]={anchor=anchor,embers=anchor.CorruptionEmbers,light=anchor.CorruptionGlow}
                end
            end end
        end
    end
    local p=self.preferences
    for _,s in self.states do
        local distance=Distance.fromCamera(camera,s.anchor.Position)
        local lightOn=p.quality>1 and distance<90
        local particlesOn=p.quality>1 and not p.reduceMotion and distance<70
        if s.light.Enabled~=lightOn then s.light.Enabled=lightOn end
        if s.embers.Enabled~=particlesOn then s.embers.Enabled=particlesOn end
        local rate=p.quality==3 and 8 or 6
        if s.embers.Rate~=rate then s.embers.Rate=rate end
    end
end
function Visuals:destroy()
    if self.connection then self.connection:Disconnect() end
    for _,s in self.states do
        if s.anchor.Parent then s.embers.Enabled=false;s.embers:Clear();s.light.Enabled=false end
    end
    self.states={}
end
return Visuals
