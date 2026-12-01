-- Durable completion outbox -> canonical minima -> ordered projections -> entitlements.
-- All reducers are idempotent; no bounded receipt list can later double-count a run.
local R=require(script.Parent.ParallaxDuoRecords)
local Competition={};Competition.__index=Competition
function Competition.new(storage)
    return setmetatable({storage=storage,records=storage:store("Teams",false),journal=storage:store("Runs",false),
        rewards=storage:store("Rewards",false),pending=storage:store("Pending",true)},Competition)
end
function Competition:ordered(name)return self.storage:store(name,true)end
function Competition:best(store,key,value)
    store:UpdateAsync(key,function(old)return if type(old)=="number"then math.min(old,value)else value end)
end
function Competition:deliver(t)
    local receipt=self.journal:GetAsync(t.id)
    assert(receipt and R.same(receipt.run,t),"Missing/mismatched verified receipt")
    if receipt.delivered then self.pending:RemoveAsync(t.id);return receipt end
    local team=self.records:UpdateAsync(t.team,function(old)return R.merge(old,t)end)
    local week=self.records:UpdateAsync("w"..t.week.."/"..t.team,function(old)return R.merge(old,t)end)
    self:best(self:ordered("All"),t.team,team.best.ms)
    self:best(self:ordered("W"..t.week),t.team,week.best.ms)
    local delivered={}
    for _,user in team.users do
        -- No main-profile lease required; rewards survive an immediate departure.
        delivered[tostring(user)]=self.rewards:UpdateAsync(tostring(user),function(old)return R.reward(old,t,user)end)
        self:best(self:ordered("U"..user),t.team,team.best.ms)
    end
    local result=self.journal:UpdateAsync(t.id,function(old)
        assert(old and R.same(old.run,t));local nextValue=table.clone(old)
        nextValue.delivered=true;return nextValue
    end)
    self.pending:RemoveAsync(t.id)
    return result,team,delivered
end
function Competition:submit(t)
    assert(R.valid(t)and t.team==R.team(t.pilot,t.pathfinder)and t.week==R.week(t.finished)and t.season==R.season,"Invalid verified transaction")
    -- Queue first: a crash after the journal commit remains discoverable by another server.
    self.pending:UpdateAsync(t.id,function(old)return old or t.finished end)
    local knownPrevious=self.records:GetAsync(t.team)
    local receipt=self.journal:UpdateAsync(t.id,function(old)
        if old then assert(R.same(old.run,t),"Run identity collision");return old end
        return {schema=1,run=t,delivered=false,previousMs=knownPrevious and knownPrevious.best.ms}
    end)
    local _,team,rewards=self:deliver(receipt.run)
    team=team or self.records:GetAsync(t.team)
    if not rewards then
        rewards={};for _,user in team.users do rewards[tostring(user)]=self.rewards:GetAsync(tostring(user))end
    end
    return {status="Saved",bestMs=team.best.ms,previousMs=receipt.previousMs,
        improved=team.best.id==t.id and (not receipt.previousMs or t.ms<receipt.previousMs),
        improvementMs=receipt.previousMs and math.max(0,receipt.previousMs-t.ms)or nil,rewards=rewards}
end
function Competition:repair(limit)
    local rows=self.pending:GetSortedAsync(true,limit or 5):GetCurrentPage()
    local repaired=0
    for _,row in rows do
        local ok=pcall(function()
            local receipt=self.journal:GetAsync(row.key)
            if receipt then self:deliver(receipt.run);repaired+=1
            else
                -- Queue-before-journal crash: retain discoverability without starving later work.
                self.pending:UpdateAsync(row.key,function(old)return math.max(old or 0,os.time()+60)end)
            end
        end)
        if not ok then
            pcall(function()self.pending:UpdateAsync(row.key,function(old)return math.max(old or 0,os.time()+60)end)end)
        end
    end
    return repaired
end
function Competition:top(view,week,limit,user)
    local name=if user then "U"..user elseif view=="Weekly"then "W"..week else "All"
    local rows=self:ordered(name):GetSortedAsync(true,limit or 50):GetCurrentPage()
    local result={};local repairing=false
    for rank,row in rows do
        local key=(view=="Weekly"and not user)and "w"..week.."/"..row.key or row.key
        local record=self.records:GetAsync(key)
        if record and record.best and record.best.ms==row.value then
            table.insert(result,{rank=rank,team=row.key,users=record.users,ms=record.best.ms,latest=record.latest,best=record.best})
        else
            repairing=true
            if record and record.best then self:best(self:ordered(name),row.key,record.best.ms)end
            -- A contradictory row is never represented as a verified rank.
        end
    end
    return result,repairing
end
function Competition:partner(user,partner)
    return self.records:GetAsync(R.team(user,partner))
end
return Competition
