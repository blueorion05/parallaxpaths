-- Ephemeral memory-only Play Client QA; never mapped into the saved game.
local R=game.ReplicatedStorage
local Renderer=require(R.Continuous.Renderer)
local Toon=require(R.Continuous.ToonSphere)
local Catalogue=require(R.ParallaxSphereCatalogue)
local Assets=require(R.ParallaxUIAssets)
local Hit=require(R.ParallaxGravityNavigator)
local Http=game:GetService("HttpService")
local player=game.Players.LocalPlayer
local previous=player.PlayerGui:FindFirstChild("SphereCollectionQA")
if previous then previous:Destroy()end
local gui=Instance.new("ScreenGui");gui.Name="SphereCollectionQA";gui.IgnoreGuiInset=true;gui.DisplayOrder=999;gui.Parent=player.PlayerGui
gui:SetAttribute("Page",1);gui:SetAttribute("Angle",0);gui:SetAttribute("Quality",3);gui:SetAttribute("Reduced",false)
local bg=Instance.new("Frame");bg.Name="Gallery";bg.Size=UDim2.fromScale(1,1);bg.BackgroundColor3=Color3.fromRGB(28,32,52);bg.Parent=gui
local renderers={};local checks={};local timings={};local frameTimes={};local framePaint={}
local function check(name,ok)assert(ok,name);table.insert(checks,name)end
local function text(parent,name,value,size,pos)
    local t=Instance.new("TextLabel");t.Name=name;t.Size=size;t.Position=pos;t.BackgroundTransparency=1
    t.Text=value;t.TextColor3=Color3.new(1,1,1);t.TextSize=14;t.Parent=parent;return t
end
local function build()
    for _,renderer in renderers do renderer:destroy()end table.clear(renderers)
    bg:ClearAllChildren()
    local page=gui:GetAttribute("Page");local started=os.clock()
    for index=1,6 do
        local item=Catalogue.items[(page-1)*6+index]
        local cell=Instance.new("Frame");cell.Name=item.art;cell.Size=UDim2.new(1/3,-6,.5,-6)
        cell.Position=UDim2.new(((index-1)%3)/3,3,math.floor((index-1)/3)/2,3);cell.BackgroundColor3=Color3.fromRGB(49,48,80);cell.Parent=bg
        text(cell,"Name",item.name,UDim2.new(1,0,0,30),UDim2.fromOffset(0,0))
        for _,spec in {{"Large",176,0,36},{"Gameplay94",94,176,30}}do
            local host=Instance.new("Frame");host.Name=spec[1];host.Size=UDim2.fromOffset(spec[2],spec[2]);host.Position=UDim2.fromOffset(spec[3],spec[4]);host.BackgroundTransparency=1;host.Parent=cell
            local renderer=Renderer.new(host,item.key)
            check(item.name..spec[1].." custom mesh",renderer.sculpted~=nil)
            local shine=renderer.sculpted.parts.ViewReflection
            check(item.name.." view reflection",shine~=nil)
            local before=shine.CFrame
            renderer:paint(CFrame.Angles(.2,.7,.1),false,false,false)
            check(item.name.." independent reflection",shine.CFrame==before)
            for _,p in renderer.sculpted.parts do check(item.name.." nonphysical "..p.Name,not p.CanCollide and not p.CanTouch and not p.CanQuery)end
            table.insert(renderers,renderer)
        end
        local art=Instance.new("ImageLabel");art.Name="OfficialReference";art.Size=UDim2.fromOffset(94,94);art.Position=UDim2.fromOffset(176,124);art.BackgroundTransparency=1;art.Image=Assets.spheres[item.art];art.Parent=cell
        task.wait()
    end
    table.insert(timings,{page=page,seconds=os.clock()-started,stats=Toon.stats()})
    gui:SetAttribute("Checks",#checks);gui:SetAttribute("Builds",Http:JSONEncode(timings))
end
local rebuilding=false
gui:GetAttributeChangedSignal("Page"):Connect(function()if rebuilding then return end rebuilding=true;build();rebuilding=false end)
build()
for _,item in Catalogue.items do
    check(item.key.." inward circular",Hit.classify(Vector2.new(.60,0),false)=="Rim")
    check(item.key.." touch inward",Hit.classify(Vector2.new(.55,0),true)=="Rim")
end
local loadResults={};local ids={}for _,id in Assets.spheres do table.insert(ids,id)end
game:GetService("ContentProvider"):PreloadAsync(ids,function(id,status)loadResults[id]=tostring(status)end)
task.wait(1)
for _,id in ids do loadResults[id]=tostring(game.ContentProvider:GetAssetFetchStatus(id))end
gui:SetAttribute("ImageFetch",Http:JSONEncode(loadResults))
local connection
connection=game:GetService("RunService").RenderStepped:Connect(function(dt)
    local start=os.clock();local a=gui:GetAttribute("Angle")
    local frame=({CFrame.identity,CFrame.Angles(.35,.75,.1),CFrame.Angles(-.4,-.85,-.2)})[a+1]
    for _,renderer in renderers do
        renderer.quality=gui:GetAttribute("Quality");renderer.reduceMotion=gui:GetAttribute("Reduced")
        renderer:paint(frame,false,false,false)
    end
    gui:SetAttribute("LastPaintMs",(os.clock()-start)*1000)
    if #frameTimes<240 and #renderers==12 and not rebuilding then table.insert(frameTimes,dt*1000);table.insert(framePaint,(os.clock()-start)*1000)
    elseif #frameTimes>=240 and not gui:GetAttribute("Performance")then
        table.sort(frameTimes);table.sort(framePaint)
        gui:SetAttribute("Performance",Http:JSONEncode({frameMedianMs=frameTimes[120],frameP95Ms=frameTimes[228],paintMedianMs=framePaint[120],paintP95Ms=framePaint[228],renderers=#renderers}))
    end
end)
gui.Destroying:Connect(function()connection:Disconnect();for _,renderer in renderers do renderer:destroy()end end)
return {checks=#checks,images=loadResults,builds=timings}
