-- PP-LV01-VISUAL-003. Opt-in finishes and cached presentation shells.
local Palette = require(script.Parent.ParallaxCelestialPopPalette)
local Style = {}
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
function Style.craft(room)
    assert(Style.ready(room),"Cosmetic architecture has not fully replicated")
    local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
    local model=Instance.new("Model");model.Name="CelestialCraft"
    local hidden={}
    local origin=room.StartTerrace.CFrame
    local function group(name,selected,gold,terrace,meshOrigin,cacheKey)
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
            part.Name=name
            part.CastShadow=true
            if gold then part.Material=Enum.Material.Metal;part.Reflectance=.015 end
            Mesh.place(part,model,meshOrigin)
            for _,p in selected do hidden[p]=p.Transparency;p.Transparency=1 end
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
    local function clear()
        for p,value in hidden do if p.Parent then p.Transparency=value end end
        model:Destroy()
    end
    local mounted=pcall(function()model.Parent=room end)
    if not mounted then clear()end
    return {model=model,clear=clear}
end

return table.freeze(Style)
