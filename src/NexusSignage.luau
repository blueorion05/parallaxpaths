local Theme=require(game:GetService("ReplicatedStorage").ParallaxTheme)
-- Celestial Pop: rounded candy-colour signs on the original board geometry.
local Signage={}
local Pop=require(script.Parent.ParallaxNexusPalette)
local gold=Pop.gold
local ivory=Pop.ivory
function Signage.build(parent,frame,name,title,subtitle,kind,size)
    size=size or Vector2.new(24,7)
    local function p(n,s,cf,c,mat)
        local x=Instance.new("Part");x.Name=n;x.Size=s;x.CFrame=frame*cf
        x.Anchored=true;x.CanCollide=false;x.CanQuery=false;x.CanTouch=false;x.CastShadow=false
        x.Color=c;x.Material=Enum.Material.SmoothPlastic;x.Transparency=1;x.Parent=parent;return x
    end
    p("BoardGoldBacking",Vector3.new(size.X+.7,size.Y+.7,.55),CFrame.identity,gold)
    local board=p(name,Vector3.new(size.X,size.Y,.32),CFrame.new(0,0,-.35),Color3.fromRGB(13,38,65),Enum.Material.Slate)
    for _,side in {-1,1} do
        p("BoardMolding",Vector3.new(size.X-.4,.16,.12),CFrame.new(0,side*(size.Y/2-.25),-.57),ivory)
        if side==1 then p("BoardCorner",Vector3.new(.65,.65,.22),CFrame.new(side*(size.X/2),side*(size.Y/2),-.62)*CFrame.Angles(0,0,math.pi/4),gold) end
    end
    local gui=Instance.new("SurfaceGui");gui.Name="Lettering";gui.Face=Enum.NormalId.Front
    gui.CanvasSize=Vector2.new(1000,1000*size.Y/size.X);gui.LightInfluence=0;gui.MaxDistance=185;gui.Parent=board
    local function rounded(parent,name,pos,sz,color,radius)
        local f=Instance.new("Frame");f.Name=name;f.Position=pos;f.Size=sz
        f.BorderSizePixel=0;f.BackgroundColor3=color;f.Parent=parent
        local c=Instance.new("UICorner");c.CornerRadius=UDim.new(radius,0);c.Parent=f
        return f
    end
    local shell=rounded(gui,"PopOutline",UDim2.fromScale(0,0),UDim2.fromScale(1,1),gold,.18)
    local face=rounded(shell,"PopFace",UDim2.fromScale(.012,.045),UDim2.fromScale(.976,.91),Pop.royal,.15)
    local wash=Instance.new("UIGradient");wash.Color=ColorSequence.new(Pop.royal:Lerp(Pop.blue,.3),Pop.royal);wash.Rotation=90;wash.Parent=face
    rounded(shell,"TopGlint",UDim2.fromScale(.09,.025),UDim2.fromScale(.82,.017),ivory,.5)
    local function text(n,value,pos,sz,font,color)
        local l=Instance.new("TextLabel");l.Name=n;l.Text=value;l.Position=pos;l.Size=sz
        l.BackgroundTransparency=1;l.Font=font;l.TextColor3=color;l.TextScaled=true;l.TextWrapped=true
        l.TextXAlignment=Enum.TextXAlignment.Left;l.ZIndex=3;l.Parent=gui;return l
    end
    text("Text",title,UDim2.fromScale(.27,.12),UDim2.fromScale(.67,.32),Theme.fonts.headingEnum,ivory)
    text("Destination",subtitle,UDim2.fromScale(.27,.5),UDim2.fromScale(.67,.35),Theme.fonts.bodyEnum,ivory)
    local icon=Instance.new("Frame");icon.Name="Insignia";icon.BackgroundTransparency=1
    icon.Size=UDim2.fromScale(.19,.7);icon.Position=UDim2.fromScale(.045,.15);icon.Parent=gui
    local ratio=Instance.new("UIAspectRatioConstraint");ratio.AspectRatio=1;ratio.Parent=icon
    local badge=rounded(icon,"IconBadge",UDim2.fromScale(0,0),UDim2.fromScale(1,1),Pop.blue,.3);badge.ZIndex=2
    local function stroke(x,y,w,h,rotation,c)
        local a=Instance.new("Frame");a.BorderSizePixel=0;a.BackgroundColor3=c or gold
        a.AnchorPoint=Vector2.new(.5,.5);a.Position=UDim2.fromScale(x,y);a.Size=UDim2.fromScale(w,h)
        a.Rotation=rotation or 0;a.ZIndex=3;a.Parent=icon;return a
    end
    if kind=="Portal" then
        stroke(.22,.63,.065,.58);stroke(.78,.63,.065,.58);stroke(.5,.94,.74,.04)
        for i=0,11 do local a=(i+.5)*math.pi/12
            stroke(.5+math.cos(a)*.28,.34-math.sin(a)*.28,.09,.04,math.deg(-a))
        end
        stroke(.5,.56,.15,.15,45,ivory)
    elseif kind=="Leaf" then
        stroke(.5,.55,.045,.7,-18)
        for i=0,3 do
            local a=stroke(.38+(i%2)*.25,.27+i*.15,.27,.15,i%2==0 and 35 or -35)
            local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=a
        end
    elseif kind=="Archive" then
        for i=0,2 do stroke(.23+i*.26,.53,.18,.63,i==1 and -8 or 0);stroke(.23+i*.26,.34,.13,.03,0,ivory) end
    else
        stroke(.5,.5,.16,.83);stroke(.5,.5,.83,.16);stroke(.5,.5,.6,.09,45);stroke(.5,.5,.6,.09,-45)
        stroke(.5,.5,.25,.25,45,ivory)
    end
    return board
end
return Signage
