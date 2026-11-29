-- Client binding contract, not a claim of physical controller/touch hardware QA.
local Navigator=require(game.ReplicatedStorage.ParallaxObjectNavigator)
local player=game.Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="ObjectInputContract";gui.Parent=player.PlayerGui
local holder=Instance.new("Frame");holder.Size=UDim2.fromOffset(100,100);holder.Position=UDim2.fromScale(.4,.5);holder.Parent=gui
local function label(parent,name,text,size,position)
    local p=Instance.new("TextLabel");p.Name=name;p.Text=text;p.Size=size;p.Position=position;p.Parent=parent;return p
end
local sent,closed={},0
local nav=Navigator.new(holder,label,function() return {enabled=true,visible=true,context="QA",profile={radius=80,height=35,yaw=-90}} end,
    function(m)table.insert(sent,m)end,function()closed+=1 end)
local ok,issue=xpcall(function()
    nav:sync({epoch="QA",id="QA",sequence=0,angles={pitch=0,yaw=90,roll=0},axes={yaw={min=-180,max=180}}})
    nav:focus()
    assert(nav.pad and game.GuiService.SelectedObject==nav.grip)
    assert(next(game.ContextActionService:GetBoundActionInfo("ParallaxObjectSphereFocus")))
    nav:begin(Vector2.zero);nav.stick=Vector2.new(-.8,0)
    for _=1,20 do nav:tick(1/60) end
    assert(nav.angles.yaw>90 and nav.angles.pitch==0 and nav.angles.roll==0)
    nav:finish(true)
    assert(sent[#sent].action=="End")
    nav:cancel()
    assert(not nav.pad and game.GuiService.SelectedObject~=nav.grip and closed>0)
    assert(not next(game.ContextActionService:GetBoundActionInfo("ParallaxObjectSphereFocus")))
end,debug.traceback)
gui:Destroy();assert(ok,issue)
return "PASS: selectable golden sphere, actual gamepad focus/action binding, stick-driven rotation and safe focus cleanup"
