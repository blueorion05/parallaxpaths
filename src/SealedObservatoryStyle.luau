-- PP-LV05-VISUAL-001. The installed enclosure and passages remain authoritative.
local Style=require(script.Parent.ParallaxCelestialPopStyle)
local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
local bevel=require(script.Parent.ParallaxCelestialPopBevel)
local Observatory={}
local expected={AzureTile=121,SanctuaryAzureTile=44,MasonryFace=161,AzureDomePanel=48,
    EntranceArchPier=8,EntranceArchStone=7,InteriorColumn=6,Pilaster=16,Capital=16}
local roles={StartTerrace="ivory",MiddleFragment="ivory",EntranceLanding="ivory",WallApron="ivory",
    RecessWallBase="ivory",EntranceJamb="ivory",EntranceLintel="ivory",
    PassageBarrier="cream",WestPassageWall="ivory",EastRecessWall="ivory",ChamberWest="ivory",
    ChamberEastFront="ivory",ChamberEastRear="ivory",ChamberRear="cream",
    AzureTile="path",SanctuaryAzureTile="path",MasonryFace="ivory",Pilaster="ivory",Capital="gold",
    AzureBanner="royal",GoldCornice="gold",Foundation="royal",SuspendedFoundation="ivory",
    AzureDomePanel="royal",DomeGoldRib="gold",DomeCrown="gold",EntranceArchPier="ivory",
    EntranceArchStone="ivory",EntranceArchGold="gold",InteriorColumn="ivory",
    SanctuaryGoldRing="gold",GoldenPathEdge="gold",DiamondInlay="gold",SanctuaryBanner="royal"}
function Observatory.origin(room)
    return room.CameraFocus.CFrame*CFrame.new(0,-8,60)
end
function Observatory.finish(room)
    local gateway=room:FindFirstChild("ParallaxGateway")
    local origin=Observatory.origin(room)
    for _,p in room:GetDescendants()do
        if p:IsA("BasePart")and not(gateway and p:IsDescendantOf(gateway))then
            local role=roles[p.Name]
            if p.Parent.Name=="ApproachRoute"then role="path"
            elseif p.Name:sub(1,5)=="Floor"then role="ivory"
            elseif p.Name:sub(1,4)=="Roof"then role="cream"
            elseif p.Name:sub(1,12)=="ExteriorWall"then role="ivory"
            elseif p.Name=="FloatingStratum"then role=if p.Size.X<15 then "royal"else "ivory"
            elseif p.Name=="SanctuaryBanner"and origin:PointToObjectSpace(p.Position).X>0 then role="pink"
            elseif p.Name=="AzureBanner"then
                local at=origin:PointToObjectSpace(p.Position)
                if at.X>20 and at.Z>55 then role="pink"end
            end
            -- GoldenLamp retains its exact original Neon and PointLight.
            if role then Style.finish(p,role)end
        end
    end
    room:SetAttribute("LevelVisualIdentity","Celestial Pop")
    room:SetAttribute("LevelVisualRevision","PP-LV05-VISUAL-001")
end
function Observatory.ready(room)
    local decor=room:FindFirstChild("CelestialRuins")
    if not decor then return false end
    for _,name in {"CameraFocus","StartTerrace","MiddleFragment","EntranceLanding","WallApron",
        "RecessWallBase","EntranceLintel","FloorCore","RoofCore","PassageBarrier","ChamberRear"}do
        if not room:FindFirstChild(name)then return false end
    end
    local counts={}
    for _,p in decor:GetChildren()do if p:IsA("BasePart")then counts[p.Name]=(counts[p.Name]or 0)+1 end end
    for name,count in expected do if counts[name]~=count then return false end end
    return true
end
-- Every group has a small source envelope. Front facade shoulders stay separate;
-- no bounding box crosses the recess, optical gaps or perpendicular passage.
function Observatory.groups(room)
    local origin=Observatory.origin(room)
    local decor=room.CelestialRuins
    local groups={}
    local function add(name,parts,basis,continuous,rows)
        if #parts>0 then table.insert(groups,{name=name,parts=parts,basis=basis or origin,continuous=continuous,rows=rows})end
    end
    -- Plain enclosed walls already batch efficiently as polished native parts.
    -- Keep their exact camera boundaries without redundant cosmetic copies.
    for _,name in {"StartTerrace","MiddleFragment","EntranceLanding","WallApron","EntranceLintel"}do
        add(name,{room[name]})
    end
    for _,side in {-1,1}do
        local selected,piers={},{}
        for _,p in room:GetChildren()do if p.Name=="EntranceJamb"and origin:PointToObjectSpace(p.Position).X*side>0 then table.insert(selected,p)end end
        for _,p in decor:GetChildren()do if p.Name=="EntranceArchPier"and origin:PointToObjectSpace(p.Position).X*side>0 then table.insert(piers,p)end end
        add("Jamb"..side,selected);add("RecessPier"..side,piers,origin,true)
    end
    local arch={}
    for _,p in decor:GetChildren()do if p.Name=="EntranceArchStone"then table.insert(arch,p)end end
    add("RecessArch",arch)
    for i=0,7 do
        local basis=origin*CFrame.new(0,0,40)*CFrame.Angles(0,i*math.pi/4,0)
        local masonry,dome={},{}
        for _,p in decor:GetChildren()do if p:IsA("BasePart")then
            local at=basis:PointToObjectSpace(p.Position)
            if p.Name=="MasonryFace"and math.abs(at.Z+42.08)<.02 and math.abs(at.X)<17 then table.insert(masonry,p)
            elseif p.Name=="AzureDomePanel"and at.Z< -7 and math.abs(at.X)<.02 then table.insert(dome,p)end
        end end
        if i==0 then
            for _,side in {-1,1}do
                local shoulder={};for _,p in masonry do if basis:PointToObjectSpace(p.Position).X*side>0 then table.insert(shoulder,p)end end
                add("FrontShoulder"..side,shoulder,basis,true)
            end
        else add("Facade"..i,masonry,basis,true)end
        add("Dome"..i,dome)
    end
    local wall=CFrame.fromMatrix(Vector3.new(0,0,-2.12),Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis)
    local lanes={
        {"StartLane",CFrame.new(0,0,-76),16,12},{"MiddleLane",CFrame.new(0,0,-48),16,12},
        {"LandingLane",CFrame.new(0,0,-20),16,12},{"ApronLane",CFrame.new(0,0,-7),10,12},
        {"WallLane",wall*CFrame.new(0,0,7),14,12},{"RecessLane",CFrame.new(0,14,9),18,12},
        {"TurnLane",CFrame.new(11,14,14)*CFrame.Angles(0,math.pi/2,0),22,10},
        {"EastLane",CFrame.new(24,14,27),26,10},
        {"InnerLane",CFrame.new(12,14,36)*CFrame.Angles(0,math.pi/2,0),30,12},
        {"SanctuaryLane",CFrame.new(0,14,47),22,12},
    }
    local assigned={}
    for _,spec in lanes do
        local basis=origin*spec[2];local selected={}
        for _,p in decor:GetChildren()do if p.Name=="AzureTile"and not assigned[p]then
            local at=basis:PointToObjectSpace(p.Position)
            if p.CFrame.RightVector:Dot(basis.RightVector)>.999 and p.CFrame.UpVector:Dot(basis.UpVector)>.999
                and math.abs(at.Y-.05)<.02 and math.abs(at.X)<spec[4]/2 and math.abs(at.Z)<spec[3]/2 then
                assigned[p]=true;table.insert(selected,p)
            end
        end end
        if spec[1]~="SanctuaryLane"then add(spec[1],selected,basis,true)end
    end
    local sanctuary={}
    for _,p in decor:GetChildren()do if p.Name=="SanctuaryAzureTile"or
        (p.Name=="AzureTile"and assigned[p]and origin:PointToObjectSpace(p.Position).Y>13 and origin:PointToObjectSpace(p.Position).Z>37
        and p.CFrame.RightVector:Dot(origin.RightVector)>.999)then table.insert(sanctuary,p)end end
    add("SanctuaryMosaic",sanctuary,origin,true,true)
    for i,z in {-76,-48,-20}do
        local selected={}
        for _,p in decor:GetChildren()do if p.Name=="FloatingStratum"and math.abs(origin:PointToObjectSpace(p.Position).Z-z)<.02 then table.insert(selected,p)end end
        add("IsletBase"..i,selected)
    end
    return groups
end
function Observatory.craft(room,isCurrent)
    assert(Observatory.ready(room),"Level 5 architecture has not replicated")
    local origin=Observatory.origin(room)
    local model=Instance.new("Model");model.Name="CelestialCraft"
    local hidden={}
    for _,group in Observatory.groups(room)do
        if isCurrent and not isCurrent()then break end
        local ok,issue=pcall(function()
            local mesh=Mesh.cached("Level5ObservatoryV1"..group.name,function(v,f)
                if group.rows then
                    -- One stepped, closed mosaic replaces both overlapping tile
                    -- layers. Shared band boundaries have no bevel gaps or Z-fight.
                    local rows={};local low,high=math.huge,-math.huge
                    for _,p in group.parts do
                        local at=origin:PointToObjectSpace(p.Position)
                        low=math.min(low,at.Y-p.Size.Y/2);high=math.max(high,at.Y+p.Size.Y/2)
                        if p.Name=="SanctuaryAzureTile"then
                            local key=math.round(at.Z)
                            local row=rows[key]or {z=key,left=math.huge,right=-math.huge,color=p.Color}
                            row.left=math.min(row.left,at.X-p.Size.X/2);row.right=math.max(row.right,at.X+p.Size.X/2);rows[key]=row
                        end
                    end
                    local bands={};for _,row in rows do table.insert(bands,row)end
                    table.sort(bands,function(a,b)return a.z<b.z end)
                    local function quad(a,b,c,d,n,color)
                        local function point(p)return v(p,n,color)end
                        local aa,bb,cc,dd=point(a),point(b),point(c),point(d);f(aa,bb,cc);f(aa,cc,dd)
                    end
                    local function front(left,right,z,n,color)
                        if right-left>.001 then quad(Vector3.new(left,low,z),Vector3.new(right,low,z),Vector3.new(right,high,z),Vector3.new(left,high,z),n,color)end
                    end
                    for i,row in bands do
                        local from=if i==1 then row.z-1.96 else (bands[i-1].z+row.z)/2
                        local to=if i==#bands then row.z+1.96 else (bands[i+1].z+row.z)/2
                        local l,r,c=row.left,row.right,row.color
                        quad(Vector3.new(l,high,from),Vector3.new(r,high,from),Vector3.new(r,high,to),Vector3.new(l,high,to),Vector3.yAxis,c)
                        quad(Vector3.new(l,low,from),Vector3.new(r,low,from),Vector3.new(r,low,to),Vector3.new(l,low,to),-Vector3.yAxis,c)
                        quad(Vector3.new(l,low,from),Vector3.new(l,high,from),Vector3.new(l,high,to),Vector3.new(l,low,to),-Vector3.xAxis,c)
                        quad(Vector3.new(r,low,from),Vector3.new(r,high,from),Vector3.new(r,high,to),Vector3.new(r,low,to),Vector3.xAxis,c)
                        if i==1 then front(l,r,from,-Vector3.zAxis,c)end
                        if i==#bands then front(l,r,to,Vector3.zAxis,c)
                        else
                            local nextRow=bands[i+1]
                            front(math.min(l,nextRow.left),math.max(l,nextRow.left),to,if l<nextRow.left then Vector3.zAxis else -Vector3.zAxis,c)
                            front(math.min(r,nextRow.right),math.max(r,nextRow.right),to,if r>nextRow.right then Vector3.zAxis else -Vector3.zAxis,c)
                        end
                    end
                elseif group.continuous then
                    local buckets={}
                    for _,p in group.parts do
                        local key=if group.rows then tostring(math.round(group.basis:PointToObjectSpace(p.Position).Z))else "strip"
                        local b=buckets[key]
                        if not b then b={lo=Vector3.one*math.huge,hi=-Vector3.one*math.huge,color=p.Color};buckets[key]=b end
                        for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
                            local at=group.basis:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2));b.lo=b.lo:Min(at);b.hi=b.hi:Max(at)
                        end end end
                    end
                    for _,b in buckets do bevel(v,f,origin:ToObjectSpace(group.basis)*CFrame.new((b.lo+b.hi)/2),b.hi-b.lo,.012,b.color)end
                else
                    for _,p in group.parts do bevel(v,f,origin:ToObjectSpace(p.CFrame),p.Size,.18,p.Color)end
                end
            end)
            if isCurrent and not isCurrent()then mesh:Destroy();return end
            mesh.Name=group.name;Mesh.place(mesh,model,origin)
            for _,p in group.parts do hidden[p]=true end
        end)
        if not ok then model:SetAttribute(group.name.."Fallback",tostring(issue))end
    end
    local Foliage=require(script.Parent.ParallaxCelestialPopFoliage)
    for i=1,4 do
        local face=2*i-1;local side=if i%2==0 then 1 else -1
        local basis=origin*CFrame.new(0,0,40)*CFrame.Angles(0,face*math.pi/4,0)
        -- Root lies inside an existing capital; growth hangs down the outer face.
        Foliage.hanging(model,basis*CFrame.new(side*15,41.4,-43.7)*CFrame.Angles(0,math.pi,0),4.5,i*7,i%2==0)
    end
    local release
    local function clear()if release then release();release=nil end;model:Destroy()end
    local mounted=not isCurrent or isCurrent()
    if mounted then mounted=pcall(function()model.Parent=room end)end
    if mounted then release=Style.hideSources(room,function(p)return hidden[p]==true end)else clear()end
    return {model=model,clear=clear}
end
function Observatory.scenery(room,isCurrent)
    local Scenery=require(script.Parent.ParallaxCelestialPopScenery)
    local model=Instance.new("Model");model.Name="CelestialScenery"
    local origin=Observatory.origin(room)*CFrame.new(0,20,35)
    for i=0,3 do
        local a=i*math.pi/2+.3
        local center=Vector3.new(math.cos(a)*245,-90+(i%3)*65,math.sin(a)*245)
        Scenery.cloud(model,origin*CFrame.new(center)*CFrame.Angles(0,a,0),1.3)
        if i%2==0 then Scenery.islet(model,origin*CFrame.new(center+Vector3.new(0,58,0)),.85,i==2)end
    end
    if not isCurrent or isCurrent()then model.Parent=room else model:Destroy()end
    return model
end
return table.freeze(Observatory)
