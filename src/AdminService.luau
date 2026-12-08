local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Text=game:GetService("TextService")
local Config=require(script.Parent.ParallaxAdminConfig)
local Policy=require(script.Parent.ParallaxAdminPolicy)
local State=require(script.Parent.ParallaxAdminState)
local Actions=require(script.Parent.ParallaxAdminActions)
local Transactions=require(script.Parent.ParallaxAdminTransactions)
local Rules=require(script.Parent.ParallaxRewardRules)
local Progress=require(script.Parent.ParallaxProgression)
local Score=require(script.Parent.ParallaxPerformanceScore)
local Spheres=require(game.ReplicatedStorage.ParallaxSphereCatalogue)
local Cosmetics=require(game.ReplicatedStorage.ParallaxGleamCatalogue)
local Service={};Service.__index=Service
local mutations={IQAdd=true,IQDeduct=true,IQSet=true,Tickets=true,Sphere=true,Title=true,Unlock=true,Reverse=true}
local function count(t)local n=0 for _ in t do n+=1 end return n end
local function copy(v)if type(v)~="table" then return v end local r={} for k,x in v do r[k]=copy(x)end return r end
function Service.new(context,remote)
    local self=setmetatable({context=context,remote=remote,ownerId=nil,ownerAt=-100,calls={},busy={},previews={},recent={},started=os.clock(),targetBusy={}},Service)
    self.catalogue={Sphere={},Title={}}
    for key,item in Spheres.byKey do self.catalogue.Sphere[key]=item.name end
    for key,item in Cosmetics.byKey do if item.kind=="Title" then self.catalogue.Title[key]=item.name end end
    local store
    if Run:IsStudio() then
        self.memoryJournal={};store={GetAsync=function(_,key)return copy(self.memoryJournal[key])end,
            UpdateAsync=function(_,key,fn)local value=fn(copy(self.memoryJournal[key]));if value then self.memoryJournal[key]=copy(value)end return copy(value)end}
    else store=game:GetService("DataStoreService"):GetDataStore("ParallaxPaths_AdminJournal_v1") end
    self.transactions=Transactions.new(store,function(p,d,fn)return context.operations:change(p,d,fn)end)
    remote.OnServerInvoke=function(p,verb,packet,...)
        if select("#",...)~=0 then return {status="Rejected",message="Extra arguments rejected."} end
        return self:receive(p,verb,packet)
    end
    Players.PlayerRemoving:Connect(function(p)self.calls[p]=nil;self.previews[p]=nil;self.busy[p]=nil end)
    task.spawn(function()self:resolveOwner()end)
    return self
end
function Service:resolveOwner()
    if self.resolving or os.clock()-self.ownerAt<60 then return end
    self.resolving=true;self.ownerAt=os.clock();self.ownerId=nil
    local id
    if Policy.integer(Config.ownerUserId,1,2^52-1) then id=Config.ownerUserId
    elseif game.CreatorType==Enum.CreatorType.User then id=game.CreatorId
    elseif game.CreatorType==Enum.CreatorType.Group then
        local ok,group=pcall(function()return game:GetService("GroupService"):GetGroupInfoAsync(game.CreatorId)end)
        if ok and group and group.Owner then id=group.Owner.Id end
    end
    self.ownerId=Policy.integer(id,1,2^52-1) and id or nil;self.resolving=false
end
function Service:role(p)
    -- Test identities only exist in explicitly opted-in Ephemeral Studio fixtures.
    if Run:IsStudio() and self.context.ephemeral() and game.ServerStorage:GetAttribute("ParallaxTestAdminEnabled")==true then
        if p.UserId==game.ServerStorage:GetAttribute("ParallaxTestOwner") then return "Owner" end
        if p.UserId==game.ServerStorage:GetAttribute("ParallaxTestModerator") then return "Moderator" end
    end
    return Policy.role(p.UserId,self.ownerId,Config.moderatorUserIds)
end
function Service:permitted(p,c)
    local role=self:role(p)
    local ok,message=Policy.validate(role,c,self.catalogue,self.context.byId,Run:IsStudio() and self.context.ephemeral())
    if not ok then return false,message end
    if c.action=="TestRecovery" and not self.context.ephemeral() then return false,"Recovery debugging is Ephemeral Studio only." end
    if c.action~="Announce" then
        local target=Players:GetPlayerByUserId(c.target)
        local data=target and self.context.state(target)
        if not data or not data.wallet then return false,"Target is no longer connected or loaded." end
        local targetRole=self:role(target)
        if c.action=="Kick" and targetRole and (role~="Owner" or targetRole=="Owner") then return false,"Owner and equally privileged administrators are protected from moderation." end
        if mutations[c.action] and (not data.canSave or data.opsBusy or data.skipPending) then return false,"Target profile is unavailable or busy." end
        if mutations[c.action] and Run:IsStudio() and not self.context.ephemeral() then return false,"Switch Studio to Ephemeral before testing. Manual progress is protected." end
        if (c.action=="EndDuo" or c.action=="TestRecovery") and not self.context.duo.members[target] then return false,"Target has no active Duo session." end
        return true,nil,target,data
    end
    return true
end
function Service:inspect(p,role)
    local d=self.context.state(p)
    if not d or not d.wallet then return {id=p.UserId,name=p.Name,status="Loading"} end
    local w=d.wallet;local s=self.context.duo.members[p];local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    local view={id=p.UserId,name=p.Name,displayName=p.DisplayName,present=true,stage=d.stage,
        mode=s and ("Duo / "..(s.pilot==p and "Pilot" or "Pathfinder")) or d.duoQueued and "Duo queue" or d.isDriver and "Guide" or d.stage==0 and "Nexus" or "Solo",
        refreshed=os.time(),save=d.canSave,testing=d.adminTesting==true,highest=d.progress.highest,completed=copy(d.progress.completed),skipped=copy(d.progress.skipped)}
    if role=="Owner" then
        view.iq=Actions.summary({highestUnlocked=d.progress.highest},w);view.performance=Score.summary(w,self.context.levels)
        view.spheres=State.owned(w,"Sphere");view.equippedSphere=w.equippedSphere;view.titles=State.owned(w,"Title");view.equippedTitle=w.equippedCosmetics.Title
        view.trials=copy(w.trials);view.entitlements={};for key,e in d.entitlements or {} do view.entitlements[key]={owned=e.owned==true,checked=e.at} end
        view.achievements=copy(d.duoRewards or {});view.adminTransactions={}
        for _,t in w.admin.transactions do table.insert(view.adminTransactions,copy(t))end
        table.sort(view.adminTransactions,function(a,b)return a.at>b.at end);while #view.adminTransactions>50 do table.remove(view.adminTransactions)end
        local c=d.continuous;local physics=c and c.physics
        view.diagnostics={gravity=tostring(c and c.protocol.frame or d.gravityFrame),up=tostring(physics and physics.base.up or Vector3.yAxis),
            holding=c and c.hold~=nil or false,epoch=c and c.protocol.epoch,sequence=c and c.protocol.sequence,
            support=tostring(physics and physics.support or "Unavailable"),velocity=tostring(root and root.AssemblyLinearVelocity),
            route=d.routeActive==true,camera=d.isDriver and "Relay" or s and "Duo" or d.stage==0 and "Nexus follow" or "Solo optics/follow",
            recovery=s and s.recovering or false,boundary=s and s.unsupportedSince~=nil or false,alive=p.Character and p.Character:FindFirstChildOfClass("Humanoid") and p.Character:FindFirstChildOfClass("Humanoid").Health>0 or false}
    end
    if s then view.duo=self:session(s) end
    return view
end
function Service:session(s)
    local r=s.run
    return {id=s.id,pilot=s.pilot.UserId,pathfinder=s.pathfinder.UserId,pilotName=s.pilot.Name,pathfinderName=s.pathfinder.Name,
        state=s.phase,checkpoint=r and r.checkpoint or 0,seconds=r and r:elapsed(workspace:GetServerTimeNow()) or 0,
        deaths=r and r.deaths or 0,recovering=s.recovering==true,competition=copy(s.competition),rankInvalid=r and r.rankInvalid==true}
end
function Service:overview(p,role)
    local users,sessions,seen={}, {}, {};local solo,queued=0,0
    for _,other in Players:GetPlayers() do
        local d=self.context.state(other)
        table.insert(users,{id=other.UserId,name=other.Name,displayName=other.DisplayName,mode=d and (d.duoPrototype and "Duo" or d.duoQueued and "Queue" or d.stage==0 and "Nexus" or "Solo") or "Loading",stage=d and d.stage})
        if d and d.stage>0 and not d.duoPrototype then solo+=1 end
        if self.context.duo.reservations[other] then queued+=1 end
        local s=self.context.duo.members[other];if s and not seen[s] then seen[s]=true;table.insert(sessions,self:session(s))end
    end
    local historyOK,history=pcall(self.transactions.recent,self.transactions,role,p.UserId)
    return {role=role,scope="Current server",jobId=game.JobId~="" and game.JobId or "Studio local",uptime=math.floor(os.clock()-self.started),
        players=users,solo=solo,queued=queued,sessions=sessions,refreshed=os.time(),
        persistence=Run:IsStudio() and (self.context.ephemeral() and "Ephemeral memory only" or "Manual development progression; admin writes disabled") or "Live profile UpdateAsync; audit status shown per transaction",
        competition=self.context.competition.backend.storage.memory and "Studio memory; no permanent ranks" or "Canonical records and retry outbox enabled",
        health=historyOK and "Admin audit reachable; profile availability shown per player" or "Audit unavailable; mutations fail closed",recent=historyOK and history or {},
        auditAvailable=historyOK,catalogue=role=="Owner" and self.catalogue or nil,levels=role=="Owner" and (function()local r={} for _,l in self.context.levels do r[l.id]=l.name end return r end)() or nil}
end
function Service:preview(p,c)
    local ok,message,target,data=self:permitted(p,c);if not ok then return {status="Rejected",message=message} end
    local rows=self.previews[p] or {};self.previews[p]=rows
    for id,e in rows do if os.clock()-e.created>600 then rows[id]=nil end end
    if count(rows)>=50 then return {status="Rejected",message="Preview limit reached. Wait before creating another."}end
    local id=Http:GenerateGUID(false)
    local entry={id=id,admin=p.UserId,target=c.target,action=c.action,args=copy(c),reason=c.reason,at=os.time(),created=os.clock()}
    entry.category=(c.action:sub(1,2)=="IQ" and "IQ") or ({Tickets="Inventory",Sphere="Inventory",Title="Inventory",Unlock="Progression",Reverse="Compensation",EndDuo="Duo",TestRecovery="Studio",Kick="Moderation",Announce="Announcement"})[c.action]
    entry.fingerprint=Http:JSONEncode({entry.id,entry.admin,entry.target or 0,c.action,c.value or "",c.key or "",c.prior or "",c.reason})
    if mutations[c.action] then
        local record=Progress.merge(nil,data.progress,self.context.levels);local wallet=Rules.read(data.wallet)
        local result,issue=Actions.reduce(entry,record,wallet)
        if not result then return {status="Rejected",message=issue}end
        entry.preview=result;entry.revision=data.wallet.revision;entry.data=data
    elseif c.action=="EndDuo" or c.action=="TestRecovery" then entry.session=self.context.duo.members[target].id;entry.preview={before=self:session(self.context.duo.members[target]),after={state=c.action=="EndDuo" and "Ended; survivors return to Nexus" or "Ephemeral checkpoint recovery; unranked"}}
    else entry.preview={before={target=target and target.Name or "Current server"},after={action=c.action,message=c.key or c.reason}} end
    rows[id]=entry
    return {status="Preview",id=id,preview=entry.preview,action=c.action,target=c.target,reason=c.reason,
        memory=Run:IsStudio(),expires=Config.previewSeconds,message=Run:IsStudio() and "Memory-only test. Affected attempt cannot score." or "Review the authoritative state, then confirm."}
end
function Service:commit(p,packet)
    if type(packet)~="table" or packet.confirm~=true or type(packet.id)~="string" or count(packet)~=2 then return {status="Rejected",message="Explicit confirmation required."}end
    local entry=self.previews[p] and self.previews[p][packet.id]
    if not entry then return {status="Rejected",message="Preview not found. Start a new preview."}end
    if entry.done then return entry.done end
    if not entry.attempted and os.clock()-entry.created>Config.previewSeconds then return {status="Rejected",message="Preview expired. Refresh and review again."}end
    local ok,message,target,data=self:permitted(p,entry.args);if not ok then return {status="Rejected",message=message}end
    if target and self.targetBusy[target] then return {status="Rejected",message="Another transaction is in progress. Retry this ID."}end
    entry.attempted=true
    if mutations[entry.action] then
        if entry.data~=data then return {status="Rejected",message="Player profile changed. Create a fresh preview."}end
        self.targetBusy[target]=true
        if Run:IsStudio() then self.context.markTest(target,data) end
        local succeeded,result=pcall(self.transactions.commit,self.transactions,entry,target,data,function(record,wallet)
            local permitted=self:permitted(p,entry.args)
            if not permitted or self:role(p)~="Owner" or self.context.state(target)~=data or target.Parent~=Players then return nil,"Authorization or target context changed." end
            if wallet.revision~=entry.revision then return nil,"Profile changed since preview. Refresh and review again."end
            local current=Actions.summary(record,wallet)
            for key,value in entry.preview.before do
                if current[key]~=nil and current[key]~=value then return nil,"Authoritative state changed. Refresh and review again." end
            end
            return Actions.reduce(entry,record,wallet)
        end)
        self.targetBusy[target]=nil
        if not succeeded then return {status="Pending",id=entry.id,message="Transaction result is uncertain. Retry this same ID."}end
        if result.status=="Committed" or result.status=="CommittedAuditPending" then
            self.context.operations:send(target);self.context.send(target,true)
            if result.status=="Committed" then entry.done=result end
        elseif result.status=="Rejected" then entry.done=result end
        return result
    end
    if (entry.action=="EndDuo" or entry.action=="TestRecovery") and (not self.context.duo.members[target] or self.context.duo.members[target].id~=entry.session or self.context.duo.members[target].transition) then return {status="Rejected",message="Duo context changed. Refresh before acting."}end
    local filtered
    if entry.action=="Kick" or entry.action=="Announce" then
        local success,value=pcall(function()return Text:FilterStringAsync(entry.action=="Announce" and entry.args.key or entry.reason,p.UserId):GetNonChatStringForBroadcastAsync()end)
        if not success then return {status="Rejected",message="Text filtering unavailable. Nothing was sent."}end
        filtered=value
        local allowed,issue=self:permitted(p,entry.args);if not allowed then return {status="Rejected",message=issue}end
    end
    if entry.action=="Announce" and os.clock()<(self.announcementAt or 0) then return {status="Rejected",message="Wait 60 seconds between announcements."}end
    if not pcall(self.transactions.journal,self.transactions,entry,"Prepared") then return {status="Unavailable",message="Audit unavailable. No action taken.",id=entry.id}end
    local permitted,problem,currentTarget=self:permitted(p,entry.args)
    local liveSession=target and self.context.duo.members[target]
    if not permitted or (target and currentTarget~=target) or (entry.session and (not liveSession or liveSession.id~=entry.session or liveSession.transition)) then
        local result={status="Rejected",id=entry.id,message=problem or "Target or session changed during audit preparation. Refresh before acting."}
        pcall(self.transactions.journal,self.transactions,entry,"Rejected",{message=result.message})
        entry.done=result;return result
    end
    -- Operational actions execute at most once per issued preview, even if final logging fails.
    entry.done={status="OperationalPending",id=entry.id,message="Action started; outcome unconfirmed. Refresh current server state."}
    if entry.action=="Kick" then target:Kick("Server moderation: "..filtered)
    elseif entry.action=="Announce" then
        self.announcementAt=os.clock()+Config.announcementCooldown
        for _,other in Players:GetPlayers()do self.context.operations:send(other,"Server announcement: "..filtered)end
    elseif entry.action=="EndDuo" then self.context.duo:finish(target,"Administrator ended this Duo session. Returned to Nexus.")
    elseif entry.action=="TestRecovery" then
        local s=self.context.duo.members[target]
        for _,member in {s.pilot,s.pathfinder}do self.context.markTest(member,self.context.state(member))end
        self.context.duo:fail(s.pathfinder,"Ephemeral administrator recovery probe")
    end
    local logged=pcall(self.transactions.journal,self.transactions,entry,"Completed",{message="Current-server action executed"})
    entry.done={status=logged and "Completed" or "CompletedAuditPending",message=logged and "Action completed and audited." or "Action completed; audit finalization pending. Do not repeat.",id=entry.id}
    return entry.done
end
function Service:receive(p,verb,packet)
    if p.Parent~=Players or type(verb)~="string" or not table.find({"Access","Panel","Overview","Inspect","Preview","Commit","Resume","Audit","Records","TestLevel"},verb) then return {status="Rejected"}end
    if os.clock()-self.ownerAt>=60 then self:resolveOwner()end
    local role=self:role(p)
    if not role then return {status="Forbidden",message="Administrator access is unavailable."}end
    local now=os.clock();local calls=self.calls[p] or {};self.calls[p]=calls
    -- Modal teardown must work even while a durable write yields or a read is throttled.
    if verb=="Panel" then
        if type(packet)~="boolean" then return {status="Rejected"}end
        if packet and now<(calls.panel or 0)then return {status="Throttled",message="Wait a moment and reopen."}end
        local d=self.context.state(p)
        if packet then
            calls.panel=now+.15
            if d and not d.adminPanel then d.adminPanel=true;self.context.pause(p)end
        elseif d then d.adminPanel=nil end
        return {status="Ready"}
    end
    if self.busy[p] or now<(calls[verb] or 0) or now<(calls.any or 0) then return {status="Throttled",message="Wait a moment and retry."}end
    calls[verb]=now+(verb=="Commit" and 2 or verb=="Records" and 5 or .75);calls.any=now+.15
    self.busy[p]=true
    local ok,result=pcall(function()
        if verb=="Access" then return {status="Ready",role=role,memory=Run:IsStudio()}end
        if verb=="Overview" then return self:overview(p,role)end
        if verb=="Inspect" and Policy.integer(packet,Run:IsStudio() and -(2^52-1) or 1,2^52-1) and packet~=0 then local target=Players:GetPlayerByUserId(packet);return target and self:inspect(target,role) or {status="Unavailable",message="Player left the server."}end
        if verb=="Preview" then return self:preview(p,packet)end
        if verb=="Commit" then return self:commit(p,packet)end
        if verb=="Resume" and role=="Owner" and type(packet)=="table" and type(packet.month)=="string" and packet.month:match("^%d%d%d%d%-%d%d$") and type(packet.id)=="string" and #packet.id==36 then
            local rows=self.transactions.store:GetAsync(packet.month) or {};local row=rows[packet.id]
            if not row or not mutations[row.action] then return {status="Rejected",message="Only profile mutations can be resumed. Inspect operational actions before repeating."}end
            local allowed,issue,target,data=self:permitted(p,row.args)
            if not allowed then return {status="Rejected",message=issue}end
            local en=copy(row);en.created=os.clock();en.attempted=true;en.data=data;en.revision=data.wallet.revision;en.resumedBy=p.UserId
            local proof=data.wallet.admin.transactions[en.id]
            if proof then en.preview={before=proof.before,after=proof.after}
            else
                local preview,problem=Actions.reduce(en,Progress.merge(nil,data.progress,self.context.levels),Rules.read(data.wallet))
                if not preview then return {status="Rejected",message=problem}end;en.preview=preview
            end
            local entries=self.previews[p] or {};self.previews[p]=entries;entries[en.id]=en
            return {status="Preview",id=en.id,preview=en.preview,action=en.action,target=en.target,reason=en.reason,memory=Run:IsStudio(),message="Review and confirm recovery of the original transaction ID."}
        end
        if verb=="Audit" then
            local month,cursor
            if type(packet)=="table" then month,cursor=packet.month,packet.cursor else month=packet end
            if month~=nil and (type(month)~="string" or not month:match("^%d%d%d%d%-%d%d$") or #month~=7) then return {status="Rejected"}end
            if cursor~=nil and (type(cursor)~="string" or #cursor~=36)then return {status="Rejected"}end
            local rows,nextCursor=self.transactions:recent(role,p.UserId,month,cursor)
            return {status="Ready",rows=rows,next=nextCursor}
        end
        if verb=="Records" and role=="Owner" and type(packet)=="table" then
            if packet.view=="All-Time" or packet.view=="Weekly" then
                local result=copy(self.context.competition:query(p,packet.view))
                result.currentServerPending=count(self.context.competition.jobs)
                local rows=self.context.competition.backend.pending:GetSortedAsync(true,5):GetCurrentPage()
                result.pendingSample={}
                for _,r in rows do
                    local receipt=self.context.competition.backend.journal:GetAsync(r.key)
                    if receipt and receipt.run then table.insert(result.pendingSample,{id=r.key,team=receipt.run.team,finished=receipt.run.finished,delivered=receipt.delivered==true})end
                end
                return result
            end
            if packet.view=="Pair" and Policy.integer(packet.a,1,2^52-1) and Policy.integer(packet.b,1,2^52-1) and packet.a~=packet.b then
                return {status="Ready",canonical=self.context.competition.backend:partner(packet.a,packet.b),message="Canonical team best. Pending delivery is shown on live sessions; projections may be repairing."}
            end
        end
        if verb=="TestLevel" and role=="Owner" and self.context.ephemeral() and Policy.integer(packet,1,100) and self.context.byId[packet] then
            local d=self.context.state(p)
            if not d or self.context.duo:busy(p) then return {status="Rejected",message="Leave Duo before navigating."}end
            self.context.markTest(p,d)
            local success,message=self.context.testLevel(p,packet)
            return {status=success and "MemoryOnly" or "Rejected",message=message}
        end
        return {status="Rejected",message="Unsupported request."}
    end)
    self.busy[p]=nil
    if not ok then return {status="Unavailable",message="Service unavailable. A commit may be pending; retain the transaction ID and retry."}end
    return result
end
return Service
