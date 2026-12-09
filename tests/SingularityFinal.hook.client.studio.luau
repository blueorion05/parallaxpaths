-- Appended temporarily to ClientMain only in an Ephemeral Studio session.
-- Removed before saving; provides actual navigator/collection access without globals.
do
 local q=Instance.new("BindableFunction");q.Name="SingularityClientQA"
 local motionConnection
 q.OnInvoke=function(action,value)
  local n=gravity.continuousSphere
  if action=="stats"then
   local r=n.renderer;local s=r.sculpted
   return {skin=n.skinId,requested=n.requestedSkin,loading=n.skinLoading,size=tostring(n.grip.AbsoluteSize),loadError=n.grip:GetAttribute("SphereLoadError"),
    enabled=n.getState().enabled,holding=n.start~=nil,frame={n.frame:GetComponents()},target={n.target:GetComponents()},
    tilt=s and s.interior and s.interior.tilt.Magnitude,swirl=s and s.interior and s.interior.swirlPhase,
    quality=r.quality,previewLoading=ops.previewWorker,previewSkin=ops.previewRenderer and ops.previewRenderer.sculpted and ops.previewRenderer.sculpted.id}
  elseif action=="preview"then ops:show("Rewards");ops.previewSphere=value;ops:render(true);return true
  elseif action=="close"then ops:close(true);return true
  elseif action=="quality"then ops:preference("quality",value);return true
  elseif action=="reduced"then ops:preference("reduceMotion",value);return true
  elseif action=="motion"then
   if motionConnection then motionConnection:Disconnect();motionConnection=nil end
   if n.start then n:finish(true)end
   if not value then return true end
   local start=os.clock();local begun=false
   motionConnection=RunService.RenderStepped:Connect(function()
    local t=os.clock()-start
    if t>13 then
     if n.start then n:finish(true)end
     motionConnection:Disconnect();motionConnection=nil;return
    end
    if not begun then begun=n:begin(Vector2.new(.64,0))end
    if begun then
     local a=t<9 and t*4.2 or 37.8+math.sin((t-9)*5)*3
     n:drag(Vector2.new(math.cos(a)*.83,math.sin(a)*.83))
    end
   end)
   return begun or true
  end
  return false
 end
 q.Parent=ReplicatedStorage
end
