-- Authored body relief and accessories. Shapes use the official icon silhouettes.
local Sculpt = require(script.Parent.SphereSculpt)
local Motifs = {motifs = {}, accents = {}, accessories = {}}
local v2, v3, rgb = Vector2.new, Vector3.new, Color3.fromRGB
local pi, tau = math.pi, math.pi * 2
local white, gold = rgb(255,255,255), rgb(255,204,70)
local mint, cyan, pink = rgb(146,255,144), rgb(113,240,255), rgb(255,158,205)
local function polar(a, r) return v2(math.cos(a), math.sin(a)) * r end
local function frame(a) return CFrame.Angles(0, a, 0) end
local function line(v, f, yaw, points, color, width, height)
    Sculpt.ribbon(v, f, yaw, (#points - 1) * 3, Sculpt.path(points), color, width, height or .022)
end
local function star(v, f, yaw, center, radius, color, count, inset)
    local vertices = Sculpt.outline(count * 2, function(a, i)
        return center + polar(a + pi/2, radius * (i % 2 == 0 and inset or 1))
    end)
    Sculpt.patch(v, f, yaw, center, vertices, color, .022, .037)
end
local function ellipse(v, f, yaw, center, rx, ry, angle, color, width, height)
    local x, y = polar(angle, 1), polar(angle + pi/2, 1)
    Sculpt.ribbon(v, f, yaw, 28, function(u)
        return center + x * (rx * math.cos(tau*u)) + y * (ry * math.sin(tau*u))
    end, color, width, height)
end
local function petal(v, f, yaw, center, angle, length, breadth, color, height)
    local up, across = polar(angle, 1), polar(angle + pi/2, 1)
    local edges = Sculpt.outline(14, function(a)
        local x, y = math.cos(a), math.sin(a)
        return center + up * (length * x) + across * (breadth * y * (.89 - .24*x))
    end)
    Sculpt.patch(v, f, yaw, center, edges, color, height, .034)
end

-- Earnable and starter sculptures.
function Motifs.motifs.Amber(v, f)
    for i = 0, 2 do
        local yaw = frame(i * tau/3)
        star(v, f, yaw, v2(.30,.30), .25, rgb(255,219,72), 4, .26)
        Sculpt.ribbon(v, f, yaw, 14, function(u) return v2(-.65 + u * .84, -.38 + .56*u - .17*math.sin(pi*u)) end,
            rgb(232,122,9), function(u) return .034*math.sin(pi*u)+.006 end, .013)
    end
end

function Motifs.motifs.Jade(v, f)
    for i = 0, 2 do
        local yaw = frame(i * tau/3)
        petal(v, f, yaw, v2(.22,.21), .76, .37, .158, mint, .020)
        petal(v, f, yaw, v2(-.38,-.25), 2.21, .18, .081, rgb(39,183,106), .016)
        Sculpt.ribbon(v, f, yaw, 20, function(u)
            return v2(-.34 + u*.88, -.30 + u*.76 + .042*math.sin(tau*u))
        end, rgb(17,134,72), function(u) return .023 - u*.018 end, .051)
    end
end

function Motifs.motifs.Frostbite(v, f)
    for i = 0, 2 do
        local yaw, center = frame(i * tau/3), v2(.21,.26)
        for branch = 0, 5 do
            local a = branch * tau/6 + pi/2
            local p = center + polar(a,.326)
            line(v,f,yaw,{center,p},rgb(211,252,255),.024,.029)
            local q = center + polar(a,.22)
            line(v,f,yaw,{q+polar(a+2.15,.112),q,q+polar(a-2.15,.112)},cyan,.015,.025)
        end
        star(v,f,yaw,center,.101,white,6,.56)
    end
end

local cracks = {
    {v2(-.79,.38),v2(-.54,.32),v2(-.42,.53),v2(-.22,.49),v2(-.07,.27),v2(.16,.34),v2(.38,.21),v2(.68,.36),v2(.85,.12)},
    {v2(.16,.34),v2(.09,.07),v2(-.14,-.10),v2(-.08,-.39),v2(.21,-.52),v2(.38,-.69)},
    {v2(-.08,-.39),v2(-.46,-.40),v2(-.62,-.61)},
    {v2(.38,.21),v2(.48,-.02),v2(.72,-.13),v2(.84,-.35)},
    {v2(-.42,.53),v2(-.39,.75),v2(-.28,.83)},
}
local function magma(v,f,hot)
    for i = 0, 3 do
        local yaw = frame(i * tau/4)
        for n, path in cracks do
            line(v, f, yaw, path, hot and rgb(255,180,20) or rgb(218,53,12),
                (hot and .019 or .045) * (n > 2 and .64 or 1), hot and .018 or .010)
        end
    end
end
function Motifs.motifs.Magma(v,f) magma(v,f,false) end
function Motifs.accents.Magma(v,f) magma(v,f,true) end

function Motifs.motifs.TwinOrbit(v,f)
    for i = 0, 2 do
        local yaw = frame(i*tau/3)
        for band = 1, 2 do
            local sign = band == 1 and 1 or -1
            Sculpt.ribbon(v,f,yaw,18,function(u) return v2(-.68+u*1.39, sign*(.41 - .16*math.sin(pi*u)) - .18*u) end,
                sign == 1 and rgb(91,88,242) or rgb(39,123,214), function(u) return .036*math.sin(pi*u)+.006 end,.014)
        end
    end
end

function Motifs.accents.Aurora(v,f)
    for i = 0, 3 do
        local yaw = frame(i*tau/4)
        Sculpt.ribbon(v,f,yaw,26,function(u)
            return v2(-.73+u*1.46,.12+.25*math.sin(u*pi*1.72+i*.8))
        end, function(u) return rgb(37,190,248):Lerp(rgb(53,247,173),math.sin(pi*u)^2) end,
            function(u) return .084*math.sin(pi*u)^2+.008 end,.010)
    end
end

function Motifs.motifs.OceanHeart(v,f)
    for i = 0, 2 do
        local yaw, c = frame(i*tau/3), v2(.23,.26)
        local function heart(a)
            return c+v2(-math.sin(a)^3*.278, (13*math.cos(a)-5*math.cos(2*a)-2*math.cos(3*a)-math.cos(4*a))*.0185)
        end
        Sculpt.patch(v,f,yaw,c,Sculpt.outline(30,heart),rgb(3,135,184),.014,.022)
        Sculpt.ribbon(v,f,yaw,36,function(u) return heart(u*tau) end,rgb(179,251,255),.046,.033)
        Sculpt.ribbon(v,f,yaw,18,function(u) return v2(-.71+u*1.32,-.48+math.sin(u*tau*1.25)*.048) end,
            rgb(48,204,232),function(u) return .055*math.sin(pi*u)+.010 end,.014)
    end
end

-- The other VIP pieces use their own sculptures and a smaller presentation envelope.
function Motifs.motifs.CelestialRoyal(v,f)
    for i = 0, 2 do
        local yaw = frame(i*tau/3)
        star(v,f,yaw,v2(.34,.38),.28,gold,4,.25)
        Sculpt.ribbon(v,f,yaw,26,function(u) return v2(-.77+u*1.08,-.22+.56*u+.18*math.sin(pi*u)) end,
            rgb(255,191,45),function(u) return .068*math.sin(pi*u)^1.4+.007 end,.023)
        Sculpt.ribbon(v,f,yaw,22,function(u) return v2(-.72+u*1.44,-.50+.68*u-.12*math.sin(pi*u)) end,
            rgb(70,144,255),function(u) return .042*math.sin(pi*u)+.006 end,.014)
        star(v,f,yaw,v2(-.42,.28),.08,rgb(255,232,144),4,.26)
        star(v,f,yaw,v2(.26,-.51),.072,gold,4,.27)
    end
end

function Motifs.motifs.RoyalBlossom(v,f)
    for i = 0, 2 do
        local yaw, center = frame(i*tau/3), v2(.12,.17)
        for layer = 1, 3 do
            local scale = 1 - .235 * (layer-1)
            for j = 0, 4 do
                local a = j*tau/5 + layer*.47
                petal(v,f,yaw,center+polar(a,.23*scale),a,.176*scale,.124*scale,
                    ({rgb(219,52,144),rgb(245,103,174),rgb(255,148,201)})[layer],.020+layer*.018)
            end
        end
        Sculpt.ribbon(v,f,yaw,28,function(u)
            return center+polar(1.20+u*tau*1.42,.30*(1-u)^.82+.019)
        end,rgb(255,215,234),function(u) return .028-.015*u end,.103)
        petal(v,f,yaw,v2(-.45,-.33),2.47,.20,.075,rgb(246,121,189),.027)
        petal(v,f,yaw,v2(.40,-.39),.71,.18,.071,rgb(255,151,202),.027)
    end
end

local function curl(v,f,yaw,center,xsign,angle,radius,color)
    Sculpt.ribbon(v,f,yaw,30,function(u)
        local p = polar(angle+u*tau*1.09, radius*(1-.86*u))
        return center+v2(p.X*xsign,p.Y)
    end,color,function(u) return .044*(1-u)+.014 end,.025)
end
function Motifs.motifs.ImperialPearl(v,f)
    for i = 0, 2 do
        local yaw = frame(i*tau/3)
        curl(v,f,yaw,v2(-.34,-.18),1,1.36,.32,gold)
        curl(v,f,yaw,v2(.36,.32),-1,3.66,.32,gold)
        Sculpt.ribbon(v,f,yaw,24,function(u) return v2(-.60+1.30*u,-.59+.47*u+.18*math.sin(pi*u)) end,
            rgb(255,192,60),function(u) return .052*math.sin(pi*u)+.010 end,.024)
        star(v,f,yaw,v2(.12,.33),.181,rgb(255,224,107),4,.26)
        star(v,f,yaw,v2(.14,-.58),.13,gold,4,.28)
    end
end

-- Premium designs.
function Motifs.motifs.CyberCore(v,f)
    for i = 0, 2 do
        local yaw = frame(i*tau/3)
        local center = v2(.13,.22)
        ellipse(v,f,yaw,center,.175,.175,0,rgb(26,185,231),.061,.017)
        ellipse(v,f,yaw,center,.169,.169,0,rgb(65,244,255),.022,.033)
        for j = 0, 5 do
            local a = j*tau/6 + .20
            local d, side = polar(a,1), polar(a+pi/2,1)
            local terminal = center+d*.65+side*.101
            line(v,f,yaw,{center+d*.18,center+d*.31,center+d*.43+side*.101,terminal},rgb(69,231,251),.020,.021)
            if j%2 == 0 then star(v,f,yaw,terminal,.049,cyan,6,1) end
        end
    end
end

function Motifs.motifs.Prismatic(v,f)
    for i = 0, 2 do
        local yaw = frame(i*tau/3)
        star(v,f,yaw,v2(.25,.25),.228,rgb(255,242,186),4,.26)
    end
end

function Motifs.motifs.Mastermind(v,f)
    local outline = {v2(-.29,-.43),v2(-.24,-.26),v2(-.43,.02),v2(-.49,.33),v2(-.31,.56),
        v2(-.06,.68),v2(.24,.63),v2(.40,.49),v2(.45,.30),v2(.44,.18),v2(.56,.07),
        v2(.45,.025),v2(.46,-.11),v2(.39,-.19),v2(.21,-.20),v2(.18,-.43)}
    for i = 0, 2 do
        local yaw = frame(i*tau/3)
        line(v,f,yaw,outline,rgb(212,136,255),.033,.020)
        ellipse(v,f,yaw,v2(-.08,.29),.45,.220,.55,rgb(154,68,249),.035,.033)
        star(v,f,yaw,v2(.11,.33),.181,rgb(255,225,130),4,.26)
        line(v,f,yaw,{v2(-.35,.15),v2(-.17,.29),v2(.11,.33),v2(.30,.50)},rgb(244,189,227),.010,.042)
        star(v,f,yaw,v2(-.31,.172),.051,white,4,.33)
    end
end

local function vortexPoint(a, x, y)
    local p, q = math.cos(a)*x, math.sin(a)*y
    return v2(p*.866-q*.5-.04,p*.5+q*.866+.13)
end
function Motifs.motifs.Singularity(v,f)
    for i = 0, 2 do
        local yaw, center = frame(i*tau/3), v2(-.04,.13)
        local outline = Sculpt.outline(28,function(a) return vortexPoint(a,.30,.17) end)
        Sculpt.patch(v,f,yaw,center,outline,rgb(10,4,30),.026,.003)
        for j = 0, 2 do
            Sculpt.ribbon(v,f,yaw,40,function(u)
                local angle = j*tau/3+u*tau*.89
                return vortexPoint(angle,.29+.45*u,.16+.20*u)
            end,function(u) return rgb(243,176,255):Lerp(rgb(100,44,227),u^.50) end,
                function(u) return .068*(1-u)^.68+.009 end,.032)
        end
    end
end
function Motifs.accents.Singularity(v,f)
    for i = 0, 2 do
        ellipse(v,f,frame(i*tau/3),v2(-.04,.13),.304,.173,pi/6,rgb(216,90,255),.026,.059)
    end
end

local function flower(v,f,yaw,center,size,color)
    for j = 0, 4 do
        local a = j*tau/5+pi/2
        petal(v,f,yaw,center+polar(a,.49*size),a,.55*size,.33*size,color,.024)
    end
    star(v,f,yaw,center,.21*size,rgb(255,218,105),5,.65)
end
function Motifs.motifs.Sakura(v,f)
    for i = 0, 2 do
        local yaw = frame(i*tau/3)
        Sculpt.ribbon(v,f,yaw,22,function(u) return v2(-.45+.98*u,-.59+.94*u-.30*math.sin(pi*u)) end,
            rgb(217,82,94),function(u) return .026*(1-u)+.012 end,.014)
        flower(v,f,yaw,v2(.31,.32),.24,rgb(255,199,201))
        flower(v,f,yaw,v2(-.25,-.36),.187,rgb(255,161,181))
        petal(v,f,yaw,v2(-.42,.18),2.12,.13,.077,rgb(255,216,220),.020)
    end
end

function Motifs.motifs.CandyPop(v,f)
    local palette = {rgb(255,240,116),rgb(84,222,253),rgb(255,218,241),rgb(253,110,209),rgb(171,126,253)}
    for face = 0, 1 do
        local yaw, center = frame(face*pi), v2(.16,.21)
        for lane, color in palette do
            Sculpt.ribbon(v,f,yaw,38,function(u)
                return center+polar(u*tau*.72 + lane*tau/#palette,.035+(1-u)^1.04*.60)
            end,color,function(u) return .118*(1-u)^.58+.008 end,.022+lane*.004)
        end
        star(v,f,yaw,v2(-.51,.48),.13,gold,5,.55)
        star(v,f,yaw,v2(.52,-.43),.10,pink,5,.57)
        petal(v,f,yaw,v2(-.52,-.34),.70,.105,.047,cyan,.024)
        petal(v,f,yaw,v2(.02,.73),2.75,.086,.038,white,.023)
    end
end

local function gem(v,f,position,radius,colors,count,inset,angle)
    Sculpt.gem(v,f,CFrame.new(position)*CFrame.Angles(.15,-.38,angle or 0),count or 4,radius,inset or 1,colors,colors[2] or colors[1])
end
function Motifs.accessories.Jade(v,f)
    gem(v,f,v3(-.82,.73,.30),.091,{mint,rgb(56,193,89)},4,.77,-.69)
    gem(v,f,v3(.75,.87,-.24),.074,{rgb(202,255,161),rgb(23,171,93)},4,.74,.42)
end
function Motifs.accessories.Frostbite(v,f)
    local colors = {white,cyan,rgb(42,154,242)}
    gem(v,f,v3(-.86,.83,.21),.115,colors,4,1,.35)
    gem(v,f,v3(.87,.67,-.20),.088,colors,4,1,-.42)
end
function Motifs.accessories.OceanHeart(v,f)
    local colors = {white,cyan,rgb(45,165,243)}
    gem(v,f,v3(-.91,.53,.53),.077,colors,12,1,.25)
    gem(v,f,v3(.86,.55,.44),.057,colors,12,1,-.34)
end
function Motifs.accessories.CelestialRoyal(v,f)
    gem(v,f,v3(-.72,.86,.37),.096,{white,gold,rgb(245,148,35)},8,.43,.13)
end
function Motifs.accessories.RoyalBlossom(v,f)
    local aMax = pi*.77
    -- Open-back tiara with a rolled rail, a taller central peak and upswept sides.
    Sculpt.grid(v,f,54,8,function(u,w)
        local a,b = (u-.5)*2*aMax,w*tau
        local radial = v3(math.sin(a),0,math.cos(a))
        local bar = 1.081 + .051*math.cos(3*a)^2 + .028*math.abs(math.sin(a))
        local n = radial*math.cos(b)+Vector3.yAxis*math.sin(b)
        return radial*.40+Vector3.yAxis*bar+n*.036,n,rgb(183,103,29):Lerp(gold,.58+.40*math.sin(b))
    end,true)
    for _, sign in {-1,1} do
        Sculpt.grid(v,f,25,8,function(u,w)
            local a,b = u*tau*1.07,w*tau
            local r = .108*(1-u*.76)
            local x = sign*(.263+math.cos(a)*r)
            local y = 1.194+math.sin(a)*r
            local n = v3(math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b))
            return v3(x,y,math.sqrt(math.max(.035,.161-x*x)))+n*.027,n,gold:Lerp(white,.19+.19*math.sin(b))
        end,sign < 0)
    end
    gem(v,f,v3(0,1.242,.438),.161,{rgb(255,235,247),rgb(255,99,185),rgb(178,24,143),pink},4,1)
end
function Motifs.accessories.CyberCore(v,f)
    local colors = {cyan,rgb(31,129,180),rgb(36,209,247)}
    gem(v,f,v3(-.94,.55,.32),.092,colors,6,1,.36)
    gem(v,f,v3(.83,.69,-.28),.085,colors,6,1,-.32)
end
function Motifs.accessories.Mastermind(v,f)
    gem(v,f,v3(.83,.70,.43),.071,{white,rgb(199,138,255),gold},8,.45)
end
function Motifs.accessories.Sakura(v,f)
    gem(v,f,v3(-.88,.65,.47),.127,{rgb(255,232,208),pink,rgb(250,114,154)},10,.66,.35)
end
function Motifs.accessories.CandyPop(v,f)
    gem(v,f,v3(-.89,.67,.32),.098,{rgb(255,244,127),rgb(255,139,208),rgb(255,197,108)},10,.55,.27)
    gem(v,f,v3(.88,.61,-.35),.095,{rgb(193,253,255),rgb(110,214,247),rgb(199,147,250)},6,1,-.51)
end

return Motifs
