-- The official collection uses a common body scale and individually authored sculptures.
local Sculpt = require(script.Parent.SphereSculpt)
local Art = require(script.Parent.SphereMotifs)
local Collection = {}
local tau = math.pi * 2
local rgb = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local v2 = Vector2.new
local tilt = CFrame.Angles(0, 0, math.rad(-22)) * CFrame.Angles(math.rad(-68), 0, 0)
local twinTilt = CFrame.Angles(0, 0, math.rad(24)) * CFrame.Angles(math.rad(63), 0, 0)
local gold = rgb(255, 199, 62)
local pink = rgb(255, 126, 209)
local cyan = rgb(117, 241, 255)
local jewelStyles = {
    Amber = {8, .50, {rgb(255,250,171), gold, rgb(255,152,27), white}},
    Jade = {4, .82, {rgb(220,255,161), rgb(113,251,123), rgb(15,162,101), rgb(163,255,151)}},
    Frostbite = {4, .82, {white, cyan, rgb(26,176,250), rgb(189,251,255)}},
    Magma = {6, 1, {rgb(135,56,47), rgb(81,34,45), rgb(42,23,38)}},
    TwinOrbit = {4, 1, {white, cyan, rgb(117,135,252), pink}},
    Aurora = {4, .76, {white, pink, rgb(155,85,255), cyan}},
    CelestialRoyal = {8, .47, {white, rgb(255,243,167), gold, rgb(255,165,23)}},
    RoyalBlossom = {4, 1, {rgb(255,232,247), pink, rgb(206,32,131), rgb(255,91,177)}},
    ImperialPearl = {4, .78, {white, cyan, rgb(188,142,255), rgb(255,177,220)}},
    CyberCore = {6, 1, {rgb(198,255,255), cyan, rgb(19,150,235)}},
    Prismatic = {4, .70, {white, rgb(110,243,255), rgb(255,135,226), rgb(251,232,119)}},
    Mastermind = {8, .49, {rgb(255,245,192), rgb(221,151,255), rgb(110,55,225), gold}},
    Singularity = {24, 1, {rgb(14,5,36)}, true},
    Sakura = {10, .70, {rgb(255,231,225), rgb(255,176,191), rgb(255,129,156)}},
    CandyPop = {10, .57, {rgb(255,248,174), pink, rgb(244,98,251), rgb(158,235,255)}},
}

local function paint(d, id, n)
    local c = d.bottom:Lerp(d.base, math.clamp(.51 + n.Y * .50 - n.X * .12, 0, 1) ^ .78)
    local a = math.atan2(n.Z, n.X)
    local y = n.Y
    if id == "Aurora" then
        local curtain = .26 + .21 * math.sin(a * 2 + .65) + .09 * math.cos(a * 3)
        local band = math.clamp(1 - math.abs(y - curtain) * 3.5, 0, 1)
        local rays = .62 + .23 * math.sin(a * 13 + y * 4) ^ 2 + .15 * math.cos(a * 23) ^ 2
        local aqua = rgb(43, 138, 255):Lerp(rgb(47, 255, 162), math.clamp(.48 + (curtain - y) * 3.7, 0, 1))
        return c:Lerp(aqua, band ^ .6 * rays)
    elseif id == "OceanHeart" then
        return c:Lerp(rgb(33, 218, 221), .34 * (.5 + .5 * math.sin(y * 17 + math.cos(a * 3) * 2)) ^ 8)
    elseif id == "ImperialPearl" then
        return c:Lerp(rgb(235, 159, 247), .32 * (.5 + .5 * math.cos(y * 5 + math.sin(a * 2) * 2)))
    elseif id == "Sakura" then
        return c:Lerp(rgb(255, 216, 105), .66 * math.exp(-((y - .16 - .17 * math.cos(a * 3)) * 3.6) ^ 2))
    elseif id == "CandyPop" then
        return c:Lerp(rgb(255, 110, 206), .28 * (.5 + .5 * math.sin(a * 5 + y * 5)))
    elseif id == "Prismatic" then
        local hue = (a / tau + .38 + .45 * y) % 1
        return Color3.fromHSV(hue, .71 - .14 * math.abs(y), .99)
    elseif d.pattern == "cosmic" then
        local belt = math.clamp(1 - math.abs(y + .29 * math.cos(a * 2) + .21) * 4, 0, 1)
        return c:Lerp(id == "CelestialRoyal" and rgb(36, 111, 240) or rgb(117, 40, 211), belt * .47)
    elseif id == "Magma" then
        return c:Lerp(rgb(122, 57, 58), math.clamp(.26 + math.noise(n.X * 5, n.Y * 5, n.Z * 5), 0, .48))
    end
    return c
end

local ico = (1 + math.sqrt(5)) / 2
local points = { {-1,ico,0},{1,ico,0},{-1,-ico,0},{1,-ico,0},{0,-1,ico},{0,1,ico},
    {0,-1,-ico},{0,1,-ico},{ico,0,-1},{ico,0,1},{-ico,0,-1},{-ico,0,1} }
for i, p in points do points[i] = Vector3.new(p[1], p[2], p[3]).Unit end
local triangles = { {1,12,6},{1,6,2},{1,2,8},{1,8,11},{1,11,12},{2,6,10},{6,12,5},{12,11,3},
    {11,8,7},{8,2,9},{4,10,5},{4,5,3},{4,3,7},{4,7,9},{4,9,10},{5,10,6},{3,5,12},{7,3,11},{9,7,8},{10,9,2} }

local function body(vertex, face, d, id)
    if d.facets then
        local index = 0
        local function triangle(a, b, c, depth)
            if depth > 0 then
                local ab, bc, ca = (a+b).Unit, (b+c).Unit, (c+a).Unit
                triangle(a, ab, ca, depth-1); triangle(b, bc, ab, depth-1)
                triangle(c, ca, bc, depth-1); triangle(ab, bc, ca, depth-1)
                return
            end
            index += 1
            local n = (b-a):Cross(c-a).Unit
            local tint = paint(d, id, (a+b+c).Unit)
            local shade = (index * 47 % 79) / 79
            tint = shade > .50 and tint:Lerp(white, (shade-.5)*.67) or tint:Lerp(d.bottom, (.5-shade)*.50)
            local function corner(p)
                local uv = d.bodyTextureUri and v2((math.atan2(p.Z,p.X)/tau)%1,math.acos(p.Y)/math.pi)
                return vertex(p*.965,n,tint,uv)
            end
            face(corner(a),corner(b),corner(c))
        end
        for _, t in triangles do triangle(points[t[1]], points[t[2]], points[t[3]], 2) end
    else
        Sculpt.grid(vertex, face, id == "Aurora" and 64 or 40, id == "Aurora" and 32 or 24, function(u, v)
            local a, b = u * tau, v * math.pi
            local n = Vector3.new(math.sin(b) * math.cos(a), math.cos(b), math.sin(b) * math.sin(a))
            return n * .965, n, paint(d, id, n), d.bodyTextureUri and v2(u,v)
        end)
    end
end

local function orbit(vertex, face, d, id, second)
    local t = second and twinTilt or tilt
    local hue = second and d.orbit2 or d.orbit
    local width = id == "OceanHeart" and .104 or .093
    local depth = id == "CyberCore" and .072 or .085
    Sculpt.grid(vertex, face, 56, 8, function(u, v)
        local a, b = u * tau, v * tau
        local r = Vector3.new(math.cos(a), math.sin(a), 0)
        local crest = id == "OceanHeart" and (.038 * math.sin(a * 7) + .014 * math.sin(a * 14 + .65)) or 0
        local radial, axial = math.cos(b), math.sin(b)
        local p = r * (1.119 + crest + radial * width) + Vector3.zAxis * (axial * depth + crest * .9)
        local n = t:VectorToWorldSpace(r * radial + Vector3.zAxis * axial)
        local color = hue
        if id == "Prismatic" or id == "Aurora" or id == "CandyPop" then
            color = hue:Lerp(Color3.fromHSV((u * 2 + .46) % 1, .57, 1), id == "Aurora" and .34 or .67)
        elseif id == "Sakura" then
            color = hue:Lerp(pink, .29 + .24 * math.sin(a * 5))
        end
        local shade = math.clamp(.57 + .34 * n.Y + .25 * n.Z, .06, .94)
        local isGold = id == "RoyalBlossom" or id == "CelestialRoyal" or id == "ImperialPearl" or id == "Amber"
        local dark = isGold and rgb(179,91,18) or color:Lerp(rgb(46,42,107), id == "CyberCore" and .76 or .47)
        local lip = math.clamp(1 - math.abs(axial - .70) * 4, 0, 1)
        color = dark:Lerp(color, shade):Lerp(white, .48 * lip + .17 * shade)
        return t * p, n:Lerp(Vector3.new(1,1,2).Unit, .20).Unit, color, d.orbitTextureUri and v2(u,v)
    end)

    local style = jewelStyles[id]
    if style then
        local a = second and 4.08 or (id == "Amber" and 4.38 or 5.34)
        local center = t * Vector3.new(math.cos(a) * 1.105, math.sin(a) * 1.105, 0) + Vector3.zAxis * .075
        local bezel = (id == "CyberCore" and rgb(20,107,150) or hue):Lerp(d.bottom, .16)
        local size = second and .174 or (id == "CandyPop" or id == "CelestialRoyal") and .248 or .226
        Sculpt.gem(vertex, face, CFrame.new(center), style[1], size, style[2], style[3], bezel, style[4])
    end
    if id == "OceanHeart" then
        for j = 0, 6 do
            local a0 = j * tau / 7
            Sculpt.grid(vertex, face, 16, 6, function(u, v)
                local a, b = a0 + .28 * u, tau * v
                local r = Vector3.new(math.cos(a), math.sin(a), 0)
                local curl = u * tau * .94
                local amplitude = .108 * math.sin(math.pi * u) ^ .62
                local ring = r * (1.15 + amplitude * math.sin(curl)) + Vector3.zAxis * (.03 + amplitude * (1 - math.cos(curl)))
                local n = r * math.cos(b) + Vector3.zAxis * math.sin(b)
                return t * (ring + n * (.012 + .023 * math.sin(math.pi * u))), t:VectorToWorldSpace(n), cyan:Lerp(white, .45 + .3 * math.sin(math.pi * u))
            end)
        end
    end
end

local function gloss(vertex, face, d, id)
    local h = Vector3.new(-.43, .48, .79).Unit
    local hx = Vector3.new(h.Z, 0, -h.X).Unit
    local hy = h:Cross(hx).Unit
    local color = d.orbit:Lerp(white, .40)
    local width = id == "StarterBlue" and .57 or .49
    Sculpt.grid(vertex, face, 32, 7, function(u, v)
        local a = u * tau
        local x, y = math.cos(a) * v * width, math.sin(a) * v * .31
        local n = (h + hx * x + hy * y).Unit
        local core = math.clamp(1 - (x/.32)^2 - (y/.166)^2, 0, 1) ^ 1.30
        local ambient = .39 * (1 - v * v) ^ 1.25
        return n * 1.038, n, color:Lerp(white, core ^ .40), nil, ambient + core * .56
    end, true)
end

function Collection.build(add, builder, d, id, authored)
    local function make(name, author, policy, material, meshUri, textureUri)
        local p, resource, loadError
        if meshUri then p, loadError = authored(meshUri,name) end
        if not p then
            local vertex, face, finish = builder()
            author(vertex, face, d, id)
            p, resource = finish(name)
        end
        if loadError then p:SetAttribute("AuthoredAssetFallback",loadError) end
        if material then p.Material = material end
        if type(textureUri) == "string" and textureUri:match("^rbxassetid://[1-9]%d*$") then p.TextureID = textureUri end
        p:SetAttribute("SphereFrame", policy or "Body")
        if policy == "View" then p.Transparency = .14 end
        add(p, resource)
    end
    make("ToonBody", body, nil, d.bodyMaterial, d.bodyMeshUri, d.bodyTextureUri)
    make("Orbit", orbit, nil, nil, d.orbitMeshUri, d.orbitTextureUri)
    if d.orbit2 then make("SecondOrbit", function(v, f) orbit(v, f, d, id, true) end) end
    if Art.motifs[id] then make("BodyRelief", Art.motifs[id]) end
    if Art.accents[id] then make("SurfaceAccent", Art.accents[id]) end
    if Art.accessories[id] then make("FloatingAccessories", Art.accessories[id], "Floating") end
    make("ViewReflection", gloss, "View")
end

local function presentation(scale)
    return table.freeze({distance = 6, viewportScale = scale, ambient = rgb(131, 117, 156),
        light = rgb(241, 236, 255), direction = Vector3.new(-1, -1, -2)})
end
local standard, wide, tall = presentation(1.16), presentation(1.24), presentation(1.34)
function Collection.presentation(id)
    if id == "RoyalBlossom" then return tall end
    if id == "OceanHeart" or id == "Sakura" or id == "Frostbite" then return wide end
    return standard
end

return Collection
