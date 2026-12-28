-- Static, opt-in background compositions. No collision, queries, lights or loops.
local P = require(script.Parent.ParallaxCelestialPopPalette)
local Scenery = {}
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
    for i, v in { {-1.1,-.06,.0,.85}, {-.48,.13,.12,1.08}, {.3,.28,-.1,1.2}, {1.08,-.02,.12,.86}, {.0,-.18,.38,1.0} } do
        local size=Vector3.new(24,13,19)*scale*v[4]
        part(model,"CloudLobe",size,frame*CFrame.new(v[1]*18*scale,v[2]*13*scale,v[3]*14*scale),
            Color3.fromRGB(255,252,247):Lerp(Color3.fromRGB(225,237,255),(i%3)*.035))
    end
    model.Parent=parent
    return model
end
function Scenery.islet(parent, frame, scale, pink)
    local model=Instance.new("Model");model.Name="DistantGardenIslet"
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
function Scenery.firstAlignment(room)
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
    model.Parent=room
    return model
end
return table.freeze(Scenery)
