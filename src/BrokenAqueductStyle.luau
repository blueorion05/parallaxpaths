-- PP-LV04-VISUAL-001. Installed Stage4 owns geometry and gameplay.
local Style=require(script.Parent.ParallaxCelestialPopStyle)
local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
local Aqueduct={}
local terraces={"StartTerrace","FirstWalkway","SecondWalkway","DestinationTerrace"}
-- Closed 44-triangle bevel: six faces, twelve edges, eight corners.
-- Shared placement/cache remain authoritative; no subdivision on flat surfaces.
local function bevel(v,f,frame,size,radius,color)
    local h=size/2
    radius=math.min(radius,math.min(h.X,h.Y,h.Z)*.8)
    local inner=h-Vector3.one*radius
    local axes={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
    local function vertex(p,n)
        n=frame:VectorToWorldSpace(n)
        local shade=math.clamp(.45+n.Y*.32-n.X*.12+n.Z*.08,0,1)
        local dark=color:Lerp(Color3.fromRGB(118,133,161),.18)
        local light=color:Lerp(Color3.new(1,1,1),.12)
        return v(frame*p,n,if shade<.5 then dark:Lerp(color,shade*2)else color:Lerp(light,(shade-.5)*2))
    end
    local function polygon(points,n)
        local vertices={}
        for _,p in points do table.insert(vertices,vertex(p,n))end
        for i=2,#vertices-1 do f(vertices[1],vertices[i],vertices[i+1])end
    end
    for i,a in axes do
        local b,c=axes[i%3+1],axes[(i+1)%3+1]
        for _,s in {-1,1}do
            local center=a*h*s
            polygon({center+b*inner+c*inner,center-b*inner+c*inner,center-b*inner-c*inner,center+b*inner-c*inner},a*s)
        end
    end
    for i=1,2 do for j=i+1,3 do
        local a,b,c=axes[i],axes[j],axes[6-i-j]
        for _,s in {-1,1}do for _,t in {-1,1}do
            local p=a*h*s+b*inner*t
            local q=a*inner*s+b*h*t
            polygon({p+c*inner,p-c*inner,q-c*inner,q+c*inner},(a*s+b*t).Unit)
        end end
    end end
    for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
        local sign=Vector3.new(x,y,z)
        local p=inner*sign
        polygon({p+Vector3.xAxis*x*radius,p+Vector3.yAxis*y*radius,p+Vector3.zAxis*z*radius},sign.Unit)
    end end end
end
local expected={AzureTile=93,ArchVoussoir=72,SandstonePillar=112,PillarFoot=16,
    ArchCapital=16,CorniceBlock=40,TowerMasonry=22,TowerCrown=2}
local roles={StartTerrace="ivory",FirstWalkway="ivory",SecondWalkway="ivory",DestinationTerrace="ivory",
    TowerWall="ivory",AzureTile="path",PillarFoot="royal",SandstonePillar="ivory",ArchCapital="gold",
    ArchVoussoir="ivory",CorniceBlock="royal",TowerMasonry="royal",TowerCrown="gold",
    GoldenPathEdge="gold",DiamondInlay="gold",IvoryColumn="ivory",ColumnFoot="gold",Capital="gold",GoldenBanner="pink"}
function Aqueduct.finish(room)
    local gateway=room:FindFirstChild("ParallaxGateway")
    for _,p in room:GetDescendants()do
        if p:IsA("BasePart")and not(gateway and p:IsDescendantOf(gateway))then
            local role=roles[p.Name]
            if p.Parent.Name=="AqueductRoute"then role="path"end
            if role then Style.finish(p,role)end
        end
    end
    room:SetAttribute("LevelVisualIdentity","Celestial Pop")
    room:SetAttribute("LevelVisualRevision","PP-LV04-VISUAL-001")
end
function Aqueduct.ready(room)
    local decor=room:FindFirstChild("CelestialRuins")
    if not decor or not room:FindFirstChild("CameraFocus")or not room:FindFirstChild("TowerWall")then return false end
    for _,name in terraces do if not room:FindFirstChild(name)then return false end end
    local counts={}
    for _,p in decor:GetChildren()do if p:IsA("BasePart")then counts[p.Name]=(counts[p.Name]or 0)+1 end end
    for name,count in expected do if counts[name]~=count then return false end end
    return true
end
function Aqueduct.craft(room,isCurrent)
    assert(Aqueduct.ready(room),"Level 4 architecture has not replicated")
    local model=Instance.new("Model");model.Name="CelestialCraft"
    -- Canonical marker frame survives replication order and room translation.
    local origin=room.CameraFocus.CFrame*CFrame.new(0,-12,20)
    local hidden={}
    local function group(name,selected,continuous)
        if #selected==0 or (isCurrent and not isCurrent())then return end
        local ok,issue=pcall(function()
            local mesh=Mesh.cached("Level4AqueductV1"..name,function(v,f)
                if continuous then
                    local buckets={}
                    for _,p in selected do
                        local at=origin:PointToObjectSpace(p.Position)
                        local key=p.Name
                        if key~="AzureTile"and key~="SandstonePillar"and key~="TowerMasonry"and key~="CorniceBlock"then
                            bevel(v,f,origin:ToObjectSpace(p.CFrame),p.Size,.20,p.Color)
                            continue
                        end
                        if key=="SandstonePillar"then key..=if at.Z%32<16 then "Near"else "Far"end
                        local b=buckets[key]
                        if not b then b={lo=Vector3.one*math.huge,hi=-Vector3.one*math.huge,color=p.Color};buckets[key]=b end
                        for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
                            local q=origin:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2))
                            b.lo=b.lo:Min(q);b.hi=b.hi:Max(q)
                        end end end
                    end
                    for _,b in buckets do bevel(v,f,CFrame.new((b.lo+b.hi)/2),b.hi-b.lo,.025,b.color)end
                else
                    for _,p in selected do bevel(v,f,origin:ToObjectSpace(p.CFrame),p.Size,.20,p.Color)end
                end
            end)
            if isCurrent and not isCurrent()then mesh:Destroy();return end
            mesh.Name=name;Mesh.place(mesh,model,origin)
            for _,p in selected do hidden[p]=true end
        end)
        if not ok then model:SetAttribute(name.."Fallback",tostring(issue))end
    end
    local decor=room.CelestialRuins
    for i,name in terraces do
        local center=origin:PointToObjectSpace(room[name].Position).Z
        group(name,{room[name]},false)
        local lane={}
        for _,p in decor:GetChildren()do if p.Name=="AzureTile"then
            local at=origin:PointToObjectSpace(p.Position)
            if math.abs(at.Z-center)<10 and at.Y<1 then table.insert(lane,p)end
        end end
        group(name.."Lane",lane,true)
        for _,side in {-1,1}do
            local stones,pillars={},{}
            for _,p in decor:GetChildren()do if p:IsA("BasePart")then
                local at=origin:PointToObjectSpace(p.Position)
                if math.abs(at.Z-center)<11 and at.X*side>0 then
                    if p.Name=="SandstonePillar"then table.insert(pillars,p)
                    elseif p.Name=="ArchVoussoir"or p.Name=="ArchCapital"or p.Name=="PillarFoot"or p.Name=="CorniceBlock"then table.insert(stones,p)end
                end
            end end
            for _,p in pillars do table.insert(stones,p)end
            group(name.."Support"..side,stones,true)
        end
    end
    local wallLane={}
    for _,p in decor:GetChildren()do if p.Name=="AzureTile"and origin:PointToObjectSpace(p.Position).Y>1 then table.insert(wallLane,p)end end
    group("TowerLane",wallLane,true)
    group("TowerWall",{room.TowerWall},false)
    for _,side in {-1,1}do
        local selected={}
        for _,p in decor:GetChildren()do if p.Name=="TowerMasonry"and origin:PointToObjectSpace(p.Position).X*side>0 then table.insert(selected,p)end end
        group("TowerTrim"..side,selected,true)
    end
    local Foliage=require(script.Parent.ParallaxCelestialPopFoliage)
    for i,name in terraces do
        local z=origin:PointToObjectSpace(room[name].Position).Z
        -- Root begins inside an existing outer capital, then drapes down its face.
        local side=if i%2==0 then 1 else -1
        local frame=origin*CFrame.new(side*12.0,-4.15,z+6)*CFrame.Angles(0,side*math.pi/2,0)
        Foliage.hanging(model,frame,4.3,i*7,i%2==0)
    end
    local release
    local function clear()if release then release();release=nil end;model:Destroy()end
    local mounted=not isCurrent or isCurrent()
    if mounted then mounted=pcall(function()model.Parent=room end)end
    if mounted then release=Style.hideSources(room,function(p)return hidden[p]==true end)else clear()end
    return {model=model,clear=clear}
end
function Aqueduct.scenery(room,isCurrent)
    local Scenery=require(script.Parent.ParallaxCelestialPopScenery)
    local model=Instance.new("Model");model.Name="CelestialScenery"
    local origin=room.CameraFocus.CFrame
    -- Disjoint silhouettes: gardens sit 55 studs above their nearest cloud.
    for i=0,7 do
        local a=i*math.pi/4+.2
        local center=Vector3.new(math.cos(a)*230,-90+(i%3)*55,math.sin(a)*230)
        Scenery.cloud(model,origin*CFrame.new(center)*CFrame.Angles(0,a,0),1.35)
        if i%2==0 then Scenery.islet(model,origin*CFrame.new(center+Vector3.new(0,55,0)),.85,i%4==0)end
    end
    if not isCurrent or isCurrent()then model.Parent=room else model:Destroy()end
    return model
end
return table.freeze(Aqueduct)
