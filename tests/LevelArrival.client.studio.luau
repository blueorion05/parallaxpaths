-- Execute on the Studio client during a memory-profile Play session.
assert(game:GetService("RunService"):IsStudio())
local Arrival = require(game.ReplicatedStorage.ParallaxLevelArrival)
local levels = require(game.ReplicatedStorage.ParallaxLevelRegistry)
local parent = game.Players.LocalPlayer.PlayerGui.ParallaxHUD.SafeArea
local reduced = false
local banner = Arrival.new(parent, function() return reduced end)
banner.root.Name = "LevelArrivalReview"
banner:layout(parent.AbsoluteSize, false, 94)
local phases, results = {}, {}
local started
local connection = banner.root:GetAttributeChangedSignal("Phase"):Connect(function()
    if started then phases[banner.root:GetAttribute("Phase")] = os.clock() - started end
end)
local ok, issue = xpcall(function()
    started = os.clock()
    banner:show(levels[1])
    assert(banner.motion.Position.Y.Offset == 44, "Entrance did not start 20px below rest")
    task.wait(0.2)
    assert(banner.root.GroupTransparency > 0 and banner.root.GroupTransparency < 1, "No fade transition")
    task.wait(3.7)
    assert(not banner.root.Visible, "Banner did not exit")
    assert(math.abs(phases.Settle - 0.4) < 0.15)
    assert(math.abs(phases.Display - 0.55) < 0.15)
    assert(math.abs(phases.Exit - 3.3) < 0.15)
    assert(math.abs(phases.Hidden - 3.75) < 0.15)
    table.insert(results, "entrance/settle/display/exit timing")

    started = nil
    banner:show(levels[1]); task.wait(0.1); banner:show(levels[2])
    task.wait(0.2); banner:show(levels[3]); task.wait(0.6)
    assert(banner.title.Text == levels[3].name and banner.root.Visible, "Stale animation replaced current level")
    assert(banner.root:GetAttribute("Phase") == "Display")
    table.insert(results, "rapid replacement cancels stale animation")

    reduced = true
    banner:show(levels[2])
    assert(banner.motion.Position.Y.Offset == 24)
    task.wait(0.2)
    assert(banner.root.GroupTransparency > 0 and banner.root.GroupTransparency < 1)
    assert(banner.motion.Position.Y.Offset == 24, "Reduced motion translated")
    task.wait(3.2)
    assert(banner.motion.Position.Y.Offset == 24, "Reduced-motion exit translated")
    assert(banner.root.GroupTransparency > 0)
    table.insert(results, "reduced motion preserves opacity transitions without translation")

    reduced = false
    banner:show(levels[1]); task.wait(0.1)
    reduced = true; banner:applyMotionPreference(); task.wait(0.1)
    assert(banner.motion.Position.Y.Offset == 24, "Mid-animation preference change retained slide")
    table.insert(results, "mid-animation reduced-motion change")

    local long = table.clone(levels[2])
    long.name = "The Celestial Observatory Beyond the Distant Shimmering Horizon"
    banner:layout(Vector2.new(479, 261), true, 64)
    banner:show(long); task.wait(0.6)
    assert(banner.title.TextBounds.X <= banner.title.AbsoluteSize.X + 1)
    assert(banner.title.TextBounds.Y <= banner.title.AbsoluteSize.Y + 1)
    assert(banner.number.Text == string.format("LEVEL %02d", long.id))
    assert(not banner.root.Active and not banner.root.Selectable)
    for _, node in banner.root:GetDescendants() do assert(not node:IsA("GuiButton"), "Banner intercepts input") end
    banner:suppress(true); assert(not banner.root.Visible)
    banner:suppress(false); assert(banner.root.Visible)
    table.insert(results, "long metadata, narrow layout, passive controls and suppression")
end, debug.traceback)
connection:Disconnect()
banner:cancel(); banner.root:Destroy()
assert(ok, issue)
return {passed = results, timing = phases}
