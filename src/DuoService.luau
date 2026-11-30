-- PP-DUO-001. Reservations and grants are ephemeral and independent of Guide.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local Stream=require(game.ReplicatedStorage.ParallaxSyncCamera)
local Duo={};Duo.__index=Duo
local roles={"Pilot","Pathfinder"}
function Duo.new(context,remote,camera)
    local self=setmetatable({context=context,remote=remote,camera=camera,pairs={},members={},reservations={},audit={}},Duo)
    remote.OnServerEvent:Connect(function(p,action,packet,...)
        if select("#",...)~=0 then return end
        self:receive(p,action,packet)
    end)
    return self
end
function Duo:record(kind)
    self.audit[kind]=(self.audit[kind] or 0)+1
end
function Duo:subject(p)
    local s=self.members[p];return s and s.pathfinder
end
function Duo:busy(p) return self.members[p]~=nil or self.reservations[p]~=nil end
function Duo:notice(p,text)
    if p.Parent==Players then self.remote:FireClient(p,"Notice",{message=text}) end
end
function Duo:eligible(p)
    return p.Parent==Players and self.context.eligible(p)
end
function Duo:near(p,pod)
    local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
    if not root or root.Anchored then return false end
    local at=pod.CFrame:PointToObjectSpace(root.Position)
    local up=root:GetAttribute("ParallaxContinuousUp")
    return math.abs(at.X)<=4.5 and math.abs(at.Z)<=4.5 and at.Y>=0 and at.Y<=8
        and (not up or up:Dot(pod.CFrame.UpVector)>.95)
end
function Duo:refresh(pair)
    for _,role in roles do
        local pod=pair.pods[role];local p=pair[role]
        pod:SetAttribute("DuoOccupant",p and p.UserId or nil)
        pod:SetAttribute("DuoStatus",p and (pair.readyAt and "Starting shortly" or "Waiting for Partner") or "Available")
        local prompt=pod:FindFirstChildOfClass("ProximityPrompt")
        prompt.ActionText=p and "Occupied" or "Choose role"
        local status=pod.Parent:FindFirstChild("Status",true)
        if status then status.Text=p and "Occupied" or "Available" end
    end
end
function Duo:release(p,reason)
    local r=self.reservations[p];if not r then return end
    self.reservations[p]=nil;r.pair[r.role]=nil;r.pair.readyAt=nil
    self:record("reservationReleased")
    if p.Parent==Players then p:SetAttribute("ParallaxDuoBusy",nil);self.remote:FireClient(p,"Idle",{message=reason}) end
    for _,role in roles do
        local other=r.pair[role]
        if other then self.remote:FireClient(other,"Reserved",{role=role,message="Waiting for Partner"}) end
    end
    self:refresh(r.pair)
end
function Duo:reserve(p,pair,role)
    if self:busy(p) then self:record("duplicateRejected");self:notice(p,"Cancel your current role first.");return false end
    if pair[role] then self:record("occupiedRejected");self:notice(p,"That pod is occupied.");return false end
    if not self:eligible(p) or not self:near(p,pair.pods[role]) then self:record("eligibilityRejected");self:notice(p,"Stand inside the pod and finish other actions first.");return false end
    pair[role]=p;self.reservations[p]={pair=pair,role=role}
    p:SetAttribute("ParallaxDuoBusy","Waiting")
    self.remote:FireClient(p,"Reserved",{role=role,message="Waiting for Partner"})
    self:record("reserved");self:refresh(pair);return true
end
function Duo:prepare(room,definition)
    local model=require(game.ReplicatedStorage.ParallaxDuoPods).build(room,definition)
    local pair={id=model:GetAttribute("DuoPairId"),pods={}}
    self.pairs[pair.id]=pair
    for _,role in roles do
        local pod=model[role].Occupancy;pair.pods[role]=pod
        pod.ProximityPrompt.Triggered:Connect(function(p) self:reserve(p,pair,role) end)
    end
    self:refresh(pair)
end
function Duo:start(pair)
    local a,b=pair.Pilot,pair.Pathfinder
    if not a or not b or a==b then return end
    for _,role in roles do
        local p=pair[role];local r=self.reservations[p]
        if not r or r.pair~=pair or r.role~=role or not self:eligible(p) or not self:near(p,pair.pods[role]) then return end
    end
    local s={id=Http:GenerateGUID(false),pilot=a,pathfinder=b,characters={[a]=a.Character,[b]=b.Character},
        started=os.clock(),transition=true,sequences={}}
    for _,p in {a,b} do
        self.reservations[p]=nil;self.members[p]=s
        p:SetAttribute("ParallaxDuoBusy","Active")
    end
    pair.Pilot,pair.Pathfinder,pair.readyAt=nil,nil,nil;self:refresh(pair)
    local ok,issue=pcall(self.context.start,s)
    s.transition=false
    if not ok then warn("Duo start failed:",issue);self:finish(a,"Duo could not start. Try again.");return end
    self:record("started")
    local data=self.context.state(b)
    s.epoch=data.continuous.protocol.epoch
    for _,p in {a,b} do
        self.remote:FireClient(p,"Started",{id=s.id,epoch=s.epoch,role=p==a and "Pilot" or "Pathfinder",
            subjectId=b.UserId,character=b.Character,partnerId=(p==a and b or a).UserId,
            partnerName=(p==a and b or a).DisplayName})
        self.context.send(p)
    end
end
function Duo:finish(p,reason)
    local s=self.members[p]
    if not s then self:release(p,reason);return end
    if s.ending or s.transition then return end
    s.ending=true
    self.lastEnd={reason=reason or "Leave Duo",seconds=os.clock()-s.started,pilot=s.pilot.UserId,pathfinder=s.pathfinder.UserId}
    -- Revoke both grants before any callback can yield or restore a character.
    self.members[s.pilot],self.members[s.pathfinder]=nil,nil
    for _,member in {s.pilot,s.pathfinder} do
        member:SetAttribute("ParallaxDuoBusy",nil)
        if member.Parent==Players then self.remote:FireClient(member,"Ended",{id=s.id,message=reason or "Duo ended. Back to Solo."}) end
    end
    self.context.finish(s)
    self:record("ended")
end
function Duo:clear(p)
    local s=self.members[p];if s and s.transition then return end
    self:finish(p,"Duo ended: a player changed or left.")
end
function Duo:valid(p,packet)
    local s=self.members[p]
    local d=s and self.context.state(s.pathfinder)
    if not s or s.transition or type(packet)~="table" or packet.id~=s.id or packet.epoch~=s.epoch
        or packet.subjectId~=s.pathfinder.UserId or packet.character~=s.characters[s.pathfinder]
        or not d or not d.continuous or d.continuous.protocol.epoch~=s.epoch then
        self:record("staleRejected");return nil
    end
    return s,d
end
function Duo:receive(p,action,packet)
    if action=="Cancel" then
        if packet==nil and self.reservations[p] then self:release(p,"Reservation cancelled.") end
        return
    end
    local s,d=self:valid(p,packet);if not s then return end
    if action=="Leave" then self:finish(p);return end
    if action~="Input" or type(packet.action)~="string" then return end
    local permitted=(p==s.pilot and table.find({"Sphere","StopMotion","Pause"},packet.action))
        or (p==s.pathfinder and table.find({"GravityMove","MoveJump","PuzzleInteract","StopMotion","Pause"},packet.action))
    if not permitted then self:record("roleRejected");return end
    local n=packet.sequence
    if type(n)~="number" or n%1~=0 or n<1 or n>2^52 or n<=(s.sequences[p] or 0) then self:record("sequenceRejected");return end
    s.sequences[p]=n
    if packet.action=="Pause" then self.context.pause(s);return end
    -- Drop movement and jump during holds; never queue a launch on release.
    if d.continuous.hold and p==s.pathfinder then d.gravityInput=nil;d.jumpUntil=nil;return end
    self.context.dispatch(s.pathfinder,packet.action,packet.value)
    self:record("accepted"..packet.action)
end
function Duo:receiveCamera(p,packet,now)
    local s,d=self:valid(p,packet)
    if not s or p~=s.pilot then return end
    local root=s.pathfinder.Character and s.pathfinder.Character:FindFirstChild("HumanoidRootPart")
    if not root or not Stream.valid(packet,root) or packet.stage~=d.stage
        or packet.sequence<=(s.cameraSequence or 0) or now-(s.cameraAt or -100)<.04 then return end
    s.cameraSequence,s.cameraAt=packet.sequence,now
    packet={id=s.id,subjectId=s.pathfinder.UserId,character=s.pathfinder.Character,epoch=s.epoch,stage=d.stage,
        sequence=packet.sequence,pose=packet.pose,focus=packet.focus,fov=packet.fov,frame=packet.frame,
        holding=d.continuous.hold~=nil,active=table.clone(d.continuous.active),routeActive=d.routeActive==true,dialTurned=d.dialTurned==true}
    self.camera:FireClient(s.pathfinder,packet)
    self:record("cameraRelayed")
end
function Duo:step(now)
    for _,pair in self.pairs do
        for _,role in roles do
            local p=pair[role]
            if p and (not pair.pods[role]:IsDescendantOf(workspace) or not self:eligible(p) or not self:near(p,pair.pods[role])) then self:release(p,"You left the pod. Reservation released.") end
        end
        if pair.Pilot and pair.Pathfinder then
            if not pair.readyAt then pair.readyAt=now+3;self:record("countdown") end
            local seconds=math.max(1,math.ceil(pair.readyAt-now))
            if seconds~=pair.lastSeconds then
                pair.lastSeconds=seconds
                for _,role in roles do self.remote:FireClient(pair[role],"Reserved",{role=role,message="Starting in "..seconds.." — stay in your pod"}) end
            end
            if now>=pair.readyAt then pair.lastSeconds=nil;self:start(pair) end
        else pair.lastSeconds=nil end
    end
    local seen={}
    for p,s in self.members do
        if seen[s] then continue end;seen[s]=true
        if s.transition then continue end
        local valid=true
        for _,member in {s.pilot,s.pathfinder} do
            local c=member.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
            if member.Parent~=Players or c~=s.characters[member] or not h or h.Health<=0 then valid=false end
        end
        local d=self.context.state(s.pathfinder)
        if not d or not d.continuous or d.continuous.protocol.epoch~=s.epoch or d.stage~=1 then valid=false end
        if not valid or now-s.started>900 or now-(s.cameraAt or s.started)>4 then self:finish(p,"Duo ended safely after a player or camera interruption.") end
    end
end
return Duo
