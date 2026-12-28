-- Client-local opt-in lighting. Every changed property/instance is restored on exit.
local Lighting=game:GetService("Lighting")
local Environment={}
Environment.__index=Environment
local values={
    Brightness=1.8, ClockTime=10.4, ExposureCompensation=-.10,
    Ambient=Color3.fromRGB(113,112,122), OutdoorAmbient=Color3.fromRGB(157,157,166),
    ColorShift_Top=Color3.fromRGB(18,11,3), ColorShift_Bottom=Color3.fromRGB(0,0,0),
    GlobalShadows=true, ShadowSoftness=.55,
    EnvironmentDiffuseScale=.35, EnvironmentSpecularScale=.42,
    FogStart=1500,FogEnd=8000,FogColor=Color3.fromRGB(193,224,255),
}
function Environment.new()
    return setmetatable({},Environment)
end
function Environment:clear()
    if not self.baseline then return end
    if self.roomAdded then self.roomAdded:Disconnect();self.roomAdded=nil end
    if self.focusAdded then self.focusAdded:Disconnect();self.focusAdded=nil end
    if self.scenery then self.scenery:Destroy();self.scenery=nil end
    if self.craft then self.craft.clear();self.craft=nil end
    self.sky:Destroy();self.sky=nil
    for _,sky in self.skies do if sky.instance then sky.instance.Parent=sky.parent end end
    for key,value in self.baseline do Lighting[key]=value end
    for instance,properties in self.effects do
        if instance.Parent then for key,value in properties do instance[key]=value end end
    end
    for part,value in self.horizon do if part.Parent then part.LocalTransparencyModifier=value end end
    self.baseline,self.effects,self.skies,self.horizon=nil,nil,nil,nil
end
function Environment:apply(room, layout)
    local rising=layout=="RisingPath"
    local roomName=if rising then "SharedStage2"else "SharedStage1"
    self:clear()
    self.baseline,self.effects,self.skies,self.horizon={},{},{},{}
    local horizon=workspace:FindFirstChild("ParallaxHorizon")
    if horizon then for _,part in horizon:GetDescendants()do if part:IsA("BasePart")then
        self.horizon[part]=part.LocalTransparencyModifier;part.LocalTransparencyModifier=1
    end end end
    for key,value in values do self.baseline[key]=Lighting[key];Lighting[key]=value end
    for _,instance in Lighting:GetChildren()do
        if instance:IsA("Sky") then
            table.insert(self.skies,{instance=instance,parent=instance.Parent});instance.Parent=nil
        elseif instance:IsA("Atmosphere") then
            local target={Density=.10,Offset=.12,Color=Color3.fromRGB(220,236,255),Decay=Color3.fromRGB(177,205,239),Haze=.35,Glare=0}
            local original={};self.effects[instance]=original
            for key,value in target do original[key]=instance[key];instance[key]=value end
        elseif instance:IsA("ColorCorrectionEffect") then
            local target={TintColor=Color3.new(1,1,1),Contrast=.045,Saturation=-.015,Brightness=0}
            local original={};self.effects[instance]=original
            for key,value in target do original[key]=instance[key];instance[key]=value end
        elseif instance:IsA("BloomEffect") then
            self.effects[instance]={Intensity=instance.Intensity,Threshold=instance.Threshold,Size=instance.Size}
            instance.Intensity,instance.Threshold,instance.Size=.055,2.7,12
        elseif instance:IsA("SunRaysEffect") then
            self.effects[instance]={Intensity=instance.Intensity};instance.Intensity=.015
        end
    end
    -- Engine-supplied six-face cloud sky, verified from a fresh Sky's defaults.
    local sky=Instance.new("Sky")
    sky.Name="CelestialPopSky";sky.CelestialBodiesShown=false;sky.StarCount=0
    sky.Parent=Lighting;self.sky=sky
    -- Rooms are only 360 studs apart. Keep the larger background client-local,
    -- so players in other levels can never see these clouds in their chamber.
    local generation=self.baseline
    local function mount(found)
        if self.focusAdded then self.focusAdded:Disconnect();self.focusAdded=nil end
        local function ready()
            if self.baseline~=generation or not found.Parent then return end
            local focus=found:FindFirstChild("CameraFocus")
            if not focus or not focus:IsA("BasePart") then return end
            local function construct()
                if self.baseline~=generation or not found.Parent then return end
                local Scenery=require(script.Parent.ParallaxCelestialPopScenery)
                local scenery=(if rising then Scenery.risingPath else Scenery.firstAlignment)(found)
                if self.baseline~=generation or not found.Parent then scenery:Destroy();return end
                self.scenery=scenery
                for _,name in (if rising then {"CelestialRuins","StartTerrace","RisingWall"}else {"CelestialRuins","StartTerrace","ExitTerrace"})do
                    if not found:WaitForChild(name,8)then return end
                end
                if self.baseline~=generation or not found.Parent then return end
                local Style=require(script.Parent.ParallaxCelestialPopStyle)
                local deadline=os.clock()+8
                local ready=if rising then Style.risingPathReady else Style.ready
                while not ready(found)do
                    if self.baseline~=generation or not found.Parent or os.clock()>deadline then return end
                    task.wait(.05)
                end
                local craft=(if rising then Style.risingPathCraft else Style.craft)(found)
                if self.baseline~=generation or not found.Parent then craft.clear();return end
                if self.craft then self.craft.clear()end
                self.craft=craft
            end
            -- Defer mesh authoring so state/input never waits on mesh creation.
            task.defer(construct)
            if self.roomAdded then self.roomAdded:Disconnect();self.roomAdded=nil end
            if self.focusAdded then self.focusAdded:Disconnect();self.focusAdded=nil end
        end
        -- A Model can replicate before its marker. Never throw or yield the
        -- production state handler, and cancel stale entry work on context exit.
        self.focusAdded=found.ChildAdded:Connect(function(child)
            if child.Name=="CameraFocus" then ready() end
        end)
        ready()
    end
    local rooms=workspace:FindFirstChild("ParallaxRooms")
    room=room or (rooms and rooms:FindFirstChild(roomName))
    if rooms then
        self.roomAdded=rooms.ChildAdded:Connect(function(found)
            if found.Name==roomName then mount(found) end
        end)
    end
    if room then mount(room) end
end
return table.freeze(Environment)
