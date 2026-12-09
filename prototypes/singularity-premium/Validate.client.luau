-- Checks unapproved variants without touching the production renderer or controls.
local R=game.ReplicatedStorage.SingularityReview
local Renderer=require(R.Renderer)
local result={checks=0,variants={}}
local function check(ok,message)assert(ok,message);result.checks+=1 end
local host=Instance.new("Frame");host.Size=UDim2.fromOffset(84,84);host.Visible=false;host.Parent=game.Players.LocalPlayer.PlayerGui
for _,id in {"A","B","C"}do
 local r=Renderer.new(host,id)
 local initial=CFrame.identity
 r:paint(initial,0)
 local maxTilt=0
 for i=1,1200 do
  local t=i/60
  local frame=CFrame.fromAxisAngle(Vector3.xAxis,t*8)*CFrame.fromAxisAngle(Vector3.yAxis,math.sin(t*3)*3)*CFrame.fromAxisAngle(Vector3.zAxis,-t*5)
  r:paint(frame,t)
  local rendered=r.layers.Body:GetPivot()
  check((rendered.RightVector-frame.RightVector).Magnitude<1e-5 and (rendered.UpVector-frame.UpVector).Magnitude<1e-5,"Immediate shell response")
  maxTilt=math.max(maxTilt,r.motion.tilt.Magnitude)
  check(r.motion.tilt.Magnitude<.60,"Bounded multi-axis interior motion")
 end
 local held=r.motion.shell
 for i=1201,1440 do r:paint(held,i/60)end
 check(r.motion.tilt.Magnitude<1e-6,"Upright recovery with a held shell")
 check(r.motion.shell==held,"Gameplay frame preserved")
 r.reduced=true;r:paint(CFrame.Angles(2,1,3),25)
 local frozen=r.layers.Interior:GetPivot()
 for i=1,90 do r:paint(CFrame.Angles(i/10,1,2),25+i/60);check(r.layers.Interior:GetPivot()==frozen,"Reduced Motion interior remains static")end
 r.reduced=false;r.quality=1
 local phase=r.motion.phase
 for i=1,90 do r:paint(CFrame.fromAxisAngle(Vector3.yAxis,i/20),27+i/60)end
 check(r.motion.phase==phase,"Low Effects freezes ambient motion")
 for _,p in r.parts do
  check(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow,"Passive cosmetic geometry")
  local policy=p:GetAttribute("Frame")
  if policy=="Interior"or policy=="InteriorDust"then check(p:GetAttribute("AuthoredRadius")<.93,"All galaxy contents remain inside glass")end
  local appearance=p:FindFirstChildWhichIsA("SurfaceAppearance")
  if appearance then check(appearance.AlphaMode==Enum.AlphaMode.Transparency,"Texture alpha preserved")end
 end
 result.variants[id]={geometry=r:counts(),maxTilt=maxTilt,clearance=.965-r:counts().maxInteriorRadius}
 r:destroy()
end
host:Destroy()
return result
