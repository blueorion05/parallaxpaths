-- Edit only, after syncing the matching Rojo project. Never rebuild level geometry.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local storage=game:GetService("ServerStorage")
local templates=storage:WaitForChild("ParallaxStages")
local backup=storage:FindFirstChild("ParallaxBeforePortal001")
if not backup then
    backup=Instance.new("Folder");backup.Name="ParallaxBeforePortal001"
    for _,level in require(game.ReplicatedStorage.ParallaxLevelRegistry) do
        if level.available then templates[level.template]:Clone().Parent=backup end
    end
    backup.Parent=storage
end
-- Fresh require supports repeated Edit-mode installation after source changes.
local module=game.ReplicatedStorage.ParallaxGateway:Clone();module.Parent=game.ReplicatedStorage
local Gateway=require(module)
for _,level in require(game.ReplicatedStorage.ParallaxLevelRegistry) do
    if level.available then
        local room=templates[level.template]
        local goal=room.GoalPad;local cf,size=goal.CFrame,goal.Size
        Gateway.install(room)
        assert(goal.CFrame==cf and goal.Size==size and goal.CanTouch,"Goal contract changed")
        task.wait()
    end
end
module:Destroy()
return "Registered catalogue updated; goal triggers preserved. Not published."
