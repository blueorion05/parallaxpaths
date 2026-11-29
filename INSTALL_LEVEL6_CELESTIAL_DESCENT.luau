-- Additive Edit-time installation. Never replaces Levels 1–5.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),"Edit only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong place")
local storage=game:GetService("ServerStorage")
local copy=storage.ParallaxLevelBuilders.CelestialDescent:Clone()
copy.Parent=storage.ParallaxLevelBuilders
local ok,room=pcall(function() return require(copy).build() end)
copy:Destroy()
assert(ok,room)
for _,name in {"StartPad","GoalPad","CameraFocus","FallZone","StartIsland","LandingMonolith","TransferPlatform","DestinationFloor","DestinationRoof","RecessBarrier"} do
    assert(room:FindFirstChild(name),"Missing "..name)
end
local registryCopy=game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
registryCopy.Parent=game.ReplicatedStorage
local levels=require(registryCopy)
registryCopy:Destroy()
assert(levels[6] and levels[6].template=="Stage6" and not levels[6].opticalBridges,"Sync registry first")
local old=storage.ParallaxStages:FindFirstChild("Stage6")
if old then
    local archive=storage:FindFirstChild("ParallaxLevel6Backups") or Instance.new("Folder")
    archive.Name,archive.Parent="ParallaxLevel6Backups",storage
    old.Name,old.Parent="Stage6_"..game:GetService("HttpService"):GenerateGUID(false),archive
end
room.Parent=storage.ParallaxStages
return {build=room:GetAttribute("BuildId"),descendants=#room:GetDescendants(),archived=old~=nil}
