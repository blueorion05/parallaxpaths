local Theme=require(game:GetService("ReplicatedStorage").ParallaxTheme)
-- Reusable aqueduct dress. Decoration never supplies support or camera queries.
local Architecture={}
local stone=Color3.fromRGB(185,173,146);local sand=Color3.fromRGB(145,124,94)
local brass=Color3.fromRGB(168,140,83);local cyan=Color3.fromRGB(94,161,167)
function Architecture.apply(room)
    local origin=room.StartPad.Position-Vector3.new(6,.1,0)
    local function decor(parent,name,size,cf,color,material)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color or stone
        p.Material=material or Enum.Material.Limestone;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Parent=parent;return p
    end
    for index=1,10 do
        local model=room[string.format("Gallery%02d",index)];local cf=CFrame.new(origin+Vector3.new((index-1)*120,0,0))
        -- Open-sky side arcades replace the former continuous blank walls.
        for _,side in {-1,1}do
            for _,x in {24,72}do
                for j=0,5 do
                    local angle=(j+.5)*math.pi/6
                    decor(model,"WeatheredVoussoir",Vector3.new(6.4,2.6,2.8),cf*CFrame.new(x+math.cos(angle)*24,10+math.sin(angle)*13,side*34)*CFrame.Angles(0,0,angle+math.pi/2),j%2==0 and stone or sand)
                end
            end
            for _,x in {0,48,96}do
                decor(model,"ColumnFoot",Vector3.new(4.5,1.2,4.5),cf*CFrame.new(x,0,side*31),sand)
                decor(model,"CarvedCollar",Vector3.new(3.7,.6,3.7),cf*CFrame.new(x,26,side*31),brass,Enum.Material.Metal)
            end
            -- Scenery stays below the route, with no misleading walkable islands.
            decor(model,"AqueductCliff",Vector3.new(31,16,12),cf*CFrame.new(28+index%3*13,-20,side*45)*CFrame.Angles(0,side*.2,0),sand,Enum.Material.Rock)
            for j=0,2 do
                decor(model,"Cypress",Vector3.new(3.1,7+j*1.3,3.1),cf*CFrame.new(17+j*37,6,side*29)*CFrame.Angles(0,.3*j,.06*side),Color3.fromRGB(74,104,80),Enum.Material.Grass).Shape=Enum.PartType.Ball
            end
        end
        for _,p in model:GetChildren()do
            if p:IsA("BasePart")and p.CanCollide and (p.Name=="Entry"or p.Name=="Launch"or p.Name=="UpperLanding"or p.Name=="HorizonLanding"or p.Name=="ReturnFloor"or p.Name=="TwinApron")then
                local size=p.Size
                -- Recessed structural moulding follows the authored support frame.
                for _,s in {-1,1}do decor(model,"RecessedMoulding",Vector3.new(size.X,.13,.22),p.CFrame*CFrame.new(0,size.Y/2-.18,s*(size.Z/2-.4)),brass,Enum.Material.Metal)end
            end
        end
        local inlay=model:FindFirstChild("CheckpointInlay");if inlay then inlay:Destroy()end
        for _,p in model:GetChildren()do
            if p.Name=="CheckpointRole"then p:Destroy()
            elseif p.Name=="CheckpointObelisk"then p.Size=Vector3.new(1.5,6,1.5);p.Position=Vector3.new(p.Position.X,origin.Y+3,p.Position.Z)end
        end
        local cp=Instance.new("Model");cp.Name="CheckpointPresentation";cp:SetAttribute("DuoCheckpoint",index);cp.Parent=model
        local center=cf*CFrame.new(111,.07,0)
        for j=0,15 do
            local a=j*math.pi/8;local b=a+math.pi/9
            local pa=Vector3.new(math.cos(a)*6.8,0,math.sin(a)*6.8);local pb=Vector3.new(math.cos(b)*6.8,0,math.sin(b)*6.8)
            local p=decor(cp,"EngravedRing",Vector3.new(.34,.08,(pb-pa).Magnitude),center*CFrame.lookAt((pa+pb)/2,pb),brass,Enum.Material.Metal)
            p:SetAttribute("CheckpointTrim",true)
        end
        local seal=decor(cp,"CheckpointSeal",Vector3.new(.08,5.3,5.3),center*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(69,91,94),Enum.Material.Slate);seal.Shape=Enum.PartType.Cylinder
        local plaque=decor(cp,"NumberPlaque",Vector3.new(3,.03,3),center*CFrame.new(0,.09,0),stone)
        local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Top;gui.CanvasSize=Vector2.new(160,160);gui.LightInfluence=.2;gui.MaxDistance=100;gui.Parent=plaque
        local number=Instance.new("TextLabel");number.Name="CheckpointNumber";number.Size=UDim2.fromScale(1,1);number.BackgroundTransparency=1
        number.Text=string.format("%02d",index);number.TextScaled=true;number.Font=Theme.fonts.headingEnum;number.TextColor3=Color3.fromRGB(34,54,65);number.Parent=gui
        -- Small staging chevrons explain local actions without broad instruction UI.
        local stages=index==7 and {Vector3.new(20,.08,0),Vector3.new(35,.08,0)}or (index==5 or index==9)and {Vector3.new(30,.08,0)}or {Vector3.new(12,.08,0)}
        for _,position in stages do
            for _,s in {-1,1}do decor(model,"StagingChevron",Vector3.new(1.8,.06,.17),cf*CFrame.new(position+Vector3.new(-.4,0,s*.6))*CFrame.Angles(0,s*.6,0),cyan,Enum.Material.Metal)end
        end
        if index==4 then
            for _,z in {-8,8}do decor(model,"CatchFaceGuide",Vector3.new(.08,15,.3),cf*CFrame.new(54.94,12,z),brass,Enum.Material.Metal)end
        elseif index==5 or index==9 then
            for _,y in {12,18}do decor(model,"OrientationRosette",Vector3.new(.08,1.2,1.2),cf*CFrame.new(68.94,y,0)*CFrame.Angles(math.pi/4,0,0),cyan,Enum.Material.Metal)end
        elseif index==7 then
            for _,x in {25,39}do decor(model,"HazardWarning",Vector3.new(.35,.06,18),cf*CFrame.new(x,.06,0),Color3.fromRGB(158,94,50),Enum.Material.Metal)end
        end
    end
    room:SetAttribute("DuoArchitecture",3)
end
return Architecture
