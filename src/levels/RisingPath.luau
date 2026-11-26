-- PP-LV02-BUILD-001. Edit-time construction only; production gravity is unchanged.
local RisingPath = {}
function RisingPath.build()
    local room = Instance.new("Model")
    room.Name = "Stage2"
    room:SetAttribute("BuildId", "PP-LV02-BUILD-001")
    local ivory = Color3.fromRGB(232, 221, 189)
    local gold = Color3.fromRGB(244, 184, 51)
    local decor = Instance.new("Folder")
    decor.Name, decor.Parent = "CelestialRuins", room
    local function part(parent, name, size, cf, color, solid, material)
        local p = Instance.new("Part")
        p.Name, p.Size, p.CFrame = name, size, cf
        p.Anchored, p.Color = true, color or ivory
        p.Material = material or Enum.Material.Sandstone
        p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
        p.CanCollide, p.CanQuery, p.CanTouch = solid == true, solid == true, false
        p.CastShadow = solid == true
        p.Parent = parent
        return p
    end
    local function marker(name, size, cf)
        local p = part(room, name, size, cf)
        p.Transparency = 1
        return p
    end
    -- One connected L. Both inside faces meet at (x,0,4), with no lip or gap.
    part(room,"StartTerrace",Vector3.new(30,4,40),CFrame.new(0,-2,-12),ivory,true)
    part(room,"RisingWall",Vector3.new(30,40,4),CFrame.new(0,20,6),ivory,true)
    local wall = CFrame.fromMatrix(Vector3.new(0,0,4),Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis)
    for _, face in {
        {frame=CFrame.identity, length=36, center=-14, name="FloorPath"},
        {frame=wall, length=40, center=20, name="WallPath"},
    } do
        local frame = face.frame
        part(room,face.name,Vector3.new(14,0.04,face.length),frame*CFrame.new(0,0,face.center),
            Color3.fromRGB(51,113,168),false,Enum.Material.Slate)
        for x=-12,12,4 do
            for z=face.center-face.length/2+2,face.center+face.length/2-1,4 do
                local path = math.abs(x)<7
                part(decor,path and "AzureTile" or "LimestoneTile",Vector3.new(3.92,0.055,3.92),
                    frame*CFrame.new(x,0.028,z),path and Color3.fromRGB(53+(z%3),112+(x%3),165) or ivory,
                    false,path and Enum.Material.Slate or Enum.Material.Limestone)
            end
        end
        for _,x in {-7,7} do
            part(decor,"GoldenPathEdge",Vector3.new(0.12,0.07,face.length),frame*CFrame.new(x,0.07,face.center),gold,false)
        end
        for _,z in {face.center-8,face.center+4} do
            for i=0,3 do
                local a=Vector3.new(math.cos(i*math.pi/2)*1.8,0,math.sin(i*math.pi/2)*1.8)
                local b=Vector3.new(math.cos((i+1)*math.pi/2)*1.8,0,math.sin((i+1)*math.pi/2)*1.8)
                part(decor,"DiamondInlay",Vector3.new(.14,.08,(b-a).Magnitude),
                    frame*CFrame.new(Vector3.new(0,.12,z)+(a+b)/2)*CFrame.lookAt(Vector3.zero,b-a),gold,false)
            end
        end
    end
    -- Reuse the exact Level 1 architectural vocabulary and native material textures.
    local source = require(script.Parent.FirstAlignment).build()
    local inverse = CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392)):Inverse()
    local portal = wall*CFrame.new(0,0,31)
    for _,p in source.CelestialRuins:GetChildren() do
        local cf = inverse*p.CFrame
        local name = p.Name
        if string.sub(name,1,6)=="Portal" or (name=="DiamondInlay" and cf.Position.Y>6 and cf.Position.Z>28) then
            p.CFrame = portal*CFrame.new(0,0,-29)*cf
            p.Parent = decor
        elseif string.sub(name,1,7)=="Distant" or name=="Cloudbank" then
            p.CFrame=cf; p.Parent=decor
        elseif cf.Position.Z < -16 and (name=="ColumnFoot" or name=="IvoryColumn" or name=="Capital"
            or name=="GoldenBanner" or (name=="DiamondInlay" and cf.Position.Y>1)) then
            p.CFrame=cf; p.Parent=decor
        elseif name=="HangingVine" or name=="VineLeaf" then
            local side=if cf.Position.X<0 then -1 else 1
            p.CFrame=CFrame.new(side*14.6,39+cf.Position.Y,3.65+(name=="VineLeaf" and -.15 or 0))*cf.Rotation
            p.Parent=decor
        end
    end
    source:Destroy()
    for _,x in {-13,13} do
        for row=0,9 do
            part(decor,"WallMasonry",Vector3.new(3.8,3.9,.12),CFrame.new(x,2+row*4,3.96),
                Color3.fromRGB(226+row%3*3,209+row%2*4,173),false,Enum.Material.Limestone)
        end
    end
    for z=-29,3,4 do
        for _,x in {-15,15} do
            part(decor,"EdgeMasonry",Vector3.new(.12,3.8,3.9),CFrame.new(x,-2,z),ivory,false)
        end
    end
    -- Wall-local up points out of the walking face (-world Z). The portal opening
    -- faces -world Y toward the approaching walker; eight studs remain beyond it.
    marker("StartPad",Vector3.new(6,.5,6),CFrame.new(0,.3,-25)*CFrame.Angles(0,math.pi,0))
    local goal=marker("GoalPad",Vector3.new(7,6,3),portal*CFrame.new(0,3,0))
    goal.CanTouch=true
    marker("CameraFocus",Vector3.one,CFrame.new(0,12,-5))
    local fall=marker("FallZone",Vector3.new(240,3,240),CFrame.new(0,-48,0))
    fall.CanTouch=true
    return room
end
return RisingPath
