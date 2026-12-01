local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserService=game:GetService("UserService")
local R=require(script.Parent.ParallaxDuoRecords)
local Service={};Service.__index=Service
Service.perfectSynchronyBadgeId=0 -- Disabled until an authenticated badge for this universe is configured.
function Service.new(context,remote)
    local self=setmetatable({context=context,remote=remote,backend=require(script.Parent.ParallaxDuoCompetition).new(require(script.Parent.ParallaxDuoStorage).open()),
        cache={},names={},queries={},jobs={},closing=false},Service)
    remote.OnServerEvent:Connect(function(p,view,partner,...)
        if select("#",...)>0 or type(view)~="string" or not table.find({"All-Time","Weekly","Friends","Mine","Partner"},view)then return end
        local d=context.state(p);local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local board=workspace:FindFirstChild("DuoRecordsPanel",true)
        if not d or d.stage~=0 or p:GetAttribute("ParallaxDuoBusy")or not root or not board or (root.Position-board.Position).Magnitude>38 then return end
        local q=self.queries[p]
        if q and (q.busy or os.clock()-q.at<3)then return end
        if view=="Partner"and (type(partner)~="number"or partner%1~=0 or partner<=0 or partner>=2^52 or partner==p.UserId)then return end
        q={busy=true,at=os.clock()};self.queries[p]=q
        task.spawn(function()
            local ok,result=pcall(self.query,self,p,view,partner)
            if p.Parent==Players then remote:FireClient(p,view,ok and result or {status="Unavailable",message="Records temporarily unavailable. Try again shortly."})end
            q.busy=false
        end)
    end)
    Players.PlayerRemoving:Connect(function(p)self.queries[p]=nil;self.cache["Mine/"..p.UserId]=nil;self.cache["Friends/"..p.UserId]=nil end)
    task.spawn(function()
        while not self.closing do
            pcall(self.backend.repair,self.backend,5)
            for p in Players:GetPlayers()do
                local d=context.state(p)
                if d and (not d.duoRewardsAt or os.clock()-d.duoRewardsAt>120)then self:load(p)end
            end
            task.wait(20)
        end
    end)
    game:BindToClose(function()
        self.closing=true;local deadline=os.clock()+25
        repeat
            local pending=false;for _ in self.jobs do pending=true;break end
            if not pending then break end
            task.wait(.2)
        until os.clock()>deadline
        -- Already-committed receipts remain in the durable outbox across shutdown.
    end)
    return self
end
function Service:load(p)
    local d=self.context.state(p);if not d then return end
    d.duoRewardsAt=os.clock()
    local ok,rewards=pcall(self.backend.rewards.GetAsync,self.backend.rewards,tostring(p.UserId))
    if not ok then d.duoRewardsAt=os.clock()-100;return end
    if self.context.state(p)~=d or not d.wallet then return end
    d.duoRewards=rewards;R.apply(d.wallet,rewards);self.context.send(p)
    if not RunService:IsStudio()and rewards and rewards.perfect and Service.perfectSynchronyBadgeId>0 and not rewards.badgeDelivered then
        local success,awarded=pcall(function()return game:GetService("BadgeService"):AwardBadgeAsync(p.UserId,Service.perfectSynchronyBadgeId)end)
        if success and awarded then pcall(function()self.backend.rewards:UpdateAsync(tostring(p.UserId),function(old)
            if not old then return nil end;local r=table.clone(old);r.badgeDelivered=true;return r
        end)end)end
    end
end
function Service:complete(s,valid,notify)
    if s.competition then return end -- Capture and guard synchronously before any persistence yield.
    if not valid then s.competition={status="Unranked",message="Run could not be verified for permanent records."};return end
    if RunService:IsStudio()then
        s.competition={status="Studio",message="Studio run · no permanent records or rewards"};return
    end
    local run=s.run
    local t=table.freeze({id=s.id,team=R.team(s.pilot.UserId,s.pathfinder.UserId),pilot=s.pilot.UserId,pathfinder=s.pathfinder.UserId,
        ms=run.durationMs,finished=run.finishedUtc,deaths=run.deaths,week=R.week(run.finishedUtc),season=R.season})
    s.competition={status="Saving",message="Saving verified team record…"}
    self.jobs[t.id]=t
    task.spawn(function()
        local function report(value)if s.id==t.id then s.competition=value end end
        local delivered=false
        for attempt=1,6 do
            local ok,result=pcall(self.backend.submit,self.backend,t)
            if ok then
                report(result);delivered=true
                for _,p in {s.pilot,s.pathfinder}do self:load(p)end
                break
            end
            -- Distinguish a durable eligible receipt from a request still only in memory.
            local known,receipt=pcall(self.backend.journal.GetAsync,self.backend.journal,t.id)
            report({status=known and receipt and "Pending"or "Unsaved",message=known and receipt and "Verified completion stored · records/rewards delivery pending"or "Save unavailable · retrying; record not confirmed"})
            notify();task.wait(math.min(20,2^attempt))
        end
        self.jobs[t.id]=nil
        if not delivered then
            local known,receipt=pcall(self.backend.journal.GetAsync,self.backend.journal,t.id)
            report({status=known and receipt and "Pending"or "Unsaved",message=known and receipt and "Verified completion stored · delivery will retry"or "Save unavailable · permanent record not confirmed"})
        end
        notify()
    end)
end
function Service:identities(rows)
    local ids,seen={},{}
    for _,row in rows do for _,id in row.users do
        local old=self.names[id]
        if not seen[id]and (not old or os.clock()-old.at>600)then seen[id]=true;table.insert(ids,id)end
    end end
    if #ids>0 then
        local lookup=self.nameLookup or function(userIds)return UserService:GetUserInfosByUserIdsAsync(userIds)end
        local ok,infos=pcall(lookup,ids)
        if ok then for _,info in infos do self.names[info.Id]={name=info.Username,at=os.clock()}end end
    end
    for _,row in rows do
        row.names={};for _,id in row.users do
            local p=Players:GetPlayerByUserId(id);local cached=self.names[id]
            table.insert(row.names,p and p.Name or cached and cached.name or "User "..id)
        end
    end
    local count=0;for _ in self.names do count+=1 end
    if count>400 then self.names={}end
end
function Service:query(p,view,partner)
    local week,start,finish=R.week(os.time());local key=view..((view=="Mine"or view=="Friends")and "/"..p.UserId or "")..(view=="Weekly"and "/"..week or "")
    local old=self.cache[key];if old and os.clock()-old.at<120 and view~="Partner"then return old.value end
    local rows,repairing={},false
    local coverage="Top 50 verified teams · refreshed every two minutes"
    if view=="Partner"then
        local record=self.backend:partner(p.UserId,partner)
        if record then rows={{team=record.team,users=record.users,ms=record.best.ms,best=record.best,latest=record.latest}}end
        coverage="Your exact team record with this UserId"
    elseif view=="Friends"then
        local lookup=self.friendLookup or function(id)return Players:GetFriendsAsync(id)end
        local ids={};local ok,pages=pcall(lookup,p.UserId)
        if not ok then error("Friendship service unavailable")end
        -- One API page only (at most 100), then 8 friends. Never persist friendship lists.
        for i,friend in pages:GetCurrentPage()do if i>100 then break end;table.insert(ids,friend.Id)end
        table.sort(ids);while #ids>8 do table.remove(ids)end
        local seen={}
        local function add(user,limit)
            local found,partial=self.backend:top("All-Time",week,limit,user);repairing=repairing or partial
            for _,row in found do if not seen[row.team]then seen[row.team]=true;table.insert(rows,row)end end
        end
        add(p.UserId,20);for _,id in ids do add(id,3)end
        table.sort(rows,function(a,b)if a.ms==b.ms then return a.team<b.team end;return a.ms<b.ms end)
        for rank,row in rows do row.rank=rank end
        coverage="Sample: your best 20 teams + best 3 of up to 8 friends (lowest IDs on first friends page, max 100). Ranks within sample."
    else
        rows,repairing=self.backend:top(view,week,50,view=="Mine"and p.UserId or nil)
        if view=="Mine"then coverage="Your 50 fastest partner teams · exact partner lookup also available"end
    end
    self:identities(rows)
    local result={status=repairing and "Repairing"or "Ready",rows=rows,coverage=coverage,weekStart=start,weekEnd=finish,
        memory=self.backend.storage.memory,refreshed=os.time()}
    if view~="Partner"then self.cache[key]={at=os.clock(),value=result}end
    return result
end
return Service
