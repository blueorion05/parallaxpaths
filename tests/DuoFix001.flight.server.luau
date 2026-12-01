-- Staged starting poses/orientations followed by production physics.
-- No route/checkpoint/proof writes. Directional coverage requires measured travel.
local P=game.Players;local a,b=P.Player1,P.Player2
local probe=game.ServerStorage.ParallaxDuo002Test;local extra=game.ServerStorage.ParallaxDuo003Test
local rpc=game.ReplicatedStorage.ParallaxDuo002Client;local Course=require(game.ReplicatedStorage.ParallaxDuoCourse)
local spawns=0;b.CharacterAdded:Connect(function()spawns+=1 end)
local flight=Instance.new("BindableFunction");flight.Name="DuoFix001Flight"
local function call(p,action,value)return rpc:InvokeClient(p,action,value)end
local function frameFor(direction)
 local up=-direction.Unit;local forward=-Vector3.zAxis
 if math.abs(up:Dot(forward))>.9 then forward=Vector3.xAxis end
 forward=(forward-up*forward:Dot(up)).Unit
 return CFrame.lookAt(Vector3.zero,forward,up)
end
flight.OnInvoke=function(direction,options)
 options=options or {};direction=direction.Unit
 local before=probe:Invoke("snapshot");local original=before.members.Player2;assert(original,"No session")
 local root=b.Character.HumanoidRootPart;local character=b.Character
 local targetFrame=frameFor(direction)
 if not options.staged then
  local readyAt=os.clock()+4;local accepted
  repeat accepted=call(a,"rotate",targetFrame);if not accepted then task.wait(.15)end until accepted or os.clock()>readyAt
  assert(accepted,"Sphere rotation rejected")
  local deadline=os.clock()+4
  repeat task.wait(.06)until not probe:Invoke("snapshot").players.Player2.holding or os.clock()>deadline
  assert(not probe:Invoke("snapshot").players.Player2.holding,"Sphere did not release")
  task.wait(.3)
 end
 local pos=options.position or Vector3.new(direction.X>.1 and 1212 or direction.X<-.1 and -12 or 600,
  direction.Y>.1 and 50 or direction.Y<-.1 and -18 or 35,direction.Z>.1 and 40 or direction.Z<-.1 and -40 or 40)
 -- Establish a clear exterior sample first. A single teleport from a checkpoint
 -- to below the route would otherwise sweep through a real hazard during setup.
 local localNow=root.Position-Course.ORIGIN
 probe:Invoke("pose",{player=b.Name,pose=CFrame.new(Course.ORIGIN+Vector3.new(localNow.X,45,localNow.Z))*targetFrame,reset=true})
 task.wait(.12)
 probe:Invoke("pose",{player=b.Name,pose=CFrame.new(Course.ORIGIN+Vector3.new(pos.X,45,pos.Z))*targetFrame,reset=true})
 task.wait(.12)
 probe:Invoke("pose",{player=b.Name,pose=CFrame.new(Course.ORIGIN+pos)*targetFrame,reset=true})
 local first=root.Position;local start=os.clock();local spawnedBefore=spawns
 local result={kind=options.staged and "Staged boundary probe"or "Staged start followed by physics-driven fall",
  direction=tostring(direction),initial=tostring(first-Course.ORIGIN),checkpoint=original.checkpoint,samples={},peakSpeed=0,travel=0}
 if options.hold or options.afterHold then
  result.holdAccepted=call(a,"begin");assert(result.holdAccepted,"Hold rejected")
  task.wait(.08);result.holdingBefore=probe:Invoke("snapshot").players.Player2.holding
  if options.afterHold then call(a,"finish",false);task.wait(.1)end
 end
 if options.impulse then root:ApplyImpulse(direction*root.AssemblyMass*options.impulse)end
 local detected;local nextTrace=0;result.readiness={}
 local deadline=os.clock()+15
 repeat
  task.wait(.04)
  local current=probe:Invoke("snapshot");local m=current.members.Player2
  assert(m,"Ordinary fall ended the pair: "..game.HttpService:JSONEncode(extra:Invoke("state").lastEnd))
  assert(current.players.Player2.stage==-1,"Fall returned Pathfinder to Nexus")
  if root.Parent and not detected then
   local position=root.Position;result.travel=math.max(result.travel,(position-first).Magnitude)
   result.peakSpeed=math.max(result.peakSpeed,root.AssemblyLinearVelocity.Magnitude)
   if #result.samples<24 then table.insert(result.samples,{at=os.clock()-start,position=tostring(position-Course.ORIGIN),speed=root.AssemblyLinearVelocity.Magnitude,phase=m.phase,up=tostring(current.players.Player2.up)})end
  end
  if m.phase=="Recovering"and not detected then detected=os.clock();result.detectedSeconds=detected-start end
  if detected and os.clock()>nextTrace then
   nextTrace=os.clock()+1
   local u=call(a,"inspect003");local v=call(b,"inspect003")
   table.insert(result.readiness,{at=os.clock()-start,members=extra:Invoke("state").members,
    pilotCharacter=u.session and u.session.character~=nil,pathCharacter=v.session and v.session.character~=nil,
    pilotSent=u.readySent,pilotPending=u.readyPending,pathSent=v.readySent,pathPending=v.readyPending})
   workspace:SetAttribute("DuoFix001FlightTrace",game.HttpService:JSONEncode(result))
  end
  if m.epoch~=original.epoch and m.phase==original.phase then break end
 until os.clock()>deadline
 local after=probe:Invoke("snapshot");local m=after.members.Player2;local d=after.players.Player2
 assert(m and m.epoch~=original.epoch and m.phase==original.phase,"Recovery did not finish")
 result.sameGUID=m.id==original.id;result.freshEpoch=m.epoch~=original.epoch;result.sameCheckpoint=m.checkpoint==original.checkpoint
 result.clockContinued=original.phase=="Complete"and m.elapsed==original.elapsed or original.phase~="Complete"and m.elapsed>original.elapsed
 result.completedProof=true
 for i=1,original.checkpoint do
  local old,new=original.proof[i],m.proof[i]
  if not new or old.at~=new.at or old.nodes~=new.nodes then result.completedProof=false end
 end
 local pad=workspace.ParallaxRooms["SharedStage-1"]:FindFirstChild("Recovery"..m.checkpoint)or workspace.ParallaxRooms["SharedStage-1"].StartPad
 local delta=d.position-pad.Position
 result.position=tostring(d.position-Course.ORIGIN);result.floor=d.up:Dot(Vector3.yAxis)>.995
 result.correctSpawn=Vector2.new(delta.X,delta.Z).Magnitude<2 and delta.Y>2 and delta.Y<3.5
 result.oneCharacter=spawns-spawnedBefore==1
 result.unfinishedRejected=probe:Invoke("wrongCheckpoint",{index=math.min(10,m.checkpoint+1)})==false
 task.wait(.6)
 local ca,cb=call(a,"cameraFix"),call(b,"cameraFix")
 result.cameraDifference=(ca.pose.Position-cb.pose.Position).Magnitude
 result.cameraReady=ca.epoch==m.epoch and cb.epoch==m.epoch and ca.phase==m.phase and cb.phase==m.phase
 result.guidanceAbsent=ca.markers==0 and cb.markers==0
 if not options.staged then
  result.physicsObserved=result.travel>=2 and result.peakSpeed>10
  assert(result.physicsObserved,"No measured physics fall")
 end
 result.passed=result.sameGUID and result.freshEpoch and result.sameCheckpoint and result.clockContinued and result.completedProof and result.floor and result.correctSpawn and result.oneCharacter and result.unfinishedRejected and result.cameraReady and result.guidanceAbsent
 assert(result.passed,"Recovery invariants: "..game.HttpService:JSONEncode(result))
 return result
end
flight.Parent=game.ServerStorage
