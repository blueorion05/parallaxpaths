-- PP-CAMERA-002 presentation contracts. Run in the Level5 exterior.
-- Native wheel/rim/D-pad and full route checks are documented separately.
assert(game:GetService("RunService"):IsStudio())
local View=require(game.ReplicatedStorage.Continuous.CameraView)
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local Framing=require(game.ReplicatedStorage.Continuous.Framing)
local levels=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local p=game.Players.LocalPlayer
local root=p.Character.HumanoidRootPart
local room=workspace.ParallaxRooms["SharedStage"..p.leaderstats.Level.Value]
local frame=root:GetAttribute("ParallaxContinuousFrame") or CFrame.identity
local up=root:GetAttribute("ParallaxContinuousUp")
local v=View.new()
local optical=levels[5]
local canonical,aim=Camera.pose(optical,room.CameraFocus.Position,root.Position,frame)
for _,steps in {20,-20,20,-20} do
    v:adjust(steps,optical)
    local previous=v.value
    for i=1,90 do
        local pose,_,fov=v:pose(optical,canonical,aim,root,room,frame,1/60)
        assert(pose.Position==canonical.Position,"Zoom moved optical origin")
        assert(fov>=Framing.minFov-.001 and fov<=optical.fov+.001,"Lens bounds")
        assert(math.abs(v.value-previous)<=.3,"Zoom discontinuity")
        previous=v.value
    end
end
v.target=1
v:pinch(1,Enum.UserInputState.Begin,optical)
v:pinch(1.2,Enum.UserInputState.Change,optical)
assert(math.abs(v.target-1/1.2)<1e-6,"Pinch uses cumulative scale")
v:pinch(1.2,Enum.UserInputState.End,optical)
assert(v.pinchFrom==nil)
v:pinch(.5,Enum.UserInputState.Change,optical)
assert(math.abs(v.target-1/1.2)<1e-6,"Ended pinch resumed")
v:adjust(20,levels[3])
assert(v.target==Framing.minZoom)
v:adjust(-20,levels[3]);v:adjust(-20,levels[3])
assert(v.target==Framing.maxZoom)
local preferred=v.target
v:resetFraming()
assert(v.target==preferred,"Respawn lost zoom preference")
for _,level in levels do
    local low,high=v:limits(level)
    assert(low==Framing.minZoom and high==Framing.maxZoom,"Per-level zoom scale")
end
assert(root:GetAttribute("ParallaxContinuousUp")==up,"Presentation changed gravity")
local c=workspace.CurrentCamera
local existing=c.CFrame
assert(c.CameraType==Enum.CameraType.Scriptable)
local liveOrigin=c:GetAttribute("ParallaxOpticalOrigin")
if View.optical(levels[p.leaderstats.Level.Value] or {}) then
    assert((existing.Position-liveOrigin).Magnitude<.001,"Live optical origin mismatch")
end
return "PASS: lens bounds and smoothing, fixed optical origin, dolly bounds, pinch cumulative scale/end, no gravity mutation"
