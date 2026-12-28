-- PP-LV07-VISUAL-001. Client observer; no gameplay/controller state changes.
local q={rows={},links={},sequence=0};_G.LV07Visual=q
local Run=game:GetService("RunService")
local R=game.ReplicatedStorage.ParallaxRemotes
local player=game.Players.LocalPlayer
function q.object()
 for _,m in workspace.ParallaxObjectInstances:GetChildren()do if m:GetAttribute("ObjectOwnerId")==player.UserId then return m end end
end
table.insert(q.links,R.State.OnClientEvent:Connect(function(s)q.state=s end))
table.insert(q.links,R.SphereState.OnClientEvent:Connect(function(s)q.sphere=s end))
table.insert(q.links,R.ObjectControl.OnClientEvent:Connect(function(s)q.control=s;q.sequence=math.max(q.sequence,s.sequence or 0)end))
function q.packet(action,yaw)
 local s=assert(q.control);q.sequence+=1
 R.ObjectControl:FireServer({action=action,id=s.id,epoch=s.epoch,sequence=q.sequence,angles={pitch=0,yaw=yaw or 0,roll=0}})
end
function q.turn(yaw)
 local from=q.object():GetAttribute("ObjectYaw");q.packet("Begin",from);task.wait(.12)
 local n=math.max(1,math.ceil(math.abs(yaw-from)/6))
 for i=1,n do q.packet("Update",from+(yaw-from)*i/n);task.wait(.12)end
 q.packet("End",yaw);local deadline=os.clock()+4
 repeat task.wait()until math.abs(q.object():GetAttribute("ObjectYaw")-yaw)<.01 or os.clock()>deadline
 assert(math.abs(q.object():GetAttribute("ObjectYaw")-yaw)<.01,"Physical rotation target not reached")
 task.wait(.15)
end
function q.observe(label)
 local row={label=label,start=os.clock(),samples=0,frames=0,maxPositionError=0,maxAngleError=0,violations={},refs={},yawMin=180,yawMax=-180}
 table.insert(q.rows,row);q.row=row
 local last=-1
 local step="LV07Observe"..#q.rows
 Run:BindToRenderStep(step,Enum.RenderPriority.Last.Value+1,function()
  local elapsed=os.clock()-row.start;row.frames+=1
  if q.state and q.state.stage~=7 then row.interrupted=true;row.duration=elapsed;row.done=true;row.refs=nil;Run:UnbindFromRenderStep(step);return end
  local object=q.object();local room=workspace.ParallaxRooms:FindFirstChild("SharedStage7")
  local craft=object and object:FindFirstChild("CelestialCraft")
  if craft and object:FindFirstChild("PassageFloor")then
   local basis=object.PassageFloor.CFrame*CFrame.new(0,14,0)
   for _,p in craft:GetDescendants()do if p:IsA("BasePart")then
    local localFrame=basis:ToObjectSpace(p.CFrame);local ref=row.refs[p]
    if ref then
     row.maxPositionError=math.max(row.maxPositionError,(localFrame.Position-ref.Position).Magnitude)
     row.maxAngleError=math.max(row.maxAngleError,math.acos(math.clamp((localFrame.RightVector:Dot(ref.RightVector)+localFrame.UpVector:Dot(ref.UpVector)+localFrame.LookVector:Dot(ref.LookVector)-1)/2,-1,1)))
    else row.refs[p]=localFrame end
   end end
   local yaw=object:GetAttribute("ObjectYaw");row.yawMin=math.min(row.yawMin,yaw);row.yawMax=math.max(row.yawMax,yaw)
  end
  if math.floor(elapsed)>last then
   last=math.floor(elapsed);row.samples+=1
   local s={t=elapsed,roomCraft=room and room:FindFirstChild("CelestialCraft")~=nil,objectCraft=craft~=nil,scenery=room and room:FindFirstChild("CelestialScenery")~=nil,shadows=game.Lighting.GlobalShadows}
   if room then s.error=room:GetAttribute("CelestialPresentationError")end
   if object then s.objectError=object:GetAttribute("CelestialPresentationError")end
   if elapsed>3 and(not s.roomCraft or not s.objectCraft or not s.scenery or s.shadows or s.error or s.objectError or row.maxPositionError>.005 or row.maxAngleError>.002)then table.insert(row.violations,s)end
  end
  if elapsed>=65 then row.duration=elapsed;row.done=true;row.refs=nil;Run:UnbindFromRenderStep(step)end
 end)
 return label
end
R.Action:FireServer("Sync")
return q.observe("Entry")
