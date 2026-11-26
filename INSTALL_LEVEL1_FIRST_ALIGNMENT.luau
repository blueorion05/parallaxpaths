-- Run in Edit after synchronizing default.project.json. Replacements are archived.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(), "Edit mode only")
local storage = game:GetService("ServerStorage")
-- Fresh clones avoid Edit-mode require caches after a source synchronization.
local function fresh(module)
    local copy = module:Clone()
    copy.Parent = module.Parent
    local ok, value = pcall(require, copy)
    copy:Destroy()
    assert(ok, value)
    return value
end
local replacement = fresh(storage.ParallaxLevelBuilders.FirstAlignment).build()
local level = fresh(game.ReplicatedStorage.ParallaxLevelRegistry)[1]
require(game.ServerScriptService.ParallaxPuzzleRules).compile(replacement, level.puzzle)
require(game.ReplicatedStorage.Continuous.OpticalCatalogue).compile(replacement, level)
local templates = storage:FindFirstChild("ParallaxStages") or Instance.new("Folder")
templates.Name, templates.Parent = "ParallaxStages", storage
local old = templates:FindFirstChild("Stage1")
if old then
    local archive = storage:FindFirstChild("ParallaxLevel1Backups") or Instance.new("Folder")
    archive.Name, archive.Parent = "ParallaxLevel1Backups", storage
    old.Name, old.Parent = "Stage1_"..game:GetService("HttpService"):GenerateGUID(false), archive
end
replacement.Parent = templates
return {build=replacement:GetAttribute("BuildId"), parts=#replacement:GetDescendants(), archived=old~=nil}
