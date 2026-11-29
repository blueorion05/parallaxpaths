assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),"Edit only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong place")
local storage=game.ServerStorage
local copy=storage.ParallaxLevelBuilders.TurningGate:Clone();copy.Parent=storage.ParallaxLevelBuilders
local ok,room=pcall(function() return require(copy).build() end);copy:Destroy();assert(ok,room)
for _,name in {"StartPad","GoalPad","CameraFocus","FallZone","TurningMonument","ObjectPedestal","DestinationFloor"} do assert(room:FindFirstChild(name),name) end
assert(not room:FindFirstChild("DestinationRoof") and not room:FindFirstChild("PortalBaffle"),"Destination must be open")
local c=game.ReplicatedStorage.ParallaxLevelRegistry:Clone();c.Parent=game.ReplicatedStorage
local registry=require(c);c:Destroy();assert(registry[7] and registry[7].template=="Stage7" and #registry[7].objects==1)
local old=storage.ParallaxStages:FindFirstChild("Stage7")
if old then
    local archive=storage:FindFirstChild("ParallaxLevel7Backups") or Instance.new("Folder")
    archive.Name,archive.Parent="ParallaxLevel7Backups",storage
    old.Name,old.Parent="Stage7_"..game.HttpService:GenerateGUID(false),archive
end
room.Parent=storage.ParallaxStages
return {build=room:GetAttribute("BuildId"),descendants=#room:GetDescendants(),objects=#registry[7].objects}
