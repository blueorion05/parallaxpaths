-- PP-PORTAL-001. +Y is the support normal, -Z is the approach. Cosmetics only.
local Gateway = { VERSION = 2 }
local gold = Color3.fromRGB(222,173,65)
function Gateway.build(parent, frame, theme)
    theme = theme or {}
    local model = Instance.new("Model")
    model.Name = "ParallaxGateway"
    local function part(name,size,cf,color,material)
        local p = Instance.new("Part")
        p.Name,p.Size,p.CFrame = name,size,frame*cf
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow = true,false,false,false,false
        p.Color,p.Material = color,material or Enum.Material.Metal
        p.TopSurface,p.BottomSurface = Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
        p.Parent=model
        return p
    end
    local sand=theme.stoneColor or Color3.fromRGB(198,158,103)
    local ivory=theme.limestoneColor or Color3.fromRGB(232,221,189)
    local stone=theme.stoneMaterial or Enum.Material.Sandstone
    local limestone=theme.limestoneMaterial or Enum.Material.Limestone
    local blue=theme.inlayColor or Color3.fromRGB(37,103,155)
    local origin=part("Origin",Vector3.one*.1,CFrame.identity,gold)
    origin.Transparency=1;model.PrimaryPart=origin
    local function line(name,a,b,width,color)
        return part(name,Vector3.new(width,width,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),color)
    end
    local function diamond(center,radius,color,name)
        for i=0,3 do
            local a=center+Vector3.new(math.sin(i*math.pi/2)*radius,math.cos(i*math.pi/2)*radius*1.45,0)
            local b=center+Vector3.new(math.sin((i+1)*math.pi/2)*radius,math.cos((i+1)*math.pi/2)*radius*1.45,0)
            line(name,a,b,.13,color)
        end
    end
    for _,s in {-1,1} do
        local x=s*5.2
        part("Plinth",Vector3.new(2.7,.65,2.7),CFrame.new(x,.325,0),sand,stone)
        part("FootGold",Vector3.new(2.45,.16,2.5),CFrame.new(x,.75,0),gold)
        part("Column",Vector3.new(1.75,6.1,1.9),CFrame.new(x,3.9,0),ivory,limestone)
        part("AzurePanel",Vector3.new(1.2,4.7,.09),CFrame.new(x,3.8,-1),blue,Enum.Material.Slate)
        for _,edge in {-1,1} do
            part("PanelTrim",Vector3.new(.09,4.9,.12),CFrame.new(x+edge*.65,3.8,-1.08),gold)
        end
        for y=1.4,6.4,1.25 do
            part("MasonryEngraving",Vector3.new(.16,.035,1.95),CFrame.new(x+s*.79,y,0),sand,stone)
        end
        diamond(Vector3.new(x,3.8,-1.13),.4,gold,"ColumnSigil")
        part("Capital",Vector3.new(2.7,.6,2.5),CFrame.new(x,7.1,0),ivory,limestone)
        part("CapitalGold",Vector3.new(2.8,.14,2.6),CFrame.new(x,6.77,0),gold)
        part("InnerLight",Vector3.new(.08,6.1,.12),CFrame.new(s*4.29,3.85,-.94),gold,Enum.Material.Neon)
    end
    for i=0,17 do
        local angle=(i+.5)*math.pi/18
        local cf=CFrame.new(math.cos(angle)*5.2,7.3+math.sin(angle)*5.2,0)*CFrame.Angles(0,0,angle-math.pi/2)
        part("ArchStone",Vector3.new(.93,1.45,1.9),cf,ivory,limestone)
        part("ArchInlay",Vector3.new(.89,.46,.1),cf*CFrame.new(0,.08,-1),blue,Enum.Material.Slate)
        part("ArchGold",Vector3.new(.94,.10,.13),cf*CFrame.new(0,.7,-1.03),gold)
        part("ArchLight",Vector3.new(.82,.08,.10),cf*CFrame.new(0,-.70,-1.01),gold,Enum.Material.Neon)
        part("ArchEngraving",Vector3.new(.08,.32,.06),cf*CFrame.new(0,.08,-1.08)*CFrame.Angles(0,0,.5),gold)
    end
    diamond(Vector3.new(0,12.6,-1.2),1.15,gold,"CrownOutline")
    part("CrownAzure",Vector3.new(1.25,1.25,.25),CFrame.new(0,12.6,-1.1)*CFrame.Angles(0,0,math.pi/4),blue,Enum.Material.Glass)
    diamond(Vector3.new(0,12.6,-1.4),.62,Color3.fromRGB(141,224,255),"CrownCrystal")
    if theme.platform ~= false then
        local disk=part("ActivationInlay",Vector3.new(.055,11.5,11.5),CFrame.new(0,.06,-1.5)*CFrame.Angles(0,0,math.pi/2),blue,Enum.Material.Slate)
        disk.Shape=Enum.PartType.Cylinder
        for i=0,31 do
            local a=i*math.pi/16;local b=(i+1)*math.pi/16
            line("PlatformGold",Vector3.new(math.cos(a)*5.65,.12,-1.5+math.sin(a)*5.65),Vector3.new(math.cos(b)*5.65,.12,-1.5+math.sin(b)*5.65),.09,gold)
        end
        for i=0,7 do
            local a=i*math.pi/4;local b=a+math.pi*3/4
            line("PlatformInsignia",Vector3.new(math.cos(a)*3,.13,-1.5+math.sin(a)*3),Vector3.new(math.cos(b)*3,.13,-1.5+math.sin(b)*3),.065,gold)
        end
    end
    part("FloatingDiamond",Vector3.new(.55,.9,.55),CFrame.new(0,8.5,-.1)*CFrame.Angles(0,0,math.pi/4),Color3.fromRGB(255,230,160),Enum.Material.Neon)
    local light=Instance.new("PointLight")
    light.Name,light.Color,light.Brightness,light.Range,light.Shadows="FrameGlow",gold,.3,14,false
    light.Parent=origin
    Gateway.refine(model)
    model:SetAttribute("GatewayVersion",Gateway.VERSION)
    if theme.decorate then theme.decorate(model,frame) end
    model.Parent=parent
    return model
end
-- PP-PORTAL-002: replace effects only, retaining every approved architectural instance.
function Gateway.refine(model)
    local old=model:FindFirstChild("EnergyField");if old then old:Destroy() end
    local field=Instance.new("Folder");field.Name="EnergyField"
    local frame=model.PrimaryPart.CFrame
    local function silhouette(name,radius,bottom,depth,color)
        -- Overlapping vertical strips follow the existing arch's 7.3-high springline.
        -- Their upper edges tuck behind the segmented inner frame, preventing sky gaps.
        local count=48;local width=radius*2/count
        for i=0,count-1 do
            local x=-radius+(i+.5)*width
            local inner=math.max(0,math.abs(x)-width*.5)
            local top=7.3+math.sqrt(math.max(0,radius*radius-inner*inner))
            local p=Instance.new("Part")
            p.Name=name;p.Size=Vector3.new(width+.012,top-bottom,depth)
            p.CFrame=frame*CFrame.new(x,(top+bottom)/2,0)
            p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
            p.Material=Enum.Material.Neon;p.Color=color;p.Transparency=0
            p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
            p.Parent=field
        end
    end
    silhouette("GoldenEdge",4.58,.03,.10,Color3.fromRGB(255,202,61))
    silhouette("LuminousCore",4.30,.10,.16,Color3.fromRGB(255,250,226))
    field.Parent=model
    model:SetAttribute("GatewayVersion",Gateway.VERSION)
    return field
end
function Gateway.install(room,theme)
    local goal=assert(room:FindFirstChild("GoalPad"),"Gateway requires authored GoalPad")
    local old=room:FindFirstChild("ParallaxGateway");if old then old:Destroy() end
    local base=goal.CFrame*CFrame.new(0,-goal.Size.Y/2,1)
    for _,p in room:GetDescendants() do
        if p:IsA("BasePart") and not p.CanCollide then
            local v=base:PointToObjectSpace(p.Position)
            if p.Name:sub(1,6)=="Portal" or (p.Name=="DiamondInlay" and math.abs(v.X)<3 and v.Y>4 and v.Y<11 and math.abs(v.Z)<3) then p:Destroy() end
        end
    end
    return Gateway.build(room,base,theme)
end
return Gateway
