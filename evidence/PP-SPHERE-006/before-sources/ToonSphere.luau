-- Native 3D cosmetics. Immutable mesh templates, no editable work during animation.
-- Rotating material/ornament layers are separate from view-relative reflections/FX.
local Asset=game:GetService("AssetService")
local Visuals=require(script.Parent.SphereVisuals)
local Royal=require(script.Parent.RoyalSphere)
local Toon={}
local cache,building,pending={},{},{}
local white=Color3.new(1,1,1)
local ink=Color3.fromRGB(31,23,70)
local gold=Color3.fromRGB(255,205,71)
local tau=math.pi*2
local tilt=CFrame.Angles(0,0,math.rad(-22))*CFrame.Angles(math.rad(-68),0,0)
local function v2(x,y)return Vector2.new(x,y)end
local function sphere(u,v)
    local a,b=u*tau,v*math.pi
    return Vector3.new(math.sin(b)*math.cos(a),math.cos(b),math.sin(b)*math.sin(a))
end
local function builder()
    local m=assert(Asset:CreateEditableMesh(),"EditableMesh memory budget exhausted")
    local faces=0
    local colors={}
    local function vertex(p,n,c,uv,alpha)
        local ck=tostring(c)..":"..tostring(alpha or 1)
        local color=colors[ck]
        if not color then color=m:AddColor(c,alpha or 1);colors[ck]=color end
        return {v=m:AddVertex(p),n=m:AddNormal(n),c=color,uv=m:AddUV(uv or Vector2.zero),p=p}
    end
    local function face(a,b,c,reverse,flat)
        if reverse then b,c=c,b end
        local f=m:AddTriangle(a.v,b.v,c.v);faces+=1
        local normals={a.n,b.n,c.n}
        if flat then local n=(b.p-a.p):Cross(c.p-a.p);if n.Magnitude>1e-7 then local id=m:AddNormal(n.Unit);normals={id,id,id} end end
        m:SetFaceNormals(f,normals);m:SetFaceColors(f,flat and {a.c,a.c,a.c}or {a.c,b.c,c.c});m:SetFaceUVs(f,{a.uv,b.uv,c.uv})
        if faces%256==0 then task.wait()end
    end
    local function finish(name)
        local ok,p=pcall(function()return Asset:CreateMeshPartAsync(Content.fromObject(m))end)
        if not ok then m:Destroy();error(p)end
        p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
        p.Color=white;p.Material=Enum.Material.SmoothPlastic
        if name=="BodyRelief"or name=="OrbitOrnament"then p.DoubleSided=true end
        p:SetAttribute("Triangles",faces)
        -- New API is optional: older clients keep shared editable content with bounded LRU.
        local baked,resource=pcall(function()
            local result,content=Asset:CreateDataModelContentAsync(Content.fromObject(m))
            assert(result==Enum.CreateContentResult.Success)
            local replacement=Asset:CreateMeshPartAsync(content)
            p:ApplyMesh(replacement);replacement:Destroy();return content
        end)
        if baked then m:Destroy();return p,nil end
        return p,m
    end
    return vertex,face,finish,m
end
local function surface(name,sample,color,nu,nv,reverse,flat)
    local vertex,face,finish=builder();local grid={}
    for y=0,nv do grid[y]={} for x=0,nu do
        local u,v=x/nu,y/nv;local p,n=sample(u,v)
        local tint,alpha=color(n,u,v)
        grid[y][x]=vertex(p,n,tint,Vector2.new(u,v),alpha)
    end end
    for y=0,nv-1 do for x=0,nu-1 do
        local a,b,c,d=grid[y][x],grid[y][x+1],grid[y+1][x],grid[y+1][x+1]
        face(a,b,c,reverse,flat);face(b,d,c,reverse,flat)
    end end
    return finish(name)
end
local function bodyColor(d,n,u,v)
    local c=d.bottom:Lerp(d.base,(n.Y+1)/2)
    if d.benchmark=="Royal"then
        local band=math.clamp((n.Y+.75)/1.6,0,1)
        local tint=d.bottom:Lerp(d.base,band^.65)
        return tint:Lerp(Color3.fromRGB(129,17,222),math.max(0,math.sin(u*12+v*8))*.12)
    end
    local pat=d.pattern
    local noise=math.noise(n.X*4+3,n.Y*4,n.Z*4)
    if pat=="magma" then
        local best,second=-2,-2
        for i=1,18 do
            local y=1-2*(i-.5)/18;local a=i*2.399963;local r=math.sqrt(1-y*y)
            local dot=n:Dot(Vector3.new(math.cos(a)*r,y,math.sin(a)*r))
            if dot>best then second,best=best,dot elseif dot>second then second=dot end
        end
        local gap=best-second
        return gap<.045 and Color3.fromRGB(255,math.floor(110+110*(1-gap/.045)),5) or c:Lerp(Color3.fromRGB(112,43,42),math.max(0,noise))
    elseif pat=="aurora" then
        local band=math.sin(u*17+math.sin(v*8)*2)*.12+.45
        local strength=math.clamp(1-math.abs(v-band)*7,0,1)
        return c:Lerp(Color3.fromRGB(37,255,192),strength*.9)
    elseif pat=="prism" then return Color3.fromHSV((u*.75+v*.7)%1,.48+.2*math.sin(v*8)^2,.98)
    elseif pat=="candy" then
        local a=math.atan2(n.Y,n.X)+n.Z*5
        return ({Color3.fromRGB(255,104,184),Color3.fromRGB(255,171,221),Color3.fromRGB(255,231,116),Color3.fromRGB(99,221,250),Color3.fromRGB(190,152,255)})[math.floor((a/tau*5)%5)+1]
    elseif pat=="pearl" then return c:Lerp(Color3.fromRGB(222,180,255),(.5+.5*math.sin(u*8+v*6))*.48)
    elseif pat=="water" then return c:Lerp(Color3.fromRGB(11,218,223),math.sin(v*37+u*15)^12*.25)
    elseif pat=="sakura" then return c:Lerp(Color3.fromRGB(255,215,118),math.max(0,math.sin(u*11+v*12))*.30)
    elseif pat=="cosmic" then return c:Lerp(Color3.fromRGB(109,42,216),math.max(0,math.sin(u*16+v*9))*.32)
    elseif d.facets then return c:Lerp(white,math.clamp(noise+.15,0,.55)) end
    return c
end
local function torus(name,color,second,wave,outline)
    local t=second and CFrame.Angles(0,0,math.rad(23))*CFrame.Angles(math.rad(64),0,0) or tilt
    return surface(name,function(u,v)
        local a,b=u*tau,v*tau;local r=1.14+(wave and .075*math.sin(a*7)or 0)
        local n=Vector3.new(math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b))
        local p=Vector3.new(math.cos(a)*r,math.sin(a)*r,0)+n*(outline and .116 or .095)
        return t*p,t:VectorToWorldSpace(n)
    end,function()return color end,64,10,outline or false,false)
end
local function crystal(d)
    local vertex,face,finish=builder()
    local g=(1+math.sqrt(5))/2
    local raw={{-1,g,0},{1,g,0},{-1,-g,0},{1,-g,0},{0,-1,g},{0,1,g},{0,-1,-g},{0,1,-g},{g,0,-1},{g,0,1},{-g,0,-1},{-g,0,1}}
    local points={}for i,p in raw do points[i]=Vector3.new(p[1],p[2],p[3]).Unit end
    local triangles={{1,12,6},{1,6,2},{1,2,8},{1,8,11},{1,11,12},{2,6,10},{6,12,5},{12,11,3},{11,8,7},{8,2,9},{4,10,5},{4,5,3},{4,3,7},{4,7,9},{4,9,10},{5,10,6},{3,5,12},{7,3,11},{9,7,8},{10,9,2}}
    local function tri(a,b,c,depth)
        if depth>0 then
            local ab,bc,ca=(a+b).Unit,(b+c).Unit,(c+a).Unit
            tri(a,ab,ca,depth-1);tri(b,bc,ab,depth-1);tri(c,ca,bc,depth-1);tri(ab,bc,ca,depth-1);return
        end
        local n=(a+b+c).Unit
        local color=bodyColor(d,n,(math.atan2(n.Z,n.X)/tau)%1,math.acos(n.Y)/math.pi)
        local function v(p)return vertex(p*.965,p,color,Vector2.new((math.atan2(p.Z,p.X)/tau)%1,math.acos(p.Y)/math.pi))end
        face(v(a),v(b),v(c),false,true)
    end
    for _,t in triangles do tri(points[t[1]],points[t[2]],points[t[3]],3)end
    return finish("ToonBody")
end
-- Draw curved relief, not 2D decals. All paths conform to the body sphere.
local function relief(d)
    local vertex,face,finish=builder()
    local function point(q,r)
        local p=Vector3.new(q.X,q.Y,math.sqrt(math.max(.04,1-q:Dot(q))))
        return p.Unit*(r or .985),p.Unit
    end
    local function poly(points,color,r,origin)
        local center=Vector2.zero for _,q in points do center+=q end center/=#points
        center=origin or center
        -- Subdivision keeps broad ornaments above the curved body instead of sinking
        -- straight triangle chords through it (especially crowns and petals).
        local function v(q)local p,n=point(q,r);return vertex(p,n,color)end
        for i,a in points do local b=points[i%#points+1];local grid={}
            local steps=d.motif=="royalFiligree"and 1 or 4
            for y=0,steps do grid[y]={}for x=0,steps-y do grid[y][x]=v(center+(a-center)*(x/steps)+(b-center)*(y/steps))end end
            for y=0,steps-1 do for x=0,steps-1-y do
                face(grid[y][x],grid[y][x+1],grid[y+1][x])
                if x<steps-1-y then face(grid[y][x+1],grid[y+1][x+1],grid[y+1][x])end
            end end
        end
    end
    local function line(points,color,width,r)
        for i=1,#points-1 do
            local a,b=points[i],points[i+1];local delta=b-a
            if delta.Magnitude>.0001 then
                local n=v2(-delta.Y,delta.X).Unit*(width or .025)
                poly({a-n,b-n,b+n,a+n},color,r)
            end
        end
    end
    local function star(center,size,color,points)
        local list={}for i=0,(points or 4)*2-1 do local a=i*math.pi/(points or 4);local radius=i%2==0 and size or size*.28
            table.insert(list,center+v2(math.sin(a),math.cos(a))*radius)end poly(list,color,1.012)
    end
    local function flower(center,size)
        for petal=0,4 do local a=petal*tau/5;local list={}
            for i=0,15 do local b=i*tau/16;local q=v2(math.sin(a),math.cos(a))*(size*.53+math.cos(b)*size*.52)+v2(math.cos(a),-math.sin(a))*math.sin(b)*size*.30
                table.insert(list,center+q)end poly(list,Color3.fromRGB(255,219,235),1.003)
        end star(center,size*.22,gold,5)
    end
    local motif=d.motif
    if motif=="royalFiligree"then
        for _,sign in {-1,1}do
            local path={}for i=0,18 do local a=i/18*math.pi*2.1;local r=.14*(1-i/25);table.insert(path,v2(sign*(.29+math.cos(a)*r),-.56+math.sin(a)*r))end
            line(path,gold,.016,1.012)
            poly({v2(0,-.72),v2(sign*.035,-.59),v2(sign*.18,-.50),v2(sign*.15,-.62)},gold,1.013)
        end
        poly({v2(-.035,-.70),v2(-.048,-.53),v2(0,-.43),v2(.048,-.53),v2(.035,-.70)},gold,1.014)
    elseif motif=="leaf" then
        local list={}for i=0,20 do local t=i/20;table.insert(list,v2(-.10+t*.66,.02+t*.53+math.sin(t*math.pi)*.18))end
        for i=20,0,-1 do local t=i/20;table.insert(list,v2(-.10+t*.66,.02+t*.53-math.sin(t*math.pi)*.18))end
        poly(list,Color3.fromRGB(139,255,143));line({v2(-.08,.04),v2(.45,.44)},Color3.fromRGB(21,148,74),.018,1.002)
    elseif motif=="snowflake" then
        local c=v2(.27,.33)
        for i=0,5 do local a=i*tau/6;local dir=v2(math.sin(a),math.cos(a));local side=v2(dir.Y,-dir.X)
            line({c,c+dir*.29},white,.018,1.002)
            for _,t in {.52,.77}do local q=c+dir*.29*t;line({q-dir*.06+side*.065,q,q-dir*.06-side*.065},white,.012,1.002)end
        end
    elseif motif=="heart" then
        local list={}for i=0,47 do local a=i*tau/48;table.insert(list,v2(.3+math.sin(a)^3*.24,.27+(13*math.cos(a)-5*math.cos(2*a)-2*math.cos(3*a)-math.cos(4*a))*.017))end
        line(list,d.orbit,.033,1.005);line({list[#list],list[1]},d.orbit,.033,1.005)
        local wave={}for i=0,48 do local x=-.81+i/48*1.62;table.insert(wave,v2(x,-.43+math.sin(x*11)*.055))end
        line(wave,d.orbit,.033,1.006)
        for _,x in {-.56,0,.56}do local curl={}for i=0,36 do local a=i/36*math.pi*1.7;local r=.14*(1-i/47);table.insert(curl,v2(x+math.cos(a)*r,-.38+math.sin(a)*r))end line(curl,white,.016,1.011)end
    elseif motif=="crown" or motif=="tiara" then
        if motif=="crown"then
            local outline={v2(-.40,.17),v2(.40,.17),v2(.52,.45),v2(.50,.52),v2(.43,.56),v2(.36,.53),v2(.35,.47),v2(.40,.43),v2(.32,.38),v2(.22,.37),v2(.15,.42),v2(.06,.58),v2(0,.70),v2(-.06,.58),v2(-.15,.42),v2(-.22,.37),v2(-.32,.38),v2(-.40,.43),v2(-.35,.47),v2(-.36,.53),v2(-.43,.56),v2(-.50,.52),v2(-.52,.45)}
            poly(outline,gold,1.007,v2(0,.25));table.insert(outline,outline[1]);line(outline,Color3.fromRGB(255,234,145),.009,1.013)
            line({v2(-.38,.12),v2(.38,.12)},gold,.025,1.008)
        else
            local arch={}for i=0,48 do local a=math.pi*.10+i/48*math.pi*.80;table.insert(arch,v2(math.cos(a)*.49,.24+math.sin(a)*.22))end line(arch,gold,.025,1.008)
            for _,x in {-.32,.32}do local curl={}for i=0,32 do local a=i/32*tau;local r=.10*(1-i/43);table.insert(curl,v2(x+math.cos(a)*r,.50+math.sin(a)*r))end line(curl,gold,.021,1.009)end
        end
        star(v2(0,.58),.11,gold,4)
        if motif=="tiara" then
            local center=v2(-.05,-.16)
            for layer=1,3 do
                local r=.34-(layer-1)*.075
                for i=0,4 do local a=i*tau/5+layer*.4;local dir=v2(math.sin(a),math.cos(a));local side=v2(dir.Y,-dir.X)
                    poly({center,center+dir*r*.75-side*r*.52,center+dir*r*1.13,center+dir*r*.75+side*r*.52},Color3.fromRGB(255,200-layer*25,226-layer*11),1.004+layer*.003)
                end
            end
            local spiral={}for i=0,70 do local a=i/70*tau*1.7;local r=i/70*.23;table.insert(spiral,center+v2(math.cos(a)*r,math.sin(a)*r*.7))end line(spiral,Color3.fromRGB(255,218,239),.009,1.018)
        end
    elseif motif=="flower" then flower(v2(.35,.32),.25);flower(v2(-.38,-.30),.22)
    elseif motif=="filigree" then
        for _,sign in {-1,1}do local path={}for i=0,50 do local a=i/50*math.pi*2.4;local r=.32*(1-i/65);table.insert(path,v2(sign*(.36+math.cos(a)*r),-.19+math.sin(a)*r))end line(path,gold,.022,1.005)end
        star(v2(.28,.37),.21,gold)
    elseif motif=="comet" then
        star(v2(.40,.42),.25,gold)
        local path={}for i=0,30 do local t=i/30;table.insert(path,v2(-.62+t*.98,-.18+t*.47+math.sin(t*math.pi)*.12))end line(path,gold,.026,1.004)
    elseif motif=="core" then
        local path={}for i=0,48 do local a=i*tau/48;table.insert(path,v2(math.cos(a)*.17,math.sin(a)*.17))end line(path,d.orbit,.025,1.006)
        for i=0,7 do local a=i*tau/8;local dir=v2(math.sin(a),math.cos(a));local side=v2(dir.Y,-dir.X)
            line({dir*.20,dir*.42,dir*.57+side*.13,dir*.83+side*.13},d.orbit,.013,1.003)
        end
    elseif motif=="mind" then
        local path={v2(-.35,-.3),v2(-.35,.1),v2(-.42,.35),v2(-.23,.60),v2(.13,.67),v2(.40,.48),v2(.43,.22),v2(.56,.08),v2(.43,0),v2(.43,-.18),v2(.20,-.25),v2(.20,-.48)}
        line(path,d.orbit,.018,1.004)
        local constellation={v2(-.26,.19),v2(-.08,.38),v2(.16,.23),v2(.28,.43)};line(constellation,gold,.008,1.008)
        for _,q in constellation do star(q,.045,white)end
    elseif motif=="vortex" then
        local function oval(a,rx,ry)
            local x,y=math.cos(a)*rx,math.sin(a)*ry
            return v2(x*.9-y*.44-.04,x*.44+y*.9+.08)
        end
        local disk={}for i=0,47 do table.insert(disk,oval(i*tau/48,.30,.19))end poly(disk,Color3.fromRGB(7,3,22),1.014)
        for layer=1,3 do local path={}for i=0,64 do local a=i/64*tau;table.insert(path,oval(a,.28+layer*.065,.18+layer*.046))end
            line(path,({Color3.fromRGB(245,190,255),Color3.fromRGB(197,83,255),Color3.fromRGB(119,44,232)})[layer],.025,1.015+layer*.001)
        end
    elseif motif=="swirl" then
        local path={}for i=0,100 do local a=i/100*tau*1.5;local r=i/100*.65;table.insert(path,v2(math.cos(a)*r,math.sin(a)*r+.08))end
        line(path,Color3.fromRGB(255,241,143),.045,1.005)
        for i=0,5 do local a=i*2.3;local q=v2(math.cos(a)*.68,math.sin(a)*.68);if i%2==0 then star(q,.045,gold,5)else line({q,q+v2(.05,.035)},Color3.fromRGB(143,235,255),.017,1.012)end end
    end
    -- Material star fields are tiny dots; bright X sparkles live in the independent layer.
    if d.pattern=="cosmic" then
        for i=1,18 do local a=i*2.399;local r=.78*math.sqrt(i/19);local q=v2(math.cos(a)*r,math.sin(a)*r)
            poly({q+v2(-.008,0),q+v2(0,-.008),q+v2(.008,0),q+v2(0,.008)},d.orbit,1.001)
        end
    end
    return finish("BodyRelief")
end
local function ornament(d)
    local vertex,face,finish=builder()
    local center=tilt*Vector3.new(.70,-.90,0)
    -- A raised faceted jewel; gold frame is physical, never a sparkle decal.
    local kind=d.ornament
    if kind then
        local count=kind=="hex"and 6 or kind=="star"and 8 or kind=="flower"and 10 or kind=="hole"and 32 or 4
        local radii={.255,.195};local last
        for layer,radius in radii do
            local edge={}
            for i=0,count-1 do
                local a=i*tau/count;local r=radius
                if (kind=="star"or kind=="flower")and i%2==1 then r*=.44 end
                edge[i+1]=center+Vector3.new(math.sin(a)*r,math.cos(a)*r,.12+layer*.015)
            end
            local c=layer==1 and (d.orbit2 or d.orbit)or (kind=="hole"and Color3.fromRGB(25,8,61)or d.base:Lerp(white,.25))
            local tip=center+Vector3.new(0,0,.24+layer*.035)
            for i=1,count do
                local a,b=edge[i],edge[i%count+1]
                face(vertex(tip,Vector3.zAxis,c:Lerp(white,.2)),vertex(a,Vector3.zAxis,c),vertex(b,Vector3.zAxis,c:Lerp(d.base,i%2*.5)),false,true)
            end
            last=edge
        end
    end
    return finish("OrbitOrnament")
end
local function reflection()
    local h=Vector3.new(-.43,.49,.78).Unit;local hx=Vector3.new(h.Z,0,-h.X).Unit;local hy=h:Cross(hx).Unit
    return surface("ViewReflection",function(u,v)
        local a=u*tau;local n=(h+hx*math.cos(a)*v*.39+hy*math.sin(a)*v*.20).Unit
        return n*1.012,n
    end,function(_,_,v)return Color3.fromRGB(190,239,255):Lerp(white,.65*(1-v)),(1-v*v*v)*.85 end,32,6,true,false)
end
local function sparkle(kind)
    local vertex,face,finish=builder()
    local c=vertex(Vector3.zero,Vector3.zAxis,white)
    if kind=="bubble" then
        for i=0,31 do
            local function p(j,r)local a=j*tau/32;return vertex(Vector3.new(math.cos(a)*r,math.sin(a)*r,0),Vector3.zAxis,white)end
            face(p(i,.75),p(i,1),p(i+1,1));face(p(i,.75),p(i+1,1),p(i+1,.75))
        end
        return finish("IndependentBubble")
    elseif kind=="leaf"or kind=="petal"then
        local function p(i)local a=i*tau/24;return vertex(Vector3.new(math.sin(a)*.55,math.cos(a),.12*math.sin(a)^2),Vector3.zAxis,white)end
        for i=0,23 do face(c,p(i+1),p(i))end
        return finish("IndependentPetal")
    elseif kind=="snow"then
        for i=0,5 do
            local a=i*tau/6;local dir=Vector3.new(math.sin(a),math.cos(a),0);local side=Vector3.new(dir.Y,-dir.X,0)*.05
            face(vertex(-side,Vector3.zAxis,white),vertex(dir-side,Vector3.zAxis,white),vertex(dir+side,Vector3.zAxis,white))
            face(vertex(-side,Vector3.zAxis,white),vertex(dir+side,Vector3.zAxis,white),vertex(side,Vector3.zAxis,white))
        end
        local p,m=finish("IndependentSnow");p.DoubleSided=true;return p,m
    end
    for i=0,7 do
        local function p(j)local a=j*math.pi/4;local r=j%2==0 and 1 or .23;return vertex(Vector3.new(math.sin(a)*r,math.cos(a)*r,0),Vector3.zAxis,white)end
        face(c,p(i+1),p(i),false,false)
    end
    return finish("IndependentSparkle")
end
local shared,effectTemplates=nil,{}
local function getShared()
    if shared then return shared end
    local reflectionPart,rm=reflection();local star,sm=sparkle()
    shared={reflectionPart,star,resources={rm,sm}}
    return shared
end
local function getEffect(kind)
    local shape=if kind=="bubble"or kind=="leaf"or kind=="petal"or kind=="snow"then kind else "star"
    if not effectTemplates[shape]then local p,m=sparkle(shape);effectTemplates[shape]={p,m}end
    return effectTemplates[shape][1]
end
local function authored(uri,name)
    if uri==nil then return nil end
    if type(uri)~="string"or not uri:match("^rbxassetid://[1-9]%d*$")then return nil,"Invalid approved mesh mapping"end
    local ok,p=pcall(function()return Asset:CreateMeshPartAsync(Content.fromUri(uri))end)
    if not ok then return nil,tostring(p)end
    p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
    p.Color=white;p.Material=Enum.Material.SmoothPlastic
    return p
end
local function build(id)
    local d=assert(Visuals[id]);local parts,resources={},{}
    pending[id]={parts=parts,resources=resources}
    local function add(p,m) table.insert(parts,p);if m then table.insert(resources,m)end end
    local body,bodyError=authored(d.bodyMeshUri,"ToonBody")
    if body then add(body)elseif d.facets then add(crystal(d))else add(surface("ToonBody",function(u,v)local n=sphere(u,v);return n*.965,n end,function(n,u,v)return bodyColor(d,n,u,v)end,64,36,false,false))end
    if bodyError then parts[1]:SetAttribute("AuthoredAssetFallback",bodyError)end
    if d.bodyMaterial then parts[1].Material=d.bodyMaterial end
    if type(d.bodyTextureUri)=="string"and d.bodyTextureUri:match("^rbxassetid://[1-9]%d*$")then parts[1].TextureID=d.bodyTextureUri end
    add(surface("IndigoSilhouette",function(u,v)local n=sphere(u,v);return n,n end,function()return ink end,32,20,true,false))
    if d.benchmark=="Royal"then
        Royal.build(add,surface,builder)
        local trim,resource=relief(d);add(trim,resource)
        for i=1,3 do local copy=trim:Clone();copy.Name="RoyalSurface"..i;copy.CFrame=CFrame.Angles(0,i*math.pi/2,0);copy:SetAttribute("BodyLocalFrame",copy.CFrame);add(copy)end
    else
    local orbit,orbitError=authored(d.orbitMeshUri,"Orbit")
    if orbit then add(orbit)else add(torus("Orbit",d.orbit,false,d.wave))end
    if orbitError then parts[#parts]:SetAttribute("AuthoredAssetFallback",orbitError)end
    if type(d.orbitTextureUri)=="string"and d.orbitTextureUri:match("^rbxassetid://[1-9]%d*$")then parts[#parts].TextureID=d.orbitTextureUri end
    if not orbit then add(torus("OrbitInk",d.orbit:Lerp(ink,.7),false,d.wave,true))end
    if d.orbit2 then add(torus("SecondOrbit",d.orbit2,true,false))end
    if d.motif or d.pattern=="cosmic" then add(relief(d))end
    if d.ornament then add(ornament(d))end
    end
    return {parts=parts,resources=resources,refs=0,used=os.clock()}
end
function Toon.mount(model,id,independent)
    id=id or "StarterBlue"
    while building[id]do task.wait()end
    local entry=cache[id]
    if not entry then
        building[id]=true;local ok,result=pcall(build,id);building[id]=nil
        if not ok then
            local partial=pending[id];pending[id]=nil
            if partial then for _,p in partial.parts do p:Destroy()end for _,m in partial.resources do m:Destroy()end end
            return nil,tostring(result)
        end
        pending[id]=nil
        entry=result;cache[id]=entry
    end
    entry.refs+=1;entry.used=os.clock()
    local parts,layers={},{}
    for _,template in entry.parts do
        local p=template:Clone();local policy=p:GetAttribute("SphereFrame")
        if policy=="Floating"or policy=="Presentation"then
            if not layers[policy]then
                local group=Instance.new("Model");group.Name=policy=="Floating"and "FloatingAccessories"or "PresentationOrbits"
                group.WorldPivot=CFrame.identity;group.Parent=independent or model;layers[policy]=group
            end
            p.Parent=layers[policy]
        else p.Parent=policy=="View"and (independent or model)or model end
        parts[p.Name]=p
    end
    local ok,templates=pcall(getShared)
    local fx={}
    if ok then
        if not parts.ViewReflection then
            local shine=templates[1]:Clone();shine.Transparency=.20;shine.Parent=independent or model;parts.ViewReflection=shine
        end
        local fxOK,template=pcall(getEffect,Visuals[id].effect)
        if fxOK then for i=1,3 do local p=template:Clone();p.Size=Vector3.new(.10,.10,.001);p.Color=Visuals[id].orbit;p.Parent=independent or model;fx[i]=p end end
    end
    return {parts=parts,layers=layers,fx=fx,id=id,entry=entry,reflectionFrame=parts.ViewReflection and parts.ViewReflection.CFrame}
end
function Toon.animate(sculpt,frame,t,quality,reduced,mode)
    local d=Visuals[sculpt.id];local parts=sculpt.parts
    parts.IndigoSilhouette.Color=mode=="Rim"and d.orbit or ink
    -- Camera-relative cap is never multiplied by body frame.
    if parts.ViewReflection then parts.ViewReflection.CFrame=sculpt.reflectionFrame end
    if d.benchmark=="Royal"then Royal.animate(sculpt,t,quality,reduced,mode);return end
    local moving=not reduced and quality>1
    for i,p in sculpt.fx do
        local phase=t*(d.effect=="ember"and .22 or .35)+i*2.1
        local visible=moving and i<=(d.effect=="paired"and 2 or quality==3 and 3 or 2)
        p.Transparency=visible and (1-math.max(0,math.sin(phase))^8*.85)or 1
        local x=({.46,-.53,.13})[i];local y=({.34,-.28,.69})[i]
        if d.effect=="bubble"then y+=moving and math.sin(phase)*.09 or 0 end
        if d.effect=="petal"or d.effect=="leaf"then x+=math.sin(phase)*.06;y+=math.cos(phase)*.08 end
        local position=Vector3.new(x,y,math.sqrt(1-x*x-y*y)+.04)
        if d.effect=="energy"then
            local a=i*tau/3;local r=.2+(phase%1)*.6;local dir=Vector2.new(math.sin(a),math.cos(a));local side=Vector2.new(dir.Y,-dir.X)
            local q=dir*r+side*math.max(0,r-.42)/.18*.13
            position=Vector3.new(q.X,q.Y,math.sqrt(math.max(.02,1-q:Dot(q)))+.035)
            p.Transparency=visible and .1 or 1
        elseif d.effect=="vortex"then
            local a=phase*.45;local x0,y0=math.cos(a)*.42,math.sin(a)*.27
            local x,y=x0*.9-y0*.44-.04,x0*.44+y0*.9+.08
            position=Vector3.new(x,y,math.sqrt(math.max(.02,1-x*x-y*y))+.035)
            p.Transparency=visible and .2 or 1
        end
        p.CFrame=((d.effect=="energy"or d.effect=="vortex")and frame or CFrame.identity)*CFrame.new(position)*CFrame.Angles(0,0,d.effect=="snow"and math.pi/4 or 0)
        if d.effect=="petal"or d.effect=="leaf"then p.Size=Vector3.new(.065,.09,.012)else p.Size=Vector3.new(.09,.09,.001)end
        p.Color=if d.effect=="ember"then Color3.fromRGB(255,151,30)elseif d.effect=="candy"then Color3.fromHSV(i/4,.5,1)
            elseif d.effect=="paired"and i==2 then d.orbit2:Lerp(white,.6)else d.orbit:Lerp(white,.6)
    end
    if moving then
        if d.effect=="aurora"or d.effect=="pearl"or d.effect=="rainbow"then
            parts.ToonBody.Color=Color3.fromHSV((t*.018)%1,.08,1)
        elseif d.effect=="paired"then
            parts.Orbit.Color=white:Lerp(d.orbit,.12+.10*math.sin(t*.8))
            parts.SecondOrbit.Color=white:Lerp(d.orbit2,.12-.10*math.sin(t*.8))
        elseif d.effect=="energy"or d.effect=="constellation"or d.effect=="vortex"or d.effect=="ember"then
            local p=parts.BodyRelief or parts.ToonBody;p.Color=white:Lerp(d.orbit,.08+.06*math.sin(t*.8))
        end
        if d.effect=="bubble"then
            local flow=tilt*CFrame.Angles(0,0,t*.025)*tilt:Inverse()
            parts.Orbit.CFrame=frame*flow;if parts.OrbitInk then parts.OrbitInk.CFrame=frame*flow end
        end
    else
        for _,p in parts do if p:IsA("BasePart")and p~=parts.IndigoSilhouette then p.Color=white end end
    end
    if parts.ViewReflection then
        local angle=(math.atan2(frame.LookVector.X,frame.LookVector.Z)/tau)%1
        parts.ViewReflection.Color=if d.effect=="rainbow"then Color3.fromHSV(angle,.35,1)
            elseif d.effect=="pearl"then Color3.fromHSV(angle,.15,1)else d.orbit:Lerp(white,.85)
    end
end
function Toon.release(sculpt)
    sculpt.entry.refs=math.max(0,sculpt.entry.refs-1)
    -- At most four unused skins retained; active previews are explicitly bounded by UI.
    local unused={}for key,entry in cache do if entry.refs==0 then table.insert(unused,{key=key,entry=entry})end end
    table.sort(unused,function(a,b)return a.entry.used>b.entry.used end)
    for i=5,#unused do local item=unused[i];for _,p in item.entry.parts do p:Destroy()end for _,m in item.entry.resources do m:Destroy()end cache[item.key]=nil end
end
function Toon.stats()
    local result={cached=0,active=0,triangles=0,editable=0}
    for _,e in cache do result.cached+=1;result.active+=e.refs;result.editable+=#e.resources;for _,p in e.parts do result.triangles+=p:GetAttribute("Triangles")or 0 end end
    return result
end
function Toon.fallback(parent,id)if Visuals[id]and Visuals[id].benchmark=="Royal"then return Royal.fallback(parent)end end
function Toon.presentation(id)return Visuals[id]and Visuals[id].benchmark=="Royal"and Royal.presentation or nil end
Toon.indigo=ink
return Toon
