local T=game:GetService("StudioTestService")
local RPC=game.ReplicatedStorage.NexusQA
local ready={};local Q={checks={},observations={},maxSeatedStep=0,maxSeatedSpeed=0}
local function seats(face)
    local list={};local room=workspace.ParallaxRooms:FindFirstChild("SharedStage0")
    if not room then return list end
    for _,o in room.Lounges[face.."Lounge"]:GetDescendants()do if o:GetAttribute("NexusSeat")then table.insert(list,o)end end
    table.sort(list,function(a,b)if math.abs(a.Position.X-b.Position.X)>.01 then return a.Position.X<b.Position.X elseif math.abs(a.Position.Z-b.Position.Z)>.01 then return a.Position.Z<b.Position.Z else return a.Position.Y<b.Position.Y end end)
    return list
end
RPC.OnServerInvoke=function(p,action,face,index)
    if action=="ready"then ready[p]=true;return true end
    local c=p.Character;local root=c.HumanoidRootPart
    if action=="seat"then local seat=seats(face)[index or 1];return {position=seat.Position-Vector3.new(-720,0,0),exit=seat.StandingExit.WorldPosition-Vector3.new(-720,0,0),frame=seat.CFrame.Rotation}end
    return {position=root.Position-Vector3.new(-720,0,0),up=root:GetAttribute("ParallaxContinuousUp"),health=c.Humanoid.Health}
end
local function state(p)return RPC:InvokeClient(p,"state")end
local last={}
game:GetService("RunService").PostSimulation:Connect(function()
    for _,p in game.Players:GetPlayers()do local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
        if root and c:GetAttribute("ParallaxSeated")then
            if last[p]then Q.maxSeatedStep=math.max(Q.maxSeatedStep,(root.Position-last[p]).Magnitude)end
            Q.maxSeatedSpeed=math.max(Q.maxSeatedSpeed,root.AssemblyLinearVelocity.Magnitude);last[p]=root.Position
        else last[p]=nil end
    end
end)
local function check(name,condition) table.insert(Q.checks,{name=name,passed=condition==true});assert(condition,name)end
local function clean(v)
    if typeof(v)=="Vector3"or typeof(v)=="CFrame"or typeof(v)=="Instance"then return tostring(v)
    elseif type(v)=="table"then local r={}for k,x in v do r[k]=clean(x)end;return r end
    return v
end
local control=Instance.new("BindableFunction");control.Name="NexusSeatQAControl";control.Parent=game.ServerStorage
control.OnInvoke=function(action,tag)
    local players=game.Players:GetPlayers();table.sort(players,function(a,b)return a.Name<b.Name end)
    local a,b=players[1],players[2]
    if action=="ready"then return #players==2 and ready[a] and ready[b] and a:GetAttribute("ParallaxJoinGateReleased")and b:GetAttribute("ParallaxJoinGateReleased")end
    if action=="start"then RPC:InvokeClient(tag=="A"and a or b,"start","floor");return true end
    if action=="killB"then Q.deadCharacter=b.Character;b.Character.Humanoid.Health=0;return true end
    if action=="finish"then Q.ok=true;T:EndTest(clean(Q));return true end
    local x,y=state(a),state(b)
    Q.observations[tag or action]={a=x,b=y}
    if action=="initial"then
        Q.initial={a=x,b=y};check("Two normal Nexus spawns",x.stage==0 and y.stage==0)
    elseif action=="floor"then
        local peer=RPC:InvokeClient(b,"other",a.UserId);Q.observations.floor.peer=peer
        check("Floor seating is unanchored",x.seated==true and not x.anchored)
        check("Floor seated animation replicates",peer.sitWeight>.9 and math.abs(peer.legDot)<.4)
        check("Occupied furniture stays visible",x.furnitureFade<.05)
        check("Independent gravity and camera while friend sits",y.frame==Q.initial.b.frame and(y.pose.Position-Q.initial.b.pose.Position).Magnitude<.3)
        check("Seating preserves sphere orientation",x.frame==Q.initial.a.frame)
    elseif action=="both"then
        local count=0;local room=workspace.ParallaxRooms.SharedStage0
        for _,s in room:GetDescendants()do if s:GetAttribute("OccupantUserId")then count+=1 end end
        check("Two friends occupy distinct sofa places",x.seated==true and y.seated==true and count==2)
        check("Both seated avatars replicate",RPC:InvokeClient(a,"other",b.UserId).sitWeight>.9)
    elseif action=="stood"then
        check("Jump stands both players",not x.seated and not y.seated)
        check("Standing restores both colliders",a.Character.ParallaxGravityBody.CanCollide and b.Character.ParallaxGravityBody.CanCollide)
        check("Standing preserves both gravity frames",x.frame==Q.initial.a.frame and y.frame==Q.initial.b.frame)
    elseif action=="wall"or action=="ceiling"then
        local expected=action=="wall"and Vector3.zAxis or -Vector3.yAxis
        local peer=RPC:InvokeClient(a,"other",b.UserId);Q.observations[action].peer=peer
        check(action.." seating uses authored gravity",y.seated==true and y.up:Dot(expected)>.999 and not y.anchored)
        check(action.." seated animation replicates",peer.sitWeight>.9 and math.abs(peer.legDot)<.4)
        check(action.." peer remains independent",x.up:Dot(Vector3.yAxis)>.999 and x.health==100)
    elseif action=="watchDenied"then check("Watch waits until seated player stands",x.watching==nil and y.seated==true)
    elseif action=="wallStood"then check("Interaction stands sideways avatar",not y.seated and y.up:Dot(Vector3.zAxis)>.999 and b.Character.ParallaxGravityBody.CanCollide)
    elseif action=="watch"then check("Watch works after standing",x.watching==b.UserId and(x.pose.Position-y.pose.Position).Magnitude<.4)
    elseif action=="guide"then check("Guide consent works after standing",x.role=="Owner"and y.role=="Driver")
    elseif action=="respawn"then
        check("Death clears seating and respawns",b.Character~=Q.deadCharacter and not y.seated and y.health==100 and y.up:Dot(Vector3.yAxis)>.999)
        check("No ghost occupancy after death",not seats("Ceiling")[1]:GetAttribute("OccupantUserId")and not seats("Ceiling")[2]:GetAttribute("OccupantUserId"))
    elseif action=="left"then
        check("Level selection safely leaves a seat",x.stage==1 and not x.seated and a.Character.ParallaxGravityBody.CanCollide)
        check("Friend remains in shared lobby",y.stage==0 and y.health==100)
        check("Constraint seating has no position jumps",Q.maxSeatedStep<.8 and Q.maxSeatedSpeed<8)
        check("Social interactions grant no IQ",x.iq==Q.initial.a.iq and y.iq==Q.initial.b.iq)
    end
    return clean({checks=Q.checks,a=x,b=y,maxStep=Q.maxSeatedStep,maxSpeed=Q.maxSeatedSpeed})
end
task.delay(480,function()T:EndTest(clean({timeout=true,partial=Q}))end)
