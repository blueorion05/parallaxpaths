-- PP-LV08-BUILD-001. Pitch-only private stairway; conventional forgiving jumps.
local Level={}
function Level.build()
    local room=Instance.new("Model");room.Name="Stage8";room:SetAttribute("BuildId","PP-LV08-BUILD-001")
    local ivory=Color3.fromRGB(232,221,189)
    local sand=Color3.fromRGB(198,158,103)
    local azure=Color3.fromRGB(51,113,168)
    local gold=Color3.fromRGB(244,184,51)
    local decor=Instance.new("Folder");decor.Name="CelestialRuins";decor.Parent=room
    local stair=Instance.new("Model");stair.Name="PivotStaircase";stair.Parent=room
    local trim=Instance.new("Folder");trim.Name="CelestialRuins";trim.Parent=stair
    local function part(parent,name,size,cf,color,solid,material)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf
        p.Color=color or ivory;p.Material=material or Enum.Material.Sandstone;p.Anchored=true
        p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
        p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false;p.CastShadow=solid==true;p.Parent=parent
        return p
    end
    local function block(parent,name,size,x,y,z,color,solid,material)
        return part(parent,name,size,CFrame.new(x,y,z),color,solid,material)
    end
    local function diamond(parent,x,y,z,r)
        for i=0,3 do
            local a=Vector3.new(math.cos(i*math.pi/2)*r,0,math.sin(i*math.pi/2)*r)
            local b=Vector3.new(math.cos((i+1)*math.pi/2)*r,0,math.sin((i+1)*math.pi/2)*r)
            part(parent,"DiamondInlay",Vector3.new(.16,.08,(b-a).Magnitude),CFrame.new(x,y,z)*CFrame.new((a+b)/2)*CFrame.lookAt(Vector3.zero,b-a),gold)
        end
    end
    local function paving(parent,x,top,z,w,d)
        for tx=-w/2+2,w/2-1,4 do for tz=-d/2+2,d/2-1,4 do
            block(parent,"AzureTile",Vector3.new(3.9,.06,3.9),x+tx,top+.04,z+tz,azure,false,Enum.Material.Slate)
        end end
        for _,dx in {-w/2,w/2} do block(parent,"GoldEdge",Vector3.new(.2,.12,d),x+dx,top+.1,z,gold) end
        diamond(parent,x,top+.13,z,math.min(2.5,w/4))
    end
    local function island(name,x,top,z,w,d,depth)
        block(room,name,Vector3.new(w,depth,d),x,top-depth/2,z,ivory,true,Enum.Material.Limestone)
        paving(decor,x,top,z,w-2,d-2)
        -- Solid tapered foundations discourage direct flight under the landing route.
        for i=1,3 do block(room,name.."Foundation"..i,Vector3.new(w-i*2,3,d-i*2),x,top-depth-i*3+1.5,z,sand,true) end
        for _,dx in {-w/2+.6,w/2-.6} do for _,dz in {-d/2+.6,d/2-.6} do
            block(decor,"CornerGold",Vector3.new(1.2,.18,1.2),x+dx,top+.12,z+dz,gold)
        end end
    end
    island("StartIsland",0,8,-44.25,36,37.5,5)
    island("UpperLanding",0,24,33.5,18,12,3)
    island("JumpPlatform1",6,26,52,16,16,3)
    island("JumpPlatform2",-3,28,73,16,16,3)
    island("JumpPlatform3",7,30,94,16,16,3)
    island("DestinationFloor",16,32,120,30,24,5)
    -- A continuous support plane keeps the spherical gravity collider from
    -- catching on discrete risers. Visible treads retain the authored stair profile.
    local slope=math.atan(17/51)
    local support=part(stair,"StairSupport",Vector3.new(14,.6,math.sqrt(51*51+17*17)),
        CFrame.new(0,16.5-.3/math.cos(slope),.5)*CFrame.Angles(-slope,0,0),ivory,true,Enum.Material.Limestone)
    support.Transparency=1
    -- 17 broad three-stud treads with one-stud visual risers.
    for i=0,16 do
        local z=-23.5+i*3;local top=8+i
        block(stair,"StairTread"..i,Vector3.new(14,1.5,3),0,top-.75,z,ivory,false,Enum.Material.Limestone)
        block(trim,"AzureTread",Vector3.new(12,.06,2.8),0,top+.04,z,azure,false,Enum.Material.Slate)
        block(trim,"GoldenNosing",Vector3.new(14,.12,.18),0,top+.08,z-1.35,gold)
        for _,x in {-7.5,7.5} do block(trim,"StairCheek",Vector3.new(1,2.6,3),x,top-.5,z,sand) end
    end
    for _,x in {-8.1,8.1} do
        local disk=part(trim,"GoldenCentralPivot",Vector3.new(1.2,7,7),CFrame.new(x,16,.5),gold,false,Enum.Material.Metal)
        disk.Shape=Enum.PartType.Cylinder
        local inset=part(trim,"PivotAzureInset",Vector3.new(1.25,5.3,5.3),CFrame.new(x,16,.5),azure,false,Enum.Material.Slate);inset.Shape=Enum.PartType.Cylinder
        local hub=part(trim,"PivotGoldenHub",Vector3.new(1.35,2.8,2.8),CFrame.new(x,16,.5),gold,false,Enum.Material.Metal);hub.Shape=Enum.PartType.Cylinder
    end
    local pivot=CFrame.new(0,16,.5);stair.WorldPivot=pivot;stair:SetAttribute("AlignedPivot",pivot);stair:SetAttribute("InitialPitch",55)
    stair:PivotTo(pivot*CFrame.Angles(math.rad(55),0,0))
    for _,x in {-11,11} do
        block(room,"PivotPier",Vector3.new(4,16,6),x,7,.5,sand,true)
        block(decor,"PierCapital",Vector3.new(5,1,7),x,15.5,.5,ivory)
        block(decor,"PierAzurePanel",Vector3.new(.15,10,3),x+(x<0 and -2.1 or 2.1),8,.5,azure,false,Enum.Material.Slate)
        block(decor,"PierGoldFoot",Vector3.new(4.5,.6,6.5),x,-.7,.5,gold)
    end
    block(room,"ObjectPedestal",Vector3.new(5,4,5),-11,10,-43,ivory,true,Enum.Material.Limestone)
    block(decor,"PedestalCapital",Vector3.new(6,1,6),-11,12.5,-43,gold)
    local sphere=block(decor,"GoldenObjectSphere",Vector3.one*3.5,-11,15,-43,gold,false,Enum.Material.Neon);sphere.Shape=Enum.PartType.Ball
    local light=Instance.new("PointLight");light.Color=gold;light.Range=15;light.Brightness=.6;light.Parent=sphere
    -- Reuse established portal, distant ruins, clouds and vegetation assets.
    local source=require(script.Parent.FirstAlignment).build()
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    for _,p in source.CelestialRuins:GetChildren() do
        if p.Name:sub(1,6)=="Portal" then p.CFrame=CFrame.new(16,32,97)*basis:Inverse()*p.CFrame;p.Parent=decor
        elseif p.Name:sub(1,7)=="Distant" or p.Name=="Cloudbank" then p.Parent=decor end
    end
    local vine=source.CelestialRuins:FindFirstChild("HangingVine")
    local leaf=source.CelestialRuins:FindFirstChild("VineLeaf")
    for i,a in {Vector3.new(-17,8,-59),Vector3.new(17,8,-59),Vector3.new(29,32,130),Vector3.new(3,32,130),Vector3.new(12,26,55),Vector3.new(-9,28,76)} do
        if vine and leaf then
            local v=vine:Clone();v.CFrame=CFrame.new(a-Vector3.yAxis*3);v.Parent=decor
            for j=1,6 do local l=leaf:Clone();l.CFrame=CFrame.new(a+Vector3.new((j%2-.5)*.7,-j,0))*CFrame.Angles(0,i+j,.3);l.Parent=decor end
        end
    end
    source:Destroy()
    -- Low entrance columns and banners stay well outside the stair's swept volume.
    for _,x in {-15,15} do
        block(room,"EntranceColumn",Vector3.new(3,17,3),x,16.5,-56,sand,true)
        block(decor,"ColumnCapital",Vector3.new(4.5,1.5,4.5),x,25.5,-56,ivory)
        block(decor,"AzureBanner",Vector3.new(2.5,9,.15),x,18,-54.3,azure,false,Enum.Material.Fabric)
        block(decor,"BannerGoldBar",Vector3.new(3,.3,.3),x,22.5,-54,gold)
    end
    block(decor,"EntranceLintel",Vector3.new(34,2,4),0,27,-56,ivory)
    block(decor,"LintelGoldCrest",Vector3.new(5,.35,4.2),0,28.2,-56,gold)
    local glow=block(decor,"PortalRadiance",Vector3.new(7,10,.15),16,38,127.5,gold,false,Enum.Material.Neon);glow.Transparency=.35
    local function marker(name,size,x,y,z)
        local p=block(room,name,size,x,y,z);p.Transparency=1;return p
    end
    marker("StartPad",Vector3.new(6,.5,6),4,8.3,-48)
    marker("CameraFocus",Vector3.one,0,24,30)
    marker("GoalPad",Vector3.new(7,6,3),16,35,126).CanTouch=true
    marker("FallZone",Vector3.new(300,3,340),0,-52,35).CanTouch=true
    return room
end
return Level
