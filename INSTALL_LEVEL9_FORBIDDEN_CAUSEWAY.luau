assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),"Edit only")
assert(game.PlaceId==127176765363804 or game.PlaceId==0,"Wrong place")
local storage=game.ServerStorage
assert(not storage.ParallaxStages:FindFirstChild("Stage9"),"Stage9 already exists; preserve authored geometry")
local copy=storage.ParallaxLevelBuilders.ForbiddenCauseway:Clone();copy.Parent=storage.ParallaxLevelBuilders
local ok,room=pcall(function() return require(copy).build() end);copy:Destroy();assert(ok,room)
for _,name in {"StartPad","GoalPad","CameraFocus","FallZone","CausewayFloor","SidewaysWall","NearFragment","FarFragment","DestinationFloor","ParallaxGateway"} do assert(room:FindFirstChild(name),name) end
assert(#require(game.ServerScriptService.ParallaxHazardService).compile(room)==4)
room.Parent=storage.ParallaxStages
return {build=room:GetAttribute("BuildId"),descendants=#room:GetDescendants()}
