-- Walk-in role stations. Containment is server state, never glass collision.
local Pods={}
function Pods.build(room,definition)
    definition=definition or {id="NexusA"}
    local name=definition.id=="NexusA" and "DuoStaging" or "DuoStaging_"..definition.id
    local old=room:FindFirstChild(name);if old then return old end
    local model=Instance.new("Model");model.Name=name;model:SetAttribute("DuoPairId",definition.id)
    local origin=definition.frame or CFrame.new(require(script.Parent.ParallaxCelestialNexus).ORIGIN)*CFrame.new(49,0,26)
    local gold=Color3.fromRGB(222,173,65);local ivory=Color3.fromRGB(232,221,199);local navy=Color3.fromRGB(18,43,65)
    local function part(parent,name,size,cf,color,solid)
        local p=Instance.new("Part");p.Name,p.Size,p.CFrame=name,size,origin*cf
        p.Anchored=true;p.CanCollide,p.CanQuery,p.CanTouch=solid==true,solid==true,false
        p.Color=color;p.Material=Enum.Material.Limestone;p.CastShadow=solid==true;p.Parent=parent;return p
    end
    local signs=require(script.Parent.ParallaxNexusSignage)
    part(model,"StagingInlay",Vector3.new(29,.04,21),CFrame.new(0,.035,0),navy,false)
    signs.build(model,origin*CFrame.new(0,11,6)*CFrame.Angles(0,math.pi,0),"DuoWelcome","TWIN PATHS","WALK IN TO JOIN · TWO ROLES · ONE PATH","Star",Vector2.new(24,4))
    for i,role in {"Pilot","Pathfinder"} do
        local x=i==1 and -7 or 7;local cyan=i==1 and Color3.fromRGB(90,207,236) or gold
        local pod=Instance.new("Model");pod.Name=role;pod.Parent=model
        local base=part(pod,"Occupancy",Vector3.new(9,.12,9),CFrame.new(x,.12,0),cyan,false)
        base:SetAttribute("DuoPod",role)
        local apron=part(pod,"ExitApron",Vector3.new(7,.05,4),CFrame.new(x,.08,-9),ivory,false)
        local energy=part(pod,"ContainmentField",Vector3.new(8.7,8.5,8.7),CFrame.new(x,4.4,0),cyan,false)
        energy.Material=Enum.Material.Glass;energy.Transparency=.94
        local light=Instance.new("PointLight");light.Name="DuoAccentLight";light.Color=cyan;light.Range=14;light.Brightness=.35;light.Shadows=false;light.Enabled=false;light.Parent=base
        for _,side in {-1,1} do
            part(pod,"SandstonePillar",Vector3.new(.7,8,.7),CFrame.new(x+side*4.8,4,4.8),ivory,true)
            part(pod,"GoldBand",Vector3.new(.8,.18,.8),CFrame.new(x+side*4.8,7.3,4.8),gold,false)
        end
        signs.build(pod,origin*CFrame.new(x,8.4,4.7)*CFrame.Angles(0,math.pi,0),"RoleSign",role=="Pilot" and "SPHERE PILOT" or "PATHFINDER",
            role=="Pilot" and "Controls perspective and gravity" or "Controls movement and jumping",role=="Pilot" and "Star" or "Portal",Vector2.new(12,3.2))
        local anchor=part(pod,"Symbol",Vector3.new(2,.05,2),CFrame.new(x,.22,0)*CFrame.Angles(0,math.pi/4,0),cyan,false)
        if role=="Pilot" then
            local orbit=Instance.new("Model");orbit.Name="OrbitMotif";orbit.Parent=pod
            for j=0,15 do
                local a=j*math.pi/8;local b=(j+1)*math.pi/8
                local p1=Vector3.new(x+math.cos(a)*2.5,.24,math.sin(a)*2.5)
                local p2=Vector3.new(x+math.cos(b)*2.5,.24,math.sin(b)*2.5)
                part(orbit,"Orbit",Vector3.new(.12,.06,(p2-p1).Magnitude),CFrame.lookAt((p1+p2)/2,p2),cyan,false)
            end
            orbit.WorldPivot=origin*CFrame.new(x,.24,0)
            orbit:SetAttribute("DuoOrbitBase",orbit.WorldPivot)
        else
            anchor.Transparency=1
            for _,s in {-1,1} do part(pod,"Footstep",Vector3.new(.8,.06,1.9),CFrame.new(x+s*.9,.24,s*.7)*CFrame.Angles(0,s*.15,0),cyan,false) end
        end
        local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(150,28);gui.StudsOffset=Vector3.new(0,3,0);gui.MaxDistance=40;gui.Parent=base
        local text=Instance.new("TextLabel");text.Name="Status";text.Size=UDim2.fromScale(1,1);text.BackgroundColor3=navy
        text.TextColor3=cyan;text.Font=Enum.Font.GothamBold;text.TextSize=14;text.Text="Available";text.Parent=gui
    end
    model.Parent=room;return model
end
return Pods
