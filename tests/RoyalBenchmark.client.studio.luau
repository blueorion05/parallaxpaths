-- Ephemeral desktop art gallery. Original sources live in RoyalBenchmarkBaseline.
local R=game.ReplicatedStorage
local Renderer=require(R.Continuous.Renderer)
local Old=require(R.RoyalBenchmarkBaseline.Renderer)
local player=game.Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="RoyalBenchmarkQA";gui.IgnoreGuiInset=true;gui.DisplayOrder=800;gui.Parent=player.PlayerGui
local panel=Instance.new("Frame");panel.Name="Gallery";panel.Size=UDim2.new(1,-40,0,465);panel.Position=UDim2.fromOffset(20,80)
panel.BackgroundColor3=Color3.fromRGB(255,248,232);panel.BorderSizePixel=0;panel.Parent=gui
local function label(value,x,y,w,h,size)
    local p=Instance.new("TextLabel");p.Name=value;p.Text=value;p.Size=UDim2.fromOffset(w,h);p.Position=UDim2.fromOffset(x,y)
    p.BackgroundTransparency=1;p.Font=Enum.Font.FredokaOne;p.TextSize=size or 20;p.TextColor3=Color3.fromRGB(65,37,85);p.TextWrapped=true;p.Parent=panel
    return p
end
local title=label("ROYAL AMETHYST  /  ART BENCHMARK",10,10,820,28,22)
title.Size=UDim2.new(1,-20,0,28)
label("OFFICIAL ART",20,40,224,28)
local art=Instance.new("ImageLabel");art.Name="OfficialArt";art.Image=require(R.ParallaxUIAssets).spheres.RoyalAmethyst
art.Size=UDim2.fromOffset(224,224);art.Position=UDim2.fromOffset(20,70);art.BackgroundTransparency=1;art.Parent=panel
label("Purple body / dimensional gold / upright floating crown",20,325,224,85,16)
local q={gui=gui,renderers={},angle=CFrame.identity,quality=3,reduced=false,timings={}}
for _,spec in {{"Before",Old,290},{"Benchmark",Renderer,560}}do
    label(spec[1],spec[3],40,224,28)
    for _,sz in {224,94}do
        local h=Instance.new("Frame");h.Name=spec[1]..sz;h.Size=UDim2.fromOffset(sz,sz)
        h.Position=UDim2.fromOffset(spec[3]+(224-sz)/2,sz==224 and 70 or 325);h.BackgroundTransparency=1;h.Parent=panel
        local start=os.clock();local renderer=spec[2].new(h,"sphere.royalamethyst.v1")
        q.timings[spec[1]..sz]={ms=(os.clock()-start)*1000,mesh=renderer.sculpted~=nil,error=h:GetAttribute("SphereMeshFallback")}
        table.insert(q.renderers,renderer)
    end
    label("ACTUAL CONTROL SIZE / 94 px",spec[3]-10,425,245,25,12)
end
q.connection=game:GetService("RunService").RenderStepped:Connect(function()
    for _,r in q.renderers do r.quality=q.quality;r.reduceMotion=q.reduced;r:paint(q.angle,q.dragging or false,q.rim or false,false)end
end)
q.destroy=function()q.connection:Disconnect();for _,r in q.renderers do r:destroy()end;gui:Destroy()end
_G.RoyalQA=q
return q.timings
