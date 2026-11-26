-- Run in Edit after synchronizing default.project.json. Existing Stage3 is archived.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(), "Edit mode only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong development destination")
local storage=game:GetService("ServerStorage")
local copy=storage.ParallaxLevelBuilders.CelestialRing:Clone()
copy.Parent=storage.ParallaxLevelBuilders
local ok,result=pcall(function() return require(copy).build() end)
copy:Destroy()
assert(ok,result)
for _,name in {"StartPad","GoalPad","CameraFocus","FallZone","BottomSurface","RightSurface","TopSurface","LeftSurface"} do
    assert(result:FindFirstChild(name),"Missing "..name)
end
assert(result.GoalPad.CFrame.UpVector:Dot(-Vector3.xAxis)>.999,"Portal must stand on the wall")
local templates=storage.ParallaxStages
local old=templates:FindFirstChild("Stage3")
if old then
    local archive=storage:FindFirstChild("ParallaxLevel3Backups") or Instance.new("Folder")
    archive.Name,archive.Parent="ParallaxLevel3Backups",storage
    old.Name,old.Parent="Stage3_"..game:GetService("HttpService"):GenerateGUID(false),archive
end
result.Parent=templates
return {build=result:GetAttribute("BuildId"),descendants=#result:GetDescendants(),archived=old~=nil}
