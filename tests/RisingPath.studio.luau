-- Installed content validation; Edit mode.
assert(not game:GetService("RunService"):IsRunning())
local r=game.ServerStorage.ParallaxStages.Stage2
local module=game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
module.Parent=game.ReplicatedStorage
local levels=require(module)
module:Destroy()
assert(#levels==4 and levels[4].placeholder == true and levels[1].id==1 and levels[2].id==2 and levels[2].available)
assert(levels[2].template==r.Name and not levels[2].puzzle and not levels[2].gravity)
assert(r.StartTerrace.Position.Y+r.StartTerrace.Size.Y/2==0)
assert(r.RisingWall.Position.Z-r.RisingWall.Size.Z/2==4)
assert(r.StartTerrace.Position.Z+r.StartTerrace.Size.Z/2>=4)
assert(r.RisingWall.Position.Y-r.RisingWall.Size.Y/2==0)
assert(r.GoalPad.CFrame.UpVector:Dot(-Vector3.zAxis)>.999)
assert(r.GoalPad.CFrame.LookVector:Dot(-Vector3.yAxis)>.999)
assert(r.GoalPad.Position.Y<r.RisingWall.Size.Y-7)
local solid=0
for _,p in r:GetDescendants() do
    if p:IsA("BasePart") then
        assert(p.Anchored)
        if p.CanCollide then
            solid+=1
            assert(p==r.StartTerrace or p==r.RisingWall,"Decorative obstacle")
        end
    end
end
assert(solid==2 and r.StartTerrace.Size.X>=28 and r.RisingWall.Size.X>=28)
return "PASS: IDs 1/2/3 plus temporary welcome island; continuous L; beginner clearance; portal faces approach with wall-relative up; only two colliders"
