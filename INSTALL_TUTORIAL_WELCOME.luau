-- Edit only, after syncing default.project.json. Additive and safe to rerun.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(), "Edit only")
assert(game.PlaceId == 127176765363804, "Use the main development place")
local storage = game.ServerStorage
local stages = storage:WaitForChild("ParallaxStages")
for id=1,3 do assert(stages:FindFirstChild("Stage"..id), "Preserve installed Levels 1–3") end
local old = stages:FindFirstChild("Stage4")
if old then
    assert(old:GetAttribute("BuildId") == "PP-TUTORIAL-001" and old:GetAttribute("ParallaxPlaceholder"),
        "Unexpected Stage4: inspect it instead of overwriting")
    return "Welcome island already installed"
end
local module = storage.ParallaxLevelBuilders.WelcomeIsland:Clone()
module.Parent = storage.ParallaxLevelBuilders
local ok, builder = pcall(require, module)
module:Destroy()
assert(ok, builder)
local room = builder.build()
assert(room:GetAttribute("ParallaxPlaceholder") and room.WelcomeTerrace.CanCollide)
assert(not room.GoalPad.CanTouch and not room.GoalPad.CanCollide)
room.Parent = stages
return "Installed temporary welcome island; Levels 1–3 preserved"
