-- Presentation fixtures only; real gesture/clear integration is tested separately.
assert(game:GetService("RunService"):IsStudio())
local player = game.Players.LocalPlayer
local previousSelection = game:GetService("GuiService").SelectedObject
local Tutorial = require(game.ReplicatedStorage.ParallaxTutorial)
local Banner = require(game.ReplicatedStorage.ParallaxLevelArrival)
local levels = require(game.ReplicatedStorage.ParallaxLevelRegistry)
local screen = Instance.new("ScreenGui")
screen.Name, screen.ScreenInsets, screen.Parent = "GuidedMessageReview", Enum.ScreenInsets.CoreUISafeInsets, player.PlayerGui
local area = Instance.new("Frame")
area.BackgroundTransparency, area.Size, area.Parent = 1, UDim2.fromOffset(479, 260), screen
local top = Instance.new("ScreenGui")
top.Name, top.Parent = "GuidedMessageReviewTop", player.PlayerGui
local function object(class, parent, name, size, position)
    local node = Instance.new(class)
    node.Name, node.Size, node.Position, node.Parent = name, size, position, parent
    return node
end
local ui = {
    frame = function(p,n,s,pos) return object("Frame",p,n,s,pos) end,
    label = function(p,n,value,s,pos) local t=object("TextLabel",p,n,s,pos);t.Text=value;return t end,
    button = function(p,n,value,s,pos) local b=object("TextButton",p,n,s,pos);b.Text=value;return b end,
    rounded = function() end,
}
local c = {stage=1,character=player.Character,root=player.Character.HumanoidRootPart,
    humanoid=player.Character.Humanoid,epoch="review",up=Vector3.yAxis,width=479,motion=true}
local done = 0
local tour = Tutorial.new(area, top, ui, {}, function() return c end, function() done+=1 end, function() end)
local reduced = false
local banner = Banner.new(area, function() return reduced end, true)
banner:layout(Vector2.new(479,260),true,64)
local results, timing = {}, {}
local began
local connection = banner.root:GetAttributeChangedSignal("Phase"):Connect(function()
    if began then timing[banner.root:GetAttribute("Phase")] = os.clock()-began end
end)
local ok, issue = xpcall(function()
    tour:start(1,true); tour:tick()
    assert(tour.cardShift.Value.X == -12)
    task.wait(.15)
    assert(tour.card.GroupTransparency > 0 and tour.card.GroupTransparency < 1)
    task.wait(.25); tour:tick()
    assert(tour.root:GetAttribute("CardPhase") == "Display")
    assert(tour.copy.TextBounds.Y <= tour.copy.AbsoluteSize.Y+1)
    tour:gesture("horizontal",.1); tour:tick(); task.wait(.4)
    assert(tour.root:GetAttribute("Step") == 2 and tour.heading.Text == "Find the alignment")
    assert(tour.progress[2].BackgroundTransparency < tour.progress[3].BackgroundTransparency)
    tour:finish(true)
    assert(not tour:gestureMode() and not tour.skip.Visible and done==1)
    task.wait(.35); assert(not tour.root.Visible)
    table.insert(results,"tutorial hierarchy, native-logic transition and asynchronous exit")

    c.motion=false; c.stage=2; tour:start(2,true); tour:tick()
    assert(tour.cardShift.Value==Vector3.zero)
    task.wait(.15)
    assert(tour.card.GroupTransparency>0 and tour.card.GroupTransparency<1)
    tour:finish(false); task.wait(.35); assert(tour.cardShift.Value==Vector3.zero)
    c.stage=4; c.gamepad=true; tour:start(4,true); tour:tick()
    assert(game:GetService("GuiService").SelectedObject==tour.next)
    for index=1,6 do
        tour:tick(); task.wait(.02)
        assert(tour.copy.TextBounds.Y<=tour.copy.AbsoluteSize.Y+1,"Narrow menu instruction clipped")
        if index<6 then tour:advance() end
    end
    tour:finish(false); task.wait(.35)
    table.insert(results,"tutorial opacity-only reduced motion and menu-tour gamepad focus")

    began=os.clock(); banner:show(levels[1],{successor=2})
    assert(banner.number.Text=="LEVEL COMPLETE" and banner.title.Text==levels[1].name)
    assert(banner.world.Text=="Continue to Level 02" and not banner.rewardRow.Visible)
    task.wait(3.4)
    assert(not banner.root.Visible)
    assert(math.abs(timing.Settle-.4)<.15 and math.abs(timing.Display-.55)<.15)
    assert(math.abs(timing.Exit-2.85)<.15 and math.abs(timing.Hidden-3.25)<.15)
    table.insert(results,"completion metadata and 0.4/0.15/2.3/0.4 timing")
    began=nil
    reduced=true
    banner:show(levels[2],{gleams=10}) -- UI-only confirmed-amount contract fixture; no reward is awarded.
    task.wait(.2)
    assert(banner.rewardRow.Visible and banner.rewardValue.Text=="+10 Gleams")
    assert(banner.rewardIcon.Artwork.Image==require(game.ReplicatedStorage.ParallaxUIAssets).icons.Gem)
    assert(banner.motion.Position.Y.Offset==24 and banner.root.GroupTransparency>0)
    local long=table.clone(levels[2]);long.name="The Celestial Observatory Beyond the Distant Shimmering Horizon"
    banner:show(long,{message="A new challenge awaits"});task.wait(.6)
    assert(banner.title.TextBounds.X<=banner.title.AbsoluteSize.X+1)
    assert(banner.title.TextBounds.Y<=banner.title.AbsoluteSize.Y+1)
    for _,n in banner.root:GetDescendants() do assert(not n:IsA("GuiButton")) end
    table.insert(results,"confirmed reward icon contract, reduced motion, long title and passive banner")
end,debug.traceback)
connection:Disconnect();banner:cancel();banner.root:Destroy()
game:GetService("GuiService").SelectedObject = previousSelection and previousSelection.Parent and previousSelection or nil
tour:finish(false); area:Destroy();screen:Destroy();top:Destroy()
assert(ok,issue)
return {passed=results,timing=timing}
