-- PP-LV03-VISUAL-001. Installed Stage3 is the geometry authority.
local Style=require(script.Parent.ParallaxCelestialPopStyle)
local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
local Ring={}
local expected={AzureTile=250,LimestoneTile=100,RimMasonry=100,FacadeLimestone=48,
    FacadeSandstone=52,CornerCapital=8,CornerIvoryInset=8,GoldenCornerOrnament=8}
local roles={BottomSurface="ivory",RightSurface="ivory",TopSurface="ivory",LeftSurface="ivory",
    BottomAzurePath="path",RightAzurePath="path",TopAzurePath="path",LeftAzurePath="path",
    AzureTile="path",LimestoneTile="ivory",RimMasonry="ivory",FacadeLimestone="ivory",
    FacadeSandstone="royal",CornerCapital="ivory",CornerIvoryInset="ivory",
    GoldenCornerOrnament="gold",GoldenPathEdge="gold",DiamondInlay="gold",
    GoldenBanner="pink",BannerPoint="pink",BannerRod="gold"}
function Ring.finish(room)
    local gateway=room:FindFirstChild("ParallaxGateway")
    for _,p in room:GetDescendants()do
        if p:IsA("BasePart")and not(gateway and p:IsDescendantOf(gateway))and roles[p.Name]then
            Style.finish(p,roles[p.Name])
        end
    end
    room:SetAttribute("LevelVisualIdentity","Celestial Pop")
    room:SetAttribute("LevelVisualRevision","PP-LV03-VISUAL-001")
end
function Ring.ready(room)
    local decor=room:FindFirstChild("CelestialRuins")
    if not decor then return false end
    for _,name in {"BottomSurface","RightSurface","TopSurface","LeftSurface","CameraFocus"}do
        if not room:FindFirstChild(name)then return false end
    end
    local counts={}
    for _,p in decor:GetChildren()do if p:IsA("BasePart")then counts[p.Name]=(counts[p.Name]or 0)+1 end end
    for name,count in expected do if counts[name]~=count then return false end end
    return true
end
function Ring.craft(room,isCurrent)
    assert(Ring.ready(room),"Level 3 architecture has not replicated")
    local model=Instance.new("Model");model.Name="CelestialCraft"
    -- Never use an unordered replicated child as a cached mesh's coordinate frame.
    local origin=room.CameraFocus.CFrame*CFrame.new(0,-24,0)
    local decor=room.CelestialRuins
    local hidden={}
    local faces={
        {"Bottom",CFrame.identity,52},
        {"Right",CFrame.new(26,24,0)*CFrame.Angles(0,0,math.pi/2),48},
        {"Top",CFrame.new(0,48,0)*CFrame.Angles(0,0,math.pi),52},
        {"Left",CFrame.new(-26,24,0)*CFrame.Angles(0,0,-math.pi/2),48},
    }
    local function group(name,selected,basis,continuous)
        if isCurrent and not isCurrent()then return end
        local ok,issue=pcall(function()
            local mesh=Mesh.cached("Level3RingV1"..name,function(v,f)
                if continuous then
                    local buckets={}
                    for _,p in selected do
                        local at=basis:PointToObjectSpace(p.Position)
                        -- Keep the two shoulders/rims separate across the blue lane.
                        local key=p.Name..(if at.Z<0 then "Back"else "Front")
                        if p.Name=="AzureTile"then key=p.Name end
                        local b=buckets[key]
                        if not b then b={lo=Vector3.one*math.huge,hi=-Vector3.one*math.huge,color=p.Color};buckets[key]=b end
                        for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
                            local q=basis:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2))
                            b.lo=b.lo:Min(q);b.hi=b.hi:Max(q)
                        end end end
                    end
                    for _,b in buckets do
                        Mesh.box(v,f,origin:ToObjectSpace(basis)*CFrame.new((b.lo+b.hi)/2),b.hi-b.lo,.012,b.color,false)
                    end
                else
                    for _,p in selected do Mesh.box(v,f,origin:ToObjectSpace(p.CFrame),p.Size,.24,p.Color,false)end
                end
            end)
            if isCurrent and not isCurrent()then mesh:Destroy();return end
            mesh.Name=name;Mesh.place(mesh,model,origin)
            for _,p in selected do hidden[p]=true end
        end)
        if not ok then model:SetAttribute(name.."Fallback",tostring(issue))end
    end
    for _,face in faces do
        local name,localFrame,length=table.unpack(face)
        local basis=origin*localFrame
        local selected={}
        for _,p in decor:GetChildren()do if p:IsA("BasePart")then
            local at=basis:PointToObjectSpace(p.Position)
            if (p.Name=="AzureTile"or p.Name=="LimestoneTile"or p.Name=="RimMasonry")
                and math.abs(at.X)<length/2 and at.Y<.1 and at.Y> -2.1 then table.insert(selected,p)end
        end end
        group(name.."Interior",selected,basis,true)
    end
    for _,sign in {-1,1}do
        for _,side in {-1,1}do
            local vertical,corners={},{}
            for _,p in decor:GetChildren()do if p:IsA("BasePart")then
                local at=origin:PointToObjectSpace(p.Position)
                if at.Z*sign>0 and at.X*side>0 then
                    if p.Name=="FacadeLimestone"then table.insert(vertical,p)
                    elseif p.Name=="CornerCapital"or p.Name=="CornerIvoryInset"then table.insert(corners,p)end
                end
            end end
            group("Facade"..sign.."Side"..side,vertical,origin,true)
            group("Corners"..sign.."Side"..side,corners,origin,false)
        end
        for _,top in {false,true}do
            local selected={}
            for _,p in decor:GetChildren()do if p:IsA("BasePart")and p.Name=="FacadeSandstone"then
                local at=origin:PointToObjectSpace(p.Position)
                if at.Z*sign>0 and (at.Y>24)==top then table.insert(selected,p)end
            end end
            group("Lintel"..sign..tostring(top),selected,origin,true)
        end
    end
    local Foliage=require(script.Parent.ParallaxCelestialPopFoliage)
    for i,face in faces do
        Foliage.hanging(model,origin*face[2]*CFrame.new(-face[3]/4,-4.8,15.7),4.2,i*7,i%2==0)
    end
    local release
    local function clear()if release then release();release=nil end;model:Destroy()end
    local mounted=not isCurrent or isCurrent()
    if mounted then mounted=pcall(function()model.Parent=room end)end
    if mounted then release=Style.hideSources(room,function(p)return hidden[p]==true end)else clear()end
    return {model=model,clear=clear}
end
return table.freeze(Ring)
