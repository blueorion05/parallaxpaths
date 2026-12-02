-- PP-LOBBY-001. Shared unnumbered architecture; local +Y is walkable.
local Nexus = { VERSION=2, ORIGIN=Vector3.new(-720,0,0), APOTHEM=120, HEIGHT=200 }
Nexus.profile = {
    id=0, name="Celestial Nexus", chapter="Celestial Ruins", mechanic="Walk",
    movementRadius=174, radius=28, height=16, yaw=90, fov=62, camera={lockOrigin=false,weight=1},
    hint="Explore every surface. Continue your path or replay from Levels.", optionalHint=true,
    environment={clock=13.2,ambient=Color3.fromRGB(155,161,172),density=.16},
}
local Pop=require(script.Parent.ParallaxNexusPalette)
local ivory=Pop.ivory
local sand=Pop.cream
local gold=Pop.gold
local blue=Pop.blue
local lightBlue=Pop.cyan
function Nexus.create(parent)
    local room=Instance.new("Model");room.Name="SharedStage0"
    room:SetAttribute("NexusVisualIdentity","Celestial Pop");room:SetAttribute("ParallaxCelestialNexus",Nexus.VERSION);room:SetAttribute("ParallaxLevelId",0)
    local origin=CFrame.new(Nexus.ORIGIN)
    local function group(name) local m=Instance.new("Model");m.Name=name;m.Parent=room;return m end
    local shell,decor,social,play=group("Enclosure"),group("Architecture"),group("Lounges"),group("Recreation")
    local function part(target,name,size,frame,color,solid,material)
        local p=Instance.new("Part");p.Name,p.Size,p.CFrame=name,size,origin*frame
        p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch=true,solid==true,solid==true,false
        p.Color,p.Material=color or ivory,material or Enum.Material.SmoothPlastic
        if p.Material==Enum.Material.Glass then p.Transparency=.18;p.Reflectance=0 end
        p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.CastShadow=solid==true;p.Parent=target;return p
    end
    local function line(target,name,a,b,width,color)
        return part(target,name,Vector3.new(width,width,(a-b).Magnitude),CFrame.lookAt((a+b)/2,b),color,false,Enum.Material.SmoothPlastic)
    end
    local function ring(frame,radius,width,name)
        for i=0,7 do
            local a,b=i*math.pi/4,(i+1)*math.pi/4
            line(decor,name,frame*Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius),frame*Vector3.new(math.cos(b)*radius,0,math.sin(b)*radius),width,gold)
        end
    end
    local function sign(name,text,frame,size,subtitle,kind)
        return require(script.Parent.ParallaxNexusSignage).build(decor,origin*frame,name,text,subtitle or "",kind or "Star",Vector2.new(size.X,size.Y))
    end
    -- Coplanar overlapping rectangles cover a regular octagon without holes.
    local side=240*math.tan(math.pi/8)
    for i=0,3 do
        for _,h in {-3,203} do
            local p=part(shell,h<0 and "Floor" or "Ceiling",Vector3.new(side,6,240),CFrame.new(0,h,0)*CFrame.Angles(0,i*math.pi/4,0),ivory,true)
            p:SetAttribute("NexusSurface",h<0 and "Floor" or "Ceiling")
        end
    end
    local faces={{name="Floor",frame=CFrame.new(-62,0,42)},
        {name="Ceiling",frame=CFrame.new(0,200,0)*CFrame.Angles(math.pi,0,0)}}
    for i=0,7 do
        local angle=i*math.pi/4
        local outward=Vector3.new(math.sin(angle),0,-math.cos(angle))
        local tangent=Vector3.new(math.cos(angle),0,math.sin(angle))
        local wf=CFrame.fromMatrix(outward*123+Vector3.new(0,100,0),-tangent,Vector3.yAxis,outward)
        local wall=part(shell,"Wall"..(i+1),Vector3.new(side+6,200,6),wf,sand,true,Enum.Material.SmoothPlastic)
        wall:SetAttribute("NexusSurface","Wall"..(i+1))
        local inner=CFrame.fromMatrix(outward*120+Vector3.new(0,100,0),tangent,-outward,-Vector3.yAxis)
        table.insert(faces,{name="Wall"..(i+1),frame=inner})
        part(decor,"RecessedPanel",Vector3.new(side-13,132,.12),wf*CFrame.new(0,-16,-3.15),i%2==0 and Pop.ivory:Lerp(Pop.sky,.12) or Pop.ivory:Lerp(Pop.pink,.24),false,Enum.Material.SmoothPlastic)
        for _,edge in {-1,1} do
            part(decor,"PanelGilding",Vector3.new(.22,132,.13),wf*CFrame.new(edge*(side/2-6.5),-16,-3.28),gold,false,Enum.Material.SmoothPlastic)
            part(decor,"PanelGilding",Vector3.new(side-13,.22,.13),wf*CFrame.new(0,-16+edge*66,-3.28),gold,false,Enum.Material.SmoothPlastic)
        end
        for _,u in {-side/2+2,side/2-2} do
            part(decor,"Pilaster",Vector3.new(3.8,192,1.4),wf*CFrame.new(u,0,-3.6),ivory,false)
            part(decor,"PilasterGold",Vector3.new(.18,192,.16),wf*CFrame.new(u,0,-4.2),gold,false,Enum.Material.SmoothPlastic)
            for _,y in {-96,96} do
                part(decor,"ColumnCapital",Vector3.new(5.8,1.4,2.7),wf*CFrame.new(u,y,-3.9),gold,false)
            end
        end
        for _,y in {-99,0,99} do
            part(decor,"Cornice",Vector3.new(side,1.1,.5),wf*CFrame.new(0,y,-3.3),y==0 and Pop.pink or Pop.sky,false)
            part(decor,"CorniceGold",Vector3.new(side,.15,.12),wf*CFrame.new(0,y+.65,-3.6),gold,false,Enum.Material.SmoothPlastic)
        end
        for _,x in {-22,0,22} do
            part(decor,"StoneJoint",Vector3.new(.06,194,.02),wf*CFrame.new(x,0,-3.35),ivory:Lerp(sand,.5),false)
        end
        -- Azure decorative windows retain solid wall backing.
        for _,u in {-30,30} do
            part(decor,"SealedAzureWindow",Vector3.new(12,40,.18),wf*CFrame.new(u,24,-3.45),Pop.sky,false,Enum.Material.Glass)
            for _,s in {-1,1} do part(decor,"WindowFrame",Vector3.new(.3,41,.3),wf*CFrame.new(u+s*6.2,24,-3.4),gold,false,Enum.Material.SmoothPlastic) end
            for _,y in {4} do part(decor,"WindowFrame",Vector3.new(12.5,.3,.3),wf*CFrame.new(u,y,-3.4),gold,false,Enum.Material.SmoothPlastic) end
            for _,signum in {-1,1} do line(decor,"WindowCrown",wf*Vector3.new(u+signum*6.2,44,-3.6),wf*Vector3.new(u,52,-3.6),.25,gold) end
        end
        part(decor,"AzureBanner",Vector3.new(8,29,.12),wf*CFrame.new(0,57,-3.3),Pop.royal,false,Enum.Material.SmoothPlastic)
        local center=wf*Vector3.new(0,57,-3.5)
        for j=0,3 do
            local a,b=j*math.pi/2,(j+1)*math.pi/2
            line(decor,"BannerSigil",center+tangent*math.sin(a)*2+Vector3.yAxis*math.cos(a)*6,center+tangent*math.sin(b)*2+Vector3.yAxis*math.cos(b)*6,.12,gold)
        end
        if i%2==0 then
            local lamp=part(decor,"Lantern",Vector3.new(1,3,1),wf*CFrame.new(0,-83,-4),Pop.gold,false,Enum.Material.Neon)
            local l=Instance.new("PointLight");l.Color=lamp.Color;l.Range=38;l.Brightness=.65;l.Shadows=false;l.Parent=lamp
        end
    end
    -- Floor/roof roses and eight axial paths. The skylight is physically sealed.
    for _,y in {.06,199.94} do
        local f=CFrame.new(0,y,0);ring(f,24,.30,"CentralRose");ring(f,31,.18,"OuterRose")
        for i=0,7 do
            local a=i*math.pi/4
            part(decor,"AzureAxis",Vector3.new(5,.04,83),f*CFrame.Angles(0,a,0)*CFrame.new(0,0,75),blue,false,Enum.Material.SmoothPlastic)
            line(decor,"Star",f*Vector3.new(math.sin(a)*22,0,math.cos(a)*22),f*Vector3.new(math.sin(a+math.pi*.75)*22,0,math.cos(a+math.pi*.75)*22),.18,i%2==0 and gold or Pop.pink)
        end
    end
    for i=0,3 do part(decor,"SealedSkylight",Vector3.new(30,.08,30/math.tan(math.pi/8)),CFrame.new(0,199.9,0)*CFrame.Angles(0,i*math.pi/4,0),lightBlue,false,Enum.Material.Glass) end
    -- Fine floor joints and a continuous perimeter band break up the grand scale.
    for coordinate=-90,90,30 do
        local extent=math.min(120,120*math.sqrt(2)-math.abs(coordinate))
        part(decor,"FloorJoint",Vector3.new(extent*2,.012,.06),CFrame.new(0,.015,coordinate),sand,false)
        part(decor,"FloorJoint",Vector3.new(.06,.012,extent*2),CFrame.new(coordinate,.015,0),sand,false)
    end
    for i=0,7 do
        local a=i*math.pi/4
        for _,y in {.08,199.92} do
            local cf=CFrame.new(0,y,0)*CFrame.Angles(0,a,0)*CFrame.new(0,0,-117)
            part(decor,"PerimeterAzure",Vector3.new(side-2,.05,2),cf,blue,false,Enum.Material.SmoothPlastic)
            part(decor,"PerimeterGold",Vector3.new(side-2,.07,.18),cf*CFrame.new(0,0,1.2),gold,false,Enum.Material.SmoothPlastic)
        end
    end
    require(script.Parent.ParallaxNexusInterior).build(room,origin,faces,part,line,social,play,decor)
    local portalFrame=CFrame.new(0,0,-91)*CFrame.Angles(0,math.pi,0)
    local gateway=require(script.Parent.ParallaxGateway).build(room,origin*portalFrame)
    gateway:ScaleTo(2.4)
    local trigger=part(room,"ContinueTrigger",Vector3.new(19.2,28.8,5),portalFrame*CFrame.new(0,14.4,0),blue,false);trigger.Transparency=1
    sign("ContinueSign","CONTINUE",CFrame.new(-34,9,-83)*CFrame.Angles(0,math.pi,0),Vector3.new(31,10,.3),"YOUR NEXT PATH","Portal")
    sign("GatewayCrest","CONTINUE",CFrame.new(0,37,-92)*CFrame.Angles(0,math.pi,0),Vector3.new(24,4.6,.3),"THE PARALLAX GATEWAY","Portal")
    sign("NexusTitle","THE CELESTIAL NEXUS",CFrame.new(0,60,-117)*CFrame.Angles(0,math.pi,0),Vector3.new(60,9,.25),"A PLACE BETWEEN PATHS","Star")
    sign("ReplaySign","LEVELS",CFrame.new(35,9,-83)*CFrame.Angles(0,math.pi,0),Vector3.new(28,10,.3),"SELECT & REPLAY\nUse the navigation bar","Archive")
    sign("SocialSign","BELONG ANYWHERE",CFrame.new(29,7,65),Vector3.new(27,8,.3),"Personal gravity. Shared company.","Star")
    for _,x in {-34,35} do
        for _,side in {-1,1} do
            part(decor,"SignPedestal",Vector3.new(1.2,4,1.5),CFrame.new(x+side*10,2,-83),ivory,false)
            part(decor,"PedestalFoot",Vector3.new(2.5,.35,2.5),CFrame.new(x+side*10,.2,-83),gold,false,Enum.Material.SmoothPlastic)
        end
    end
    local start=part(room,"StartPad",Vector3.one,CFrame.new(0,.3,42),blue,false);start.Transparency=1
    local focus=part(room,"CameraFocus",Vector3.one,CFrame.new(0,100,0),blue,false);focus.Transparency=1
    room.Parent=parent;return room
end
return Nexus
