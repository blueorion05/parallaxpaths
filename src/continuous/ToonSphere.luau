-- Immutable client-side mesh templates and independent presentation layers.
local Asset = game:GetService("AssetService")
local Visuals = require(script.Parent.SphereVisuals)
local Royal = require(script.Parent.RoyalSphere)
local Collection = require(script.Parent.CollectionSphere)
local Sculpt = require(script.Parent.SphereSculpt)
local Singularity = require(script.Parent.SingularitySphere)
local Solid = require(script.Parent.SolidSphere)
local Gem = require(script.Parent.GemSphere)
local Elemental = require(script.Parent.ElementalSphere)
local AuroraOcean = require(script.Parent.AuroraOceanSphere)
local Toon = {}
local cache, building, shared = {}, {}, {}
local white = Color3.new(1, 1, 1)
local ink = Color3.fromRGB(31, 23, 70)
local gold = Color3.fromRGB(255, 205, 71)
local tau = math.pi * 2

local function configure(part, name)
    part.Name = name
    part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
    part.Color, part.Material = white, Enum.Material.SmoothPlastic
    return part
end

local function authored(uri, name)
    if type(uri) ~= "string" or not uri:match("^rbxassetid://[1-9]%d*$") then return nil,"Invalid approved mesh mapping" end
    local ok, part = pcall(function() return Asset:CreateMeshPartAsync(Content.fromUri(uri)) end)
    if not ok then return nil,tostring(part) end
    return configure(part,name)
end

local function builder(scratch, reuseNormals)
    local mesh = assert(Asset:CreateEditableMesh(), "EditableMesh memory budget exhausted")
    scratch[mesh] = true
    local faces, colors, normals = 0, {}, {}
    local defaultUV
    local function vertex(p, n, color, uv, alpha)
        local key = tostring(color) .. ":" .. tostring(alpha or 1)
        local colorId = colors[key]
        if not colorId then
            colorId = mesh:AddColor(color, alpha or 1)
            colors[key] = colorId
        end
        local normalId = reuseNormals and normals[n]
        if not normalId then
            normalId = mesh:AddNormal(n)
            if reuseNormals then normals[n] = normalId end
        end
        return { v = mesh:AddVertex(p), n = normalId, c = colorId, uv = uv and mesh:AddUV(uv) }
    end
    local function face(a, b, c, reverse)
        if reverse then b, c = c, b end
        local id = mesh:AddTriangle(a.v, b.v, c.v)
        mesh:SetFaceNormals(id, {a.n, b.n, c.n})
        mesh:SetFaceColors(id, {a.c, b.c, c.c})
        if a.uv or b.uv or c.uv then
            defaultUV = defaultUV or mesh:AddUV(Vector2.zero)
            mesh:SetFaceUVs(id, {a.uv or defaultUV, b.uv or defaultUV, c.uv or defaultUV})
        end
        faces += 1
        if faces % 512 == 0 then task.wait() end
    end
    local function finish(name)
        local unbaked = Content.fromObject(mesh)
        local ok, result, baked = pcall(function() return Asset:CreateDataModelContentAsync(unbaked) end)
        local compact = ok and result == Enum.CreateContentResult.Success
        local part
        if compact then compact, part = pcall(Asset.CreateMeshPartAsync, Asset, baked) end
        if not compact then part = Asset:CreateMeshPartAsync(unbaked) end
        configure(part,name)
        part.DoubleSided = name == "BodyRelief"
        part:SetAttribute("Triangles", faces)
        if compact then
            scratch[mesh] = nil
            mesh:Destroy()
            return part
        end
        return part, mesh
    end
    return vertex, face, finish
end

local function surface(factory, name, sample, color, around, across, reverse)
    local vertex, face, finish = factory()
    Sculpt.grid(vertex, face, around, across, function(u, v)
        local p, n = sample(u,v)
        local tint, alpha = color(n, u, v)
        return p, n, tint, nil, alpha
    end, reverse)
    return finish(name)
end

local function sphere(u,v)
    local a,b = u*tau,v*math.pi
    return Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
end

local function royalRelief(factory)
    local vertex, face, finish = factory()
    local v2 = Vector2.new
    local function poly(points, radius)
        local function onBody(q)
            local n = Vector3.new(q.X, q.Y, math.sqrt(math.max(.04, 1 - q:Dot(q)))).Unit
            return vertex(n * radius, n, gold)
        end
        local center = Vector2.zero
        for _, q in points do center += q end
        local origin = onBody(center / #points)
        for i, a in points do face(origin, onBody(a), onBody(points[i % #points + 1])) end
    end
    for _, sign in {-1, 1} do
        local previous
        for i = 0, 18 do
            local a, r = i/18*math.pi*2.1, .14*(1-i/25)
            local p = v2(sign*(.29+math.cos(a)*r),-.56+math.sin(a)*r)
            if previous then
                local delta = p - previous
                local n = v2(-delta.Y,delta.X).Unit * .016
                poly({previous-n,p-n,p+n,previous+n},1.012)
            end
            previous = p
        end
        poly({v2(0,-.72),v2(sign*.035,-.59),v2(sign*.18,-.50),v2(sign*.15,-.62)},1.013)
    end
    poly({v2(-.035,-.70),v2(-.048,-.53),v2(0,-.43),v2(.048,-.53),v2(.035,-.70)},1.014)
    return finish("BodyRelief")
end

local function effectShape(kind)
    if kind == "bubble" then return "Bubble" end
    if kind == "petal" or kind == "leaf" then return "Petal" end
    if kind == "snow" then return "Snow" end
    return "Star"
end

local function effectTemplate(factory, shape)
    local vertex, face, finish = factory()
    local function point(x,y,z) return vertex(Vector3.new(x,y,z),Vector3.zAxis,white) end
    local center = point(0,0,0)
    if shape == "Bubble" then
        for i = 0, 19 do
            local a,b = i*tau/20,(i+1)*tau/20
            local x1,y1,x2,y2 = math.cos(a),math.sin(a),math.cos(b),math.sin(b)
            face(point(x1*.71,y1*.71,0),point(x1,y1,0),point(x2,y2,0))
            face(point(x1*.71,y1*.71,0),point(x2,y2,0),point(x2*.71,y2*.71,0))
        end
    elseif shape == "Snow" then
        for i = 0, 5 do
            local a = i*tau/6
            local x,y = math.cos(a),math.sin(a)
            face(point(y*.16,-x*.16,0),point(x,y,0),point(-y*.16,x*.16,0))
        end
    else
        local count = shape == "Petal" and 16 or 8
        local edge = {}
        for i = 0, count-1 do
            local a = i*tau/count
            local x,y = math.cos(a),math.sin(a)
            local r = shape == "Star" and i%2 == 1 and .23 or 1
            edge[i+1] = shape == "Petal" and point(x*.55,y,.12*x*x) or point(x*r,y*r,0)
        end
        for i,p in edge do face(center,p,edge[i%count+1]) end
    end
    return finish("Independent" .. shape)
end

-- Shared templates have fixed cardinality. Waiters reuse the first completed mesh.
local function sharedPart(name, author)
    while building[name] do task.wait() end
    if shared[name] then return shared[name].part end
    local scratch = {}
    building[name] = true
    local ok, part, resource = pcall(author, function() return builder(scratch) end)
    building[name] = nil
    if not ok then
        for mesh in scratch do mesh:Destroy() end
        return nil, tostring(part)
    end
    shared[name] = {part = part, resource = resource}
    return part
end

local function build(id, scratch, parts, resources)
    local d = assert(Visuals[id])
    local function factory() return builder(scratch, d.interior ~= nil) end
    local function add(p, resource)
        table.insert(parts, p)
        if resource then table.insert(resources, resource) end
    end
    local function grid(...) return surface(factory, ...) end
    local solid=id=="StarterBlue" or id=="Amber"
    local gemstone=id=="Jade" or id=="Prismatic"
    local elemental=id=="Frostbite" or id=="Magma"
    local auroraOcean=id=="Aurora" or id=="OceanHeart"
    if elemental then
        Elemental.build(add,factory,id)
    elseif auroraOcean then
        AuroraOcean.build(add,factory,id)
    elseif gemstone then
        Gem.build(add,factory,id)
    elseif solid then
        Solid.build(add,factory,id)
    elseif d.interior == "LivingGlass" then
        Singularity.build(add, factory)
    elseif d.benchmark == "Royal" then
        add(grid("ToonBody", function(u,v)
            local n = sphere(u,v)
            return n*.965,n
        end,function(n,u,v)
            local band = math.clamp((n.Y+.75)/1.6,0,1)
            local tint = d.bottom:Lerp(d.base,band^.65)
            return tint:Lerp(Color3.fromRGB(129,17,222),math.max(0,math.sin(u*12+v*8))*.12)
        end,64,36,false))
        Royal.build(add,grid,factory)
        local trim, resource = royalRelief(factory)
        add(trim,resource)
        for i=1,3 do
            local copy = trim:Clone()
            copy.Name = "RoyalSurface" .. i
            copy.CFrame = CFrame.Angles(0,i*math.pi/2,0)
            copy:SetAttribute("BodyLocalFrame",copy.CFrame)
            add(copy)
        end
    else
        Collection.build(add,factory,d,id,authored)
    end

    if not d.interior and not solid and not gemstone and not elemental and not auroraOcean then
    local silhouette, err = sharedPart("Silhouette", function(sharedFactory)
        return surface(sharedFactory,"IndigoSilhouette",function(u,v)
            local n = sphere(u,v)
            return n,n
        end,function() return ink end,32,20,true)
    end)
    add(assert(silhouette,err):Clone())
    end
    return { parts=parts, resources=resources, refs=0, used=os.clock() }
end

local effectPositions = {Vector2.new(.48,.41),Vector2.new(-.56,-.32),Vector2.new(.09,.76)}
local candyTints = {Color3.fromRGB(255,227,123),Color3.fromRGB(110,239,255),Color3.fromRGB(255,170,242)}
local royalPositions = {Vector3.new(-.76,.55,.61),Vector3.new(.73,.15,.76)}
local ordinarySize, royalSize = Vector3.new(.118,.133,.001),Vector3.new(.12,.16,.001)
local petalSize, snowSize = Vector3.new(.106,.145,.014),Vector3.new(.105,.105,.001)

function Toon.mount(model, id, independent)
    id, independent = id or "StarterBlue", independent or model
    while building[id] do task.wait() end
    local entry = cache[id]
    if not entry then
        local scratch, parts, resources = {}, {}, {}
        building[id] = true
        local ok, result = pcall(build,id,scratch,parts,resources)
        building[id] = nil
        if not ok then
            for _, p in parts do p:Destroy() end
            for mesh in scratch do mesh:Destroy() end
            return nil,tostring(result)
        end
        entry = result
        cache[id] = entry
    end
    entry.refs += 1
    entry.used = os.clock()
    local parts, layers = {}, {}
    for _, template in entry.parts do
        local p = template:Clone()
        local policy = p:GetAttribute("SphereFrame")
        if policy == "Floating" or policy == "Interior" or policy == "InteriorDust" or policy == "Energy" or policy == "Stars" or policy == "Orbit" then
            if not layers[policy] then
                local group = Instance.new("Model")
                group.Name, group.WorldPivot = policy == "Floating" and "FloatingAccessories" or policy, CFrame.identity
                group.Parent = independent
                layers[policy] = group
            end
            p.Parent = layers[policy]
        else
            p.Parent = policy == "View" and independent or model
        end
        parts[p.Name] = p
    end
    local d = Visuals[id]
    local shape = effectShape(d.effect)
    local solid=id=="StarterBlue" or id=="Amber"
    local gemstone=id=="Jade" or id=="Prismatic"
    local elemental=id=="Frostbite" or id=="Magma"
    local auroraOcean=id=="Aurora" or id=="OceanHeart"
    local template = not d.interior and not solid and not gemstone and not elemental and sharedPart(shape,function(factory) return effectTemplate(factory,shape) end)
    local fx = {}
    if template then
        for i = 1, (d.benchmark == "Royal" or id == "StarterBlue" or d.effect == "paired") and 2 or 3 do
            local p = template:Clone()
            p.Transparency = 1
            p.Size = if d.benchmark == "Royal" then royalSize elseif shape == "Petal" then petalSize
                elseif shape == "Snow" then snowSize else ordinarySize
            p.Color = if d.benchmark == "Royal" then (i == 2 and Color3.fromRGB(230,164,255) or Color3.fromRGB(255,230,135))
                elseif id == "StarterBlue" then white
                elseif d.effect == "candy" then candyTints[i]
                elseif d.effect == "paired" and i == 2 then d.orbit2:Lerp(white,.42)
                else d.orbit:Lerp(white,.38)
            if d.benchmark == "Royal" then p.CFrame = CFrame.new(royalPositions[i]) end
            p.Parent = independent
            fx[i] = p
        end
    end
    return { parts=parts, layers=layers, fx=fx, id=id, entry=entry,
        interior=d.interior and Singularity.mount(parts,layers) or nil,
        special=auroraOcean and AuroraOcean.mount(parts,layers,id) or nil,
        solid=solid and Solid.mount(parts,independent,id) or gemstone and Gem.mount(parts,independent,id) or elemental and Elemental.mount(parts,independent,id) or nil }
end

local function animateEffects(sculpt, d, frame, t, quality)
    local kind = d.effect
    for i,p in sculpt.fx do
        if i > (quality == 3 and 3 or 2) then
            p.Transparency = 1
            continue
        end
        local phase = t * (kind == "ember" and 1.42 or .91) + i * 2.31
        local q = effectPositions[i]
        local pulse = math.max(0,math.sin(phase)) ^ (kind == "twinkle" and 11 or 5)
        local roll = 0
        local space = CFrame.identity
        if kind == "bubble" or kind == "petal" or kind == "leaf" or kind == "ember" or kind == "snow" then
            local travel = (phase/tau)%1
            q += Vector2.new(math.sin(phase)*.12,(travel-.5)*.30)
            roll = kind == "bubble" and 0 or math.sin(phase)*.79
        elseif kind == "energy" or kind == "constellation" or kind == "vortex" then
            local a = phase*.61
            if kind == "energy" then
                local heading = (i-1)*tau/6+.20
                local distance = .18+.45*(phase/tau%1)
                local jog = math.clamp((distance-.31)/.12,0,1)*.10
                q = Vector2.new(.13+math.cos(heading)*distance-math.sin(heading)*jog,.22+math.sin(heading)*distance+math.cos(heading)*jog)
                pulse = .85
            elseif kind == "vortex" then
                local x,y = math.cos(a)*.37,math.sin(a)*.21
                q = Vector2.new(x*.866-y*.50-.04,x*.50+y*.866+.13)
                pulse = .75
            else
                q = Vector2.new(-.32 + .59 * ((phase/tau)%1),.21 + .28 * ((phase/tau)%1))
            end
            space = frame
        end
        local position = space * Vector3.new(q.X,q.Y,math.sqrt(math.max(.045,1-q:Dot(q)))+.07)
        p.CFrame = CFrame.new(position)*CFrame.Angles(0,0,roll)
        p.Transparency = 1 - pulse * .92
    end
end

function Toon.animate(sculpt, frame, t, quality, reduced)
    local d, parts = Visuals[sculpt.id], sculpt.parts
    if sculpt.id=="Frostbite" or sculpt.id=="Magma"then Elemental.animate(sculpt,frame,t,quality,reduced);return end
    if sculpt.id=="Aurora" or sculpt.id=="OceanHeart"then
        AuroraOcean.animate(sculpt,frame,t,quality,reduced)
        if sculpt.id=="Aurora" then animateEffects(sculpt,d,frame,t,quality) end
        return
    end
    if sculpt.solid then if sculpt.id=="Jade" or sculpt.id=="Prismatic"then Gem.animate(sculpt,frame,t,quality,reduced)else Solid.animate(sculpt,frame,t,quality,reduced)end;return end
    if sculpt.interior then
        Singularity.animate(sculpt,frame,t,quality,reduced)
        return
    end
    local moving = not reduced and quality > 1
    local changed = sculpt.moving ~= moving or sculpt.quality ~= quality
    if d.effect == "rainbow" or d.effect == "pearl" then
        local angle = math.atan2(frame.LookVector.X,frame.LookVector.Z)/tau
        if sculpt.reflectionAngle ~= angle then
            parts.ViewReflection.Color = Color3.fromHSV((angle+.52)%1,d.effect=="rainbow" and .37 or .16,1)
            sculpt.reflectionAngle = angle
        end
    end
    if not changed and (not moving or t < sculpt.nextPaint) then return end
    sculpt.moving, sculpt.quality, sculpt.nextPaint = moving, quality, t+1/30
    if d.benchmark == "Royal" then
        Royal.animate(sculpt,t,quality,reduced)
        return
    end
    local floating = sculpt.layers.Floating
    if floating then floating:PivotTo(moving and CFrame.new(0,math.sin(t*1.24)*.024,0) or CFrame.identity) end
    local accent = parts.SurfaceAccent
    if accent then
        local pulse = moving and (.50+.50*math.sin(t*1.09)) or .72
        accent.Color = white:Lerp(d.orbit,.22*(1-pulse))
        accent.Transparency = d.effect == "aurora" and (.38+.28*(1-pulse)) or .20*(1-pulse)
    end
    if d.effect == "paired" then
        local pulse = moving and math.sin(t*1.31)*.14 or 0
        parts.Orbit.Color = white:Lerp(d.orbit,.17+pulse)
        parts.SecondOrbit.Color = white:Lerp(d.orbit2,.17-pulse)
    end
    if moving then
        animateEffects(sculpt,d,frame,t,quality)
    else
        for _, p in sculpt.fx do p.Transparency = 1 end
    end
end

function Toon.release(sculpt)
    if sculpt.released then return end
    sculpt.released = true
    sculpt.entry.refs -= 1
    local unused = {}
    for key, entry in cache do
        if entry.refs == 0 then table.insert(unused,{key=key,entry=entry}) end
    end
    table.sort(unused,function(a,b) return a.entry.used > b.entry.used end)
    for i = 5,#unused do
        local item = unused[i]
        for _, p in item.entry.parts do p:Destroy() end
        for _, resource in item.entry.resources do resource:Destroy() end
        cache[item.key] = nil
    end
end

function Toon.stats()
    local result = {cached=0,active=0,triangles=0,editable=0,shared=0}
    for _, entry in cache do
        result.cached += 1
        result.active += entry.refs
        result.editable += #entry.resources
        for _, p in entry.parts do result.triangles += p:GetAttribute("Triangles") or 0 end
    end
    for _, entry in shared do
        result.shared += 1
        if entry.resource then result.editable += 1 end
    end
    return result
end

function Toon.fallback(parent,id)
    if id=="Aurora" or id=="OceanHeart" then return AuroraOcean.fallback(parent,id) end
    if Visuals[id] and Visuals[id].interior == "LivingGlass" then return Singularity.fallback(parent) end
    if Visuals[id] and Visuals[id].benchmark == "Royal" then return Royal.fallback(parent) end
end

function Toon.presentation(id)
    if id=="Aurora" or id=="OceanHeart"then return AuroraOcean.presentation(id) end
    if id=="Frostbite" or id=="Magma"then return Elemental.presentation end
    if id=="Jade" or id=="Prismatic"then return Gem.presentation end
    if id=="StarterBlue" or id=="Amber"then return Solid.presentation end
    local d = Visuals[id]
    if d and d.interior == "LivingGlass" then return Singularity.presentation end
    if d then return d.benchmark == "Royal" and Royal.presentation or Collection.presentation(id) end
end

return Toon
