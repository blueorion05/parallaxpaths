-- Synthetic lifecycle interruption regression; real Studio restart tests supplement it.
local H=require(game.ReplicatedStorage.Continuous.HoldPresentation)
local V=require(game.ReplicatedStorage.Continuous.CameraView)
local char=game.Players.LocalPlayer.Character
local camera=workspace.CurrentCamera
local initial={}
local disconnect=H.observeOwner()
for _,p in char:GetDescendants() do if p:IsA("BasePart") then initial[p]=p.LocalTransparencyModifier end end
local function owner()
    return Instance.new("LocalScript"),Instance.new("ScreenGui")
end
local a,gui=owner()
local h=H.new();h:bind(a,gui);h:prepare(char,camera,true);h:update(char,camera,true,-Vector3.yAxis,0)
local visual=h.visual
assert(h:displayed(char)==visual)
-- A new owner must deterministically dispose the previous owner's presentation.
local b,gui2=owner()
local nextHold=H.new();nextHold:bind(b,gui2)
assert(not visual.Parent and not h.visual and h.destroyed)
for p,value in initial do assert(p.LocalTransparencyModifier==value,"Handoff lost appearance") end
nextHold:prepare(char,camera,true);nextHold:update(char,camera,true,-Vector3.yAxis,0)
b.Enabled=false;task.wait()
assert(not nextHold.visual,"Disable left a proxy")
b.Enabled=true
nextHold:prepare(char,camera,true)
gui2:Destroy();task.wait()
assert(not nextHold.visual and nextHold.destroyed,"HUD teardown left a proxy")
-- Named unrelated models must never become camera fade/outline targets.
local unrelated=Instance.new("Folder");unrelated.Name="SphereHoldPresentation";unrelated.Parent=workspace
local model=Instance.new("Model");model.Name="HeldAvatar";model.Parent=unrelated
local part=Instance.new("Part");part.Anchored=true;part.Parent=model
part.CFrame=camera.CFrame
local view=V.new();view:avatarClearance(camera,char)
assert(part.LocalTransparencyModifier==0,"Touched an unrelated named model")
view:clearNearAvatar();unrelated:Destroy()
a:Destroy();b:Destroy();gui:Destroy()
disconnect()
for p,value in initial do assert(p.LocalTransparencyModifier==value,"Teardown lost appearance") end
return "PASS: explicit ownership handoff, disabled owner, HUD teardown, appearance restoration, unrelated named-model isolation"
