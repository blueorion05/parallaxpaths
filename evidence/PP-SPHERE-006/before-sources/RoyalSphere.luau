-- PP-SPHERE-004. Authored Royal Amethyst geometry and presentation choreography.
-- Factory callbacks share ToonSphere's content cache, failure cleanup and mesh budget.
local Royal={}
local tau=math.pi*2
local white=Color3.new(1,1,1)
local gold=Color3.fromRGB(255,194,36)
local goldLight=Color3.fromRGB(255,230,135)
local goldEdge=Color3.fromRGB(196,101,14)
local goldKey=Vector3.new(1,1,2).Unit
local function goldNormal(n)return n:Lerp(goldKey,.32).Unit end
local purple=Color3.fromRGB(176,37,255)
local ink=Color3.fromRGB(39,10,80)
local tilt=CFrame.Angles(0,0,math.rad(-20))*CFrame.Angles(math.rad(-68),0,0)
Royal.presentation=table.freeze({distance=6,viewportScale=1.4,ambient=Color3.fromRGB(123,90,164),
    light=Color3.fromRGB(255,239,255),direction=Vector3.new(-1,-1,-2)})

function Royal.build(add,surface,builder)
    local function layer(p,m,policy)
        if policy=="Presentation"then policy="Body"end
        if policy=="Floating"then
            p.Size*=1.2
            p.CFrame=CFrame.new(0,-.14,0)
        end
        p:SetAttribute("SphereFrame",policy);add(p,m);return p
    end
    local meshes={}
    local function make(name,sample,color,nu,nv,reverse,policy)
        if policy=="Floating"or policy=="Presentation"then
            if not meshes[policy]then meshes[policy]={builder()}end
            local vertex,face=meshes[policy][1],meshes[policy][2];local grid={}
            for y=0,nv do grid[y]={};for x=0,nu do
                local u,v=x/nu,y/nv;local p,n=sample(u,v);local c,alpha=color(n,u,v)
                grid[y][x]=vertex(p,n,c,Vector2.new(u,v),alpha)
            end end
            for y=0,nv-1 do for x=0,nu-1 do
                local a,b,c,d=grid[y][x],grid[y][x+1],grid[y+1][x],grid[y+1][x+1]
                face(a,b,c,reverse);face(b,d,c,reverse)
            end end
            return
        end
        local p,m=surface(name,sample,color,nu,nv,reverse or false,false)
        return layer(p,m,policy)
    end
    -- A bevelled ribbon cross-section: warm shaded edges and a broad satin crest.
    local function orbit(outline)
        return make(outline and "OrbitInk"or "Orbit",function(u,v)
            local a,b=u*tau,v*tau
            local radial=Vector3.new(math.cos(a),math.sin(a),0)
            local c,s=math.cos(b),math.sin(b)
            local offset=radial*c*(outline and .083 or .070)+Vector3.zAxis*s*(outline and .079 or .066)
            local n=(radial*c+Vector3.zAxis*s).Unit
            return tilt*(radial*1.135+offset),outline and tilt:VectorToWorldSpace(n)or goldNormal(tilt:VectorToWorldSpace(n))
        end,function(_,u,v)
            if outline then return ink end
            local a,b=u*tau,v*tau
            local n=tilt:VectorToWorldSpace(Vector3.new(math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b)))
            local lit=math.clamp((n:Dot(Vector3.new(-.35,.75,.56).Unit)+1)/2,0,1)
            return lit<.5 and goldEdge:Lerp(gold,lit*2)or gold:Lerp(goldLight,(lit-.5)*2)
        end,64,10,outline,"Presentation")
    end
    orbit(false);orbit(true)

    -- Closed faceted cabochons; raised bezel, bevel, sides and projecting jewel tip.
    local function gems(name,centers,policy)
        local mesh=assert(meshes[policy]);local vertex,face=mesh[1],mesh[2]
        local function triangle(a,b,c,color)
            local n=goldNormal((b-a):Cross(c-a).Unit)
            face(vertex(a,n,color),vertex(b,n,color),vertex(c,n,color))
        end
        for _,spec in centers do
            local center,r=spec[1],spec[2]
            local points={}
            for i=0,3 do local a=i*math.pi/2;points[i+1]=Vector3.new(math.sin(a)*r,math.cos(a)*r,0)end
            for i=1,4 do
                local a,b=points[i],points[i%4+1]
                local outerA,outerB=center+a,center+b
                local innerA,innerB=center+a*.75+Vector3.zAxis*.025,center+b*.75+Vector3.zAxis*.025
                local side=({goldLight,gold,goldEdge,gold})[i]
                triangle(outerA,innerA,outerB,side);triangle(outerB,innerA,innerB,side)
                local backA,backB=outerA-Vector3.zAxis*.065,outerB-Vector3.zAxis*.065
                triangle(backA,outerA,backB,goldEdge);triangle(backB,outerA,outerB,goldEdge)
                triangle(innerA,center+Vector3.zAxis*r*.60,innerB,
                    ({Color3.fromRGB(240,164,255),Color3.fromRGB(190,65,255),Color3.fromRGB(100,15,206),Color3.fromRGB(153,47,245)})[i])
            end
        end
    end
    gems("OrbitOrnament",{{tilt*Vector3.new(math.cos(-1.03)*1.135,math.sin(-1.03)*1.135,0)+Vector3.zAxis*.075,.235}},"Presentation")
    local orbitPart,orbitResource=meshes.Presentation[3]("Orbit")
    layer(orbitPart,orbitResource,"Presentation")

    -- A continuous open crown, not a front-facing plaque. Six rounded points,
    -- substantial curved walls, an interior, a top lip and a rolled base band.
    local function top(a)return 1.105+.205*(.5+.5*math.cos(a*6))^1.35 end
    local function crownWall(inner)
        return make(inner and "CrownInterior"or "FloatingCrown",function(u,v)
            local a=u*tau;local r=.375+v*.055-(inner and .052 or 0)
            local n=Vector3.new(math.sin(a),-.22,math.cos(a)).Unit*(inner and -1 or 1)
            return Vector3.new(math.sin(a)*r,1.025+(top(a)-1.025)*v,math.cos(a)*r),goldNormal(n)
        end,function(_,u,v)
            local n=Vector3.new(math.sin(u*tau),-.22,math.cos(u*tau)).Unit
            if inner then return goldEdge:Lerp(gold,v*.65)end
            return gold:Lerp(goldLight,math.clamp(n.Y*.3+n.Z*.28-n.X*.25+v*.3,0,.7))
        end,72,1,inner,"Floating")
    end
    crownWall(false);crownWall(true)
    make("CrownRim",function(u,v)
        local a=u*tau;local r=.430-v*.052
        return Vector3.new(math.sin(a)*r,top(a),math.cos(a)*r),Vector3.yAxis
    end,function()return goldLight end,72,1,false,"Floating")
    make("CrownBand",function(u,v)
        local a,b=u*tau,v*tau;local r=.383+math.cos(b)*.035
        local n=Vector3.new(math.sin(a)*math.cos(b),math.sin(b),math.cos(a)*math.cos(b))
        return Vector3.new(math.sin(a)*r,1.055+math.sin(b)*.037,math.cos(a)*r),goldNormal(n)
    end,function(_,_,v)
        local y=math.sin(v*tau)
        return y>0 and gold:Lerp(goldLight,y*.7)or gold:Lerp(goldEdge,-y*.65)
    end,48,8,false,"Floating")
    gems("CrownJewels",{{Vector3.new(0,1.075,.425),.075},{Vector3.new(-.305,1.075,.285),.045},{Vector3.new(.305,1.075,.285),.045}},"Floating")
    local crownPart,crownResource=meshes.Floating[3]("FloatingCrown")
    crownPart:SetAttribute("HasCrownJewels",true)
    layer(crownPart,crownResource,"Floating")

    -- Broad soft cap plus a small crisp glint; always in the presentation frame.
    -- Alpha is a material fade, never a body texture or per-frame editable image.
    local h=Vector3.new(-.43,.48,.79).Unit
    local hx=Vector3.new(h.Z,0,-h.X).Unit;local hy=h:Cross(hx).Unit
    local p=make("ViewReflection",function(u,v)
        local a=u*tau;local n=(h+hx*math.cos(a)*v*.53+hy*math.sin(a)*v*.30).Unit
        return n*1.016,n
    end,function(_,u,v)
        local a=u*tau
        local inner=math.sqrt((math.cos(a)*v*.53/.34)^2+(math.sin(a)*v*.30/.16)^2)
        local soft=.28*(1-v*v)^1.5
        local crisp=inner<1 and .92*(1-inner*inner)^1.5 or 0
        local alpha=soft+crisp*(1-soft)
        return Color3.fromRGB(219,158,255):Lerp(white,alpha>0 and crisp/alpha or 0),alpha
    end,40,10,true,"View")
    p.Transparency=.08
end

function Royal.animate(sculpt,t,quality,reduced,mode)
    local moving=not reduced and quality>1
    -- Independent pivots are always absolute; previous body orientation cannot leak in.
    local crown=sculpt.layers.Floating
    if crown then crown:PivotTo(CFrame.new(0,moving and math.sin(t*1.35)*.016 or 0,0))end
    local orbit=sculpt.layers.Presentation
    if orbit then orbit:PivotTo(CFrame.Angles(0,0,moving and math.sin(t*.35)*.012 or 0))end
    for i,p in sculpt.fx do
        local phase=t*.72+i*2.35
        local pulse=math.max(0,math.sin(phase))^8
        p.Transparency=moving and i<=2 and (1-pulse*.95)or 1
        local positions={Vector3.new(-.76,.55,.61),Vector3.new(.73,.15,.76),Vector3.new(.49,1.20,.25)}
        p.CFrame=CFrame.new(positions[i]);p.Size=Vector3.new(.12,.16,.001)
        p.Color=i==2 and Color3.fromRGB(230,164,255)or goldLight
    end
    -- Circular feedback is a distinct screen-space stroke, not a recoloured crown.
    sculpt.parts.IndigoSilhouette.Color=ink
end
-- A lightweight, static crown survives a mesh allocation failure. No input surfaces.
function Royal.fallback(parent)
    local model=Instance.new("Model");model.Name="FloatingCrownFallback";model.Parent=parent
    local function p(name,size,frame,color,shape)
        local part=Instance.new("Part");part.Name=name;part.Size=size;part.CFrame=frame;part.Color=color
        part.Material=Enum.Material.SmoothPlastic;part.Shape=shape;part.Anchored=true
        part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow=false,false,false,false;part.Parent=model
    end
    p("CrownBand",Vector3.new(.075,.78,.64),CFrame.new(0,1.06,0)*CFrame.Angles(0,0,math.pi/2),gold,Enum.PartType.Cylinder)
    for i=-1,1 do
        local h=i==0 and .22 or .15;local x=i*.27
        p("CrownPoint",Vector3.new(h,.085,.085),CFrame.new(x,1.08+h/2,.22)*CFrame.Angles(0,0,math.pi/2),gold,Enum.PartType.Cylinder)
        p("RoundedTip",Vector3.one*.10,CFrame.new(x,1.08+h,.22),goldLight,Enum.PartType.Ball)
    end
    return model
end
return Royal
