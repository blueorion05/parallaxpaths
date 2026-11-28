local RS=game.ReplicatedStorage
local Notice=require(RS.ParallaxContextNotifications)
local Arrival=require(RS.ParallaxLevelArrival)
local Dock=require(RS.ParallaxHUDDock)
local root=Instance.new('ScreenGui');root.Parent=game.Players.LocalPlayer.PlayerGui
local n=Notice.new(root,function()return false end)
n:dock(20,6,316);n:suppress(false)
n:push('Trace','Dismissal while resizing','information','test',.1)
local position=n.root.Position;local parent=n.root.Parent
for _=1,8 do n:layout(Vector2.new(888,529),false);task.wait(.05);assert(n.root.Position==position and n.root.Parent==parent,'Notice translated during fade')end
local a=Arrival.new(root,function()return false end)
a:dock(8,6,316);a:show({id=3,name='The Celestial Ring'})
local serial=a.serial;a:show({id=3,name='The Celestial Ring'});assert(a.serial==serial,'Duplicate entry')
assert(a.root.Size.Y.Offset==48)
task.wait(.25);local entryPosition=a.root.Position
a:suppress(true);local elapsed=a.elapsed;task.wait(.1);assert(a.elapsed==elapsed,'Suppressed entry lifetime elapsed')
a:suppress(false);task.wait(.1);assert(a.root.Position==entryPosition,'Entry translated')
a:show({id=4,name='The Broken Aqueduct'});assert(a.root:GetAttribute('LevelId')==4 and a.serial>serial)
for _,area in {Vector2.new(888,529),Vector2.new(666,317),Vector2.new(1376,974)}do
    local region=Dock.inventory(area,area.X<800)
    local entry=Dock.find(area,316,48,{region},6);assert(entry)
    local timer=Dock.find(area,112,28,{region,entry},6);assert(timer)
    assert(entry.Y+entry.H<=region.Y and timer.Y+timer.H<=region.Y)
end
local area=Instance.new('Frame');area.Size=UDim2.fromOffset(420,300);area.Parent=root
local occupied=Instance.new('Frame');occupied.Position=UDim2.fromOffset(0,60);occupied.Size=UDim2.new(1,0,0,240);occupied.Parent=area
local model=Instance.new('Model');local human=Instance.new('Humanoid');human.Parent=model
local fake={Character=model,GetAttribute=function()return workspace:GetServerTimeNow()-1 end}
local entry={active=true,setDockAvailable=function(self,v)self.available=v end,dock=function()end}
local notice={queue={},cardHeight=80,suppress=function()end,dock=function()end}
local timer=Dock.new(area,fake,function()return {reserved={occupied},notices=notice,announcement=entry,top=6}end)
task.wait(.2)
assert(timer.Visible and not entry.available,'A constrained entry took the last timer slot')
model:Destroy()
root:Destroy()
return {passed=7,cases={'stationary notice exit across layout calls','duplicate entry suppression','compact entry','paused entry lifetime','stationary entry fade and latest entry','three native inventory exclusion fixtures','timer priority in constrained space'}}
