-- Installed content and clearance checks, no gameplay mutations.
assert(not game:GetService("RunService"):IsRunning())
local m=game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
m.Parent=game.ReplicatedStorage
local levels=require(m);m:Destroy()
assert(#levels==4 and levels[4].placeholder == true and levels[3].id==3 and levels[3].available)
assert(levels[2].id==2 and levels[3].template=="Stage3")
assert(not levels[3].puzzle and not levels[3].gravity)
local r=game.ServerStorage.ParallaxStages.Stage3
assert(r:GetAttribute("BuildId")=="PP-LV03-BUILD-002")
local solid=0
for _,p in r:GetDescendants() do
    if p:IsA("BasePart") then
        assert(p.Anchored)
        if p.CanCollide then
            solid+=1
            assert(p.Name:match("Surface$"),"Decorative obstacle")
        end
        assert(p:GetAttribute("RequiredView")==nil,"Unexpected private bridge")
    end
end
assert(solid==4)
assert(r.BottomSurface.Position.Y+r.BottomSurface.Size.Y/2==0)
assert(r.TopSurface.Position.Y-r.TopSurface.Size.Y/2==48)
assert(r.RightSurface.Position.X-r.RightSurface.Size.X/2==26)
assert(r.LeftSurface.Position.X+r.LeftSurface.Size.X/2==-26)
assert(r.RightSurface.Size.Y==48 and r.LeftSurface.Size.Y==48)
for _,name in {"BottomSurface","RightSurface","TopSurface","LeftSurface"} do
    assert(r[name].Size.Z==28)
end
assert(r.StartPad.Position.Y<1 and math.abs(r.StartPad.Position.Z)<1)
assert(r.GoalPad.CFrame.UpVector:Dot(-Vector3.xAxis)>.999)
assert(r.GoalPad.CFrame.LookVector:Dot(-Vector3.yAxis)>.999)
assert(r.GoalPad.Position.Y>15 and r.GoalPad.Position.Y<38)
-- Entire avatar landing footprint remains deep inside the right-face depth.
assert(math.abs(r.StartPad.Position.Z)+4<14)
assert(math.abs(r.GoalPad.Position.Z)+7<14)
for _,name in {"Bottom","Right","Top","Left"} do
    local p=r.CelestialRuins[name.."AzurePath"]
    assert(p and p.Size.Z==20 and not p.CanCollide)
end
local ornaments=0
for _,p in r.CelestialRuins:GetChildren() do
    if p.Name=="GoldenCornerOrnament" then ornaments+=1 end
end
assert(ornaments==8)
return "PASS: Levels 1–3 plus temporary welcome island; four connected deep faces; continuous azure lane; eight corner ornaments; roll-oriented portal; four colliders only"
