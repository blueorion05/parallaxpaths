-- PP-LV03-BUILD-002. Edit-time content; uses unchanged production SO(3) gravity.
local CelestialRing = {}
function CelestialRing.build()
    local room=Instance.new("Model")
    room.Name="Stage3"
    room:SetAttribute("BuildId","PP-LV03-BUILD-002")
    local ivory=Color3.fromRGB(232,221,189)
    local gold=Color3.fromRGB(244,184,51)
    local azure=Color3.fromRGB(51,113,168)
    local decor=Instance.new("Folder")
    decor.Name,decor.Parent="CelestialRuins",room
    local function part(parent,name,size,cf,color,solid,material)
        local p=Instance.new("Part")
        p.Name,p.Size,p.CFrame=name,size,cf
        p.Anchored,p.Color,p.Material=true,color or ivory,material or Enum.Material.Sandstone
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.CanCollide,p.CanQuery,p.CanTouch=solid==true,solid==true,false
        p.CastShadow=solid==true
        p.Parent=parent
        return p
    end
    local function marker(name,size,cf)
        local p=part(room,name,size,cf)
        p.Transparency=1
        return p
    end
    local function diamond(frame,radius,width,color)
        for i=0,3 do
            local a=Vector3.new(math.cos(i*math.pi/2),math.sin(i*math.pi/2),0)*radius
            local b=Vector3.new(math.cos((i+1)*math.pi/2),math.sin((i+1)*math.pi/2),0)*radius
            part(decor,"DiamondInlay",Vector3.new(width,width,(b-a).Magnitude),
                frame*CFrame.new((a+b)/2)*CFrame.lookAt(Vector3.zero,b-a),color or gold)
        end
    end
    -- Clear opening: 52 wide x 48 high. Depth 28; all four faces are walkable.
    part(room,"BottomSurface",Vector3.new(60,4,28),CFrame.new(0,-2,0),ivory,true)
    part(room,"RightSurface",Vector3.new(4,48,28),CFrame.new(28,24,0),ivory,true)
    part(room,"TopSurface",Vector3.new(60,4,28),CFrame.new(0,50,0),ivory,true)
    part(room,"LeftSurface",Vector3.new(4,48,28),CFrame.new(-28,24,0),ivory,true)
    for _,face in {
        {"Bottom",CFrame.identity,52},
        {"Right",CFrame.new(26,24,0)*CFrame.Angles(0,0,math.pi/2),48},
        {"Top",CFrame.new(0,48,0)*CFrame.Angles(0,0,math.pi),52},
        {"Left",CFrame.new(-26,24,0)*CFrame.Angles(0,0,-math.pi/2),48},
    } do
        local name,frame,length=face[1],face[2],face[3]
        part(decor,name.."AzurePath",Vector3.new(length,.025,20),frame*CFrame.new(0,.025,0),azure,false,Enum.Material.Slate)
        for x=-length/2+2,length/2-1,4 do
            for z=-12,12,4 do
                local lane=math.abs(z)<10
                part(decor,lane and "AzureTile" or "LimestoneTile",Vector3.new(3.92,.045,3.92),
                    frame*CFrame.new(x,.055,z),lane and Color3.fromRGB(53+x%3,112+z%3,165) or ivory,false,
                    lane and Enum.Material.Slate or Enum.Material.Limestone)
            end
        end
        for _,z in {-10,10} do
            part(decor,"GoldenPathEdge",Vector3.new(length,.065,.12),frame*CFrame.new(0,.095,z),gold)
        end
        for _,x in {-length/4,length/4} do
            diamond(frame*CFrame.new(x,.13,0)*CFrame.Angles(math.pi/2,0,0),1.6,.14)
        end
        -- Sandstone block joints around both open rims; no rails or obstacles.
        for _,z in {-14,14} do
            for x=-length/2+2,length/2-1,4 do
                part(decor,"RimMasonry",Vector3.new(3.9,3.85,.18),frame*CFrame.new(x,-1.95,z),ivory)
            end
        end
    end
    -- Block-built facade, broad hanging gold banners and pale diamond insignias.
    for _,z in {-14.2,14.2} do
        for _,x in {-28,28} do
            for y=2,46,4 do
                part(decor,"FacadeLimestone",Vector3.new(3.88,3.88,.3),CFrame.new(x,y,z),ivory,false,Enum.Material.Limestone)
            end
            local front=z+math.sign(z)*.4
            part(decor,"GoldenBanner",Vector3.new(4.8,12,.18),CFrame.new(x,36,front),gold,false,Enum.Material.Fabric)
            part(decor,"BannerPoint",Vector3.new(3.4,3.4,.16),CFrame.new(x,30,front)*CFrame.Angles(0,0,math.pi/4),gold,false,Enum.Material.Fabric)
            part(decor,"BannerRod",Vector3.new(6,.35,.5),CFrame.new(x,42.2,front),gold)
            diamond(CFrame.new(x,36,front+math.sign(z)*.18),1.65,.18,ivory)
        end
        for _,y in {-2,50} do
            for x=-24,24,4 do
                part(decor,"FacadeSandstone",Vector3.new(3.88,3.88,.3),CFrame.new(x,y,z),ivory)
            end
        end
    end
    -- Monumental corner caps and nested golden diamonds on front AND back.
    for _,x in {-28,28} do
        for _,y in {-1,49} do
            for _,z in {-14.5,14.5} do
                part(decor,"CornerCapital",Vector3.new(8,8,2),CFrame.new(x,y,z),ivory)
                part(decor,"GoldenCornerOrnament",Vector3.new(5.7,5.7,.28),CFrame.new(x,y,z+math.sign(z)*1.1)*CFrame.Angles(0,0,math.pi/4),gold)
                part(decor,"CornerIvoryInset",Vector3.new(4.5,4.5,.3),CFrame.new(x,y,z+math.sign(z)*1.28)*CFrame.Angles(0,0,math.pi/4),ivory)
                diamond(CFrame.new(x,y,z+math.sign(z)*1.5),2.1,.26)
            end
        end
    end
    -- Portal stands on right face: local up=-X, opening faces -Y along approach.
    local portal=CFrame.fromMatrix(Vector3.new(26,34,0),-Vector3.zAxis,-Vector3.xAxis,Vector3.yAxis)
    local source=require(script.Parent.FirstAlignment).build()
    local inverse=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392)):Inverse()
    for _,p in source.CelestialRuins:GetChildren() do
        local cf=inverse*p.CFrame
        local name=p.Name
        if string.sub(name,1,6)=="Portal" or (name=="DiamondInlay" and cf.Position.Y>6 and cf.Position.Z>28) then
            p.CFrame=portal*CFrame.new(0,0,-29)*cf
            p.Parent=decor
        elseif string.sub(name,1,7)=="Distant" or name=="Cloudbank" then
            p.CFrame=CFrame.new(0,20,0)*cf;p.Parent=decor
        elseif name=="HangingVine" or name=="VineLeaf" then
            p.CFrame=CFrame.new(math.sign(cf.Position.X)*30.4,47+cf.Position.Y,cf.Position.Z*.43)*cf.Rotation
            p.Parent=decor
        end
    end
    source:Destroy()
    marker("StartPad",Vector3.new(6,.5,6),CFrame.new(-12,.3,0))
    marker("GoalPad",Vector3.new(7,6,3),portal*CFrame.new(0,3,0)).CanTouch=true
    marker("CameraFocus",Vector3.one,CFrame.new(0,24,0))
    marker("FallZone",Vector3.new(260,3,260),CFrame.new(0,-50,0)).CanTouch=true
    return room
end
return CelestialRing
