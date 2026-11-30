-- One client controller; no remotes, physics, shared animation or completion timers.
local RunService=game:GetService("RunService")
local Distance=require(script.Parent.ParallaxVisualDistance)
local Effects={}
Effects.__index=Effects
local GOLD=Color3.fromRGB(255,183,52)
local function emitter(parent)
    local e=Instance.new("ParticleEmitter")
    e.Name="GatewayMotes";e.Texture="rbxasset://textures/particles/sparkles_main.dds"
    e.Color=ColorSequence.new(GOLD,Color3.fromRGB(255,255,244));e.LightEmission=.4;e.LightInfluence=0
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.32),NumberSequenceKeypoint.new(.5,.6),NumberSequenceKeypoint.new(1,0)})
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.15,.08),NumberSequenceKeypoint.new(.8,.15),NumberSequenceKeypoint.new(1,1)})
    e.Lifetime=NumberRange.new(2,3);e.Speed=NumberRange.new(.4,1.1);e.Drag=.4
    e.SpreadAngle=Vector2.new(25,25);e.Rate=3;e.Rotation=NumberRange.new(0,360);e.RotSpeed=NumberRange.new(-12,12)
    e.Parent=parent
    return e
end
local function ring(parent,name)
    local nodes={}
    for i=0,24 do
        local a=Instance.new("Attachment");a.Name=name..i;a.Parent=parent;nodes[i+1]=a
        if i>0 then
            local beam=Instance.new("Beam")
            beam.Name=name;beam.Attachment0=nodes[i];beam.Attachment1=a
            beam.Color=ColorSequence.new(GOLD);beam.LightEmission=.6;beam.LightInfluence=0
            beam.Width0=.065;beam.Width1=.065;beam.FaceCamera=true
            beam.Transparency=NumberSequence.new(.28);beam.Parent=a
        end
    end
    return nodes
end
local function positionRing(nodes,radius,y,z,scale)
    for i,a in nodes do local t=(i-1)*math.pi/12;a.Position=Vector3.new(math.cos(t)*radius,y,z+math.sin(t)*radius)*(scale or 1) end
end
function Effects.new(presentation,rooms)
    local self=setmetatable({presentation=presentation,rooms=rooms,states={},elapsed=0,clock=0},Effects)
    self.connection=RunService.Heartbeat:Connect(function(dt) self:step(dt) end)
    return self
end
function Effects:attach(model)
    local scale=model:GetScale() -- Canonical architecture also serves grand social entrances.
    local origin=model.PrimaryPart
    if not origin or not model:FindFirstChild("FloatingDiamond") or not model:FindFirstChild("EnergyField") then return end
    local folder=Instance.new("Folder");folder.Name="GatewayLocalFX";folder.Parent=model
    local anchor=Instance.new("Attachment");anchor.Name="MoteSource";anchor.Position=Vector3.new(0,5,0)*scale;anchor.Parent=origin
    local motes=emitter(anchor)
    local ambience=Instance.new("Sound")
    ambience.Name="GatewayAmbience";ambience.SoundId="rbxassetid://9063726568"
    ambience.Looped=true;ambience.Volume=0;ambience.RollOffMinDistance=5;ambience.RollOffMaxDistance=42;ambience.Parent=origin
    local state={scale=scale,model=model,origin=origin,folder=folder,anchor=anchor,motes=motes,ambience=ambience,ribbons={},accents={},aura=ring(origin,"Aura"),burst=ring(origin,"CompletionRing"),halo=ring(origin,"GroundHalo")}
    for _,a in state.halo do for _,b in a:GetChildren() do b.Width0=.65;b.Width1=.65;b.Transparency=NumberSequence.new(.86) end end
    for i=0,10 do
        local angle=i*math.pi/10
        local a=Instance.new("Attachment");a.Name="OpeningSparkles"
        a.Position=Vector3.new(math.cos(angle)*5.8,7.3+math.sin(angle)*5.8,-1.6)*scale;a.Parent=origin
        local e=emitter(a);e.Rate=1.2;e.Speed=NumberRange.new(.35,.8)
        table.insert(state.accents,{attachment=a,emitter=e})
    end
    for _,x in {-5.7,5.7} do
        local a=Instance.new("Attachment");a.Name="ColumnSparkles";a.Position=Vector3.new(x,2,-1.6)*scale;a.Parent=origin
        local e=emitter(a);e.Rate=2;table.insert(state.accents,{attachment=a,emitter=e})
    end
    local a=Instance.new("Attachment");a.Name="ArchIllumination";a.Position=Vector3.new(0,8,-.8)*scale;a.Parent=origin
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,221,153);light.Range=13;light.Brightness=.6;light.Shadows=false;light.Parent=a
    state.archLight=light;state.lightAnchor=a
    local outward=emitter(anchor);outward.Name="OutwardSparks";outward.Rate=0;outward.EmissionDirection=Enum.NormalId.Front;outward.Speed=NumberRange.new(1,2);outward.SpreadAngle=Vector2.new(50,50);state.outward=outward
    for _,a in state.burst do for _,b in a:GetChildren() do b.Enabled=false end end
    for ribbon=1,3 do
        local nodes={}
        for i=0,24 do
            local a=Instance.new("Attachment");a.Name="RibbonNode";a.Parent=origin;table.insert(nodes,a)
            if i>0 then
                local beam=Instance.new("Beam");beam.Name="EnergyRibbon";beam.Attachment0=nodes[i];beam.Attachment1=a
                beam.Width0=.09;beam.Width1=.09;beam.FaceCamera=true;beam.LightEmission=.1;beam.LightInfluence=0
                beam.Color=ColorSequence.new(Color3.fromRGB(232,153,39));beam.Transparency=NumberSequence.new(.22);beam.Parent=a
            end
        end
        table.insert(state.ribbons,nodes)
    end
    for _,v in state.accents do
        local glow=Instance.new("ParticleEmitter");glow.Name="SoftEdgeGlow"
        glow.Texture="rbxasset://textures/particles/forcefield_glow_main.dds";glow.LightEmission=1;glow.LightInfluence=0
        glow.Color=ColorSequence.new(Color3.fromRGB(255,220,133));glow.Size=NumberSequence.new(2)
        glow.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.88),NumberSequenceKeypoint.new(1,1)})
        glow.Lifetime=NumberRange.new(2.5);glow.Speed=NumberRange.new(0);glow.Rate=.6;glow.Parent=v.attachment;v.glow=glow
    end
    self.states[model]=state
    return state
end
function Effects:step(dt)
    self.elapsed+=dt;self.clock+=dt
    if self.elapsed<1/30 then return end
    self.elapsed=0
    local camera=workspace.CurrentCamera;if not camera then return end
    for model,s in self.states do
        if not model:IsDescendantOf(self.rooms) then
            s.ambience:Destroy();s.anchor:Destroy();s.folder:Destroy();s.lightAnchor:Destroy()
            for _,v in s.accents do v.attachment:Destroy() end
            for _,list in {s.aura,s.burst,s.halo} do for _,a in list do a:Destroy() end end
            for _,list in s.ribbons do for _,a in list do a:Destroy() end end
            self.states[model]=nil
        end
    end
    -- Discovery is throttled separately from animation and tolerates room replacement.
    if not self.scanAt or self.clock>self.scanAt then
        self.scanAt=self.clock+.5
        for _,room in self.rooms:GetChildren() do
            local model=room:FindFirstChild("ParallaxGateway")
            if model and not self.states[model] then self:attach(model) end
        end
    end
    local p=self.presentation
    for model,s in self.states do
        local physicalDistance=(camera.CFrame.Position-s.origin.Position).Magnitude
        local distance=Distance.fromCamera(camera,s.origin.Position)
        local near=distance<110
        local moving=near and not p.reduceMotion and p.quality>1
        s.motes.Enabled=moving and distance<65
        s.motes.Rate=p.quality==3 and 6 or 3
        for _,v in s.accents do v.emitter.Enabled=moving and distance<65;v.emitter.Rate=p.quality==3 and 2 or 1.2;v.glow.Enabled=moving and distance<65 end
        if moving and distance<65 and self.clock>(s.nextOutward or 0) then
            s.outward:Emit(p.quality==3 and 4 or 2);s.nextOutward=self.clock+3.5
        end
        s.ambience.Volume=physicalDistance<42 and p.volume*.09 or 0
        if s.ambience.Volume>0 then if not s.ambience.Playing then s.ambience:Play() end
        elseif s.ambience.Playing then s.ambience:Stop() end
        if s.near~=near or s.quality~=p.quality then
            for _,list in s.ribbons do for _,a in list do for _,b in a:GetChildren() do b.Enabled=near end end end
            for _,a in s.aura do for _,b in a:GetChildren() do b.Enabled=near end end
            s.origin.FrameGlow.Enabled=near and p.quality>1
            s.archLight.Enabled=near and p.quality>1
            for _,a in s.halo do for _,b in a:GetChildren() do b.Enabled=near end end
        end
        s.near=near;s.quality=p.quality
        if near then
            local t=moving and self.clock or 0
            model.FloatingDiamond.CFrame=s.origin.CFrame*CFrame.new(Vector3.new(0,8.5+math.sin(t*.8)*.2,-.1)*s.scale)*CFrame.Angles(0,t*.22,math.pi/4)
            s.archLight.Brightness=.6+math.sin(t*.6)*.08
            s.origin.FrameGlow.Brightness=.5+math.sin(t*.7)*.07
            positionRing(s.aura,4.8+math.sin(t*.7)*.09,.16,-1.5,s.scale)
            positionRing(s.halo,4.8+math.sin(t*.7)*.09,.15,-1.5,s.scale)
            for r,list in s.ribbons do
                for i,a in list do
                    local u=(i-1)/24;local angle=u*math.pi*2+r*math.pi*2/3+t*.18
                    a.Position=Vector3.new(math.sin(angle)*3.6*math.sin(u*math.pi),.5+u*9.5,-.9+math.cos(angle)*.18)*s.scale
                end
            end
        end
        if s.completedAt then
            local u=(self.clock-s.completedAt)/.75
            if u>=1 then s.completedAt=nil end
            positionRing(s.burst,1+math.min(u,1)*6,.2,-1.5,s.scale)
            for _,a in s.burst do for _,b in a:GetChildren() do b.Enabled=u<1;b.Transparency=NumberSequence.new(math.clamp(u,.15,1)) end end
        end
    end
end
function Effects:complete(goal)
    local model=goal and goal.Parent:FindFirstChild("ParallaxGateway")
    if not model then return end
    local s=self.states[model] or self:attach(model)
    if not s then return end
    if self.presentation.reduceMotion or self.presentation.quality==1 then return end
    s.completedAt=self.clock
    s.motes:Emit(self.presentation.quality==3 and 15 or 9)
end
function Effects:destroy()
    self.connection:Disconnect()
    for model,s in self.states do
        s.ambience:Destroy();s.anchor:Destroy();s.folder:Destroy();s.lightAnchor:Destroy()
            for _,v in s.accents do v.attachment:Destroy() end
        for _,list in {s.aura,s.burst,s.halo} do for _,a in list do a:Destroy() end end
        for _,list in s.ribbons do for _,a in list do a:Destroy() end end
    end
    table.clear(self.states)
end
return Effects
