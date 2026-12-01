-- Authored procedural surface: no uploaded IDs and no flat highlight overlays.
-- Shared immutable mesh templates keep the per-client editable budget bounded.
local Asset=game:GetService("AssetService")
local Toon={}
local cached,failed
local indigo=Color3.fromRGB(39,30,82)
local function smooth(a,b,x)local t=math.clamp((x-a)/(b-a),0,1);return t*t*(3-2*t)end
local light=Vector3.new(-.45,.55,.7).Unit
local function paint(n)
    local c=Color3.fromRGB(12,52,188):Lerp(Color3.fromRGB(25,160,255),smooth(-.8,.9,n.Y))
    c=c:Lerp(Color3.fromRGB(59,185,255),math.max(0,n:Dot(light))*.25)
    return c
end
local function mesh(sample,nu,nv,invert,color,extra)
    local m=assert(Asset:CreateEditableMesh(),"Editable mesh budget exhausted")
    local grid={}
    for y=0,nv do
        grid[y]={}
        for x=0,nu do
            local p,n=sample(x/nu,y/nv)
            grid[y][x]={v=m:AddVertex(p),n=m:AddNormal(invert and -n or n),c=m:AddColor(color(n),1)}
        end
    end
    local function face(a,b,c)
        if invert then b,c=c,b end
        local f=m:AddTriangle(a.v,b.v,c.v)
        m:SetFaceNormals(f,{a.n,b.n,c.n});m:SetFaceColors(f,{a.c,b.c,c.c})
    end
    for y=0,nv-1 do for x=0,nu-1 do
        local a,b,c,d=grid[y][x],grid[y][x+1],grid[y+1][x],grid[y+1][x+1]
        face(a,b,c);face(b,d,c)
    end end
    if extra then extra(m)end
    local p=Asset:CreateMeshPartAsync(Content.fromObject(m))
    p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false
    p.Material,p.Color=Enum.Material.SmoothPlastic,Color3.new(1,1,1)
    return p,m
end
local function sphere(radius)
    return function(u,v)
        local theta,phi=u*math.pi*2,v*math.pi
        local n=Vector3.new(math.sin(phi)*math.cos(theta),math.cos(phi),math.sin(phi)*math.sin(theta))
        return n*radius,n
    end
end
local tilt=CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)
local function torus(radius)
    return function(u,v)
        local a,b=u*2*math.pi,v*2*math.pi
        local n=Vector3.new(math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b))
        local p=Vector3.new(math.cos(a)*1.14,math.sin(a)*1.14,0)+n*radius
        return tilt*p,tilt:VectorToWorldSpace(n)
    end
end
local function signature(m)
    -- Curved highlight cap shares the body mesh, normals, depth and rotation.
    local h=Vector3.new(-.43,.48,.78).Unit
    local hx=Vector3.new(h.Z,0,-h.X).Unit
    local hy=h:Cross(hx).Unit
    local rings={}
    for j=0,8 do
        rings[j]={}
        for i=0,48 do
            local a=i*2*math.pi/48;local r=j/8
            local n=(h+hx*(math.cos(a)*r*.42)+hy*(math.sin(a)*r*.22)).Unit
            local c=paint(n):Lerp(Color3.fromRGB(162,234,255),(1-smooth(.72,1,r))*.88)
            rings[j][i]={v=m:AddVertex(n*.968),n=m:AddNormal(n),c=m:AddColor(c,1)}
        end
    end
    local function cap(a,b,c)
        local f=m:AddTriangle(a.v,b.v,c.v);m:SetFaceNormals(f,{a.n,b.n,c.n});m:SetFaceColors(f,{a.c,b.c,c.c})
    end
    for j=0,7 do for i=0,47 do
        cap(rings[j][i],rings[j+1][i],rings[j][i+1])
        cap(rings[j][i+1],rings[j+1][i],rings[j+1][i+1])
    end end
    local n=Vector3.new(.43,.22,.875).Unit
    local tx=Vector3.new(n.Z,0,-n.X).Unit
    local ty=n:Cross(tx).Unit
    local function layer(scale,radius,color)
        local tips={}
        for i=0,7 do local a=i*math.pi/4;local r=(i%2==0 and .22 or .075)*scale;tips[i+1]=Vector2.new(math.cos(a)*r,math.sin(a)*r)end
        local function vertex(q)
            local normal=(n+tx*q.X+ty*q.Y).Unit
            return {v=m:AddVertex(normal*radius),n=m:AddNormal(normal),c=m:AddColor(color,1)}
        end
        local function face(a,b,c)
            local f=m:AddTriangle(a.v,b.v,c.v);m:SetFaceNormals(f,{a.n,b.n,c.n});m:SetFaceColors(f,{a.c,b.c,c.c})
        end
        for i=1,8 do
            local a,b=tips[i],tips[i%8+1]
            local rows={}
            for y=0,4 do rows[y]={};for x=0,4-y do rows[y][x]=vertex((a*x+b*y)/4)end end
            for y=0,3 do for x=0,3-y do
                face(rows[y][x],rows[y][x+1],rows[y+1][x])
                if x<3-y then face(rows[y][x+1],rows[y+1][x+1],rows[y+1][x])end
            end end
        end
    end
    layer(1.20,.968,indigo)
    layer(1,.971,Color3.fromRGB(215,248,255))
end
local function build()
    local parts,resources={},{}
    local function add(name,sample,nu,nv,invert,color)
        local p,m=mesh(sample,nu,nv,invert,color,name=="ToonBody"and signature or nil);p.Name=name
        table.insert(parts,p);table.insert(resources,m)
    end
    add("ToonBody",sphere(.965),64,40,false,paint)
    add("IndigoSilhouette",sphere(1),48,32,true,function()return Color3.new(1,1,1)end)
    parts[2].Color,parts[2].Material=indigo,Enum.Material.Neon
    add("OrbitInk",torus(.12),96,12,true,function()return Color3.new(1,1,1)end)
    parts[3].Color,parts[3].Material=indigo,Enum.Material.Neon
    add("CyanOrbit",torus(.095),96,12,false,function(n)
        return Color3.fromRGB(32,135,209):Lerp(Color3.fromRGB(177,247,255),smooth(-.6,.8,n.Y*.7+n.Z*.7))
    end)
    return {parts=parts,resources=resources}
end
function Toon.mount(model)
    if failed then return nil,failed end
    if not cached then
        local ok,result=pcall(build)
        if not ok then failed=tostring(result);warn("Cartoon sphere needs Mesh/Image APIs: "..failed);return nil,failed end
        cached=result
    end
    local result={}
    for _,template in cached.parts do local p=template:Clone();p.Parent=model;result[p.Name]=p end
    return result
end
Toon.indigo=indigo
return Toon

