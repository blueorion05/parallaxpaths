-- PP-DUO-002. Walk-in reservations and run grants remain independent of Guide.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local Stream=require(game.ReplicatedStorage.ParallaxSyncCamera)
local Course=require(game.ReplicatedStorage.ParallaxDuoCourse)
local Duo={};Duo.__index=Duo
local roles={"Pilot","Pathfinder"}
function Duo.new(context,remote,camera)
    local self=setmetatable({context=context,remote=remote,camera=camera,pairs={},members={},reservations={},cooldowns={},audit={}},Duo)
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
    return Vector2.new(at.X,at.Z).Magnitude<=3.2 and at.Y>=1 and at.Y<=9.3
end
function Duo:refresh(pair)
    for _,role in roles do
        local pod=pair.pods[role];local p=pair[role]
        pod:SetAttribute("DuoOccupant",p and p.UserId or nil)
        local statusText=not p and "AVAILABLE" or pair.readyAt and "STARTING" or self.context.ready(p) and "WAITING" or "OCCUPIED"
        pod:SetAttribute("DuoStatus",statusText)
        local status=pod.Parent:FindFirstChild("Status",true)
        if status then status.Text=statusText end
    end
end
function Duo:release(p,reason)
    local r=self.reservations[p];if not r then return end
    self.reservations[p]=nil;r.pair[r.role]=nil;r.pair.readyAt=nil
    self.cooldowns[p]=os.clock()+2.5
    self.context.dequeue(p,false)
    self:record("reservationReleased")
    if p.Parent==Players then p:SetAttribute("ParallaxDuoBusy",nil);self.remote:FireClient(p,"Idle",{message=reason}) end
    for _,role in roles do
        local other=r.pair[role]
        if other then self.remote:FireClient(other,"Reserved",{role=role,pod=r.pair.pods[role],phase="Waiting",message="Waiting for Partner"}) end
    end
    self:refresh(r.pair)
end
function Duo:reserve(p,pair,role)
    if os.clock()<(self.cooldowns[p] or 0) then return false end
    if self:busy(p) then self:record("duplicateRejected");self:notice(p,"Cancel your current role first.");return false end
    if pair[role] then self:record("occupiedRejected");self:notice(p,"That pod is occupied.");return false end
    if not self:eligible(p) or not self:near(p,pair.pods[role]) then self:record("eligibilityRejected");self:notice(p,"Stand inside the pod and finish other actions first.");return false end
    if self.context.canQueue and not self.context.canQueue(p,pair.pods[role])then self:record("captureBlocked");return false end
    pair[role]=p;self.reservations[p]={pair=pair,role=role,at=os.clock()}
    self.context.queue(p,pair.pods[role])
    p:SetAttribute("ParallaxDuoBusy","Waiting")
    self.remote:FireClient(p,"Reserved",{role=role,pod=pair.pods[role],phase="Entering",message="Entering pod"})
    self:record("reserved");self:refresh(pair);return true
end
function Duo:prepare(room,definition)
    local model=require(game.ReplicatedStorage.ParallaxDuoPods).build(room,definition)
    local pair={id=model:GetAttribute("DuoPairId"),pods={}}
    self.pairs[pair.id]=pair
    for _,role in roles do
        local pod=model[role].Occupancy;pair.pods[role]=pod
    end
    self:refresh(pair)
end
function Duo:start(pair)
    local a,b=pair.Pilot,pair.Pathfinder
    if not a or not b or a==b then return end
    for _,role in roles do
        local p=pair[role];local r=self.reservations[p]
        if not r or r.pair~=pair or r.role~=role or not self:eligible(p) or not self:near(p,pair.pods[role]) or not self.context.ready(p) then return end
    end
    local s={id=Http:GenerateGUID(false),pilot=a,pathfinder=b,characters={[a]=a.Character,[b]=b.Character},
        started=os.clock(),transition=true,sequences={},phase="Loading",ready={},replay={}}
    for _,p in {a,b} do
        self.reservations[p]=nil;self.members[p]=s
        self.context.dequeue(p,true)
        p:SetAttribute("ParallaxDuoBusy","Active")
    end
    pair.Pilot,pair.Pathfinder,pair.readyAt=nil,nil,nil;self:refresh(pair)
    local ok,issue=pcall(self.context.start,s)
    s.transition=false
    if not ok then warn("Duo start failed:",issue);self:finish(a,"Duo could not start. Try again.");return end
    self:record("started")
    local data=self.context.state(b)
    s.epoch=data.continuous.protocol.epoch
    self:publish(s,"Started")
end
function Duo:publish(s,event)
    s.lastPublish=os.clock()
    local run=s.run
    for _,p in {s.pilot,s.pathfinder} do
        if p.Parent~=Players then continue end
        local partner=p==s.pilot and s.pathfinder or s.pilot
        self.remote:FireClient(p,event or "Updated",{id=s.id,epoch=s.epoch,role=p==s.pilot and "Pilot" or "Pathfinder",
            subjectId=s.pathfinder.UserId,character=s.pathfinder.Character,partnerId=partner.UserId,
            partnerName=partner.DisplayName,pilotName=s.pilot.Name,pathfinderName=s.pathfinder.Name,
            phase=s.phase,checkpoint=run and run.checkpoint or 0,deaths=run and run.deaths or 0,
            startTime=run and run.started,finalTime=run and run.duration,
            competition=s.competition,replayMine=s.replay[p]==true,replayPartner=s.replay[partner]==true})
        self.context.send(p)
    end
end
function Duo:recover(p)
    local s=self.members[p]
    if not s or p~=s.pathfinder then return false end
    if s.phase=="Recovering"then return true end -- Death callback joins the same recovery.
    if s.phase~="Playing"and s.phase~="Complete"then return false end
    s.returnPhase=s.phase
    s.phase="Recovering";s.recovering=true;s.ready={};s.recoverAt=os.clock()
    s.unsupportedSince,s.motionAt=nil,nil
    if not s.run.finished then s.run.deaths+=1 end
    self.context.pause(s);self:publish(s)
    self:record("checkpointDeath");return true
end
function Duo:fail(p,reason)
    local s=self.members[p]
    if not s or p~=s.pathfinder or (s.phase~="Playing"and s.phase~="Complete")then return false end
    if not self:recover(p)then return false end
    self:record("fallRecovery");s.recoveryReason=reason
    self.context.fail(s) -- Existing death/character lifecycle owns the one respawn.
    return true
end
function Duo:checkRecovery(s,d,root,now)
    local p=root.Position;local v=root.AssemblyLinearVelocity
    if p.X~=p.X or p.Y~=p.Y or p.Z~=p.Z or p.Magnitude==math.huge or v.Magnitude~=v.Magnitude or v.Magnitude==math.huge then
        self:finish(s.pathfinder,"Duo ended safely after invalid controller state.");return true
    end
    if Course.outside(p)then self:fail(s.pathfinder,"Outside course envelope");return true end
    local dt=now-(s.motionAt or now);s.motionAt=now
    if d.gravitySupport then s.unsupportedSince=nil
    elseif d.continuous.hold then
        if s.unsupportedSince then s.unsupportedSince+=dt end
    else s.unsupportedSince=s.unsupportedSince or now end
    if s.unsupportedSince and now-s.unsupportedSince>=Course.unsupportedSeconds then
        self:fail(s.pathfinder,"Unsupported fall");return true
    end
    return false
end
function Duo:characterAdded(p,character)
    local s=self.members[p]
    if not s or p~=s.pathfinder or not s.recovering then return false end
    s.characters[p]=character;return true
end
function Duo:resume(p)
    local s=self.members[p]
    if not s or not s.recovering or p~=s.pathfinder then return false end
    self.context.recover(s);s.recovering=false;s.epoch=self.context.state(p).continuous.protocol.epoch
    s.ready={};s.sequences={};s.cameraAt=nil;s.started=os.clock();s.unsupportedSince,s.motionAt=nil,nil;self:publish(s)
    return true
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
    local s=self.members[p];if s and (s.transition or (s.recovering and p==s.pathfinder)) then return end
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
    if action=="Leave" and self.members[p] and type(packet)=="table" and packet.id==self.members[p].id then self:finish(p);return end
    local s,d=self:valid(p,packet);if not s then return end
    if action=="Ready" then
        if s.phase=="Loading" or s.phase=="Recovering" then
            s.ready[p]=true
            if s.ready[s.pilot] and s.ready[s.pathfinder] then
                s.phase=s.returnPhase or "Playing";s.returnPhase=nil
                if not s.run.started then s.run:begin(workspace:GetServerTimeNow()) end
                self.context.play(s);self:publish(s);self:record("playable")
            end
        end
        return
    end
    if action=="Replay" and s.phase=="Complete" then
        s.replay[p]=true;self:publish(s)
        if s.replay[s.pilot] and s.replay[s.pathfinder] then
            s.transition=true;s.id=Http:GenerateGUID(false);s.ready={};s.replay={};s.sequences={};s.phase="Loading"
            self.context.replay(s);s.epoch=d.continuous.protocol.epoch;s.started=os.clock();s.transition=false
            self:publish(s,"Started");self:record("replayed")
        end
        return
    end
    if s.phase~="Playing" and action=="Input" then return end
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
        sequence=packet.sequence,pose=packet.pose,focus=packet.focus,fov=packet.fov,
        frame=d.continuous.protocol.frame,
        holding=d.continuous.hold~=nil,active=table.clone(d.continuous.active),routeActive=d.routeActive==true,dialTurned=d.dialTurned==true}
    self.camera:FireClient(s.pathfinder,packet)
    self:record("cameraRelayed")
end
function Duo:step(now)
    for _,pair in self.pairs do
        for _,role in roles do
            local p=pair[role]
            if p then
                if not pair.pods[role]:IsDescendantOf(workspace) or not self:eligible(p) or now-self.reservations[p].at>120 then self:release(p,"Pod released. Walk in again when ready.")
                elseif not self.context.contain(p,pair.pods[role])then self:release(p,"Pod entry ended safely.")
                elseif self.context.ready(p) and not self.reservations[p].ready then
                    self.reservations[p].ready=true;self.remote:FireClient(p,"Reserved",{role=role,pod=pair.pods[role],phase="Waiting",message="Waiting for Partner"});self:refresh(pair)
                end
            elseif pair.pods[role]:IsDescendantOf(workspace) then
                for _,candidate in Players:GetPlayers() do
                    if not self:busy(candidate) and now>=(self.cooldowns[candidate] or 0) and self:near(candidate,pair.pods[role]) and self:eligible(candidate) then
                        self:reserve(candidate,pair,role);break
                    end
                end
            end
        end
        if pair.Pilot and pair.Pathfinder and self.context.ready(pair.Pilot) and self.context.ready(pair.Pathfinder) then
            if not pair.readyAt then pair.readyAt=now+3;self:record("countdown");self:refresh(pair) end
            local seconds=math.max(1,math.ceil(pair.readyAt-now))
            if seconds~=pair.lastSeconds then
                pair.lastSeconds=seconds
                for _,role in roles do local other=role=="Pilot"and pair.Pathfinder or pair.Pilot
                    self.remote:FireClient(pair[role],"Reserved",{role=role,pod=pair.pods[role],phase="Starting",countdown=seconds,partnerName=other.DisplayName,message="Starting in "..seconds})end
            end
            if now>=pair.readyAt then pair.lastSeconds=nil;self:start(pair) end
        else
            if pair.readyAt then pair.readyAt=nil;self:refresh(pair)end
            pair.lastSeconds=nil
        end
    end
    local seen={}
    for p,s in self.members do
        if seen[s] then continue end;seen[s]=true
        if s.transition then continue end
        local valid=true
        for _,member in {s.pilot,s.pathfinder} do
            local c=member.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
            -- A deferred death signal must not make an ordinary Pathfinder death
            -- look like a lost participant between simulation callbacks.
            if member==s.pathfinder and h and h.Health<=0 then self:recover(member)end
            if member.Parent~=Players then valid=false
            elseif not (member==s.pathfinder and s.recovering)then
                if c~=s.characters[member] or not h or h.Health<=0 then valid=false end
            end
        end
        local d=self.context.state(s.pathfinder)
        if not d or d.stage~=-1 then valid=false end
        if not s.recovering and (not d or not d.continuous or d.continuous.protocol.epoch~=s.epoch) then valid=false end
        local grace=s.phase=="Loading" or s.phase=="Recovering"
        if not valid or (not grace and now-(s.cameraAt or s.started)>5) or (grace and now-(s.recoverAt or s.started)>20) then
            self:finish(p,"Duo ended safely after a player or camera interruption.")
        elseif grace then
            -- A new character reference can initially arrive before replication.
            -- Retry the authoritative state until both epoch-bound Ready acks land.
            if now-(s.lastPublish or 0)>.5 then self:publish(s)end
        elseif s.phase=="Playing"or s.phase=="Complete"then
            local root=s.pathfinder.Character:FindFirstChild("HumanoidRootPart")
            if root and not self:checkRecovery(s,d,root,now)and s.phase=="Playing"and self.context.validate(s,d,root) then
                local checkpoint=s.run:step(d,root,workspace:GetServerTimeNow())
                if checkpoint then
                    self:record("checkpoint")
                    if s.run.finished then s.phase="Complete";self.context.pause(s);self.context.complete(s);self:record("completed")
                    else self.context.section(s) end
                    self:publish(s)
                end
            end
        end
    end
end
return Duo
