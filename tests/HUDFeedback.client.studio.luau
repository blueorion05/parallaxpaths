local RS=game.ReplicatedStorage
local Notice=require(RS.ParallaxContextNotifications)
local Kit=require(RS.ParallaxMenuKit)
local Interface=require(RS.ParallaxInterface)
local gui=Instance.new('ScreenGui');gui.Parent=game.Players.LocalPlayer.PlayerGui
local n=Notice.new(gui,function()return true end)
n:suppress(true)
n:push('Level complete','6.04s · +100 IQ','rewards','completion:test',4)
n:clear()
assert(#n.queue==1 and not n.root.Visible)
n:dock(8,46,316);n:suppress(false);n:tick()
assert(n.root.Visible and n.copy.Text:find('IQ') and n.root.AnchorPoint==Vector2.zero)
n:clear();assert(n.current.key=='completion:test')
local modal=Kit.modal(gui,function()return true end,function()end)
modal:open();local closed=false
modal:close(true,function()closed=true end)
assert(closed and not modal.overlay.Visible)
for _,size in {16,24,32}do
 local icon=Interface.icon(gui,'Gem',Color3.new(1,1,1),size,UDim2.new())
 assert(icon:GetAttribute('Artwork')=='PuzzleIQBrain' and not icon:FindFirstChildWhichIsA('ImageLabel',true))
end
gui:Destroy()
return {passed=5,cases={'queued completion survives entry','docked IQ copy','active completion survives entry','immediate close callback','brain legacy alias at small sizes'}}
