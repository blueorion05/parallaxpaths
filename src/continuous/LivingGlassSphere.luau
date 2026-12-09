-- A miniature volumetric galaxy contained in a clear marble. No decals/particles.
-- Uses the existing shared mesh authoring/cache/fallback lifetime.
local Sculpt = require(script.Parent.SphereSculpt)
local Glass = {}
local tau = math.pi * 2
local rgb = Color3.fromRGB
local white, violet, blue = rgb(255, 248, 238), rgb(177, 87, 255), rgb(76, 142, 255)
Glass.natural = CFrame.Angles(math.rad(60), 0, math.rad(-26))
Glass.presentation = table.freeze({distance = 6, viewportScale = 1.16, encapsulated = true,
    ambient = rgb(175, 171, 205), light = rgb(230, 224, 255), direction = Vector3.new(-1, -1, -2)})

local function ellipsoid(vertex, face, center, scale, color, around, across)
    Sculpt.grid(vertex, face, around or 12, across or 6, function(u, v)
        local a, b = u * tau, v * math.pi
        local n = Vector3.new(math.sin(b) * math.cos(a), math.cos(b), math.sin(b) * math.sin(a))
        local p = center + n * scale
        return p, (n / scale).Unit, color:Lerp(white, math.max(0, n.Y) * .18)
    end)
end

local function grain(vertex, face, p, r, color)
    local tips = {Vector3.new(1,1,1).Unit,Vector3.new(-1,-1,1).Unit,
        Vector3.new(-1,1,-1).Unit,Vector3.new(1,-1,-1).Unit}
    local corners={}
    for i,n in tips do corners[i]=vertex(p+n*r,n,color) end
    for _, indices in {{1,3,2},{1,2,4},{1,4,3},{2,3,4}} do
        face(corners[indices[1]],corners[indices[2]],corners[indices[3]])
    end
end

local function armPoint(u, arm)
    local r = .045 + .72 * u
    local a = arm * tau / 4 + u * 6.6 + .10*math.sin(u*17+arm)
    return Vector3.new(math.cos(a) * r, .025 * math.sin(a * 2 + arm), math.sin(a) * r), a
end

function Glass.build(add, factory)
    local function make(name, policy, author, transparency)
        local vertex, face, finish = factory()
        author(vertex, face)
        local p, resource = finish(name)
        p:SetAttribute("SphereFrame", policy)
        p.Transparency = transparency or 0
        p.DoubleSided = false
        add(p, resource)
    end
    make("ToonBody", "Body", function(vertex, face)
        Sculpt.grid(vertex, face, 32, 20, function(u, v)
            local a, b = u*tau, v*math.pi
            local n = Vector3.new(math.sin(b)*math.cos(a), math.cos(b), math.sin(b)*math.sin(a))
            return n*.965, n, rgb(147, 127, 220)
        end)
    end, .96)
    make("GlassAbsorption", "View", function(vertex, face)
        -- A translucent rear wall gives bright HUD/collection backgrounds contrast.
        -- It remains behind every contained point; the front stays almost clear.
        Sculpt.grid(vertex, face, 64, 12, function(u,v)
            local a,b=u*tau,v*math.pi/2
            local n=Vector3.new(math.cos(a)*math.sin(b),math.sin(a)*math.sin(b),-math.cos(b))
            return n*.958,n*-1,rgb(20,12,48),nil,.76+.10*math.sin(b)^6
        end,true)
    end, .10)
    make("GlassRim", "View", function(vertex, face)
        -- Front hemisphere only: avoids two transparent shell surfaces competing.
        Sculpt.grid(vertex, face, 64, 14, function(u, v)
            local a, b = u*tau, v*math.pi/2
            local n = Vector3.new(math.cos(a)*math.sin(b), math.sin(a)*math.sin(b), math.cos(b))
            local edge = math.sin(b)^18
            local bright = (.5 + .5*math.sin(a*3 + .8))^6
            return n*.967, n, violet:Lerp(rgb(203, 210, 255), bright), nil, .006 + edge*(.43 + .50*bright)
        end, true)
    end, .12)
    make("ViewReflection", "View", function(vertex, face)
        local function patch(h, width, height, opacity)
            h = h.Unit
            local right = Vector3.new(h.Z, 0, -h.X).Unit
            local up = h:Cross(right).Unit
            Sculpt.grid(vertex, face, 32, 6, function(u, v)
                local a = u*tau
                local x, y = math.cos(a)*v*width, math.sin(a)*v*height
                local n = (h + right*x + up*y).Unit
                return n*.970, n, white:Lerp(rgb(180, 160, 255), v*.35), nil, opacity*(1-v^4)
            end, true)
        end
        patch(Vector3.new(-.42, .65, .66), .31, .13, .83)
        patch(Vector3.new(.23, .92, .22), .37, .034, .80)
        patch(Vector3.new(.43, -.81, .39), .33, .036, .65)
        patch(Vector3.new(-.87, -.12, .34), .025, .24, .50)
    end, .05)
    make("GalaxyCore", "Interior", function(vertex, face)
        ellipsoid(vertex, face, Vector3.zero, Vector3.new(.085,.028,.085), rgb(255, 217, 177), 24, 10)
        ellipsoid(vertex, face, Vector3.new(0,.012,0), Vector3.new(.047,.025,.047), rgb(255, 250, 225), 16, 8)
    end)
    make("GalaxyArms", "Interior", function(vertex, face)
        for arm = 0, 3 do
            -- Closed irregular elliptical tubes: depth remains visible edge-on.
            Sculpt.grid(vertex, face, 64, 6, function(u, v)
                local center, a = armPoint(u, arm)
                local radial = Vector3.new(math.cos(a),0,math.sin(a))
                local b = v*tau
                local taper = math.sin(math.pi*u)^.65
                local width = (.002+.072*taper)*(.78+.22*math.sin(u*67+arm))
                local n = radial*math.cos(b)+Vector3.yAxis*math.sin(b)
                local p = center + radial*(math.cos(b)*width) + Vector3.yAxis*(math.sin(b)*(.008+.012*taper))
                local tint = rgb(255,190,178):Lerp(arm%2==0 and violet or blue, math.clamp(u*2,0,1))
                local lit = .30+.70*math.max(0,math.sin(b))
                return p, n, tint:Lerp(white, .30*lit), nil, (.015+.68*math.sin(b)^2)*taper
            end)
        end
    end, .12)
    -- Small batches also avoid compact-content index corruption on large meshes.
    for cluster = 1, 3 do
    make("GalaxyStarlight" .. cluster, "Interior", function(vertex, face)
        local rng = Random.new(7007+cluster*17)
        local function gaussian()
            return math.sqrt(-2*math.log(math.max(1e-6,rng:NextNumber())))*math.cos(tau*rng:NextNumber())
        end
        for i = 1, 400 do
            local u, arm = rng:NextNumber(.04,1), i%4
            local center, a = armPoint(u, arm)
            local spread = .017+.036*math.sin(math.pi*u)
            local jitter = Vector3.new(gaussian()*spread,gaussian()*.019,gaussian()*spread)
            local p = center+jitter
            local color = i%7==0 and rgb(255,217,174) or (i%3==0 and rgb(124,173,255) or rgb(220,181,255))
            if p.Magnitude < .86 then grain(vertex,face,p,rng:NextNumber(.002,.0065)*(1-.2*u),color) end
        end
        for i = 1, 80 do
            local p=Vector3.new(gaussian()*.064,gaussian()*.019,gaussian()*.064)
            if p.Magnitude < .30 then grain(vertex,face,p,rng:NextNumber(.002,.007),rgb(255,218,187):Lerp(white,rng:NextNumber())) end
        end
        for i = 1, 6 do
            local u = rng:NextNumber(.12,.92)
            local p = armPoint(u,i%4)+Vector3.new(0,.042,0)
            grain(vertex,face,p,rng:NextNumber(.011,.017),white)
        end
    end)
    end
    make("CosmicDust", "InteriorDust", function(vertex, face)
        local rng = Random.new(731)
        for i = 1, 160 do
            local a, r = rng:NextNumber(0,tau), rng:NextNumber(.21,.80)
            local p = Vector3.new(math.cos(a)*r,rng:NextNumber(-.10,.10),math.sin(a)*r)
            grain(vertex,face,p,rng:NextNumber(.002,.005),i%2==0 and blue or violet:Lerp(white,.30))
        end
        for i = 1, 32 do
            local p = rng:NextUnitVector()*rng:NextNumber(.35,.82)
            grain(vertex,face,p,rng:NextNumber(.003,.007),rgb(218,211,255))
        end
    end)
end

function Glass.fallback(parent)
    -- Mesh denial still provides a transparent vessel and a genuinely inside core.
    local core = Instance.new("Part")
    core.Shape = Enum.PartType.Ball
    core.Anchored, core.CanCollide, core.CanTouch, core.CanQuery, core.CastShadow = true,false,false,false,false
    core.Name,core.Size,core.Transparency,core.Color = "ContainedCore",Vector3.new(.36,.13,.36),0,white
    core.Parent = parent
end

return Glass
