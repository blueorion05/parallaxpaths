local F=require(game.ReplicatedStorage.Review.Foundations)
local host=Instance.new('Frame');host.Visible=false;host.Size=UDim2.fromOffset(94,94);host.Parent=game.Players.LocalPlayer.PlayerGui
local result={checks=0,skins={}}
local function check(ok,msg)assert(ok,msg);result.checks+=1 end
for _,id in {'StarterBlue','Amber'}do
 local full,low=F.new(host,id,3),F.new(host,id,1)
 result.skins[id]={full=full:counts(),low=low:counts()}
 check(low:counts().triangles<full:counts().triangles*.6,'Meaningful Low Effects geometry reduction')
 check(full.parts.PermanentStar==nil and low.parts.PermanentStar==nil and full.sparkle~=nil and low.sparkle~=nil,'Surface stars are optical sparkles')
 for _,r in {full,low}do
  for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}do
   for i=0,120 do local cf=CFrame.fromAxisAngle(axis,i*math.pi*2/120);r:paint(cf,i/60,true)
    check((r.body:GetPivot().UpVector-cf.UpVector).Magnitude<1e-5,'Immediate continuous all-axis response')
   end
  end
  for _,p in r.parts do check(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery and not p.CastShadow,'Passive cosmetics');check(p:GetAttribute('Radius')<1.3,'Viewport bound')end
 end
 if id=='Amber'then
  check(full.parts.HoneyDepth~=nil and low.parts.HoneyDepth==nil,'Low Effects removes alpha depth layer')
  full:paint(CFrame.identity,0,true);local c=full.parts.HoneyDepth.Color;full:paint(CFrame.identity,10,true);check(full.parts.HoneyDepth.Color==c,'Reduced Motion stable depth light')
  full:paint(CFrame.identity,15,false);check(full.parts.HoneyDepth.Color~=c,'Full Effects subtle light drift')
 end
 full:destroy();low:destroy()
end
local previous=F.new(host,'StarterBlue',3)
local done=false
F.request(host,'Unsupported',3,previous,function()return true end,function(candidate,err)check(candidate==nil and err~=nil,'Allocation/authoring errors reported');done=true end)
local deadline=os.clock()+5;repeat task.wait()until done or os.clock()>deadline
check(done and previous.viewport.Parent==host,'Previous renderer retained on failure')
local accepted=false
F.request(host,'Amber',3,previous,function()return false end,function()accepted=true end)
task.wait(.2);check(not accepted and previous.viewport.Parent==host,'Stale candidate discarded')
previous:destroy();host:Destroy();return result
