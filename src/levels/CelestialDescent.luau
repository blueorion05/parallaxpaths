-- PP-LV06-BUILD-001. Static content only; universal production gravity and camera.
local Descent = {}
function Descent.build()
    local room=Instance.new("Model")
    room.Name="Stage6"
    room:SetAttribute("BuildId","PP-LV06-BUILD-001")
    local ivory=Color3.fromRGB(232,221,189)
    local sand=Color3.fromRGB(198,158,103)
    local azure=Color3.fromRGB(51,113,168)
    local gold=Color3.fromRGB(244,184,51)
    local decor=Instance.new("Folder")
    decor.Name,decor.Parent="CelestialRuins",room
    local function part(parent,name,size,cf,color,solid,material)
        local p=Instance.new("Part")
        p.Name,p.Size,p.CFrame=name,size,cf
        p.Anchored,p.Color,p.Material=true,color or ivory,material or Enum.Material.Limestone
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.CanCollide,p.CanQuery,p.CanTouch=solid==true,solid==true,false
        p.CastShadow=solid==true
        p.Parent=parent
        return p
    end
    local function solid(name,size,position)
        return part(room,name,size,CFrame.new(position),ivory,true)
    end
    local function marker(name,size,position)
        local p=part(room,name,size,CFrame.new(position))
        p.Transparency=1
        return p
    end
    local function diamond(frame,radius)
        for i=0,3 do
            local a=Vector3.new(math.cos(i*math.pi/2),0,math.sin(i*math.pi/2))*radius
            local b=Vector3.new(math.cos((i+1)*math.pi/2),0,math.sin((i+1)*math.pi/2))*radius
            part(decor,"DiamondInlay",Vector3.new(.22,.1,(b-a).Magnitude),frame*CFrame.new((a+b)/2)*CFrame.lookAt(Vector3.zero,b-a),gold)
        end
    end
    local function landing(frame,width,depth)
        for x=-width/2+2,width/2-1,4 do for z=-depth/2+2,depth/2-1,4 do
            part(decor,"AzureTile",Vector3.new(3.92,.08,3.92),frame*CFrame.new(x,.06,z),azure,false,Enum.Material.Slate)
        end end
        for _,x in {-width/2,width/2} do
            part(decor,"GoldenBorder",Vector3.new(.3,.12,depth),frame*CFrame.new(x,.14,0),gold)
        end
        for _,z in {-depth/2,depth/2} do
            part(decor,"GoldenBorder",Vector3.new(width,.12,.3),frame*CFrame.new(0,.14,z),gold)
        end
        diamond(frame*CFrame.new(0,.19,0),3.4)
    end
    local function foundation(center,width,depth)
        for row=1,4 do
            part(decor,"FloatingStratum",Vector3.new(width-row*4,4,depth-row*3),CFrame.new(center-Vector3.yAxis*(row*3+2)),row%2==0 and ivory or sand)
        end
    end
    solid("StartIsland",Vector3.new(28,4,28),Vector3.new(-46,50,-24))
    landing(CFrame.new(-46,52,-24),24,24)
    foundation(Vector3.new(-46,50,-24),28,28)
    -- Open eastern rim faces the monolith; solid western protection stops backfalls.
    solid("StartRearParapet",Vector3.new(2,5,28),Vector3.new(-60,54,-24))
    solid("LandingMonolith",Vector3.new(8,88,48),Vector3.new(-8,34,-18))
    local wall=CFrame.fromMatrix(Vector3.new(-12,34,-18),Vector3.zAxis,-Vector3.xAxis,-Vector3.yAxis)
    landing(wall,40,80)
    for _,z in {-42,6} do
        part(decor,"MonolithPilaster",Vector3.new(9,90,2.5),CFrame.new(-8,34,z),sand)
    end
    part(decor,"MonolithCapital",Vector3.new(12,3,52),CFrame.new(-8,79,-18),sand)
    part(decor,"CapitalGold",Vector3.new(12,.35,52),CFrame.new(-8,80.7,-18),gold)
    solid("TransferPlatform",Vector3.new(64,4,48),Vector3.new(0,-10,-4))
    landing(CFrame.new(0,-8,-4),60,44)
    for _,x in {-18,0,20} do diamond(CFrame.new(x,-7.75,14),2.2) end
    foundation(Vector3.new(0,-10,-4),64,48)
    -- Destination shell: one generous opening, offset from spawn and monolith.
    solid("DestinationFloor",Vector3.new(56,4,40),Vector3.new(8,-10,46))
    solid("DestinationRoof",Vector3.new(60,4,44),Vector3.new(8,16,46))
    solid("DestinationBack",Vector3.new(56,24,4),Vector3.new(8,2,66))
    solid("DestinationWest",Vector3.new(4,24,40),Vector3.new(-20,2,46))
    solid("DestinationEast",Vector3.new(4,24,40),Vector3.new(36,2,46))
    solid("EntranceScreen",Vector3.new(32,24,4),Vector3.new(-4,2,26))
    solid("EntranceEastJamb",Vector3.new(8,24,4),Vector3.new(32,2,26))
    solid("EntranceOverhang",Vector3.new(20,7,10),Vector3.new(20,12.5,25))
    -- Passage turn blocks an entrance-to-portal gravity ray, without route gates.
    solid("RecessBarrier",Vector3.new(28,24,4),Vector3.new(-4,2,44))
    landing(CFrame.new(20,-8,36),16,16)
    landing(CFrame.new(20,-8,54),16,16)
    landing(CFrame.new(0,-8,55),20,16)
    landing(CFrame.new(8,18,46),48,32)
    for _,x in {-18,34} do for _,z in {27,64} do
        part(decor,"MonumentColumn",Vector3.new(3,25,3),CFrame.new(x,3,z),sand)
        part(decor,"MonumentCapital",Vector3.new(5,2,5),CFrame.new(x,15,z),ivory)
    end end
    for _,z in {26,66} do
        part(decor,"GoldCornice",Vector3.new(60,.4,2),CFrame.new(8,18.4,z),gold)
    end
    -- Azure pavilion crown and dressed side elevations reuse the established palette.
    for _,side in {-1,1} do
        local roof=CFrame.new(8,21.5,46+side*7)*CFrame.Angles(side*math.rad(22),0,0)
        part(decor,"AzureRoofPanel",Vector3.new(46,.6,15.5),roof,azure,false,Enum.Material.Slate)
        for _,x in {-23,23} do
            part(decor,"RoofGoldRib",Vector3.new(.35,.8,15.7),roof*CFrame.new(x,.2,0),gold)
        end
    end
    part(decor,"RoofGoldRidge",Vector3.new(48,.5,1),CFrame.new(8,24.7,46),gold)
    for _,x in {-22.2,38.2} do
        for row=0,5 do for col=0,8 do
            part(decor,"SideMasonry",Vector3.new(.18,3.85,3.85),CFrame.new(x,-6+row*4,30+col*4),row%2==0 and ivory or sand)
        end end
        local sign=x<0 and -1 or 1
        part(decor,"SideAzureBanner",Vector3.new(.18,14,8),CFrame.new(x+sign*.2,3,46),azure,false,Enum.Material.Fabric)
        diamond(CFrame.new(x+sign*.35,3,46)*CFrame.Angles(0,0,-sign*math.pi/2),2.5)
        part(decor,"SideGoldCornice",Vector3.new(2,.4,42),CFrame.new(x,18.4,46),gold)
    end
    for _,x in {-14,4,33} do
        part(decor,"AzureBanner",Vector3.new(6,14,.18),CFrame.new(x,3,23.55),azure,false,Enum.Material.Fabric)
        diamond(CFrame.new(x,3,23.4)*CFrame.Angles(math.pi/2,0,0),2)
    end
    for _,x in {11,29} do for row=0,3 do
        part(decor,"EntranceArchPier",Vector3.new(2.4,3.5,3),CFrame.new(x,-6+row*3.5,24),sand)
    end end
    for i=-3,3 do
        local y=5.5+(3-math.abs(i))*.7
        part(decor,"EntranceArchStone",Vector3.new(2.7,2.6,3),CFrame.new(20+i*2.5,y,24)*CFrame.Angles(0,0,-i*.16),ivory)
        part(decor,"EntranceArchGold",Vector3.new(2.1,.2,.2),CFrame.new(20+i*2.5,y-1.2,22.4)*CFrame.Angles(0,0,-i*.16),gold)
    end
    for _,z in {23.8,68.2} do for row=0,5 do for col=0,6 do
        local x=-16+col*8
        if z>60 or x<8 or x>30 then
            part(decor,"FacadeMasonry",Vector3.new(7.85,3.85,.14),CFrame.new(x,-6+row*4,z),row%2==0 and ivory or sand)
        end
    end end end
    foundation(Vector3.new(8,-10,46),56,40)
    -- Reuse the established carved portal, vines and distant floating ruins.
    local source=require(script.Parent.FirstAlignment).build()
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    for _,p in source.CelestialRuins:GetChildren() do
        if string.sub(p.Name,1,6)=="Portal" then
            p.CFrame=CFrame.new(0,-8,30)*basis:Inverse()*p.CFrame
            p.Parent=decor
        elseif string.sub(p.Name,1,7)=="Distant" or p.Name=="Cloudbank" then
            p.Parent=decor
        end
    end
    local vine=source.CelestialRuins:FindFirstChild("HangingVine")
    local leaf=source.CelestialRuins:FindFirstChild("VineLeaf")
    for i,anchor in {
        Vector3.new(-58,52,-36),Vector3.new(-34,52,-36),
        Vector3.new(-12.4,80,-38),Vector3.new(-12.4,80,-32),Vector3.new(-12.4,80,0),
        Vector3.new(-28,-8,18),Vector3.new(28,-8,18),
        Vector3.new(-18,18,23.5),Vector3.new(8,18,23.5),Vector3.new(33,18,23.5),
        Vector3.new(-21,18,60),Vector3.new(37,18,60),
    } do
        if vine and leaf then
            local length=5+i%4*1.5
            local stem=vine:Clone()
            stem.Size=Vector3.new(.24,length,.28)
            stem.CFrame=CFrame.new(anchor-Vector3.yAxis*length/2)
            stem.Parent=decor
            for j=1,math.floor(length) do
                local frond=leaf:Clone()
                frond.CFrame=CFrame.new(anchor+Vector3.new((j%2==0 and 1 or -1)*.35,-j,0))*CFrame.Angles(0,j*.8,.3)
                frond.Parent=decor
            end
        end
    end
    source:Destroy()
    local glow=part(decor,"PortalRadiance",Vector3.new(7,10,.15),CFrame.new(0,-2,60.5),gold,false,Enum.Material.Neon)
    glow.Transparency=.4
    local light=Instance.new("PointLight")
    light.Color,light.Brightness,light.Range=gold,1,20
    light.Parent=glow
    diamond(CFrame.new(0,-2,59.5)*CFrame.Angles(math.pi/2,0,0),2.4)
    marker("StartPad",Vector3.new(6,.5,6),Vector3.new(-46,52.3,-24))
    marker("CameraFocus",Vector3.one,Vector3.new(0,24,10))
    marker("GoalPad",Vector3.new(7,6,3),Vector3.new(0,-5,59)).CanTouch=true
    marker("FallZone",Vector3.new(270,3,270),Vector3.new(0,-62,0)).CanTouch=true
    return room
end
return Descent
