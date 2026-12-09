-- Local review checks; production motion module is reused without edits.
local root=game.ReplicatedStorage.SingularityIdentityReview
local Renderer=require(root.Renderer)
local results={checks=0,traces={}}
local function check(ok,message)assert(ok,message);results.checks+=1 end
local function close(a,b)
 return (a.RightVector-b.RightVector).Magnitude<2e-5 and (a.UpVector-b.UpVector).Magnitude<2e-5 and (a.Position-b.Position).Magnitude<2e-5
end
local host=Instance.new("Frame");host.Visible=false;host.Size=UDim2.fromOffset(84,84);host.Parent=game.Players.LocalPlayer.PlayerGui
for _,hz in {30,60,144}do
 local r=Renderer.new(host);r:paint(CFrame.identity,0)
 local maximum=0
 for i=1,hz*16 do
  local t=i/hz
  local cf=CFrame.fromAxisAngle(Vector3.xAxis,t*8)*CFrame.fromAxisAngle(Vector3.yAxis,math.sin(t*3)*3)*CFrame.fromAxisAngle(Vector3.zAxis,-t*5)
  r:paint(cf,t)
  check(close(r.layers.Body:GetPivot(),cf),"Immediate body response")
  check(close(r.layers.Orbit:GetPivot(),cf*r.orbitOffset),"Ring follows shell plus bounded independent offset")
  check(r.motion.tilt.Magnitude<.60,"All-axis rotation remains bounded")
  maximum=math.max(maximum,r.motion.tilt.Magnitude)
 end
 local held=r.motion.shell
 for i=1,hz*4 do r:paint(held,16+i/hz)end
 check(r.motion.tilt.Magnitude<1e-6,"Upright recovery while shell is held")
 local recovered=r.motion.tilt.Magnitude
 check(r.motion.shell==held,"Cosmetics preserve supplied gameplay rotation")
 local relative=r.parts.LavenderOrbitAndBezel.CFrame:ToObjectSpace(r.parts.AttachedBlackHoleOrnament.CFrame)
 local phases={r.swirlPhase,r.orbitPhase,r.starPhase,r.motion.phase}
 r.reduced=true
 for i=1,hz do
  local cf=CFrame.fromAxisAngle(Vector3.yAxis,i*5/hz)
  r:paint(cf,20+i/hz)
  check(close(r.layers.Body:GetPivot(),cf),"Reduced Motion retains immediate controls")
  check(close(r.parts.LavenderOrbitAndBezel.CFrame:ToObjectSpace(r.parts.AttachedBlackHoleOrnament.CFrame),relative),"Ornament stays attached during rotation")
 end
 check(r.motion.tilt.Magnitude==0,"Reduced Motion restores natural orientation")
 check(r.swirlPhase==phases[1] and r.orbitPhase==phases[2] and r.starPhase==phases[3] and r.motion.phase==phases[4],"Reduced Motion freezes ambient phases")
 r.reduced=false;r.quality=1
 for i=1,hz do r:paint(CFrame.fromAxisAngle(Vector3.xAxis,i*3/hz),21+i/hz)end
 check(r.swirlPhase==phases[1] and r.orbitPhase==phases[2] and r.starPhase==phases[3] and r.motion.phase==phases[4],"Low Effects freezes ambient phases")
 r.quality=3
 for i=1,hz do r:paint(CFrame.identity,22+i/hz)end
 check(r.swirlPhase~=phases[1] and r.orbitPhase~=phases[2],"Normal idle advances swirl and orbit")
 for _,p in r.parts do
  check(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow,"Passive geometry")
  if p:GetAttribute("Frame")=="Interior"or p:GetAttribute("Frame")=="Stars"or p:GetAttribute("Frame")=="Energy"then check(p:GetAttribute("AuthoredRadius")<.945,"Interior containment")end
 end
 results.traces[tostring(hz)]={hz=hz,maxTilt=maximum,heldRecovery=recovered,geometry=r:counts()}
 r:destroy()
end
host:Destroy()
return results
