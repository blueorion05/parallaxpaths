-- Client-local sky, fog and effects. Shared surface lighting is globally owned.
local Lighting=game:GetService("Lighting")
local LightingStandard=require(script.Parent.ParallaxLightingStandard)
local Environment={}
Environment.__index=Environment
local values={
    ClockTime=10.4,
    FogStart=1500,FogEnd=8000,FogColor=Color3.fromRGB(193,224,255),
}
function Environment.new()
    LightingStandard.start()
    return setmetatable({},Environment)
end
function Environment:clearRoom()
    local job=self.job
    if job then
        job.closed=true
        for _,link in job.links do link:Disconnect()end
        if job.hideOriginal then job.hideOriginal()end
        self.job=nil
    end
    if self.craft then self.craft.clear();self.craft=nil end
    if self.scenery then self.scenery:Destroy();self.scenery=nil end
end
function Environment:clear()
    local baseline=self.baseline
    if not baseline then return end
    self.baseline=nil -- Revoke asynchronous work before restoring any sources.
    if self.roomAdded then self.roomAdded:Disconnect();self.roomAdded=nil end
    self:clearRoom()
    if self.hideHorizon then self.hideHorizon();self.hideHorizon=nil end
    self.sky:Destroy();self.sky=nil
    for _,sky in self.skies do if sky.instance then sky.instance.Parent=sky.parent end end
    for key,value in baseline do Lighting[key]=value end
    for instance,properties in self.effects do
        if instance.Parent then for key,value in properties do instance[key]=value end end
    end
    self.effects,self.skies,self.horizon=nil,nil,nil
end
function Environment:apply(room, layout)
    local turning=layout=="TurningGate"
    local Turning=if turning then require(script.Parent.ParallaxTurningGateStyle)else nil
    local descent=layout=="CelestialDescent"
    local Descent=if descent then require(script.Parent.ParallaxCelestialDescentStyle)else nil
    local rising=layout=="RisingPath"
    local ring=layout=="CelestialRing"
    local aqueduct=layout=="BrokenAqueduct"
    local observatory=layout=="SealedObservatory"
    local Observatory=if observatory then require(script.Parent.ParallaxSealedObservatoryStyle)else nil
    local Aqueduct=if aqueduct then require(script.Parent.ParallaxBrokenAqueductStyle)else nil
    local Ring=if ring then require(script.Parent.ParallaxCelestialRingStyle)else nil
    local roomName=if turning then "SharedStage7"elseif descent then "SharedStage6"elseif observatory then "SharedStage5"elseif aqueduct then "SharedStage4"elseif ring then "SharedStage3"elseif rising then "SharedStage2"else "SharedStage1"
    self:clear()
    self.baseline,self.effects,self.skies,self.horizon={},{},{},{}
    local Style=require(script.Parent.ParallaxCelestialPopStyle)
    self.hideHorizon=Style.hideSources(workspace,function(p)
        local horizon=workspace:FindFirstChild("ParallaxHorizon")
        return horizon~=nil and p:IsDescendantOf(horizon)
    end)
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
        if self.baseline~=generation or not found.Parent then return end
        if self.job and self.job.room==found and not self.job.closed then return end
        self:clearRoom()
        local job={room=found,links={},revision=0,craftDirty=true}
        self.job=job
        local function current()
            return self.baseline==generation and self.job==job and not job.closed and found.Parent~=nil
        end
        if rising or ring or aqueduct or observatory or descent or turning then
            job.hideOriginal=Style.hideSources(found,function(p)
                local decor=found:FindFirstChild("CelestialRuins")
                return decor~=nil and p:IsDescendantOf(decor) and
                    (p.Name:sub(1,7)=="Distant" or p.Name=="Cloudbank" or p.Name=="HangingVine" or p.Name=="VineLeaf")
            end)
        end
        local request
        request=function()
            if job.queued or job.building or not current()then return end
            job.queued=true
            task.defer(function()
                job.queued=false
                if not current()then return end
                local focus=found:FindFirstChild("CameraFocus")
                if not focus or not focus:IsA("BasePart")then return end
                job.building=true
                local revision=job.revision
                local function valid()return current() and job.revision==revision end
                local ok,issue=xpcall(function()
                    if not self.scenery then
                        local Scenery=require(script.Parent.ParallaxCelestialPopScenery)
                        local scenery=(if turning then Turning.scenery elseif descent then Descent.scenery elseif observatory then Observatory.scenery elseif aqueduct then Aqueduct.scenery elseif ring then Scenery.celestialRing elseif rising then Scenery.risingPath else Scenery.firstAlignment)(found,valid)
                        if not valid()then scenery:Destroy();return end
                        self.scenery=scenery
                    end
                    if job.craftDirty and self.craft then self.craft.clear();self.craft=nil end
                    local ready=if turning then Turning.ready elseif descent then Descent.ready elseif observatory then Observatory.ready elseif aqueduct then Aqueduct.ready elseif ring then Ring.ready elseif rising then Style.risingPathReady else Style.ready
                    if not ready(found)then return end
                    if not self.craft then
                        local craft=(if turning then Turning.craft elseif descent then Descent.craft elseif observatory then Observatory.craft elseif aqueduct then Aqueduct.craft elseif ring then Ring.craft elseif rising then Style.risingPathCraft else Style.craft)(found,valid)
                        if not valid()then craft.clear();return end
                        self.craft=craft;job.craftDirty=false
                    end
                end,debug.traceback)
                job.building=false
                if not ok and current()then found:SetAttribute("CelestialPresentationError",tostring(issue))end
                if current() and job.revision~=revision then request()end
            end)
        end
        local function sourceChanged(p)
            if p:IsA("BasePart") and not p:FindFirstAncestor("CelestialCraft") and not p:FindFirstAncestor("CelestialScenery")then
                job.revision+=1;job.craftDirty=true;request()
            end
        end
        table.insert(job.links,found.DescendantAdded:Connect(sourceChanged))
        table.insert(job.links,found.DescendantRemoving:Connect(sourceChanged))
        table.insert(job.links,found.AncestryChanged:Connect(function()if not found.Parent and self.job==job then self:clearRoom()end end))
        request()
    end
    local rooms=workspace:FindFirstChild("ParallaxRooms")
    room=room or (rooms and rooms:FindFirstChild(roomName))
    if rooms then
        self.roomAdded=rooms.ChildAdded:Connect(function(found)
            if found.Name==roomName then mount(found)end
        end)
    end
    if room then mount(room)end
end

return table.freeze(Environment)

