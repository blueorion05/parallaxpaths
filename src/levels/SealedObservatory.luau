-- PP-LV05-BUILD-002. Static native geometry; no control or physics overrides.
local Observatory = {}
function Observatory.build()
    local room = Instance.new("Model")
    room.Name = "Stage5"
    room:SetAttribute("BuildId", "PP-LV05-BUILD-002")
    local ivory, sand = Color3.fromRGB(232,221,189), Color3.fromRGB(198,158,103)
    local azure, gold = Color3.fromRGB(51,113,168), Color3.fromRGB(244,184,51)
    local basis = CFrame.lookAt(Vector3.zero, Vector3.new(-.92,0,.392))
    local decor = Instance.new("Folder")
    decor.Name, decor.Parent = "CelestialRuins", room
    local function part(parent,name,size,cf,color,solid,material)
        local p=Instance.new("Part")
        p.Name,p.Size,p.CFrame=name,size,basis*cf
        p.Anchored,p.Color,p.Material=true,color or ivory,material or Enum.Material.Sandstone
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.CanCollide,p.CanQuery,p.CanTouch=solid==true,solid==true,false
        p.Parent=parent
        return p
    end
    local function marker(name,size,cf)
        local p=part(room,name,size,cf)
        p.Transparency,p.CastShadow=1,false
        return p
    end
    local function diamond(frame,radius)
        for i=0,3 do
            local a=Vector3.new(math.cos(i*math.pi/2)*radius,0,math.sin(i*math.pi/2)*radius)
            local b=Vector3.new(math.cos((i+1)*math.pi/2)*radius,0,math.sin((i+1)*math.pi/2)*radius)
            part(decor,"DiamondInlay",Vector3.new(.18,.1,(b-a).Magnitude),frame*CFrame.new((a+b)/2)*CFrame.lookAt(Vector3.zero,b-a),gold)
        end
    end
    local function lane(frame,length,width)
        for x=-width/2+2,width/2-1,4 do
            for z=-length/2+2,length/2-1,4 do
                part(decor,"AzureTile",Vector3.new(3.92,.07,3.92),frame*CFrame.new(x,.05,z),azure,false,Enum.Material.Slate)
            end
        end
        for _,x in {-width/2,width/2} do
            part(decor,"GoldenPathEdge",Vector3.new(.15,.09,length),frame*CFrame.new(x,.1,0),gold)
        end
        diamond(frame*CFrame.new(0,.15,0),2.5)
    end
    -- Broad terrace, two stationary fragments, two independently required spans.
    for i,z in {-76,-48,-20} do
        part(room,({"StartTerrace","MiddleFragment","EntranceLanding"})[i],Vector3.new(i==1 and 28 or 20,4,16),CFrame.new(0,-2,z),ivory,true,Enum.Material.Limestone)
        lane(CFrame.new(0,0,z),16,12)
        for row=1,3 do
            part(decor,"FloatingStratum",Vector3.new(24-row*4,4,18-row*3),CFrame.new(0,-4-row*3,z),sand)
        end
    end
    -- Permanent short apron meets the wall's outward face at local Z=-2.
    part(room,"WallApron",Vector3.new(20,4,10),CFrame.new(0,-2,-7),ivory,true)
    lane(CFrame.new(0,0,-7),10,12)
    local route=Instance.new("Folder")
    route.Name,route.Parent="ApproachRoute",room
    for i,z in {-62,-34} do
        part(route,"OpticalSpan"..i,Vector3.new(12,2,12),CFrame.new(0,-1,z),azure,true,Enum.Material.Slate)
        for _,edge in {{"Left",-6},{"Right",6}} do
            marker("Near"..i..edge[1],Vector3.one*.1,CFrame.new(edge[2],0,z-6))
            marker("Far"..i..edge[1],Vector3.one*.1,CFrame.new(edge[2],0,z+6))
        end
    end
    -- Octagonal enclosure: sealed floor, walls and roof. Radial slabs overlap
    -- the central plate; no openings through the dome or underside.
    local center=CFrame.new(0,0,40)
    for _,spec in {{"Floor",12,4},{"Roof",44,4}} do
        part(room,spec[1].."Core",Vector3.new(48,spec[3],48),center*CFrame.new(0,spec[2],0),ivory,true)
        for i=0,7 do
            local f=center*CFrame.Angles(0,i*math.pi/4,0)
            part(room,spec[1].."Sector"..i,Vector3.new(33.14,spec[3],24),f*CFrame.new(0,spec[2],-28),ivory,true)
        end
    end
    for i=0,7 do
        local f=center*CFrame.Angles(0,i*math.pi/4,0)*CFrame.new(0,0,-40)
        if i==0 then
            part(room,"RecessWallBase",Vector3.new(33.14,18,4),f*CFrame.new(0,5,0),ivory,true)
            for _,x in {-12,12} do
                part(room,"EntranceJamb",Vector3.new(10,28,4),f*CFrame.new(x,28,0),ivory,true)
            end
            part(room,"EntranceLintel",Vector3.new(33.14,13,4),f*CFrame.new(0,35.5,0),ivory,true)
        else
            part(room,"ExteriorWall"..i,Vector3.new(33.2,46,4),f*CFrame.new(0,19,0),ivory,true)
        end
        -- Block joints, pilasters, azure banners and gold diamond medallions.
        for row=0,6 do
            for col=-1,1 do
                if i~=0 or math.abs(col)==1 then
                    part(decor,"MasonryFace",Vector3.new(10.8,3.85,.16),f*CFrame.new(col*11,16+row*4,-2.08),row%2==0 and ivory or sand)
                end
            end
        end
        for _,x in {-15,15} do
            part(decor,"Pilaster",Vector3.new(2.6,29,3),f*CFrame.new(x,28,-2),ivory)
            part(decor,"Capital",Vector3.new(4,1.4,4),f*CFrame.new(x,41,-2),sand)
        end
        if i~=0 then
            part(decor,"AzureBanner",Vector3.new(8,17,.16),f*CFrame.new(0,29,-2.18),azure,false,Enum.Material.Fabric)
            local face=f*CFrame.new(0,29,-2.3)*CFrame.Angles(math.pi/2,0,0)
            diamond(face,2.8)
        end
        part(decor,"GoldCornice",Vector3.new(34,.35,4.5),f*CFrame.new(0,42,-.2),gold)
        part(decor,"Foundation",Vector3.new(33,6,9),f*CFrame.new(0,7,3),sand)
        -- Blue, gold-ribbed faceted dome above a physically closed roof.
        for band=0,5 do
            local radius=9+band*4
            local dome=center*CFrame.Angles(0,i*math.pi/4,0)*CFrame.new(0,56-(radius-9)*.42,-radius)*CFrame.Angles(math.rad(-23),0,0)
            part(decor,"AzureDomePanel",Vector3.new((radius+2)*.8285,1,4.5),dome,azure,false,Enum.Material.Slate)
            for _,x in {-radius*.4142,radius*.4142} do
                part(decor,"DomeGoldRib",Vector3.new(.36,1.3,4.8),dome*CFrame.new(x,0,0)*CFrame.Angles(0,x<0 and -.38 or .38,0),gold)
            end
        end
    end
    part(decor,"DomeCrown",Vector3.new(16,2,16),center*CFrame.new(0,56,0),gold)
    for row=1,5 do
        for i=0,7 do
            part(decor,"SuspendedFoundation",Vector3.new(28-row*3,5,14),center*CFrame.Angles(0,i*math.pi/4,0)*CFrame.new(0,7-row*4,-(27-row*3)),row%2==0 and ivory or sand)
        end
    end
    -- Carved recessed arch surrounds, without filling, the 14-stud opening.
    for _,x in {-8.2,8.2} do
        for row=0,3 do
            part(decor,"EntranceArchPier",Vector3.new(2.5,3.5,4),CFrame.new(x,15.75+row*3.5,-2.2),ivory)
        end
    end
    for i=-3,3 do
        local x=i*2.35
        local y=29+(3-math.abs(i))*.9
        part(decor,"EntranceArchStone",Vector3.new(2.8,2.8,4),CFrame.new(x,y,-2.2)*CFrame.Angles(0,0,-i*.18),sand)
        part(decor,"EntranceArchGold",Vector3.new(2.1,.16,.2),CFrame.new(x,y-1.3,-4.25)*CFrame.Angles(0,0,-i*.18),gold)
    end
    -- Elevated recess: gravity along +Z draws the avatar through the opening.
    local wall=CFrame.fromMatrix(Vector3.new(0,0,-2.12),Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis)
    lane(wall*CFrame.new(0,0,7),14,12)
    lane(CFrame.new(0,14,9),18,12)
    -- A sealed L passage. Front barrier stops a direct line to the portal;
    -- the eastern opening requires a perpendicular turn around it.
    part(room,"PassageBarrier",Vector3.new(44,28,4),CFrame.new(-4,28,22),ivory,true)
    part(room,"WestPassageWall",Vector3.new(4,28,20),CFrame.new(-9,28,10),ivory,true)
    part(room,"EastRecessWall",Vector3.new(4,28,8),CFrame.new(9,28,4),ivory,true)
    part(room,"ChamberWest",Vector3.new(4,28,36),CFrame.new(-24,28,42),ivory,true)
    part(room,"ChamberEastFront",Vector3.new(4,28,6),CFrame.new(18,28,27),ivory,true)
    part(room,"ChamberEastRear",Vector3.new(4,28,26),CFrame.new(18,28,55),ivory,true)
    part(room,"ChamberRear",Vector3.new(44,28,4),CFrame.new(-4,28,66),ivory,true)
    lane(CFrame.new(11,14,14)*CFrame.Angles(0,math.pi/2,0),22,10)
    lane(CFrame.new(24,14,27),26,10)
    lane(CFrame.new(12,14,36)*CFrame.Angles(0,math.pi/2,0),30,12)
    lane(CFrame.new(0,14,47),22,12)
    for x=-16,12,4 do for z=36,60,4 do
        if (Vector2.new(x+2,z-48)).Magnitude<15 then
            part(decor,"SanctuaryAzureTile",Vector3.new(3.92,.08,3.92),CFrame.new(x,14.05,z),azure,false,Enum.Material.Slate)
        end
    end end
    for _,radius in {7,13} do for i=0,31 do
        local a=i*math.pi/16
        local b=(i+1)*math.pi/16
        local p=Vector3.new(-2+radius*math.cos(a),14.17,48+radius*math.sin(a))
        local q=Vector3.new(-2+radius*math.cos(b),14.17,48+radius*math.sin(b))
        part(decor,"SanctuaryGoldRing",Vector3.new(.14,.09,(q-p).Magnitude),CFrame.lookAt((p+q)/2,q),gold)
    end end
    for _,x in {-21.8,15.8} do for _,z in {46,59} do
        part(decor,"SanctuaryBanner",Vector3.new(.15,14,7),CFrame.new(x,29,z),azure,false,Enum.Material.Fabric)
        local normal=x<0 and Vector3.xAxis or -Vector3.xAxis
        diamond(CFrame.fromMatrix(Vector3.new(x,29,z)+normal*.15,Vector3.zAxis,normal,Vector3.zAxis:Cross(normal)),2.3)
    end end
    -- Interior sanctuary columns and warm gold lamps, all decorative.
    for _,x in {-19,13} do
        for _,z in {30,46,60} do
            part(decor,"InteriorColumn",Vector3.new(2,25,2),CFrame.new(x,27,z),ivory)
            local lamp=part(decor,"GoldenLamp",Vector3.new(2.6,1,2.6),CFrame.new(x,38,z),gold,false,Enum.Material.Neon)
            local light=Instance.new("PointLight")
            light.Color,light.Brightness,light.Range=gold,.7,20
            light.Parent=lamp
        end
    end
    local source=require(script.Parent.FirstAlignment).build()
    for _,p in source.CelestialRuins:GetChildren() do
        local cf=basis:Inverse()*p.CFrame
        if string.sub(p.Name,1,6)=="Portal" or (p.Name=="DiamondInlay" and cf.Position.Y>3 and cf.Position.Z>28) then
            p.CFrame=basis*CFrame.new(0,14,27)*cf;p.Parent=decor
        elseif string.sub(p.Name,1,7)=="Distant" or p.Name=="Cloudbank" then
            p.Parent=decor
        elseif p.Name=="HangingVine" or p.Name=="VineLeaf" then
            for i=0,7 do
                local clone=p:Clone()
                clone.CFrame=basis*center*CFrame.Angles(0,i*math.pi/4,0)*CFrame.new(cf.Position.X,41+cf.Position.Y,-41)*cf.Rotation
                clone.Parent=decor
            end
        end
    end
    source:Destroy()
    local glow=part(decor,"PortalRadiance",Vector3.new(7,10,.15),CFrame.new(0,20,57.2),gold,false,Enum.Material.Neon)
    glow.Transparency=.35
    local light=Instance.new("PointLight")
    light.Color,light.Brightness,light.Range=gold,.8,22
    light.Parent=glow
    marker("StartPad",Vector3.new(6,.5,6),CFrame.new(0,.3,-78)*CFrame.Angles(0,math.pi,0))
    marker("CameraFocus",Vector3.one,CFrame.new(0,8,-60))
    marker("GoalPad",Vector3.new(7,6,3),CFrame.new(0,17,56)).CanTouch=true
    marker("FallZone",Vector3.new(310,3,310),CFrame.new(0,-55,0)).CanTouch=true
    return room
end
return Observatory
