-- Client-only cosmetic probe. Temporary geometry is removed even after failure.
assert(game:GetService("RunService"):IsStudio())
local RS=game:GetService("ReplicatedStorage")
local folder=Instance.new("Folder");folder.Name="Portal001FXProbe";folder.Parent=workspace
local room=Instance.new("Model");room.Parent=folder
local frame=workspace.CurrentCamera.CFrame*CFrame.new(0,0,-20)*CFrame.Angles(.4,.2,.6)
local model=require(RS.ParallaxGateway).build(room,frame)
local goal=Instance.new("Part");goal.Name="GoalPad";goal.CanCollide=false;goal.Anchored=true;goal.Transparency=1;goal.Parent=room
local prefs={quality=3,reduceMotion=false,volume=0}
local camera=workspace.CurrentCamera
local savedCamera={cf=camera.CFrame,fov=camera.FieldOfView}
local fx=require(RS.ParallaxGatewayEffects).new(prefs,folder)
fx.connection:Disconnect()
local result
local ok,issue=xpcall(function()
    fx:step(.04)
    local state=assert(fx.states[model])
    local before=model.FloatingDiamond.CFrame
    local began=os.clock()
    for _=1,120 do fx:step(.04) end
    local mean=(os.clock()-began)/120*1000
    assert(model.FloatingDiamond.CFrame~=before and state.motes.Enabled)
    fx:complete(goal);fx:step(.04)
    assert(state.burst[2]:FindFirstChildOfClass("Beam").Enabled)
    for _=1,25 do fx:step(.04) end
    assert(not state.burst[2]:FindFirstChildOfClass("Beam").Enabled)
    prefs.reduceMotion=true;fx:step(.04)
    before=model.FloatingDiamond.CFrame;fx:step(.04)
    assert(model.FloatingDiamond.CFrame==before and not state.motes.Enabled)
    for _,v in state.accents do assert(not v.emitter.Enabled and not v.glow.Enabled) end
    prefs.reduceMotion=false;prefs.quality=1;fx:step(.04)
    before=model.FloatingDiamond.CFrame;fx:step(.04)
    assert(model.FloatingDiamond.CFrame==before and not state.motes.Enabled)
    for _,v in state.accents do assert(not v.emitter.Enabled and not v.glow.Enabled) end
    prefs.quality=3
    -- Lens zoom restores cosmetics without extending the existing audio radius.
    local point=model.PrimaryPart.Position
    camera.CFrame=CFrame.lookAt(point+Vector3.new(0,0,195),point)
    camera.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(55/2))*30/195))
    prefs.volume=1;fx:step(.04)
    assert(state.motes.Enabled and state.archLight.Enabled and state.ambience.Volume==0)
    camera.FieldOfView=55;fx:step(.04)
    assert(not state.motes.Enabled and not state.archLight.Enabled)
    model:PivotTo(model:GetPivot()+Vector3.new(1000,0,0));fx:step(.04)
    assert(not state.motes.Enabled and not state.origin.FrameGlow.Enabled and not state.archLight.Enabled)
    for _,v in state.accents do assert(not v.emitter.Enabled and not v.glow.Enabled) end
    assert(not state.ribbons[1][2]:FindFirstChildOfClass("Beam").Enabled)
    result={meanStepMilliseconds=mean,nearAnimation=true,burstExpiry=true,reduceMotion=true,lowQuality=true,distanceCull=true,lensZoom=true,audioRadiusPreserved=true}
end,debug.traceback)
fx:destroy()
assert(#model.PrimaryPart:GetChildren()==1,"FX attachments leaked")
folder:Destroy()
camera.CFrame=savedCamera.cf;camera.FieldOfView=savedCamera.fov
assert(ok,issue)
return result
