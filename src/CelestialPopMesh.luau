-- PP-LV01-VISUAL-003. Cached, closed, vertex-coloured cosmetic meshes only.
local Asset=game:GetService("AssetService")
local Mesh={}
local cache={}
local building={}
function Mesh.builder()
    local editable=assert(Asset:CreateEditableMesh(),"Cosmetic mesh budget unavailable")
    local colors,triangles={},0
    local function vertex(p,n,c)
        local key=c:ToHex()
        local color=colors[key]
        if not color then color=editable:AddColor(c,1);colors[key]=color end
        return {v=editable:AddVertex(p),n=editable:AddNormal(n),c=color,p=p,normal=n}
    end
    local function face(a,b,c)
        if (b.p-a.p):Cross(c.p-a.p):Dot(a.normal+b.normal+c.normal)<0 then b,c=c,b end
        local id=editable:AddTriangle(a.v,b.v,c.v)
        editable:SetFaceNormals(id,{a.n,b.n,c.n})
        editable:SetFaceColors(id,{a.c,b.c,c.c})
        triangles+=1
    end
    local function finish(name)
        local vertices=editable:GetVertices()
        local low,high=Vector3.one*math.huge,-Vector3.one*math.huge
        for _,id in vertices do local p=editable:GetPosition(id);low=low:Min(p);high=high:Max(p)end
        local center=(low+high)/2
        for _,id in vertices do editable:SetPosition(id,editable:GetPosition(id)-center)end
        local raw=Content.fromObject(editable)
        local ok,result,content=pcall(function()return Asset:CreateDataModelContentAsync(raw)end)
        local part
        if ok and result==Enum.CreateContentResult.Success then
            local success,value=pcall(Asset.CreateMeshPartAsync,Asset,content)
            if success then part=value end
        end
        if part then editable:Destroy() else
            local success,value=pcall(Asset.CreateMeshPartAsync,Asset,raw)
            if not success then editable:Destroy();error(value)end
            part=value
            -- Retain live content only for engines where compact conversion fails.
            part.Destroying:Once(function()editable:Destroy()end)
        end
        part.Name=name;part.Color=Color3.new(1,1,1)
        part.CFrame=CFrame.new(center);part:SetAttribute("CelestialPopCenter",center)
        part.Material=Enum.Material.SmoothPlastic
        part.Anchored,part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow=true,false,false,false,false
        part:SetAttribute("CelestialPopTriangles",triangles)
        return part
    end
    return vertex,face,finish,editable
end
function Mesh.place(part,parent,frame,scale)
    scale=scale or 1
    part.Size*=scale
    part.CFrame=frame*CFrame.new((part:GetAttribute("CelestialPopCenter")or Vector3.zero)*scale)
    part.Parent=parent
    return part
end
function Mesh.cached(key,author)
    -- Multiple deferred environment jobs must share one authoring operation.
    while building[key]do building[key].Event:Wait()end
    if not cache[key]then
        local signal=Instance.new("BindableEvent");building[key]=signal
        local editable
        local ok,result=pcall(function()
            local v,f,finish,mesh=Mesh.builder();editable=mesh
            author(v,f);return finish(key)
        end)
        if ok then cache[key]=result end
        building[key]=nil;signal:Fire();signal:Destroy()
        if not ok then if editable then pcall(function()editable:Destroy()end)end;error(result)end
    end
    return cache[key]:Clone()
end
function Mesh.grid(v,f,nu,nv,sample)
    local rows={}
    for y=0,nv do
        rows[y]={}
        for x=0,nu do rows[y][x]=v(sample(x/nu,y/nv))end
    end
    for y=0,nv-1 do for x=0,nu-1 do
        local a,b,c,d=rows[y][x],rows[y][x+1],rows[y+1][x],rows[y+1][x+1]
        f(a,c,b);f(b,c,d)
    end end
end
-- Rounded cuboid made from six bevelled faces. Exact outer bounds; closed seams.
function Mesh.box(v,f,frame,size,radius,color,gold)
    local half=size/2
    local radius=math.min(radius,math.min(half.X,half.Y,half.Z)*.8)
    local inner=half-Vector3.one*radius
    for _,basis in {
        {Vector3.xAxis,Vector3.zAxis,Vector3.yAxis},
        {-Vector3.xAxis,-Vector3.zAxis,Vector3.yAxis},
        {Vector3.yAxis,Vector3.xAxis,Vector3.zAxis},
        {-Vector3.yAxis,Vector3.xAxis,-Vector3.zAxis},
        {Vector3.zAxis,-Vector3.xAxis,Vector3.yAxis},
        {-Vector3.zAxis,Vector3.xAxis,Vector3.yAxis},
    }do
        local normal,uaxis,vaxis=table.unpack(basis)
        local function extent(axis)return math.abs(axis.X)*half.X+math.abs(axis.Y)*half.Y+math.abs(axis.Z)*half.Z end
        Mesh.grid(v,f,3,3,function(u,w)
            local function coordinate(t,h)
                return ({-h,-h+radius,h-radius,h})[math.round(t*3)+1]
            end
            local p=normal*extent(normal)+uaxis*coordinate(u,extent(uaxis))+vaxis*coordinate(w,extent(vaxis))
            local q=Vector3.new(math.clamp(p.X,-inner.X,inner.X),math.clamp(p.Y,-inner.Y,inner.Y),math.clamp(p.Z,-inner.Z,inner.Z))
            local n=(p-q).Unit;p=q+n*radius
            local worldN=frame:VectorToWorldSpace(n)
            local shade=math.clamp(.45+worldN.Y*.32-worldN.X*.12+worldN.Z*.08,0,1)
            local dark=gold and Color3.fromRGB(194,118,34)or color:Lerp(Color3.fromRGB(118,133,161),.18)
            local light=gold and Color3.fromRGB(255,229,157)or color:Lerp(Color3.new(1,1,1),.12)
            local tint=if shade<.5 then dark:Lerp(color,shade*2)else color:Lerp(light,(shade-.5)*2)
            return frame*p,worldN,tint
        end)
    end
end
return table.freeze(Mesh)
