-- PP-LIGHTING-001. Play Client, isolated Studio session. No profiles or mechanics changed.
assert(game:GetService("RunService"):IsStudio())
local Standard=require(game.ReplicatedStorage.ParallaxLightingStandard)
local Lighting=game.Lighting
Standard.start();Standard.start()
Lighting.GlobalShadows=true
Lighting.Ambient=Color3.new(0,0,0)
task.wait()
assert(not Lighting.GlobalShadows and Lighting.Ambient==Standard.values.Ambient)
local P=require(game.ReplicatedStorage.ParallaxPresentation)
local p=setmetatable({},P)
local levels=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local ok,issue=xpcall(function()
    for cycle=1,10 do
        for _,id in {1,2,3,5,9,0}do
            p:applyEnvironment(id>0 and levels[id].environment or nil)
            assert(not Lighting.GlobalShadows and Lighting.Ambient==Standard.values.Ambient)
            assert(Lighting.OutdoorAmbient==Lighting.Ambient)
        end
    end
end,debug.traceback)
p:applyEnvironment(nil)
assert(ok,issue)
return {cycles=10,transitions=60,shadowWriteRejected=true,ambientWriteRejected=true}
