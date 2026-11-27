-- PP-LV04-BUILD-001. Stationary edit-time construction; production systems only.
local Aqueduct = {}
function Aqueduct.build()
    local room = Instance.new("Model")
    room.Name = "Stage4"
    room:SetAttribute("BuildId", "PP-LV04-BUILD-001")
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
        p.CastShadow=true
        p.Parent=parent
        return p
    end
    local function marker(name,size,cf)
        local p=part(room,name,size,cf)
        p.Transparency,p.CastShadow=1,false
        return p
    end
    local function lane(frame,length,width)
        for x=-width/2+2,width/2-1,4 do
            for z=-length/2+2,length/2-1,4 do
                part(decor,"AzureTile",Vector3.new(3.92,.06,3.92),frame*CFrame.new(x,.04,z),azure,false,Enum.Material.Slate)
            end
        end
        for _,x in {-width/2,width/2} do
            part(decor,"GoldenPathEdge",Vector3.new(.13,.09,length),frame*CFrame.new(x,.09,0),gold)
        end
        for i=0,3 do
            local a=Vector3.new(math.cos(i*math.pi/2)*2.5,0,math.sin(i*math.pi/2)*2.5)
            local b=Vector3.new(math.cos((i+1)*math.pi/2)*2.5,0,math.sin((i+1)*math.pi/2)*2.5)
            part(decor,"DiamondInlay",Vector3.new(.2,.1,(b-a).Magnitude),frame*CFrame.new((a+b)/2+Vector3.yAxis*.14)*CFrame.lookAt(Vector3.zero,b-a),gold)
        end
    end
    -- Equal elevation, distinct world-X/Z depths. Broad permanent islands and
    -- three 12-stud optical spans; none of the supports provides collision.
    for i,z in {-48,-16,16,48} do
        local name=({"StartTerrace","FirstWalkway","SecondWalkway","DestinationTerrace"})[i]
        part(room,name,Vector3.new(24,4,20),CFrame.new(0,-2,z),ivory,true,Enum.Material.Limestone)
        lane(CFrame.new(0,0,z),20,12)
        for _,x in {-10,10} do
            for _,dz in {-6,6} do
                part(decor,"PillarFoot",Vector3.new(4.6,2,4.6),CFrame.new(x,-33,z+dz),sand)
                for row=0,6 do
                    part(decor,"SandstonePillar",Vector3.new(3.2,3.9,3.2),CFrame.new(x,-29+row*4,z+dz),ivory)
                end
                part(decor,"ArchCapital",Vector3.new(4.8,1.4,4.8),CFrame.new(x,-4.8,z+dz),sand)
            end
            -- Voussoirs form two monumental arches beneath each walkway.
            for k=0,8 do
                local angle=math.pi*k/8
                local y=-14+8*math.sin(angle)
                local zz=z+8*math.cos(angle)
                part(decor,"ArchVoussoir",Vector3.new(3.2,2.8,3.5),CFrame.new(x,y,zz)*CFrame.Angles(angle-math.pi/2,0,0),ivory)
            end
            for k=0,4 do
                part(decor,"CorniceBlock",Vector3.new(2,.8,3.9),CFrame.new(x,-.5,z-8+k*4),sand)
            end
        end
    end
    local route=Instance.new("Folder")
    route.Name,route.Parent="AqueductRoute",room
    for i,z in {-32,0,32} do
        part(route,"OpticalSpan"..i,Vector3.new(12,2,12),CFrame.new(0,-1,z),azure,true,Enum.Material.Slate)
        for _,edge in {{"Left",-6},{"Right",6}} do
            marker("Near"..i..edge[1],Vector3.one*.1,CFrame.new(edge[2],0,z-6))
            marker("Far"..i..edge[1],Vector3.one*.1,CFrame.new(edge[2],0,z+6))
        end
    end
    -- Destination floor and wall meet at local Z=58 without a lip.
    part(room,"TowerWall",Vector3.new(24,44,4),CFrame.new(0,22,60),ivory,true)
    local wall=CFrame.fromMatrix(Vector3.new(0,0,58),Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis)
    lane(wall*CFrame.new(0,0,22),44,12)
    for _,x in {-10,10} do
        for y=2,42,4 do
            part(decor,"TowerMasonry",Vector3.new(3.8,3.9,.15),CFrame.new(x,y,57.98),ivory,false,Enum.Material.Limestone)
        end
        part(decor,"TowerCrown",Vector3.new(5,2,6),CFrame.new(x,44,60),sand)
    end
    -- Exact portal architecture/environment assets from First Alignment.
    local source=require(script.Parent.FirstAlignment).build()
    local inverse=basis:Inverse()
    local portal=wall*CFrame.new(0,0,34)
    for _,p in source.CelestialRuins:GetChildren() do
        local cf=inverse*p.CFrame
        local name=p.Name
        if string.sub(name,1,6)=="Portal" or (name=="DiamondInlay" and cf.Position.Y>6 and cf.Position.Z>28) then
            p.CFrame=basis*portal*CFrame.new(0,0,-29)*cf
            p.Parent=decor
        elseif string.sub(name,1,7)=="Distant" or name=="Cloudbank" then
            p.Parent=decor
        elseif name=="HangingVine" or name=="VineLeaf" then
            for _,z in {-48,-16,16,48} do
                local clone=p:Clone()
                clone.CFrame=basis*CFrame.new(cf.Position.X,cf.Position.Y-2,z+(cf.Position.Z%16)-8)*cf.Rotation
                clone.Parent=decor
            end
            p.CFrame=basis*CFrame.new(cf.Position.X,42+cf.Position.Y,57.6)*cf.Rotation
            p.Parent=decor
        elseif cf.Position.Z < -16 and (name=="ColumnFoot" or name=="IvoryColumn" or name=="Capital" or name=="GoldenBanner") then
            p.CFrame=basis*CFrame.new(0,0,-22)*cf;p.Parent=decor
        end
    end
    source:Destroy()
    marker("StartPad",Vector3.new(6,.5,6),CFrame.new(0,.3,-52)*CFrame.Angles(0,math.pi,0))
    local goal=marker("GoalPad",Vector3.new(7,6,3),portal*CFrame.new(0,3,0))
    goal.CanTouch=true
    marker("CameraFocus",Vector3.one,CFrame.new(0,12,-20))
    local fall=marker("FallZone",Vector3.new(300,3,300),CFrame.new(0,-60,0))
    fall.CanTouch=true
    return room
end
return Aqueduct
