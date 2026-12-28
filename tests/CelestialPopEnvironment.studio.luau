-- Isolated Edit QA: checks presentation entry/exit against the original implementation.
assert(game:GetService("RunService"):IsStudio())
return function(oldPresentation,room)
    local P=require(game.ReplicatedStorage.ParallaxPresentation)
    local level=require(game.ReplicatedStorage.ParallaxLevelRegistry)
    local function snapshot()
        local out={lighting={},effects={},horizon={}}
        for _,k in {"ClockTime","Brightness","Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom","ExposureCompensation","GlobalShadows","ShadowSoftness","EnvironmentDiffuseScale","EnvironmentSpecularScale","FogStart","FogEnd","FogColor"}do out.lighting[k]=game.Lighting[k]end
        for _,c in game.Lighting:GetChildren()do
            local keys=if c:IsA("Sky")then {"SkyboxBk","SkyboxDn","SkyboxFt","SkyboxLf","SkyboxRt","SkyboxUp","CelestialBodiesShown","StarCount"}
                elseif c:IsA("Atmosphere")then {"Density","Offset","Color","Decay","Haze","Glare"}
                elseif c:IsA("ColorCorrectionEffect")then {"TintColor","Brightness","Contrast","Saturation","Enabled"}
                elseif c:IsA("BloomEffect")then {"Intensity","Threshold","Size","Enabled"}
                elseif c:IsA("SunRaysEffect")then {"Intensity","Enabled"}else nil
            if keys then local row={};out.effects[c]=row;for _,k in keys do row[k]=c[k]end end
        end
        for _,p in workspace.ParallaxHorizon:GetDescendants()do if p:IsA("BasePart")then out.horizon[p]=p.LocalTransparencyModifier end end
        return out
    end
    local function equal(a,b)
        for k,v in a do if type(v)=="table" then assert(type(b[k])=="table");equal(v,b[k])else assert(v==b[k],"Restoration changed "..tostring(k))end end
        for k in b do assert(a[k]~=nil,"Unexpected property/instance")end
    end
    local initial=snapshot()
    local old=setmetatable({},oldPresentation)
    old:applyEnvironment(level[3].environment);local expected3=snapshot();old:applyEnvironment(nil)
    equal(initial,snapshot())
    local current=setmetatable({},P)
    -- Environment can locate this clone as if it had just replicated.
    local originalName,originalParent=room.Name,room.Parent
    room.Name="SharedStage1";room.Parent=workspace.ParallaxRooms
    for i=1,10 do
        current:applyEnvironment(level[1].environment)
        local deadline=os.clock()+8
        repeat task.wait(.05)until room:FindFirstChild("CelestialCraft")or os.clock()>deadline
        assert(game.Lighting:FindFirstChild("CelestialPopSky") and room:FindFirstChild("CelestialScenery"),"Missing local visuals")
        assert(#room.CelestialScenery:GetDescendants()>0)
        current:applyEnvironment(level[3].environment)
        equal(expected3,snapshot())
        assert(not room:FindFirstChild("CelestialScenery") and not game.Lighting:FindFirstChild("CelestialPopSky"),"Leaked visuals")
        current:applyEnvironment(nil);equal(initial,snapshot())
    end
    room.Name=originalName;room.Parent=originalParent
    local Environment=require(game.ReplicatedStorage.ParallaxCelestialPopEnvironment)
    local delayed=Instance.new("Model");delayed.Name="SharedStage1";delayed.Parent=workspace.ParallaxRooms
    local env=Environment.new();env:apply()
    assert(not delayed:FindFirstChild("CelestialScenery"),"Mounted without a marker")
    local focus=Instance.new("Part");focus.Name="CameraFocus";focus.Parent=delayed
    local deadline=os.clock()+8
    repeat task.wait(.05)until delayed:FindFirstChild("CelestialScenery")or os.clock()>deadline
    assert(delayed:FindFirstChild("CelestialScenery"),"Delayed marker did not mount")
    env:clear();delayed:Destroy();equal(initial,snapshot())
    local stale=Instance.new("Model");stale.Name="SharedStage1";stale.Parent=workspace.ParallaxRooms
    env:apply();env:clear()
    focus=Instance.new("Part");focus.Name="CameraFocus";focus.Parent=stale;task.wait()
    assert(not stale:FindFirstChild("CelestialScenery"),"Stale entry mounted after exit")
    stale:Destroy();equal(initial,snapshot())
    return {cycles=10,checks={"Original Level 3 environment unchanged","All lighting/effects restored exactly","Original Sky instance and texture/bodies settings restored","All global horizon fades restored","Local cloud/islet geometry removed on every exit","No duplicate sky or scenery across repeated entry","Room-before-marker replication mounts safely","Context exit cancels delayed marker work"}}
end
