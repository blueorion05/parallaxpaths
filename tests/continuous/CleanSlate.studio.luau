-- Run in the candidate's production server during Studio Play; no player writes.
assert(game:GetService("RunService"):IsStudio())
local Storage = game.ReplicatedStorage
local Runtime = require(game.ServerScriptService.Continuous.Runtime)
local Progress = require(game.ServerScriptService.ParallaxProgression)
local Catalogue = require(Storage.Continuous.OpticalCatalogue)
local Development = require(Storage.Continuous.Development)
assert(#require(Storage.ParallaxLevelRegistry) == 0, "Legacy levels still registered")
for _, profile in {{}, {id=0}, {id=1}, {id=13}, {id=16}, {id=200}} do
    assert(Runtime.physicalLevel(profile) and Runtime.enabled(profile), "Gravity depends on content ID")
end
assert(Runtime.physicalLevel(nil))
local old = {version=2, highestUnlocked=16, stage=16, completed={['1']=true,['12']=true},
    skipped={['15']=true}, rewards={gleams=400, skips=3}, inventory={blue=true}, other="preserved"}
local progress = Progress.read(old)
local furthest, completed = Progress.resolve(progress, {})
assert(furthest == nil and not completed, "Empty content counted as completed")
local merged = Progress.merge(old, progress, {})
assert(merged.highestUnlocked == 16 and merged.completed['12'] and merged.skipped['15'])
assert(merged.rewards == old.rewards and merged.inventory == old.inventory and merged.other == old.other)
local wallet = {skips=3}
assert(not Progress.spendSkip(old, wallet, {}, 0) and wallet.skips == 3)
local player = game.Players:GetPlayers()[1]
local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
assert(root and player.leaderstats.Level.Value == 0, "Development spawn failed")
assert(root:FindFirstChild("ParallaxGravity"), "Missing production gravity assembly")
local room = workspace.ParallaxRooms:FindFirstChild("SharedStage0")
assert(room and room:GetAttribute("ParallaxDevelopmentArea") and not room:FindFirstChild("GoalPad"))
assert(#Catalogue.compile(room, Development.profile) == 0, "Empty content compiled a route")
-- Generic future occlusion must resolve authored geometry without historical IDs.
local fixture = Instance.new("Model")
local function part(name, size, position)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position, p.Anchored, p.Parent = name, size, position, true, fixture
    return p
end
part("Opening", Vector3.new(8,8,0.1), Vector3.zero)
part("Probe", Vector3.one, Vector3.new(0,0,-5))
local deck = Instance.new("Folder"); deck.Name, deck.Parent = "Deck", fixture
local p = part("Support", Vector3.one, Vector3.new(0,-5,0)); p.Parent = deck
local boxes = Instance.new("Folder"); boxes.Name, boxes.Parent = "Occluders", fixture
local profile = {id=200, fov=55, opticalBridges={{route="Deck", probes={"Probe"}, occluders="Occluders", apertures={"Opening"}}}}
local routes = Catalogue.compile(fixture, profile)
assert(#routes == 1 and Catalogue.evaluate(routes[1], profile, CFrame.new(0,0,10)) <= 1)
assert(Catalogue.evaluate(routes[1], profile, CFrame.new(0,0,-10)*CFrame.Angles(0,math.pi,0)) == math.huge)
fixture:Destroy()
return {"zero registered levels", "universal ID-independent gravity", "legacy data preserved",
    "skip rejected without spend", "production development spawn", "reusable geometric occlusion"}
