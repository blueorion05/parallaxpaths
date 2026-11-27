-- Run in Edit after sync. Preserve the replaced template in ServerStorage.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),"Edit only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong development place")
local storage=game:GetService("ServerStorage")
local copy=storage.ParallaxLevelBuilders.BrokenAqueduct:Clone()
copy.Parent=storage.ParallaxLevelBuilders
local ok,result=pcall(function() return require(copy).build() end)
copy:Destroy()
assert(ok,result)
for _,name in {"StartPad","GoalPad","CameraFocus","FallZone","TowerWall","AqueductRoute","StartTerrace","FirstWalkway","SecondWalkway","DestinationTerrace"} do
    assert(result:FindFirstChild(name),"Missing "..name)
end
local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
assert(result.GoalPad.CFrame.UpVector:Dot(basis:VectorToWorldSpace(-Vector3.zAxis))>.999,"Portal orientation")
local templates=storage.ParallaxStages
local old=templates:FindFirstChild("Stage4")
if old then
    local archive=storage:FindFirstChild("ParallaxLevel4Backups") or Instance.new("Folder")
    archive.Name,archive.Parent="ParallaxLevel4Backups",storage
    old.Name,old.Parent="Stage4_"..game:GetService("HttpService"):GenerateGUID(false),archive
end
result.Parent=templates
return {build=result:GetAttribute("BuildId"),descendants=#result:GetDescendants(),archived=old~=nil}
