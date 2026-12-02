-- Ten authored social identities built from shared furniture and botanical forms.
local Interior={}
local C={ivory=Color3.fromRGB(234,224,202),gold=Color3.fromRGB(217,174,82),navy=Color3.fromRGB(18,43,65),
    blue=Color3.fromRGB(34,102,136),jade=Color3.fromRGB(48,111,94),plum=Color3.fromRGB(99,61,104),
    rose=Color3.fromRGB(221,141,155),leaf=Color3.fromRGB(77,124,91),pale=Color3.fromRGB(157,188,162)}
local themes={
    {"CROWN COURT","Royal company, at your own pace",C.navy,"Star","royal"},
    {"MOONWAKE SALON","A different side of the sky",C.blue,"Star","moon"},
    {"AURORA CONSERVATORY","A quiet place to take root",C.jade,"Leaf","garden"},
    {"ASTRAL ARCHIVE","Stories between distant worlds",C.navy,"Archive","archive"},
    {"SOVEREIGN BALCONY","A seat among the stars",C.plum,"Star","royal"},
    {"PRISM GARDEN","Where colour finds its orbit",C.jade,"Leaf","crystal"},
    {"SOLSTICE TERRACE","Follow the light, without a clock",C.blue,"Star","sun"},
    {"STARLIGHT PROMENADE","Small leaps. Endless possibilities.",C.navy,"Star","arches"},
    {"WISTERIA GALLERY","Rest beneath a violet canopy",C.plum,"Leaf","wisteria"},
    {"CHARTMAKER'S REST","Every path begins with a possibility",C.blue,"Star","telescope"},
}
function Interior.build(room,origin,faces,part,line,social,play,decor)
    local Signage=require(script.Parent.ParallaxNexusSignage)
    local function ball(m,n,size,cf,color)
        local p=part(m,n,size,cf,color,false,Enum.Material.SmoothPlastic)
        local mesh=Instance.new("SpecialMesh");mesh.Name="SoftForm";mesh.MeshType=Enum.MeshType.Sphere;mesh.Scale=Vector3.one;mesh.Parent=p;return p
    end
    local function rod(m,n,a,b,width,color,mat)
        local p=part(m,n,Vector3.new((b-a).Magnitude,width,width),CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0),color,false,mat)
        p.Shape=Enum.PartType.Cylinder;return p
    end
    local function ring(m,f,r,color)
        for i=0,11 do local a,b=i*math.pi/6,(i+1)*math.pi/6
            line(m,"OrbitArc",f*Vector3.new(math.cos(a)*r,math.sin(a)*r,0),f*Vector3.new(math.cos(b)*r,math.sin(b)*r,0),.12,color)
        end
    end
    local function rug(m,f,color,large)
        local w,d=large and 39 or 32,large and 36 or 28
        part(m,"WovenGround",Vector3.new(w,.06,d),f*CFrame.new(0,.04,0),color,false,Enum.Material.Fabric)
        for _,s in {-1,1} do
            part(m,"RugBraid",Vector3.new(w-1,.04,.16),f*CFrame.new(0,.09,s*(d/2-.6)),C.gold,false,Enum.Material.Metal)
            part(m,"RugBraid",Vector3.new(.16,.04,d-1),f*CFrame.new(s*(w/2-.6),.09,0),C.gold,false,Enum.Material.Metal)
            for _,t in {-1,1} do part(m,"RugMedallion",Vector3.new(1,.04,1),f*CFrame.new(s*(w/2-1.6),.1,t*(d/2-1.6))*CFrame.Angles(0,math.pi/4,0),C.ivory,false) end
        end
    end
    local function seat(m,f,style,color)
        local furniture=Instance.new("Model");furniture.Name=style=="chair" and "Armchair" or (style=="bench" and "GardenBench" or "RoyalSofa");furniture.Parent=m;m=furniture
        local chair=style=="chair";local bench=style=="bench"
        local width=chair and 4.1 or 9.6
        part(m,"CarvedSeatBase",Vector3.new(width,1.45,4.1),f*CFrame.new(0,1.25,0),C.ivory,true)
        for _,x in {-width/2+.5,width/2-.5} do
            part(m,"GildedFoot",Vector3.new(.6,.65,3.7),f*CFrame.new(x,.325,0),C.gold,false,Enum.Material.Metal)
        end
        part(m,"UpholsteredBack",Vector3.new(width,chair and 4.5 or 2.5,.65),f*CFrame.new(0,chair and 3.5 or 3.1,1.65),color,true,Enum.Material.Fabric)
        part(m,"BackCrown",Vector3.new(width+.2,.18,.8),f*CFrame.new(0,chair and 5.85 or 4.45,1.65),C.gold,false,Enum.Material.Metal)
        if not bench then for _,s in {-1,1} do
            part(m,"RolledArm",Vector3.new(.7,1,4.5),f*CFrame.new(s*(width/2+.1),2.7,0),color,true,Enum.Material.Fabric)
            part(m,"ArmPiping",Vector3.new(.75,.12,4.55),f*CFrame.new(s*(width/2+.1),3.22,0),C.gold,false,Enum.Material.Metal)
        end end
        local slots=chair and {0} or {-2.3,2.3}
        for _,x in slots do
            local trim=part(m,"CushionPiping",Vector3.new(chair and 3.5 or 4.3,.12,3.7),f*CFrame.new(x,2.04,-.2),color:Lerp(C.gold,.32),false,Enum.Material.Metal)
            ball(m,"VelvetCushion",Vector3.new(chair and 4.4 or 4.5,3.8,5),f*CFrame.new(x,2.8,0),color)
            ball(m,"LooseBackPillow",Vector3.new(chair and 2.8 or 3.7,1.8,.9),f*CFrame.new(x,3.4,1.16)*CFrame.Angles(-.12,0,0),color:Lerp(C.ivory,.18))
            ball(m,"TuftButton",Vector3.new(.16,.16,.1),f*CFrame.new(x,3.4,.68),C.gold)
            local anchor=part(m,"SeatAnchor",Vector3.one*.1,f*CFrame.new(x,2.66,-1.1),C.gold,false)
            anchor.Transparency=1;anchor:SetAttribute("NexusSeat",true)
            anchor:SetAttribute("SeatLabel",style=="chair" and "Celestial armchair" or (bench and "Garden bench" or "Royal sofa"))
            anchor:SetAttribute("IdleTrimColor",trim.Color)
            local detail=Instance.new("ObjectValue");detail.Name="SeatTrim";detail.Value=trim;detail.Parent=anchor
            local region=part(anchor,"SeatingRegion",Vector3.new(chair and 4.4 or 4.5,3.8,5),f*CFrame.new(x,2.8,0),C.gold,false)
            region.Transparency=1;region.CanQuery=false;region.CanTouch=false
            local exit=Instance.new("Attachment");exit.Name="StandingExit"
            exit.Position=Vector3.new(0,-2.66,-6.7);exit.Parent=anchor
        end
    end
    local function planter(m,f,color)
        part(m,"PlanterFoot",Vector3.new(5.8,.5,5.8),f*CFrame.new(0,.25,0),C.ivory,true)
        part(m,"FlutedPlanter",Vector3.new(5,2.3,5),f*CFrame.new(0,1.65,0),C.ivory,true)
        part(m,"PlanterLip",Vector3.new(5.5,.2,5.5),f*CFrame.new(0,2.9,0),C.gold,false,Enum.Material.Metal)
        part(m,"GardenBed",Vector3.new(4.6,.15,4.6),f*CFrame.new(0,2.95,0),color or C.jade,false,Enum.Material.Grass)
    end
    local function flowers(m,f,color)
        planter(m,f)
        for i=0,2 do
            local a=i*2.4;local x,z=math.cos(a)*1.4,math.sin(a)*1.4
            rod(m,"FlowerStem",f*Vector3.new(x,3,z),f*Vector3.new(x,4.1+i*.25,z),.12,C.leaf,Enum.Material.Wood)
            for j=0,2 do
                local b=j*math.pi*2/3
                ball(m,"SculptedPetal",Vector3.new(.9,.2,.55),f*CFrame.new(x+math.cos(b)*.3,4.1+i*.25,z+math.sin(b)*.3)*CFrame.Angles(0,-b,0),color)
            end
            ball(m,"GoldenPollen",Vector3.one*.25,f*CFrame.new(x,4.2+i*.25,z),C.gold)
        end
    end
    local function tree(m,f,color,cascade)
        planter(m,f)
        local trunk={Vector3.new(0,3,0),Vector3.new(.6,6,0),Vector3.new(.2,9,.3),Vector3.new(1.2,11,0)}
        for j=1,3 do rod(m,"SculpturalTrunk",f*trunk[j],f*trunk[j+1],.7-j*.13,Color3.fromRGB(117,111,91),Enum.Material.Wood) end
        for j=0,5 do
            local a=j*math.pi/3;local tip=Vector3.new(math.cos(a)*3.5,8.5+(j%3),math.sin(a)*2.8)
            rod(m,"Branch",f*Vector3.new(.3,6.5,0),f*tip,.22,C.pale,Enum.Material.Wood)
            ball(m,"LayeredCanopy",Vector3.new(4.7,1.6,3.4),f*CFrame.new(tip)*CFrame.Angles(.25,j*.8,.2),color:Lerp(C.pale,(j%3)*.15))
            if cascade and j%2==0 then
                for k=1,3 do
                    local pos=tip+Vector3.new(k*.18,-k*1.3,.15)
                    rod(m,"HangingVine",f*(pos+Vector3.yAxis*1.4),f*pos,.09,C.leaf)
                    ball(m,"TrailingLeaf",Vector3.new(.8,1.4,.4),f*CFrame.new(pos)*CFrame.Angles(.2,.3*k,.35),color)
                end
            end
        end
    end
    local function tableTop(m,f,color)
        part(m,"TablePedestal",Vector3.new(2.2,2.6,2.2),f*CFrame.new(0,1.3,0),C.ivory,true)
        part(m,"TableGoldApron",Vector3.new(5.8,.14,5.8),f*CFrame.new(0,2.72,0),C.gold,false,Enum.Material.Metal)
        part(m,"PolishedTable",Vector3.new(5.5,.4,5.5),f*CFrame.new(0,3,0),color or C.ivory,true)
    end
    for index,face in faces do
        local t=themes[index];local f=face.frame
        if index==2 then f=CFrame.new(-55,200,-25)*CFrame.Angles(math.pi,0,0) end
        local m=Instance.new("Model");m.Name=face.name.."Lounge";m:SetAttribute("Identity",t[1]);m:SetAttribute("WalkingUp",f.UpVector);m.Parent=social
        local marker=part(m,"SurfaceAnchor",Vector3.one*.1,f,C.gold,false);marker.Transparency=1
        rug(m,f,t[3],index==1)
        if index==1 then
            seat(m,f*CFrame.new(-14,0,0)*CFrame.Angles(0,-math.pi/2,0),"sofa",C.navy)
            seat(m,f*CFrame.new(14,0,0)*CFrame.Angles(0,math.pi/2,0),"sofa",C.navy)
            for _,x in {-8,8} do seat(m,f*CFrame.new(x,0,14),"chair",C.blue) end
            tableTop(m,f,C.navy);flowers(m,f*CFrame.new(-18,0,-14),C.rose)
        elseif t[5]=="royal" then
            for _,x in {-10,10} do seat(m,f*CFrame.new(x,0,3),"chair",C.plum) end
            tableTop(m,f*CFrame.new(0,0,-10),C.ivory)
            tree(m,f*CFrame.new(18,0,-13),C.pale)
        else
            local benchFrame=t[5]=="wisteria" and f*CFrame.new(0,0,4)*CFrame.Angles(0,math.pi,0) or f*CFrame.new(-11,0,1)*CFrame.Angles(0,-math.pi/2,0)
            seat(m,benchFrame,"bench",t[3])
            tableTop(m,f*CFrame.new(9,0,-9),C.ivory)
            if t[5]=="garden" or t[5]=="wisteria" then
                tree(m,f*(t[5]=="wisteria" and CFrame.new(-16,0,-10) or CFrame.new(16,0,9)),t[5]=="wisteria" and Color3.fromRGB(164,137,193) or C.pale,true)
                flowers(m,f*(t[5]=="wisteria" and CFrame.new(12,0,12) or CFrame.new(15,0,-16)),t[5]=="wisteria" and C.rose or Color3.fromRGB(141,185,234))
            elseif t[5]=="archive" then
                part(m,"ArchiveCase",Vector3.new(12,8,2),f*CFrame.new(4,4,-17),C.ivory,true)
                for k=0,7 do part(m,"BoundVolume",Vector3.new(.9,2.2+(k%3)*.3,.5),f*CFrame.new(-.8+k*1.3,5,-18.2),k%2==0 and C.blue or C.plum,false) end
                for _,y in {2,6.8} do part(m,"ArchiveShelf",Vector3.new(12.3,.2,2.5),f*CFrame.new(4,y,-17),C.gold,false,Enum.Material.Metal) end
            elseif t[5]=="crystal" then
                flowers(m,f*CFrame.new(16,0,9),Color3.fromRGB(218,184,108))
                for k=0,3 do part(m,"PrismBloom",Vector3.new(1.5,3+k*.7,1.5),f*CFrame.new(13+k*1.7,2,-16)*CFrame.Angles(0,.4,k*.16-.2),Color3.fromRGB(123,179+k*9,178),false,Enum.Material.Glass) end
            end
        end
        local kind=t[5]
        if kind=="wisteria" then
            local top=m:FindFirstChild("PolishedTable");top.Shape=Enum.PartType.Cylinder
            top.Size=Vector3.new(.4,5.5,5.5);top.CFrame=origin*f*CFrame.new(9,3,-9)*CFrame.Angles(0,0,math.pi/2)
            for _,x in {-1,1} do
                local cup=part(m,"PorcelainCup",Vector3.new(.6,.65,.65),f*CFrame.new(9+x,3.5,-9),C.ivory,false);cup.Shape=Enum.PartType.Cylinder;cup.CFrame*=CFrame.Angles(0,0,math.pi/2)
                local tea=part(m,"AmberTea",Vector3.new(.03,.48,.48),f*CFrame.new(9+x,3.81,-9),C.gold,false);tea.Shape=Enum.PartType.Cylinder;tea.CFrame*=CFrame.Angles(0,0,math.pi/2)
            end
        end
        if kind=="moon" or kind=="sun" or kind=="archive" then
            local globe=f*CFrame.new(9,6.2,-9)
            ring(m,globe*CFrame.Angles(.7,.2,0),3,C.gold)
            ring(m,globe*CFrame.Angles(-.7,1,0),2.6,C.ivory)
            ball(m,"CelestialGlobe",Vector3.one*2.6,globe,kind=="sun" and C.gold or C.blue)
            ball(m,"OrbitingMoon",Vector3.one*.65,globe*CFrame.new(2.5,.4,0),C.ivory)
        elseif kind=="telescope" then
            local mount=f*CFrame.new(9,5.2,-9)*CFrame.Angles(-.5,.7,0)
            rod(m,"ObservatoryBarrel",mount*Vector3.new(0,0,-3),mount*Vector3.new(0,0,3),1.5,C.navy)
            for _,z in {-2.9,2.9} do rod(m,"BrassObjective",mount*Vector3.new(0,0,z-.15),mount*Vector3.new(0,0,z+.15),1.8,C.gold) end
            flowers(m,f*CFrame.new(16,0,10),C.rose)
        end
        -- Three distinct optional courses; no timers, rewards, death or moving parts.
        if index==4 or index==7 or index==8 then
            local course=Instance.new("Model");course.Name=face.name..(index==4 and "StarHops" or (index==7 and "OrbitRing" or "ArcadeClimb"));course.Parent=play
            for j=1,(index==7 and 6 or (index==8 and 3 or 5)) do
                local theta=(j-3)*.45
                local pos=Vector3.new(29+math.sin(theta)*10,1+(j%3)*1.2,math.cos(theta)*13-2)
                if index==7 then local a=(j-1)*math.pi/3;pos=Vector3.new(29+math.cos(a)*10,1.5,math.sin(a)*10-2)
                elseif index==8 then pos=Vector3.new(22+j*6,j*1.4,-10+(j-1)*8) end
                local cf=f*CFrame.new(pos)
                part(course,"StarLanding"..j,Vector3.new(index==8 and 8 or 5.5,1,5.5),cf,C.ivory,true)
                part(course,"GoldLandingRim",Vector3.new(5.6,.12,5.6),cf*CFrame.new(0,.55,0),C.gold,false,Enum.Material.Metal)
                part(course,"AzureLanding",Vector3.new(4.8,.14,4.8),cf*CFrame.new(0,.65,0)*CFrame.Angles(0,math.pi/4,0),t[3],false)
            end
            part(course,"NarrowCauseway",Vector3.new(2.2,1,16),f*CFrame.new(29,1.5,-12),C.ivory,true)
            if index==8 then
                for _,x in {22,36} do part(course,"PromenadeColumn",Vector3.new(1.5,9,1.5),f*CFrame.new(x,4.5,-21),C.ivory,false) end
                for _,s in {-1,1} do line(course,"PointedArch",f*Vector3.new(29+s*7,9,-21),f*Vector3.new(29,14,-21),.65,C.gold) end
            end
        end
        part(m,"SignPier",Vector3.new(2.4,4.4,1.6),f*CFrame.new(0,2.2,-22),C.ivory,true)
        part(m,"PierShoe",Vector3.new(4,.3,2.8),f*CFrame.new(0,.15,-22),C.gold,false,Enum.Material.Metal)
        if index==1 or index==2 or index==5 then
            local light=Instance.new("PointLight");light.Name="NexusAccentLight";light.Color=index==2 and Color3.fromRGB(160,207,234) or Color3.fromRGB(255,219,161)
            light.Brightness=.5;light.Range=19;light.Shadows=false;light.Enabled=false;light.Parent=m:FindFirstChild("PolishedTable")
        end
        Signage.build(m,origin*f*CFrame.new(0,7.5,-22)*CFrame.Angles(0,math.pi,0),"AreaSign",t[1],t[2],t[4],Vector2.new(28,6.5))
    end
end
return Interior
