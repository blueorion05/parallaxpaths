-- Isolated cosmetic copy. No player settings or gameplay writes.
assert(game:GetService("RunService"):IsStudio())
local V=require(game.ReplicatedStorage.ParallaxHazardVisuals)
local D=require(game.ReplicatedStorage.ParallaxVisualDistance)
local camera=workspace.CurrentCamera
local saved={cf=camera.CFrame,fov=camera.FieldOfView}
local folder=Instance.new("Folder");folder.Name="HazardVisualQA";folder.Parent=workspace
local room=Instance.new("Model");room.Parent=folder
local group=Instance.new("Folder");group.Name="HazardVisuals";group.Parent=room
local model=workspace.ParallaxRooms.SharedStage9.HazardVisuals.CorruptedStrip1:Clone();model.Parent=group
model:PivotTo(camera.CFrame*CFrame.new(0,0,-20))
local prefs={quality=2,reduceMotion=false}
local fx=V.new(prefs,folder);fx.connection:Disconnect()
local result
local ok,issue=xpcall(function()
    camera.FieldOfView=55;fx:step(.2)
    local s=assert(fx.states[model]);assert(s.light.Enabled and s.embers.Enabled and s.embers.Rate==6)
    for _,p in model:GetDescendants() do if p:IsA("BasePart") then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery) end end
    prefs.reduceMotion=true;fx:step(.2)
    assert(not s.embers.Enabled and s.light.Enabled and model.PrimaryPart.Material==Enum.Material.Neon)
    prefs.reduceMotion=false;prefs.quality=1;fx:step(.2)
    assert(not s.light.Enabled and not s.embers.Enabled and model.PrimaryPart.Transparency==0)
    prefs.quality=3;fx:step(.2);assert(s.embers.Enabled and s.embers.Rate==8)
    local position=s.anchor.Position
    camera.CFrame=CFrame.lookAt(position+Vector3.new(0,0,195),position);camera.FieldOfView=55;fx:step(.2)
    assert(not s.light.Enabled and not s.embers.Enabled)
    camera.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(55/2))*30/195));fx:step(.2)
    assert(math.abs(D.fromCamera(camera,position)-30)<.001 and s.light.Enabled and s.embers.Enabled)
    camera.FieldOfView=70;assert(math.abs(D.fromCamera(camera,position)-195)<.001)
    group.Parent=nil;fx:step(.6);assert(not next(fx.states));group:Destroy()
    result={near=true,lowQuality=true,reduceMotion=true,staticDangerRetained=true,distanceCull=true,lensZoom=true,removedRoomCleaned=true}
end,debug.traceback)
fx:destroy();folder:Destroy();camera.CFrame=saved.cf;camera.FieldOfView=saved.fov
assert(ok,issue);return result
