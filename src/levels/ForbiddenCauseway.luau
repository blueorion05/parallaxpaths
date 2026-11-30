-- PP-LV09-BUILD-001. Stationary authored ruins; shared gravity/optics/gateway.
local Causeway={}
function Causeway.build()
    local room=Instance.new("Model")
    room.Name="Stage9";room:SetAttribute("BuildId","PP-LV09-BUILD-001")
    local decor=Instance.new("Folder");decor.Name="CelestialRuins";decor.Parent=room
    local ivory=Color3.fromRGB(232,221,189)
    local sand=Color3.fromRGB(198,158,103)
    local gold=Color3.fromRGB(244,184,51)
    local azure=Color3.fromRGB(51,113,168)
    local function part(parent,name,size,cf,color,solid,material)
        local p=Instance.new("Part")
        p.Name,p.Size,p.CFrame=name,size,cf
        p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch=true,solid==true,solid==true,false
        p.Color,p.Material=color or ivory,material or Enum.Material.Sandstone
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.CastShadow=solid==true;p.Parent=parent;return p
    end
    local function line(name,a,b,width,color,frame,material)
        return part(decor,name,Vector3.new(width,width,(b-a).Magnitude),frame*CFrame.lookAt((a+b)/2,b),color,false,material)
    end
    local function diamond(frame,r)
        for i=0,3 do
            local a=Vector3.new(math.cos(i*math.pi/2)*r,.12,math.sin(i*math.pi/2)*r)
            local b=Vector3.new(math.cos((i+1)*math.pi/2)*r,.12,math.sin((i+1)*math.pi/2)*r)
            line("GoldenDiamond",a,b,.14,gold,frame)
        end
    end
    local function lane(frame,width,length)
        for x=-width/2+2,width/2-1,4 do for z=-length/2+2,length/2-1,4 do
            local tint=Color3.fromRGB(48+(z%3)*3,107+(x%3)*3,160+(z%2)*4)
            part(decor,"AzurePaving",Vector3.new(3.92,.06,3.92),frame*CFrame.new(x,.035,z),tint,false,Enum.Material.Slate)
        end end
        for _,x in {-width/2,width/2} do
            part(decor,"GoldenPathEdge",Vector3.new(.15,.09,length),frame*CFrame.new(x,.09,0),gold)
        end
    end
    local function island(name,x,top,z,width,length,rotation)
        local frame=CFrame.new(x,top,z)*(rotation or CFrame.identity)
        part(room,name,Vector3.new(width,3,length),frame*CFrame.new(0,-1.5,0),ivory,true,Enum.Material.Limestone)
        for row=1,3 do
            part(decor,"FloatingStratum",Vector3.new(width-row*3,3,length-row*3),frame*CFrame.new((row%2-.5),-3-row*2.5,0),sand)
        end
        lane(frame,width-4,length)
        for _,side in {-1,1} do for dz=-length/2+2,length/2-1,4 do
            part(decor,"CorniceBlock",Vector3.new(1.6,.8,3.85),frame*CFrame.new(side*(width/2-.7),-.35,dz),sand)
        end end
        return frame
    end
    local function column(x,y,z,height,banner)
        local frame=CFrame.new(x,y,z)
        part(decor,"ColumnFoot",Vector3.new(3.8,1,3.8),frame*CFrame.new(0,.5,0),sand)
        for h=2,height,3 do part(decor,"IvoryColumn",Vector3.new(2.6,2.94,2.6),frame*CFrame.new(0,h,0),ivory) end
        part(decor,"Capital",Vector3.new(4.1,1,3.8),frame*CFrame.new(0,height+1,0),sand)
        if banner then
            part(decor,"GoldenBanner",Vector3.new(1.8,4.5,.12),frame*CFrame.new(0,height-2,-1.38),gold)
            diamond(frame*CFrame.new(0,height-2,-1.48)*CFrame.Angles(math.pi/2,0,0),.65)
        end
        local leaf=Color3.fromRGB(102,139,53)
        for i=1,3 do
            part(decor,"HangingVine",Vector3.new(.19,6+i,.2),frame*CFrame.new(1.5,height-2, i*.5-1),leaf)
            for j=1,4 do part(decor,"VineLeaf",Vector3.new(.9,.18,.7),frame*CFrame.new(1.6+(j%2)*.3,height-j*1.5,i*.5-1),leaf,false) end
        end
    end
    local function hazard(name,frame,width)
        local p=part(room,name,Vector3.new(width,.16,2),frame*CFrame.new(0,-.06,0),Color3.fromRGB(70,29,26),false,Enum.Material.Basalt)
        p:SetAttribute("ParallaxHazard",true)
        require(game.ReplicatedStorage.ParallaxHazardVisuals).build(room,p,frame)
    end
    island("StartTerrace",0,0,-72,28,24)
    island("CausewayFloor",0,0,-21,20,78) -- -60 to18, flush with start.
    for i,z in {-48,-24,0} do hazard("CorruptedStrip"..i,CFrame.new(0,0,z),20) end
    -- Solid side fins break the direct diagonal spawn-to-upper-island sightline.
    -- They remain open above and leave the complete central walking route clear.
    for _,s in {-1,1} do
        part(room,"OffsetButtress"..s,Vector3.new(5,18,12),CFrame.new(s*14,7,-10+s*12),ivory,true)
        column(s*14,16,-10+s*12,8,true)
    end
    part(room,"SidewaysWall",Vector3.new(20,40,4),CFrame.new(0,19,20),ivory,true)
    local wall=CFrame.fromMatrix(Vector3.new(0,0,18),Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis)
    lane(wall*CFrame.new(0,0,19),16,38)
    hazard("SidewaysCorruption",wall*CFrame.new(0,0,22),20)
    for _,x in {-11,11} do
        for y=2,40,4 do part(decor,"WallMasonry",Vector3.new(2.4,3.9,5),CFrame.new(x,y,20),sand) end
        part(decor,"WallCrown",Vector3.new(4,1,6),CFrame.new(x,43,20),ivory)
    end
    -- A fixed 45-degree bevel provides supported gravity rebasing at the crest.
    local bevel=CFrame.fromMatrix(Vector3.new(0,41,20),Vector3.xAxis,
        Vector3.new(0,1,-1).Unit,Vector3.new(0,1,1).Unit)
    part(room,"CrestBevel",Vector3.new(20,2,math.sqrt(32)),bevel*CFrame.new(0,-1,0),ivory,true)
    lane(bevel,16,math.sqrt(32))
    island("UpperLanding",0,43,31,24,18) -- bevel joins at local Z22.
    -- Two disconnected static fragments. Their diagonal gap matches the optical deck.
    local direction=Vector3.new(8,0,20).Unit
    local fragmentRotation=CFrame.fromMatrix(Vector3.zero,Vector3.yAxis:Cross(direction),Vector3.yAxis,direction)
    local nearCenter=Vector3.new(0,43,48)-direction*5
    local farCenter=Vector3.new(8,43,68)+direction*5
    local near=island("NearFragment",nearCenter.X,43,nearCenter.Z,16,10,fragmentRotation)
    local far=island("FarFragment",farCenter.X,43,farCenter.Z,16,10,fragmentRotation)
    diamond(near,2.6);diamond(far,2.6)
    local route=Instance.new("Folder");route.Name="CausewayOpticalRoute";route.Parent=room
    local a,b=Vector3.new(0,43,48),Vector3.new(8,43,68)
    local bridge=CFrame.lookAt((a+b)/2,b)
    part(route,"PrivateOpticalDeck",Vector3.new(12,2,(b-a).Magnitude+.5),bridge*CFrame.new(0,-1,0),azure,true,Enum.Material.Slate)
    for _,sign in {-1,1} do
        part(route,"PrivateOpticalEdge",Vector3.new(.13,.09,(b-a).Magnitude+.5),bridge*CFrame.new(sign*6,.07,0),gold,false,Enum.Material.Neon)
        for _,item in {{"Near",a},{"Far",b}} do
            local p=part(room,item[1]..(sign==-1 and "Left" or "Right"),Vector3.one*.1,CFrame.new(item[2]+bridge.RightVector*sign*6))
            p.Transparency=1
        end
    end
    island("DestinationFloor",12,43,93,32,32) -- overlaps the far fragment's cut.
    for _,x in {-1,25} do column(x,43,101,12,true) end
    for _,z in {-77,-54,-30,-6} do
        for _,x in {-12,12} do column(x,0,z,if z==-77 then 12 else 8,z==-77 or z==-30) end
    end
    part(decor,"EntranceLintel",Vector3.new(28,2.2,3),CFrame.new(0,14,-77),ivory)
    -- Reuse established distant ruins/clouds without importing another level's portal.
    local source=require(script.Parent.FirstAlignment).build()
    for _,p in source.CelestialRuins:GetChildren() do
        if string.sub(p.Name,1,7)=="Distant" or p.Name=="Cloudbank" then p.Parent=decor end
    end
    source:Destroy()
    local function marker(name,size,frame)
        local p=part(room,name,size,frame);p.Transparency=1;p.CastShadow=false;return p
    end
    marker("StartPad",Vector3.new(6,.5,6),CFrame.new(0,.3,-73)*CFrame.Angles(0,math.pi,0))
    marker("GoalPad",Vector3.new(7,6,3),CFrame.new(12,46,98)).CanTouch=true
    marker("CameraFocus",Vector3.one,CFrame.new(4,22,18))
    marker("FallZone",Vector3.new(400,3,400),CFrame.new(0,-65,10)).CanTouch=true
    require(game.ReplicatedStorage.ParallaxGateway).install(room)
    return room
end
return Causeway
