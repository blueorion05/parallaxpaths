-- PP-LV07-BUILD-001. Authored gate geometry; no new object-control mechanics.
local Gate={}
function Gate.build()
    local room=Instance.new("Model")
    room.Name="Stage7"
    room:SetAttribute("BuildId","PP-LV07-BUILD-001")
    room:SetAttribute("ObjectControlDependency","Server-authoritative traversable object rotation is not implemented")
    local ivory=Color3.fromRGB(232,221,189)
    local sand=Color3.fromRGB(198,158,103)
    local azure=Color3.fromRGB(51,113,168)
    local gold=Color3.fromRGB(244,184,51)
    local decor=Instance.new("Folder");decor.Name,decor.Parent="CelestialRuins",room
    local cube=Instance.new("Model");cube.Name,cube.Parent="TurningMonument",room
    local cubeDecor=Instance.new("Folder");cubeDecor.Name,cubeDecor.Parent="CelestialRuins",cube
    local function part(parent,name,size,cf,color,solid,material)
        local p=Instance.new("Part")
        p.Name,p.Size,p.CFrame=name,size,cf
        p.Anchored,p.Color,p.Material=true,color or ivory,material or Enum.Material.Sandstone
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.CanCollide,p.CanQuery,p.CanTouch=solid==true,solid==true,false
        p.CastShadow=solid==true;p.Parent=parent
        return p
    end
    local function solid(parent,name,size,x,y,z)
        return part(parent,name,size,CFrame.new(x,y,z),ivory,true,Enum.Material.Limestone)
    end
    local function marker(name,size,x,y,z)
        local p=part(room,name,size,CFrame.new(x,y,z));p.Transparency=1;return p
    end
    local function diamond(parent,frame,radius)
        for i=0,3 do
            local a=Vector3.new(math.cos(i*math.pi/2),0,math.sin(i*math.pi/2))*radius
            local b=Vector3.new(math.cos((i+1)*math.pi/2),0,math.sin((i+1)*math.pi/2))*radius
            part(parent,"DiamondInlay",Vector3.new(.2,.1,(b-a).Magnitude),frame*CFrame.new((a+b)/2)*CFrame.lookAt(Vector3.zero,b-a),gold)
        end
    end
    local function lane(parent,frame,width,depth)
        for x=-width/2+2,width/2-1,4 do for z=-depth/2+2,depth/2-1,4 do
            part(parent,"AzureTile",Vector3.new(3.92,.07,3.92),frame*CFrame.new(x,.06,z),azure,false,Enum.Material.Slate)
        end end
        for _,x in {-width/2,width/2} do
            part(parent,"GoldEdge",Vector3.new(.22,.12,depth),frame*CFrame.new(x,.14,0),gold)
        end
        diamond(parent,frame*CFrame.new(0,.18,0),2.3)
    end
    local function foundation(x,y,z,width,depth)
        for i=1,4 do
            part(decor,"FloatingStratum",Vector3.new(width-i*3,3,depth-i*3),CFrame.new(x,y-i*2.5,z),i%2==0 and ivory or sand)
        end
    end
    solid(room,"StartIsland",Vector3.new(32,4,24),0,6,-58)
    lane(decor,CFrame.new(0,8,-58),28,20)
    foundation(0,4,-58,32,24)
    solid(room,"ApproachWalkway",Vector3.new(16,4,28),0,6,-32)
    lane(decor,CFrame.new(0,8,-32),12,28)
    solid(room,"DestinationWalkway",Vector3.new(16,4,28),0,6,32)
    lane(decor,CFrame.new(0,8,32),12,28)
    solid(room,"DestinationApron",Vector3.new(32,4,12),0,6,42)
    lane(decor,CFrame.new(0,8,42),28,12)
    -- A real hollow sandstone cube. At zero yaw, its floor meets both walkways.
    solid(cube,"PassageFloor",Vector3.new(36,8,36),0,4,0)
    solid(cube,"PassageRoof",Vector3.new(36,8,36),0,32,0)
    solid(cube,"PassageWest",Vector3.new(10,20,36),-13,18,0)
    solid(cube,"PassageEast",Vector3.new(10,20,36),13,18,0)
    lane(cubeDecor,CFrame.new(0,8,0),12,36)
    lane(cubeDecor,CFrame.new(0,36,0),28,28)
    for _,z in {-18.2,18.2} do
        for _,x in {-17,17} do
            part(cubeDecor,"GateGoldEdge",Vector3.new(.4,36,.5),CFrame.new(x,18,z),gold)
            part(cubeDecor,"GatePilaster",Vector3.new(2.5,35,2.5),CFrame.new(x,18,z),sand)
            for _,y in {1,35} do
                local p=part(cubeDecor,"GateCornerLamp",Vector3.new(3,3,3),CFrame.new(x,y,z),gold,false,Enum.Material.Neon)
                p.Transparency=.15
            end
        end
        for _,y in {8,28} do
            part(cubeDecor,"MatchingEntranceEdge",Vector3.new(16,.35,.35),CFrame.new(0,y,z),gold)
        end
        for row=0,8 do for _,x in {-13,13} do
            part(cubeDecor,"GateMasonry",Vector3.new(7.8,3.85,.2),CFrame.new(x,2+row*4,z),row%2==0 and ivory or sand)
        end end
    end
    for _,x in {-18.2,18.2} do
        part(cubeDecor,"AzureSidePanel",Vector3.new(.2,22,24),CFrame.new(x,18,0),azure,false,Enum.Material.Slate)
        diamond(cubeDecor,CFrame.new(x+(x<0 and -.2 or .2),18,0)*CFrame.Angles(0,0,math.pi/2),5)
    end
    for _,x in {-7.8,7.8} do
        part(cubeDecor,"InteriorBanner",Vector3.new(.15,12,14),CFrame.new(x,18,0),azure,false,Enum.Material.Slate)
        diamond(cubeDecor,CFrame.new(x+(x<0 and .15 or -.15),18,0)*CFrame.Angles(0,0,math.pi/2),3)
    end
    cube.WorldPivot=CFrame.new(0,18,0)
    cube:SetAttribute("AlignedPivot",CFrame.new(0,18,0))
    cube:SetAttribute("InitialYaw",90)
    cube:PivotTo(CFrame.new(0,18,0)*CFrame.Angles(0,math.pi/2,0))
    -- Dedicated golden control object: visibly authored, intentionally unwired.
    solid(room,"ObjectPedestal",Vector3.new(5,4,5),-9,10,-59)
    part(decor,"PedestalCapital",Vector3.new(6,1,6),CFrame.new(-9,12.5,-59),gold)
    diamond(decor,CFrame.new(-9,10,-61.6)*CFrame.Angles(math.pi/2,0,0),1.3)
    local sphere=part(decor,"GoldenObjectSphere",Vector3.one*3.5,CFrame.new(-9,15,-59),gold,false,Enum.Material.Neon)
    sphere.Shape=Enum.PartType.Ball
    sphere:SetAttribute("ControlStatus","DependencyMissing")
    local light=Instance.new("PointLight");light.Color,light.Range,light.Brightness=gold,15,.6;light.Parent=sphere
    -- Protected recessed destination. The offset opening and baffle block direct flight.
    solid(room,"DestinationFloor",Vector3.new(40,4,40),0,6,66)
    solid(room,"DestinationRoof",Vector3.new(44,4,44),0,34,66)
    solid(room,"DestinationBack",Vector3.new(40,24,4),0,20,86)
    solid(room,"DestinationWest",Vector3.new(4,24,40),-20,20,66)
    solid(room,"DestinationEast",Vector3.new(4,24,40),20,20,66)
    solid(room,"FrontBarrier",Vector3.new(22,24,4),-9,20,48)
    solid(room,"EntranceJamb",Vector3.new(2,24,4),19,20,48)
    solid(room,"EntranceOverhang",Vector3.new(18,6,10),10,29,47)
    solid(room,"PortalBaffle",Vector3.new(24,24,4),-8,20,64)
    lane(decor,CFrame.new(10,8,56),12,16)
    lane(decor,CFrame.new(10,8,74),12,16)
    lane(decor,CFrame.new(0,8,76),16,16)
    foundation(0,4,66,40,40)
    for _,x in {-18,18} do for _,z in {47,85} do
        part(decor,"MonumentPilaster",Vector3.new(3,27,3),CFrame.new(x,21,z),sand)
        part(decor,"Capital",Vector3.new(5,2,5),CFrame.new(x,34,z),ivory)
    end end
    for _,x in {-12,-3} do
        part(decor,"AzureBanner",Vector3.new(6,14,.2),CFrame.new(x,21,45.8),azure,false,Enum.Material.Fabric)
        diamond(decor,CFrame.new(x,21,45.6)*CFrame.Angles(math.pi/2,0,0),2)
    end
    for _,z in {45,87} do part(decor,"GoldCornice",Vector3.new(44,.4,2),CFrame.new(0,36.2,z),gold) end
    for _,side in {-1,1} do
        local roof=CFrame.new(0,39,66+side*6)*CFrame.Angles(side*math.rad(22),0,0)
        part(decor,"AzureRoofPanel",Vector3.new(32,.6,13),roof,azure,false,Enum.Material.Slate)
        for _,x in {-16,16} do part(decor,"RoofGoldRib",Vector3.new(.35,.8,13.2),roof*CFrame.new(x,.2,0),gold) end
    end
    part(decor,"RoofGoldRidge",Vector3.new(34,.4,1),CFrame.new(0,41.6,66),gold)
    for _,x in {-22.2,22.2} do
        for row=0,5 do for col=0,8 do
            part(decor,"SideMasonry",Vector3.new(.18,3.85,3.85),CFrame.new(x,10+row*4,50+col*4),row%2==0 and ivory or sand)
        end end
        local sign=x<0 and -1 or 1
        part(decor,"SideAzureBanner",Vector3.new(.18,14,8),CFrame.new(x+sign*.2,21,66),azure,false,Enum.Material.Fabric)
        diamond(decor,CFrame.new(x+sign*.35,21,66)*CFrame.Angles(0,0,math.pi/2),2.4)
    end
    for _,x in {1,19} do for row=0,3 do
        part(decor,"EntranceArchPier",Vector3.new(2.4,3.5,3),CFrame.new(x,9.75+row*3.5,46),sand)
    end end
    for i=-3,3 do
        local y=23+(3-math.abs(i))*.8
        part(decor,"EntranceArchStone",Vector3.new(2.7,2.6,3),CFrame.new(10+i*2.5,y,46)*CFrame.Angles(0,0,-i*.16),ivory)
    end
    local source=require(script.Parent.FirstAlignment).build()
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    for _,p in source.CelestialRuins:GetChildren() do
        if p.Name:sub(1,6)=="Portal" then
            p.CFrame=CFrame.new(0,8,50)*basis:Inverse()*p.CFrame;p.Parent=decor
        elseif p.Name:sub(1,7)=="Distant" or p.Name=="Cloudbank" then p.Parent=decor end
    end
    local vine=source.CelestialRuins:FindFirstChild("HangingVine")
    local leaf=source.CelestialRuins:FindFirstChild("VineLeaf")
    for i,anchor in {Vector3.new(-15,8,-68),Vector3.new(15,8,-68),Vector3.new(-18,36,46),Vector3.new(17,36,46),Vector3.new(-17,36,82)} do
        if vine and leaf then
            local stem=vine:Clone();stem.CFrame=CFrame.new(anchor-Vector3.yAxis*3);stem.Parent=decor
            for j=1,6 do local p=leaf:Clone();p.CFrame=CFrame.new(anchor+Vector3.new((j%2-.5)*.7,-j,0))*CFrame.Angles(0,i+j,.3);p.Parent=decor end
        end
    end
    if vine and leaf then
        local transform=cube:GetPivot()*cube:GetAttribute("AlignedPivot"):Inverse()
        for _,anchor in {Vector3.new(-17,36,-18),Vector3.new(17,36,-18),Vector3.new(-17,36,18),Vector3.new(17,36,18)} do
            local stem=vine:Clone();stem.CFrame=transform*CFrame.new(anchor-Vector3.yAxis*3);stem.Parent=cubeDecor
            for j=1,6 do local p=leaf:Clone();p.CFrame=transform*CFrame.new(anchor+Vector3.new((j%2-.5)*.7,-j,0));p.Parent=cubeDecor end
        end
    end
    source:Destroy()
    local glow=part(decor,"PortalRadiance",Vector3.new(7,10,.15),CFrame.new(0,14,80.5),gold,false,Enum.Material.Neon)
    glow.Transparency=.35
    diamond(decor,CFrame.new(0,14,79.5)*CFrame.Angles(math.pi/2,0,0),2.4)
    marker("StartPad",Vector3.new(6,.5,6),6,8.3,-61)
    marker("CameraFocus",Vector3.one,0,16,6)
    marker("GoalPad",Vector3.new(7,6,3),0,11,79).CanTouch=true
    marker("FallZone",Vector3.new(280,3,280),0,-50,8).CanTouch=true
    return room
end
return Gate
