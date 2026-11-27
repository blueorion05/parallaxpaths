-- Run after synchronizing the matching source, in Edit on the development place.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),"Edit only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong place")
local storage=game:GetService("ServerStorage")
local copy=storage.ParallaxLevelBuilders.SealedObservatory:Clone()
copy.Parent=storage.ParallaxLevelBuilders
local ok,room=pcall(function() return require(copy).build() end)
copy:Destroy()
assert(ok,room)
for _,name in {"StartPad","GoalPad","CameraFocus","FallZone","ApproachRoute","PassageBarrier","RoofCore","FloorCore"} do
    assert(room:FindFirstChild(name),"Missing "..name)
end
local registryCopy=game.ReplicatedStorage.ParallaxLevelRegistry:Clone()
registryCopy.Parent=game.ReplicatedStorage
local levels=require(registryCopy)
registryCopy:Destroy()
assert(levels[5] and levels[5].template=="Stage5","Sync registry first")
require(game.ServerScriptService.ParallaxPuzzleRules).bridgeViews(room,levels[5])
local old=storage.ParallaxStages:FindFirstChild("Stage5")
if old then
    local archive=storage:FindFirstChild("ParallaxLevel5Backups") or Instance.new("Folder")
    archive.Name,archive.Parent="ParallaxLevel5Backups",storage
    old.Name,old.Parent="Stage5_"..game:GetService("HttpService"):GenerateGUID(false),archive
end
room.Parent=storage.ParallaxStages
return {build=room:GetAttribute("BuildId"),descendants=#room:GetDescendants(),archived=old~=nil}
