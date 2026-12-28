-- PP-LV01-VISUAL-003. Opt-in finishes and cached presentation shells.
local Palette = require(script.Parent.ParallaxCelestialPopPalette)
local Style = {}
-- Shared visibility leases keep stale teardown from revealing a newer owner's
-- sources. Use Transparency; the camera retains exclusive ownership of LTM.
local hiddenSources=setmetatable({},{__mode="k"})
function Style.hideSources(root,predicate)
    local owned,links={},{}
    local closed=false
    local function release(p)
        if not owned[p]then return end
        owned[p]=nil
        local state=hiddenSources[p]
        state.count-=1
        if state.count==0 then
            state.changed:Disconnect();hiddenSources[p]=nil
            if p.Parent then p.Transparency=state.original end
        end
    end
    local function update(p)
        if closed or not p:IsA("BasePart")then return end
        if not predicate(p)then release(p);return end
        if owned[p]then return end
        local state=hiddenSources[p]
        if not state then
            state={count=0,original=p.Transparency};hiddenSources[p]=state
            state.changed=p:GetPropertyChangedSignal("Transparency"):Connect(function()
                if p.Transparency~=1 then state.original=p.Transparency;p.Transparency=1 end
            end)
        end
        state.count+=1;owned[p]=true;p.Transparency=1
    end
    local function added(p)
        if p:IsA("BasePart")then
            if not links[p]then links[p]=p:GetPropertyChangedSignal("Name"):Connect(function()update(p)end)end
            update(p)
        end
    end
    local a=root.DescendantAdded:Connect(added)
    local b=root.DescendantRemoving:Connect(function(p)
        release(p);if links[p]then links[p]:Disconnect();links[p]=nil end
    end)
    for _,p in root:GetDescendants()do added(p)end
    return function()
        if closed then return end;closed=true;a:Disconnect();b:Disconnect()
        for _,link in links do link:Disconnect()end
        for p in owned do release(p)end
    end
end
local roles = table.freeze({
    cream = { color = Palette.cream },
    ivory = { color = Palette.ivory },
    path = { color = Palette.sky },
    royal = { color = Palette.royal },
    gold = { color = Palette.gold, material = Enum.Material.Metal, reflectance = 0.025 },
    pink = { color = Palette.pink },
    leaf = { color = Palette.leaf },
    paleLeaf = { color = Palette.pale },
})

function Style.finish(part, role)
    local finish = assert(roles[role], "Unknown Celestial Pop finish")
    -- A material change must not change friction, bounce or density.
    if part.CanCollide and not part.CustomPhysicalProperties then
        part.CustomPhysicalProperties = part.CurrentPhysicalProperties
    end
    part.Material = finish.material or Enum.Material.SmoothPlastic
    part.MaterialVariant = ""
    part.Color = finish.color
    part.Reflectance = finish.reflectance or 0
end

local firstAlignmentRoles = table.freeze({
    StartTerrace = "ivory", ExitTerrace = "ivory",
    LimestoneTile = "path", AzureTile = "path",
    NearFragment = "path", FarFragment = "path", AlignmentDeck = "path",
    IvoryColumn = "ivory", ColumnFoot = "gold", Capital = "gold",
    GoldenBanner = "pink", GoldenPathEdge = "gold",
    HangingVine = "leaf", VineLeaf = "paleLeaf",
    DistantIsland = "cream", DistantRoot = "ivory",
    DistantColumn = "ivory", DistantLintel = "royal",
})

function Style.firstAlignment(room)
    local gateway = room:FindFirstChild("ParallaxGateway")
    for _, part in room:GetDescendants() do
        if not part:IsA("BasePart") or part.Transparency == 1
            or (gateway and part:IsDescendantOf(gateway)) then continue end
        local role = firstAlignmentRoles[part.Name]
        if part.Name == "FloatingStratum" then
            role = if part.Size.X == 20 then "royal" else "cream"
        elseif part.Name == "DiamondInlay" then
            -- Raised banner insignias and horizontal route insignias stay gold.
            role = "gold"
        end
        if role then Style.finish(part, role) end
        if part.Name == "IvoryColumn" or part.Name == "ColumnFoot" or part.Name == "Capital" then
            part.CastShadow = true
        end
        -- AlignmentLight retains its original cyan Neon and private-route owner.
    end
    room:SetAttribute("LevelVisualIdentity", "Celestial Pop")
    room:SetAttribute("LevelVisualRevision", "PP-LV01-VISUAL-003")
end

-- Client-only visual shells. Original colliders, their top faces and optical
-- fragments/landmarks are never resized or replaced. No shell enters the route.
function Style.ready(room)
    local decor=room:FindFirstChild("CelestialRuins")
    if not decor or not room:FindFirstChild("StartTerrace") or not room:FindFirstChild("ExitTerrace")then return false end
    local counts={ColumnFoot=0,Capital=0,IvoryColumn=0,FloatingStratum=0,LimestoneTile=0}
    for _,p in decor:GetChildren()do if counts[p.Name]then counts[p.Name]+=1 end end
    return counts.ColumnFoot==4 and counts.Capital==4 and counts.IvoryColumn==10
        and counts.FloatingStratum==6 and counts.LimestoneTile==32
end
function Style.craft(room,isCurrent)
    assert(Style.ready(room),"Cosmetic architecture has not fully replicated")
    local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
    local model=Instance.new("Model");model.Name="CelestialCraft"
    local hidden={}
    local origin=room.StartTerrace.CFrame
    local function group(name,selected,gold,terrace,meshOrigin,cacheKey)
        if isCurrent and not isCurrent()then return end
        meshOrigin=meshOrigin or origin
        local ok,result=pcall(function()
            local part=Mesh.cached("Level1"..(cacheKey or name),function(v,f)
            for _,p in selected do
                        -- Existing tile tops stay at exactly the authored height.
                        Mesh.box(v,f,meshOrigin:ToObjectSpace(p.CFrame),p.Size,if p.Name=="LimestoneTile"then .025 elseif p.Name=="FloatingStratum"then .38 else .18,p.Color,gold)
            end
            if terrace then
                local p=terrace
                    -- A side-only bevelled fascia below the walking plane.
                    -- Thin outward projection is cosmetic; no cap covers the top.
                    local s=p.Size
                    for _,sign in {-1,1}do
                        Mesh.box(v,f,meshOrigin:ToObjectSpace(p.CFrame)*CFrame.new(sign*(s.X/2+.025),.05,0),Vector3.new(.12,s.Y-.18,s.Z),.055,Palette.ivory,false)
                        Mesh.box(v,f,meshOrigin:ToObjectSpace(p.CFrame)*CFrame.new(0,.05,sign*(s.Z/2+.025)),Vector3.new(s.X,.3,.12),.055,Palette.ivory,false)
                    end
            end
            end)
            if isCurrent and not isCurrent()then part:Destroy();return end
            part.Name=name
            part.CastShadow=true
            if gold then part.Material=Enum.Material.Metal;part.Reflectance=.015 end
            Mesh.place(part,model,meshOrigin)
            for _,p in selected do hidden[p]=true end
        end)
        if not ok then model:SetAttribute(name.."Fallback",tostring(result))end
    end
    local feet={}
    for _,p in room.CelestialRuins:GetChildren()do if p.Name=="ColumnFoot"then table.insert(feet,p)end end
    table.sort(feet,function(a,b)
        local x,y=origin:PointToObjectSpace(a.Position),origin:PointToObjectSpace(b.Position)
        if math.abs(x.X-y.X)>.1 then return x.X<y.X end
        return x.Z<y.Z
    end)
    for i,foot in feet do
        local at=origin:PointToObjectSpace(foot.Position)
        local stone,gold={},{}
        for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")then
            local point=origin:PointToObjectSpace(p.Position)
            if math.abs(point.X-at.X)<.1 and math.abs(point.Z-at.Z)<.1 then
                if p.Name=="IvoryColumn"then table.insert(stone,p)
                elseif p.Name=="Capital"or p.Name=="ColumnFoot"then table.insert(gold,p)end
            end
        end end
        local variant=if #stone==3 then "Tall"else "Short"
        group("PillarCeramic"..i,stone,false,nil,foot.CFrame,"PillarCeramic"..variant)
        group("PillarGold"..i,gold,true,nil,foot.CFrame,"PillarGold"..variant)
    end
    for i,terrace in {room.StartTerrace,room.ExitTerrace}do
        local selected={}
        for _,p in room.CelestialRuins:GetChildren()do
            if p:IsA("BasePart")and (p.Name=="LimestoneTile"or p.Name=="FloatingStratum")
                and (p.Position-terrace.Position).Magnitude<25 then table.insert(selected,p)end
        end
        group("IslandCeramic"..i,selected,false,terrace,terrace.CFrame,"IslandCeramic")
    end
    local releaseSources
    local function clear()
        if releaseSources then releaseSources();releaseSources=nil end
        model:Destroy()
    end
    local mounted=not isCurrent or isCurrent()
    if mounted then mounted=pcall(function()model.Parent=room end)end
    if mounted then releaseSources=Style.hideSources(room,function(p)return hidden[p]==true end)
    else clear()end
    return {model=model,clear=clear}
end

-- PP-LV02-VISUAL-001. Installed architecture remains the collision reference.
function Style.risingPath(room)
    local roles2={StartTerrace="ivory",RisingWall="ivory",FloorPath="path",WallPath="path",
        AzureTile="path",LimestoneTile="ivory",WallMasonry="ivory",EdgeMasonry="royal"}
    local gateway=room:FindFirstChild("ParallaxGateway")
    for _,p in room:GetDescendants()do
        if p:IsA("BasePart") and p.Transparency<1 and not (gateway and p:IsDescendantOf(gateway))then
            local role=roles2[p.Name] or firstAlignmentRoles[p.Name]
            if p.Name=="DiamondInlay"then role="gold" end
            if role then Style.finish(p,role) end
        end
    end
    room:SetAttribute("LevelVisualIdentity","Celestial Pop")
    room:SetAttribute("LevelVisualRevision","PP-LV02-VISUAL-001")
    room:SetAttribute("LevelPresentationRevision","PP-LV02-VISUAL-FIX-001")
end
function Style.risingPathReady(room)
    local decor=room:FindFirstChild("CelestialRuins")
    if not decor or not room:FindFirstChild("StartTerrace") or not room:FindFirstChild("RisingWall")then return false end
    local counts={AzureTile=0,LimestoneTile=0,IvoryColumn=0,ColumnFoot=0,Capital=0,WallMasonry=0,EdgeMasonry=0}
    for _,p in decor:GetChildren()do if counts[p.Name]then counts[p.Name]+=1 end end
    return counts.AzureTile==57 and counts.LimestoneTile==76 and counts.IvoryColumn==5
        and counts.ColumnFoot==2 and counts.Capital==2 and counts.WallMasonry==20 and counts.EdgeMasonry==18
end
function Style.risingPathCraft(room,isCurrent)
    assert(Style.risingPathReady(room),"Level 2 decoration has not replicated")
    local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
    local model=Instance.new("Model");model.Name="CelestialCraft"
    local origin=room.StartTerrace.CFrame*CFrame.new(0,2,12)
    local hidden={}
    local function hide(p)hidden[p]=true end
    local function group(name,parts,gold)
        if isCurrent and not isCurrent()then return end
        if #parts==0 then return end
        -- Child replication order is not a coordinate system. Cached content and
        -- placement must use the same stable room frame on every entry.
        local meshOrigin=origin
        local ok,issue=pcall(function()
            local mesh=Mesh.cached("Level2Continuous"..name,function(v,f)
                if name:sub(1,5)=="Floor"or name:sub(1,4)=="Wall"then
                    -- Thin repeated bevel boxes expose the ivory backing at every
                    -- masonry joint. Author closed, coplanar color strips instead;
                    -- stay inside each source union, retaining its exact top/front.
                    local basis=if name:sub(1,4)=="Wall"then origin*CFrame.fromMatrix(Vector3.new(0,0,4),Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis)else origin
                    local buckets={}
                    for _,p in parts do
                        local key=p.Color:ToHex()
                        local b=buckets[key]
                        if not b then b={low=Vector3.one*math.huge,high=-Vector3.one*math.huge,color=p.Color};buckets[key]=b end
                        for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
                            local at=basis:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2))
                            b.low=b.low:Min(at);b.high=b.high:Max(at)
                        end end end
                    end
                    for _,b in buckets do
                        Mesh.box(v,f,origin:ToObjectSpace(basis)*CFrame.new((b.low+b.high)/2),b.high-b.low,.012,b.color,false)
                    end
                else
                    for _,p in parts do Mesh.box(v,f,meshOrigin:ToObjectSpace(p.CFrame),p.Size,.16,p.Color,gold)end
                end
            end)
            if isCurrent and not isCurrent()then mesh:Destroy();return end
            mesh.Name=name
            if gold then mesh.Material=Enum.Material.Metal;mesh.Reflectance=.015 end
            Mesh.place(mesh,model,meshOrigin)
            for _,p in parts do hide(p)end
        end)
        if not ok then model:SetAttribute(name.."Fallback",tostring(issue))end
    end
    local decor=room.CelestialRuins
    for _,side in {-1,1}do
        local stone,gold={},{}
        for _,p in decor:GetChildren()do if p:IsA("BasePart")then
            local at=origin:PointToObjectSpace(p.Position)
            if at.X*side>0 then
                if p.Name=="IvoryColumn"then table.insert(stone,p)
                elseif p.Name=="Capital"or p.Name=="ColumnFoot"then table.insert(gold,p)end
            end
        end end
        group("PillarCeramic"..side,stone,false);group("PillarGold"..side,gold,true)
    end
    -- Each half-face owns separate bounds for the existing obstruction policy.
    for _,wall in {false,true}do for _,side in {-1,1}do
        local selected={}
        for _,p in decor:GetChildren()do if p:IsA("BasePart") and (p.Name=="AzureTile"or p.Name=="LimestoneTile"or p.Name=="WallMasonry"or p.Name=="EdgeMasonry")then
            local at=origin:PointToObjectSpace(p.Position)
            if (at.X>=0)==(side==1) and (at.Y>0.5)==wall then table.insert(selected,p)end
        end end
        group((wall and "Wall"or "Floor")..side,selected,false)
    end end
    -- Retain sources; local visibility is restored on exit.
    for _,p in decor:GetChildren()do if p:IsA("BasePart") and (p.Name=="Cloudbank"or p.Name:sub(1,7)=="Distant"or p.Name=="HangingVine"or p.Name=="VineLeaf")then hide(p)end end
    local Foliage=require(script.Parent.ParallaxCelestialPopFoliage)
    for _,side in {-1,1}do for i=1,3 do
        Foliage.hanging(model,origin*CFrame.new(side*15.8,12*i+1,3.5)*CFrame.Angles(0,side*math.pi/2,0),5.8,i+side*7,i==2)
    end end
    local releaseSources
    local function clear()
        if releaseSources then releaseSources();releaseSources=nil end
        model:Destroy()
    end
    -- Mesh construction can yield while the player leaves a streamed room.
    local mounted=not isCurrent or isCurrent()
    if mounted then mounted=pcall(function()model.Parent=room end)end
    if mounted then releaseSources=Style.hideSources(room,function(p)return hidden[p]==true end)
    else clear()end
    return {model=model,clear=clear}
end
return table.freeze(Style)
