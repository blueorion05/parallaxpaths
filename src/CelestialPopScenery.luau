-- Static, opt-in background compositions. No collision, queries, lights or loops.
local P = require(script.Parent.ParallaxCelestialPopPalette)
local Scenery = {}
local Mesh=require(script.Parent.ParallaxCelestialPopMesh)
local function part(parent, name, size, frame, color, shape)
    local p=Instance.new("Part")
    p.Name,p.Size,p.CFrame=name,size,frame
    p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    p.Material,p.Color=Enum.Material.SmoothPlastic,color
    p.Shape=shape or Enum.PartType.Block
    if not shape then
        local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=p
    end
    p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end
function Scenery.cloud(parent, frame, scale)
    local model=Instance.new("Model");model.Name="CloudCluster"
    local ok,cloud=pcall(Mesh.cached,"SoftCloud",function(v,f)
        local function point(u,w)
            local a=u*math.pi*2;local x=(w*2-1)*29
            local r=math.sqrt(math.max(0,1-(w*2-1)^2))
            local function bell(center,width)return math.exp(-((x-center)/width)^2)end
            -- Three upper pillows share one broad belly and a watertight surface.
            local top=8+4*bell(-17,10)+6*bell(0,11)+4*bell(17,10)
            local height=if math.cos(a)>0 then top else 7.5
            return Vector3.new(x,math.cos(a)*r*height,math.sin(a)*r*14)
        end
        Mesh.grid(v,f,12,24,function(u,w)
            local p=point(u,w)
            local du=point(u+.0002,w)-point(u-.0002,w)
            local dv=point(u,math.min(.99999,w+.0002))-point(u,math.max(.00001,w-.0002))
            local n=du:Cross(dv)
            n=if n.Magnitude>.00001 then n.Unit else Vector3.new(0,if w<.5 then 1 else -1,0)
            if n:Dot(p)<0 then n=-n end
            local c=Color3.fromRGB(218,230,245):Lerp(Color3.fromRGB(255,252,247),math.clamp(.55+n.Y*.42,0,1))
            return p,n,c
        end)
    end)
    if ok then Mesh.place(cloud,model,frame,scale)
    else
        model:SetAttribute("MeshFallback",true)
        part(model,"SoftCloudFallback",Vector3.new(58,14.8,30)*scale,frame,Color3.fromRGB(248,249,255))
    end
    model.Parent=parent
    return model
end
function Scenery.islet(parent, frame, scale, pink)
    local model=Instance.new("Model");model.Name="DistantGardenIslet"
    local ok,islet=pcall(Mesh.cached,pink and "RoseGardenIslet"or "MintGardenIslet",function(v,f)
        local rings={
            {-10,.4,P.cream},{-7,4,P.cream},{-3,7.7,P.ivory},
            {-.9,10.9,P.ivory},{-.35,11.4,P.royal},{.15,11.3,P.royal},
            {.65,11.0,P.ivory},{1.15,10.4,P.ivory},{1.35,8.8,P.pale},
            {2.05,6.4,P.pale},{2.35,.05,P.pale},
        }
        for row=1,#rings-1 do
            local a,b=rings[row],rings[row+1]
            Mesh.grid(v,f,24,1,function(u,w)
                local angle=u*math.pi*2
                local y=a[1]+(b[1]-a[1])*w;local r=a[2]+(b[2]-a[2])*w
                local wave=1+.045*math.cos(angle*6)
                local p=Vector3.new(math.cos(angle)*r*wave,y,math.sin(angle)*r*.83*wave)
                local n=Vector3.new(math.cos(angle),-(b[2]-a[2])/(b[1]-a[1]),math.sin(angle)/.83).Unit
                return p,n,a[3]:Lerp(b[3],w)
            end)
        end
        -- A miniature garden pavilion with warm feet, blue caps and a pink canopy.
        for _,x in {-3,3}do
            Mesh.box(v,f,CFrame.new(x,4.2,0),Vector3.new(1,4,1),.18,P.ivory,false)
            Mesh.box(v,f,CFrame.new(x,2.6,0),Vector3.new(1.7,.45,1.7),.14,P.gold,true)
        end
        Mesh.box(v,f,CFrame.new(0,6.7,0),Vector3.new(8,1.3,3.2),.45,P.royal,false)
        Mesh.box(v,f,CFrame.new(0,7.3,0),Vector3.new(6.8,.65,2.5),.25,pink and P.pink or P.pale,false)
        -- Low rounded shrubs integrate with the mound; no tall tree-on-plate silhouette.
        for _,x in {-5,5}do
            Mesh.grid(v,f,12,6,function(u,w)
                local a=u*math.pi*2;local t=w*math.pi
                local n=Vector3.new(math.cos(a)*math.sin(t),math.cos(t),math.sin(a)*math.sin(t))
                return Vector3.new(x,2.7,3)+n*2.2,n,(pink and P.pink or P.leaf):Lerp(P.pale,.25+.18*n.Y)
            end)
        end
    end)
    if ok then
        Mesh.place(islet,model,frame,scale);model.Parent=parent;return model
    end
    model:SetAttribute("MeshFallback",true)
    local function disk(name,size,offset,color)
        return part(model,name,size*scale,frame*CFrame.new(offset*scale)*CFrame.Angles(0,0,math.pi/2),color,Enum.PartType.Cylinder)
    end
    disk("IvoryRim",Vector3.new(2.4,25,22),Vector3.zero,P.ivory)
    disk("RoyalBand",Vector3.new(1.1,24,21),Vector3.new(0,-1.5,0),P.royal)
    disk("SoftRoot",Vector3.new(4,17,15),Vector3.new(0,-3.7,0),P.cream)
    disk("SoftRoot",Vector3.new(3.5,10,9),Vector3.new(1,-6.8,0),P.ivory)
    disk("GardenTop",Vector3.new(.25,20.5,18),Vector3.new(0,1.25,0),P.pale)
    part(model,"TreeTrunk",Vector3.new(.8,6,.8)*scale,frame*CFrame.new(-2*scale,4*scale,0),P.cream)
    for i,v in {Vector3.new(-3,8,0),Vector3.new(1,9,1),Vector3.new(-1,11,-1)} do
        part(model,"RoundCanopy",Vector3.new(7,6,7)*scale,frame*CFrame.new(v*scale),
            if pink then P.pink:Lerp(P.blossom,i*.1) else P.leaf:Lerp(P.pale,i*.18))
    end
    model.Parent=parent
    return model
end
function Scenery.retireFirstAlignment(room)
    for _,p in room.CelestialRuins:GetChildren()do
        if p.Name=="Cloudbank" or p.Name:sub(1,7)=="Distant" then p:Destroy()end
    end
end
function Scenery.firstAlignment(room,isCurrent)
    local model=Instance.new("Model");model.Name="CelestialScenery"
    local origin=room.CameraFocus.Position-Vector3.yAxis*2
    -- A loose shell, not a single ground horizon, so rolls/pitches keep visual depth.
    for i=0,11 do
        local a=i*math.pi/6+.21
        local center=origin+Vector3.new(math.cos(a)*225,-125+(i%3)*12,math.sin(a)*225)
        Scenery.cloud(model,CFrame.new(center)*CFrame.Angles(0,a,0),1.65+(i%3)*.18)
        if i%3==0 then
            Scenery.islet(model,CFrame.new(center+Vector3.new(-10,58,-10))*CFrame.Angles(0,a*.4,0),.95+(i%3)*.13,i%2==0)
        end
    end
    for i=0,5 do
        local a=i*math.pi/3+.4
        Scenery.cloud(model,CFrame.new(origin+Vector3.new(math.cos(a)*255,75+(i%2)*30,math.sin(a)*255)),1.55)
    end
    for i=0,7 do
        local a=i*math.pi/4+.15
        Scenery.cloud(model,CFrame.new(origin+Vector3.new(math.cos(a)*350,-25+(i%3)*12,math.sin(a)*350)),1.75)
    end
    for i,center in {Vector3.new(80,205,-190),Vector3.new(-145,-180,-100),Vector3.new(90,-190,165),Vector3.new(-140,190,120)}do
        Scenery.cloud(model,CFrame.new(origin+center),1.5)
    end
    if not isCurrent or isCurrent()then model.Parent=room else model:Destroy()end
    return model
end
-- Shared cached meshes staggered beside the vertical ascent.
function Scenery.risingPath(room,isCurrent)
    local model=Instance.new("Model");model.Name="CelestialScenery"
    local origin=room.CameraFocus.Position
    for i=0,11 do
        local a=i*math.pi/6+.21
        local center=origin+Vector3.new(math.cos(a)*220,-100+(i%4)*58,math.sin(a)*220)
        Scenery.cloud(model,CFrame.new(center)*CFrame.Angles(0,a,0),1.65)
        if i%3==0 then Scenery.islet(model,CFrame.new(center+Vector3.new(0,42,0)),1,i%2==0)end
    end
    for _,offset in {Vector3.new(90,200,-190),Vector3.new(-160,175,100),Vector3.new(110,-170,140),Vector3.new(-160,-160,-120)}do
        Scenery.cloud(model,CFrame.new(origin+offset),1.6)
    end
    if not isCurrent or isCurrent()then model.Parent=room else model:Destroy()end
    return model
end
-- Four-way depth uses the approved shared meshes around every gravity axis.
function Scenery.celestialRing(room,isCurrent)
    local model=Instance.new("Model");model.Name="CelestialScenery"
    local origin=room.CameraFocus.CFrame
    for i=0,7 do
        local a=i*math.pi/4+.18
        local radial=CFrame.Angles(0,0,a)
        local center=Vector3.new(math.sin(a)*210,math.cos(a)*210,if i%2==0 then -125 else 135)
        Scenery.cloud(model,origin*CFrame.new(center)*radial,1.6)
        if i%2==0 then Scenery.islet(model,origin*CFrame.new(center*.85)*radial,.9,i%4==0)end
    end
    for _,z in {-260,260}do Scenery.cloud(model,origin*CFrame.new(70,-45,z),1.5)end
    if not isCurrent or isCurrent()then model.Parent=room else model:Destroy()end
    return model
end
return table.freeze(Scenery)
