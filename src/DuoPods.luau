local Theme=require(game:GetService("ReplicatedStorage").ParallaxTheme)
-- Faceted walk-in chambers; glass is architecture, reservation is server-owned.
local Pop=require(script.Parent.ParallaxNexusPalette)
local Pods={}
function Pods.camera(pod)
    -- Local -Z is the authored entrance, independent of incoming personal gravity.
    local frame=pod.CFrame
    local aim=frame:PointToWorldSpace(Vector3.new(0,7.2,0))
    return CFrame.lookAt(frame:PointToWorldSpace(Vector3.new(0,8.2,-22)),aim,frame.UpVector),aim,55
end
function Pods.build(room,definition)
    definition=definition or {id="NexusA"}
    local name=definition.id=="NexusA" and "DuoStaging" or "DuoStaging_"..definition.id
    if room:FindFirstChild(name)then return room[name]end
    local model=Instance.new("Model");model.Name=name;model:SetAttribute("DuoPairId",definition.id)
    local origin=definition.frame or CFrame.new(require(script.Parent.ParallaxCelestialNexus).ORIGIN)*CFrame.new(49,0,26)
    local stone=Pop.cream;local ivory=Pop.ivory
    local gold=Pop.gold;local navy=Pop.royal
    local function part(parent,name,size,cf,color,solid,material)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=origin*cf;p.Anchored=true
        p.CanCollide,p.CanQuery,p.CanTouch=solid==true,solid==true,false;p.Material=material or Enum.Material.SmoothPlastic
        p.Color=color;p.CastShadow=solid==true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
    end
    local function disc(parent,name,diameter,height,y,x,color,solid,material)
        local p=part(parent,name,Vector3.new(height,diameter,diameter),CFrame.new(x,y,0)*CFrame.Angles(0,0,math.pi/2),color,solid,material)
        p.Shape=Enum.PartType.Cylinder;return p
    end
    local signs=require(script.Parent.ParallaxNexusSignage)
    for i,role in {"Pilot","Pathfinder"}do
        local x=i==1 and -7 or 7;local accent=i==1 and Pop.sky or Pop.pink
        local pod=Instance.new("Model");pod.Name=role;pod.Parent=model
        disc(pod,"RoundedFoundation",12.3,.6,.05,x,stone,true)
        disc(pod,"MetalBaseLip",11.9,.1,.38,x,gold,false,Enum.Material.SmoothPlastic)
        disc(pod,"EngravedFloor",10.7,.08,.46,x,navy,false,Enum.Material.SmoothPlastic)
        local occupancy=part(pod,"Occupancy",Vector3.new(.2,.2,.2),CFrame.new(x,.38,0),accent,false)
        occupancy.Transparency=1;occupancy:SetAttribute("DuoPod",role)
        disc(pod,"Crown",12.1,.55,12,x,ivory,true)
        disc(pod,"CrownMetal",12.2,.1,11.7,x,gold,false,Enum.Material.SmoothPlastic)
        -- A broad front aperture accommodates an oblique spherical body.
        for j=0,10 do
            local a=math.rad(70+j*20);local b=a+math.rad(20)
            local pa=Vector3.new(x+math.sin(a)*5.55,6.1,-math.cos(a)*5.55)
            local pb=Vector3.new(x+math.sin(b)*5.55,6.1,-math.cos(b)*5.55)
            local cf=CFrame.lookAt((pa+pb)/2,pb)*CFrame.Angles(0,math.pi/2,0)
            local glass=part(pod,"ChamberGlass",Vector3.new((pb-pa).Magnitude+.08,10.7,.18),cf,Pop.cyan,true,Enum.Material.Glass)
            glass.Transparency=.8;glass.CastShadow=false
            part(pod,"CurvedStoneShell",Vector3.new((pb-pa).Magnitude+.12,2.2,.35),cf*CFrame.new(0,-4.4,0),stone,false)
            if j%2==0 then
                part(pod,"SculptedRib",Vector3.new(.42,11,.5),CFrame.new(pa.X,6.1,pa.Z)*CFrame.Angles(0,-a,0),ivory,true)
                part(pod,"MetalRibInlay",Vector3.new(.11,9.5,.05),CFrame.new(pa.X,6.1,pa.Z)*CFrame.Angles(0,-a,0)*CFrame.new(0,0,-.28),gold,false,Enum.Material.SmoothPlastic)
            end
        end
        local door=part(pod,"ContainmentField",Vector3.new(10.3,10.5,.1),CFrame.new(x,6,-3.9),accent,false,Enum.Material.Glass)
        door.Transparency=1
        local light=Instance.new("PointLight");light.Name="DuoAccentLight";light.Color=accent;light.Range=12
        light.Brightness=.3;light.Shadows=false;light.Enabled=false;light.Parent=occupancy
        signs.build(pod,origin*CFrame.new(x,10.5,-4.4),"RoleSign",role=="Pilot"and "SPHERE PILOT"or "PATHFINDER",
            role=="Pilot"and "Perspective + gravity"or "Walk + jump",role=="Pilot"and "Star"or "Portal",Vector2.new(7.7,1.6))
        local status=part(pod,"StatusPlaque",Vector3.new(5.4,.65,.12),CFrame.new(x,8.95,-5.15),navy,false)
        local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(540,65);gui.LightInfluence=0;gui.MaxDistance=45;gui.Parent=status
        local label=Instance.new("TextLabel");label.Name="Status";label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1
        label.Text="AVAILABLE";label.TextColor3=accent;label.Font=Theme.fonts.headingEnum;label.TextSize=34;label.Parent=gui
        local orbit=Instance.new("Model");orbit.Name="OrbitMotif";orbit.Parent=pod
        for j=0,19 do
            local a=j*math.pi/10;local b=a+math.pi/11
            local pa=Vector3.new(x+math.cos(a)*3.8,.53,math.sin(a)*3.8)
            local pb=Vector3.new(x+math.cos(b)*3.8,.53,math.sin(b)*3.8)
            part(orbit,"EmblemArc",Vector3.new(.13,.06,(pb-pa).Magnitude),CFrame.lookAt((pa+pb)/2,pb),accent,false,Enum.Material.SmoothPlastic)
        end
        orbit.WorldPivot=origin*CFrame.new(x,.53,0);orbit:SetAttribute("DuoOrbitBase",orbit.WorldPivot)
        if role=="Pilot"then
            for _,angle in {-.6,.6}do part(pod,"OrbitAxis",Vector3.new(4.4,.07,.15),CFrame.new(x,.56,0)*CFrame.Angles(0,angle,0),accent,false,Enum.Material.SmoothPlastic)end
            disc(pod,"PilotCore",.9,.07,.58,x,accent,false,Enum.Material.Neon)
        else
            for _,s in {-1,1}do
                part(pod,"Footstep",Vector3.new(.85,.07,1.6),CFrame.new(x+s*.85,.56,s*.5)*CFrame.Angles(0,s*.15,0),accent,false,Enum.Material.SmoothPlastic)
                part(pod,"Heel",Vector3.new(.8,.07,.5),CFrame.new(x+s*.85,.56,s*.5+.98),accent,false,Enum.Material.SmoothPlastic)
            end
        end
        part(pod,"ExitApron",Vector3.new(8,.05,5),CFrame.new(x,.04,-10),ivory,false)
        for j=0,2 do part(pod,"EntryChevron",Vector3.new(1.6,.06,.16),CFrame.new(x,.09,-9+j*1.3)*CFrame.Angles(0,math.pi/4,0),accent,false,Enum.Material.SmoothPlastic)end
        -- Face the Nexus arrival side while retaining both authored pod centres.
        pod.WorldPivot=origin*CFrame.new(x,0,0);pod:PivotTo(pod:GetPivot()*CFrame.Angles(0,math.pi,0))
        orbit:SetAttribute("DuoOrbitBase",orbit:GetPivot())
    end
    model.Parent=room;return model
end
return Pods
