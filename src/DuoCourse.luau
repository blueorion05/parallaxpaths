-- PP-DUO-002. One continuous authored environment; never part of Solo registry.
local Course={ID=-1,ORIGIN=Vector3.new(6000,60,0),LENGTH=120}
-- One authored envelope for the entire aqueduct, including wall/ceiling jumps.
-- Local centre limits leave clearance around the highest supports and side piers.
Course.recoveryMin=Vector3.new(-20,-26,-48)
Course.recoveryMax=Vector3.new(1220,58,48)
Course.unsupportedSeconds=4
function Course.outside(position)
    local p=position-Course.ORIGIN;local a,b=Course.recoveryMin,Course.recoveryMax
    return p.X<a.X or p.X>b.X or p.Y<a.Y or p.Y>b.Y or p.Z<a.Z or p.Z>b.Z
end
Course.names={"Linked Beginning","The Broken Walkway","Rising Together","The Suspended Gap","Rotating Corridor",
    "Shifting Perspective","Hazard Passage","The Split Horizon","Gravity Relay","Twin Alignment"}
local optical={[1]=true,[2]=true,[6]=true,[8]=true,[10]=true}
function Course.profile(section)
    section=math.clamp(section or 1,1,10)
    local routes={}
    if optical[section] then
        for index=1,(section==6 or section==8 or section==10) and 2 or 1 do
            local prefix=string.format("Duo%02d_%d",section,index)
            table.insert(routes,{route=prefix,pairs={{prefix.."NearL",prefix.."FarL"},{prefix.."NearR",prefix.."FarR"}},tolerance=index==1 and .12 or .09})
        end
    end
    return {id=-1,name="Twin Paths",chapter=Course.names[section],mechanic="Duo",movementRadius=850,
        radius=optical[section] and 100 or 34,height=optical[section] and 16 or 23,yaw=90,fov=60,
        camera={lockOrigin=optical[section]==true,weight=0},opticalBridges=routes,
        environment={clock=13.2,ambient=Color3.fromRGB(155,161,172),density=.12},hint="Two roles. One path.",optionalHint=true}
end
function Course.focus(index) return Course.ORIGIN+Vector3.new((index-1)*120+44,4,0) end
function Course.create(parent)
    local room=Instance.new("Model");room.Name="SharedStage-1";room:SetAttribute("ParallaxDuoCourse",3)
    local C={stone=Color3.fromRGB(199,187,160),sand=Color3.fromRGB(165,143,111),gold=Color3.fromRGB(193,157,83),
        blue=Color3.fromRGB(118,143,142),cyan=Color3.fromRGB(92,177,188),navy=Color3.fromRGB(18,43,65),leaf=Color3.fromRGB(79,126,102)}
    local function part(target,name,size,cf,color,solid,material)
        local p=Instance.new("Part");p.Name,p.Size,p.CFrame=name,size,CFrame.new(Course.ORIGIN)*cf
        p.Anchored=true;p.CanCollide,p.CanQuery,p.CanTouch=solid==true,solid==true,false;p.Material=material or Enum.Material.Limestone
        p.Color=color or C.stone;p.CastShadow=solid==true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=target;return p
    end
    local function marker(name,size,cf)
        local p=part(room,name,size,cf,C.gold,false);p.Transparency=1;return p
    end
    marker("CameraFocus",Vector3.one,CFrame.new(600,4,0))
    marker("StartPad",Vector3.new(8,.2,8),CFrame.new(6,.1,0))
    marker("GoalPad",Vector3.new(7,7,12),CFrame.new(1192,3.5,0))
    local definitions={}
    for i=1,10 do
        local x=(i-1)*120;local f=CFrame.new(x,0,0)
        local model=Instance.new("Model");model.Name=string.format("Gallery%02d",i);model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;model.Parent=room
        local definition={index=i,nodes={},frame=f,profile=Course.profile(i)};definitions[i]=definition
        local function block(name,size,cf,color,solid,material) return part(model,name,size,f*cf,color,solid,material) end
        local function surface(name,a,b,y,z,width)
            return block(name,Vector3.new(b-a,2,width or 18),CFrame.new((a+b)/2,y-1,z or 0),C.blue,true,Enum.Material.Slate)
        end
        local function node(p,point,up,options)
            local value={part=p.Name,point=point or p.Position-Course.ORIGIN-Vector3.new(x,0,0),up=up or Vector3.yAxis}
            for k,v in options or {} do value[k]=v end
            table.insert(definition.nodes,value);return p
        end
        local function bridge(index,a,b)
            local prefix=string.format("Duo%02d_%d",i,index)
            local route=Instance.new("Model");route.Name=prefix;route.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;route.Parent=room
            local d=b-a;local frame=CFrame.lookAt((a+b)/2,b)
            local deck=part(route,"Deck",Vector3.new(10,2,d.Magnitude),f*frame*CFrame.new(0,-1,0),Color3.fromRGB(55,106,123),true,Enum.Material.Slate)
            deck:SetAttribute("DuoSection",i)
            for _,edge in {{"L",-5},{"R",5}} do
                local near=frame*Vector3.new(edge[2],0,d.Magnitude/2)
                local far=frame*Vector3.new(edge[2],0,-d.Magnitude/2)
                marker(prefix.."Near"..edge[1],Vector3.one*.15,f*CFrame.new(near))
                marker(prefix.."Far"..edge[1],Vector3.one*.15,f*CFrame.new(far))
                part(route,"GoldCutEdge",Vector3.new(.16,.1,d.Magnitude),f*frame*CFrame.new(edge[2],.07,0),C.gold,false,Enum.Material.Metal):SetAttribute("DuoSection",i)
                for _,point in {near,far} do block("CutLandmark",Vector3.new(.4,.12,.7),CFrame.new(point+Vector3.yAxis*.07),C.gold,false,Enum.Material.Metal) end
            end
            node(deck,(a+b)/2,Vector3.yAxis,{route=index,crossing=true,reference=prefix.."/Deck",from=a,to=b})
            return deck
        end
        local function wall(name,at,bottom,top)
            return block(name,Vector3.new(2,top-bottom,22),CFrame.new(at,(bottom+top)/2,0),C.stone,true)
        end
        local function ramp(a,b,top)
            local delta=Vector3.new(b-a,-top,0);local mid=Vector3.new((a+b)/2,top/2-1,0)
            local tangent=delta.Unit;local cf=CFrame.fromMatrix(mid,tangent,Vector3.new(-tangent.Y,tangent.X,0),Vector3.zAxis)
            return block("DescentRamp",Vector3.new(delta.Magnitude,2,20),cf,C.stone,true)
        end
        local function hazard(name,cf,size)
            local pit=name=="RecoveryMist"
            local p=block(name,size,cf,pit and C.navy or Color3.fromRGB(255,84,28),true,pit and Enum.Material.Slate or Enum.Material.Neon);p:SetAttribute("ParallaxHazard",true)
            block("BasaltEdge",size+Vector3.new(.3,-.02,.3),cf*CFrame.new(0,-.1,0),Color3.fromRGB(58,42,35),false,Enum.Material.Basalt)
        end
        -- An inhabited, continuous aqueduct: recessed galleries, shared piers,
        -- staggered exterior buttresses, open crowns and visible return pits.
        block("Undercroft",Vector3.new(118,3,66),CFrame.new(58,-18.5,0),C.sand,true)
        hazard("RecoveryMist",CFrame.new(58,-16.6,0),Vector3.new(118,.6,66))
        for _,side in {-1,1} do
            block("GalleryParapet",Vector3.new(118,4,2),CFrame.new(58,1,side*34),C.sand,true)
            block("CarvedFrieze",Vector3.new(118,.5,.3),CFrame.new(58,3.2,side*32.9),C.gold,false)
            for j=0,4 do
                block("LimestonePier",Vector3.new(3,35,3),CFrame.new(j*24,14,side*31),C.stone,true)
                block("GildedCapital",Vector3.new(4,.5,4),CFrame.new(j*24,31.5,side*31),C.gold,false,Enum.Material.Metal)
                if j%2==i%2 then
                    block("GardenBasin",Vector3.new(6,2,4),CFrame.new(j*24,1,side*27),C.stone,true)
                    block("GardenCanopy",Vector3.new(6,4,4),CFrame.new(j*24,4,side*27),C.leaf,false,Enum.Material.Grass)
                end
            end
        end
        for j=0,2 do
            block("CrownBeam",Vector3.new(2,2,66),CFrame.new(j*48,32,0),C.stone,false)
            block("CrownKey",Vector3.new(4,3,4),CFrame.new(j*48,33,0)*CFrame.Angles(0,math.pi/4,0),i%2==0 and C.cyan or C.gold,false)
        end
        -- Non-colliding landmarks distinguish the galleries without adding a
        -- second traversal surface or obstructing the shared spherical body.
        local function arch(name,center,radius,tilt,color)
            for segment=0,11 do
                local angle=math.pi*segment/11
                local cf=CFrame.new(center)*CFrame.Angles(0,tilt,0)*CFrame.new(math.cos(angle)*radius,math.sin(angle)*radius,0)*CFrame.Angles(0,0,angle+math.pi/2)
                block(name,Vector3.new(radius*.31,1.1,1.5),cf,color,false)
            end
        end
        if i==1 then
            arch("LinkedCrown",Vector3.new(10,22,-22),7,0,C.gold)
            arch("LinkedCrown",Vector3.new(18,22,-22),7,0,C.cyan)
        elseif i==2 then
            for j=0,4 do block("BrokenCornice",Vector3.new(5,1.5,5),CFrame.new(30+j*9,22+j%2*3,-23)*CFrame.Angles(0,j*.18,.12*j),C.stone,false)end
        elseif i==3 then
            for j=0,4 do block("AscendingFin",Vector3.new(2,8+j*4,6),CFrame.new(28+j*5,12+j*2,-23),j%2==0 and C.gold or C.stone,false)end
        elseif i==4 then
            arch("SuspendedRib",Vector3.new(54,25,-21),10,math.pi/2,C.stone)
            block("SuspendedKeystone",Vector3.new(4,4,4),CFrame.new(54,34,-21)*CFrame.Angles(0,math.pi/4,0),C.gold,false)
        elseif i==5 then
            for j=0,4 do block("CorridorGyre",Vector3.new(13,.8,1),CFrame.new(28+j*10,29,-22)*CFrame.Angles(0,0,j*math.pi/8),j%2==0 and C.cyan or C.gold,false)end
        elseif i==6 then
            arch("PerspectiveArc",Vector3.new(45,22,-22),10,math.pi/3,C.gold)
            arch("PerspectiveArc",Vector3.new(65,22,-22),7,-math.pi/3,C.cyan)
        elseif i==7 then
            for j=0,3 do block("BasaltSpire",Vector3.new(4,14+j*3,5),CFrame.new(22+j*16,10+j*1.5,-23)*CFrame.Angles(0,.4,0),Color3.fromRGB(64,57,52),false,Enum.Material.Basalt)end
        elseif i==8 then
            arch("SplitHorizon",Vector3.new(40,23,-23),11,0,C.cyan)
            arch("SplitHorizon",Vector3.new(65,24,23),8,math.pi/2,C.gold)
        elseif i==9 then
            for j=0,3 do arch("RelayRib",Vector3.new(30+j*16,28,-23),5,j*math.pi/5,j%2==0 and C.stone or C.gold)end
        else
            arch("TwinLaurel",Vector3.new(107,7,-14),12,math.pi/2,C.gold)
            arch("TwinLaurel",Vector3.new(107,7,14),12,math.pi/2,C.cyan)
            block("VictoryCrown",Vector3.new(3,3,3),CFrame.new(111,20,0)*CFrame.Angles(0,math.pi/4,0),C.gold,false)
        end
        -- Recessed passage framing makes the connection to the next gallery clear.
        for _,z in {-20,20} do block("ExitBaffle",Vector3.new(3,26,26),CFrame.new(116,11,z),C.stone,true) end
        local entry=surface("Entry",0,18,0)
        node(entry,Vector3.new(10,0,0))
        if i==1 then
            bridge(1,Vector3.new(18,0,0),Vector3.new(34,0,0));surface("Walkway",34,100,0)
        elseif i==2 then
            bridge(1,Vector3.new(18,0,0),Vector3.new(34,0,0))
            local launch=surface("Launch",34,50,0);node(launch,Vector3.new(44,0,0))
            local land=surface("JumpLanding",56,100,0);node(land,Vector3.new(64,0,0),nil,{jumpFrom="Launch"})
        elseif i==3 or i==4 or i==7 then
            local at=i==4 and 56 or i==7 and 62 or 36
            local launch=surface("Launch",18,i==4 and 42 or at-3,0)
            if i==4 then node(launch,Vector3.new(33,0,0)) end
            if i==7 then
                hazard("CorruptedFloorA",CFrame.new(28,.09,0),Vector3.new(1.2,.18,18))
                hazard("CorruptedFloorB",CFrame.new(42,.09,0),Vector3.new(1.2,.18,18))
            end
            local w=wall("AscentWall",at,0,24)
            node(w,Vector3.new(at-1,19,0),-Vector3.xAxis,i==4 and {jumpFrom="Launch"} or nil)
            block("CrestBevel",Vector3.new(4,4,16),CFrame.new(at,22,0)*CFrame.Angles(0,0,math.pi/4),C.stone,true)
            if i==7 then hazard("CorruptedWall",CFrame.new(at-1.1,12,0),Vector3.new(.2,1.2,22)) end
            local top=surface("UpperLanding",at,at+15,24);node(top,Vector3.new(at+8,24,0))
            ramp(at+15,100,24)
        elseif i==5 or i==9 then
            local first=wall("FirstWall",36,0,18)
            if i==9 then
                local landing=surface("RelayLanding",24,33,0);node(landing,Vector3.new(29,0,0),nil,{jumpFrom="Entry"})
            else surface("Approach",18,33,0) end
            node(first,Vector3.new(35,18,0),-Vector3.xAxis)
            local ceiling=block("CeilingPath",Vector3.new(35,2,22),CFrame.new(52.5,25,0),C.blue,true,Enum.Material.Slate)
            node(ceiling,Vector3.new(54,24,0),-Vector3.yAxis)
            local second=wall("DescentWall",70,8,24);node(second,Vector3.new(69,11,0),-Vector3.xAxis)
            surface("ReturnFloor",64,i==9 and 82 or 100,0)
            if i==9 then
                local exit=surface("RelayExit",88,100,0);node(exit,Vector3.new(96,0,0),nil,{jumpFrom="ReturnFloor"})
            end
        elseif i==6 or i==8 then
            bridge(1,Vector3.new(18,0,0),Vector3.new(32,0,0))
            local mid=surface("MiddleCourt",32,44,0);node(mid,Vector3.new(40,0,0))
            if i==8 then
                local land=surface("HorizonLanding",50,62,0);node(land,Vector3.new(56,0,0),nil,{jumpFrom="MiddleCourt"})
                block("TurningApron",Vector3.new(12,2,24),CFrame.new(56,-1,8),C.blue,true,Enum.Material.Slate)
            else block("TurningApron",Vector3.new(12,2,26),CFrame.new(42,-1,8),C.blue,true,Enum.Material.Slate) end
            block("SightlineBaffle",Vector3.new(3,14,16),CFrame.new(48,6,i==8 and -14 or 0),C.stone,true)
            local a=i==8 and Vector3.new(60,0,14) or Vector3.new(44,0,18)
            local b=i==8 and Vector3.new(76,0,24) or Vector3.new(68,0,28)
            bridge(2,a,b)
            block("HorizonGallery",Vector3.new(98-b.X,2,18),CFrame.new((98+b.X)/2,-1,26),C.blue,true,Enum.Material.Slate)
            block("ReturnColonnade",Vector3.new(12,2,32),CFrame.new(94,-1,12),C.blue,true,Enum.Material.Slate)
        elseif i==10 then
            bridge(1,Vector3.new(18,0,0),Vector3.new(34,0,0))
            surface("Approach",34,43,0)
            local w=wall("TwinWall",46,0,24);node(w,Vector3.new(45,19,0),-Vector3.xAxis)
            block("CrestBevel",Vector3.new(4,4,16),CFrame.new(46,22,0)*CFrame.Angles(0,0,math.pi/4),C.stone,true)
            local top=surface("TwinApron",46,62,24,0,22);node(top,Vector3.new(55,24,0))
            bridge(2,Vector3.new(62,24,0),Vector3.new(78,24,10))
            surface("TwinCrown",78,85,24,8,28);ramp(85,105,24)
        end
        local exit=surface("CheckpointLanding",100,120,0,0,24)
        node(exit,Vector3.new(110,0,0))
        local checkpoint=marker("Checkpoint"..i,Vector3.new(9,7,16),f*CFrame.new(111,3.5,0))
        checkpoint:SetAttribute("DuoCheckpoint",i)
        local spawn=marker("Recovery"..i,Vector3.new(6,.2,6),f*CFrame.new(112,.1,0))
        definition.checkpoint=checkpoint.Name;definition.spawn=spawn.Name
        block("CheckpointInlay",Vector3.new(8,.08,16),CFrame.new(111,.06,0),C.gold,false,Enum.Material.Metal)
        for _,s in {-1,1} do
            block("CheckpointObelisk",Vector3.new(1.5,10,1.5),CFrame.new(111,5,s*11),C.stone,true)
            block("CheckpointRole",Vector3.new(1.6,1.5,1.6),CFrame.new(111,10,s*11),s==-1 and C.cyan or C.gold,false,Enum.Material.Neon)
        end
        local sign=require(script.Parent.ParallaxNexusSignage)
        sign.build(model,CFrame.new(Course.ORIGIN)*f*CFrame.new(4,6,-16)*CFrame.Angles(0,math.pi,0),"GalleryTitle",Course.names[i],"TWIN PATHS",i%2==0 and "Portal" or "Star",Vector2.new(12,3.4))
        model:SetAttribute("DuoSection",i)
        room:SetAttribute("DuoNodeCount"..i,#definition.nodes)
    end
    require(script.Parent.ParallaxDuoArchitecture).apply(room)
    room.Parent=parent
    return room,definitions
end
return Course
