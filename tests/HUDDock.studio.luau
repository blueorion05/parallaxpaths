local Dock=require(game.ReplicatedStorage.ParallaxHUDDock)
local function overlap(a,b)return a.X<b.X+b.W and b.X<a.X+a.W and a.Y<b.Y+b.H and b.Y<a.Y+a.H end
for _,area in {Vector2.new(1100,700),Vector2.new(568,250),Vector2.new(749,381),Vector2.new(1376,932)}do
 local reserved={{X=area.X-126,Y=6,W=120,H=44},{X=6,Y=6,W=200,H=48}}
 local timer=Dock.find(area,132,32,reserved,6);assert(timer)
 for _,r in reserved do assert(not overlap(timer,r))end
 table.insert(reserved,timer)
 local toast=Dock.find(area,math.min(316,area.X-16),80,reserved,6)
 if toast then for _,r in reserved do assert(not overlap(toast,r))end end
end
assert(not Dock.find(Vector2.new(568,250),316,80,{{X=0,Y=0,W=568,H=250}},6))
return {passed=5,cases='desktop, small phone, phone, tablet, occupied-region queue'}
