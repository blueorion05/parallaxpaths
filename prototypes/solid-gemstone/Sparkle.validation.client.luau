local R=game.ReplicatedStorage
local F=require(R.Review.Foundations)
local Sparkle=require(R.Review.Sparkle)
local h=Instance.new('Frame');h.Size=UDim2.fromOffset(94,94);h.Visible=false;h.Parent=game.Players.LocalPlayer.PlayerGui
local out={checks=0,activity={},geometry={}}
local function check(ok,msg)assert(ok,msg);out.checks+=1 end
for _,id in {'StarterBlue','Amber'}do
 local r=F.new(h,id,3)
 check(r.parts.PermanentStar==nil,'No physical surface sparkle')
 check(r.sparkle.part.Parent==r.view,'Sparkle is outside rotating body')
 if id=='Amber'then check(r.parts.CrystalRibbon:GetAttribute('Triangles')==1376,'Physical orbital star geometry preserved')end
 r.sparkle.mode='full';r.sparkle.start=0;r.sparkle.position=Vector2.new(.43,.24)
 r:paint(CFrame.identity,.425,false);local fixed=r.sparkle.part.CFrame
 for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}do
  for i=0,120 do local cf=CFrame.fromAxisAngle(axis,i*math.pi*2/120);r:paint(cf,.425,false)
   check(r.sparkle.part.CFrame==fixed,'View-relative sparkle ignores all-axis rotation')
   check((r.body:GetPivot().UpVector-cf.UpVector).Magnitude<1e-5,'Immediate shell preserved')
  end
 end
 r:paint(CFrame.Angles(1,2,3),.5,true)
 check(r.sparkle.part.Transparency==1 and r.parts.CurvedReflections.Transparency<1,'Reduced Motion disables pulse, keeps polish')
 out.geometry[id]=r:counts();r:destroy()
end
for _,quality in {3,1}do
 local s=Sparkle.new(h,{seed=1401})
 local positions={};local lastOpacity=0;local biggest=0
 for i=0,180*60 do
  Sparkle.step(s,i/60,quality,false,CFrame.identity)
  local opacity=1-s.part.Transparency
  biggest=math.max(biggest,math.abs(opacity-lastOpacity));lastOpacity=opacity
  if s.position then positions[tostring(s.position)]=true end
 end
 local locations=0;for _ in positions do locations+=1 end
 check(locations>1,'Placement changes between appearances')
 check(biggest<.13,'Smooth opacity transitions')
 out.activity[tostring(quality)]={appearances=s.appearances,locations=locations,maxOpacityStepAt60Hz=biggest}
 Sparkle.destroy(s)
end
check(out.activity['1'].appearances<out.activity['3'].appearances*.6,'Low Effects reduces frequency')
for _,hz in {30,60,144}do
 local s=Sparkle.new(h,{seed=1401});for i=0,60*hz do Sparkle.step(s,i/hz,3,false,CFrame.identity)end
 out.activity[tostring(hz)..'Hz']=s.appearances;Sparkle.destroy(s)
end
check(math.abs(out.activity['30Hz']-out.activity['144Hz'])<=1,'Frame-rate-independent activity')
h:Destroy();return out
