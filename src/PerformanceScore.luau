-- Server only. Call finish ONLY after existing portal/movement/evidence validation.
local Replicated=game:GetService("ReplicatedStorage")
local Config=require(Replicated.ParallaxLevelRewards)
local Registry=require(Replicated.ParallaxLevelRegistry)
local Spheres=require(Replicated.ParallaxSphereCatalogue)
local Score={}
local Admin=require(script.Parent.ParallaxAdminState)
local byId={}
for _,level in Registry do if level.available and not level.placeholder then byId[level.id]=level end end
local function ms(value)
    return type(value)=="number" and value==value and value>=1 and value<2^52 and value%1==0 and value or nil
end
function Score.read(raw)
    raw=type(raw)=="table" and raw or {}
    local result={schema=2,season=Config.season,total=0,levels={}}
    for key,value in pairs(type(raw.levels)=="table" and raw.levels or {}) do
        local level=byId[tonumber(key)]
        if not level or key~=tostring(level.id) or type(value)~="table" then continue end
        local best,assisted=ms(value.bestMs),ms(value.assistedMs)
        if best or assisted then
            local reward=best and Config.score(best,Config.config(level)) or 0
            result.levels[tostring(level.id)]={bestMs=best,assistedMs=assisted,reward=reward,
                hinted=value.hinted==true,assistedReason=type(value.assistedReason)=="string" and string.sub(value.assistedReason,1,48) or nil}
            result.total+=reward
        end
    end
    return result
end
function Score.begin(data, now, character)
    data.performanceAttempt={stage=data.stage,epoch=data.commerceAttempt,started=now,character=character,
        assisted=data.isDriver==true,reason=data.isDriver and "Guide" or nil}
end
function Score.assist(data, reason)
    local a=data.performanceAttempt
    if a and not a.finished then a.assisted,a.reason=true,a.reason or reason end
end
function Score.finish(data, now, character)
    if data.adminTesting then return nil end
    local a=data.performanceAttempt
    if not a or a.finished or a.stage~=data.stage or a.epoch~=data.commerceAttempt
        or a.character~=character or not byId[data.stage] or now<=a.started then return nil end
    a.finished=true
    local elapsed=math.ceil((now-a.started)*1000)
    if not ms(elapsed) then return nil end
    return {stage=a.stage,milliseconds=elapsed,assisted=a.assisted==true,reason=a.reason,hinted=a.hinted==true,
        season=Config.season,epoch=a.epoch}
end
function Score.apply(score, run)
    if type(run)~="table" or run.season~=Config.season or not byId[run.stage] or not ms(run.milliseconds) then return false end
    local key=tostring(run.stage)
    local record=score.levels[key] or {reward=0}
    score.levels[key]=record
    local field=run.assisted and "assistedMs" or "bestMs"
    local improved=not record[field] or run.milliseconds<record[field]
    local before=record.reward
    if improved then
        record[field]=run.milliseconds
        if run.assisted then record.assistedReason=run.reason
        else record.reward=math.max(before,Config.score(run.milliseconds,Config.config(byId[run.stage])));record.hinted=run.hinted end
    end
    score.total+=record.reward-before
    return improved,record.reward-before
end
function Score.applyPending(wallet,pending)
    local changed=0
    for _,run in pending or {} do if Score.apply(wallet.performance,run) then changed+=1 end end
    wallet.gleams=wallet.performance.total
    Score.unlock(wallet)
    return changed
end
function Score.unlock(wallet)
    for _,item in Spheres.items do
        local current,total=Spheres.progress(item,wallet.performance,byId,Config)
        if (item.kind=="Default" or item.kind=="Milestone" or item.kind=="Mastery") and current>=total then wallet.ownedSpheres[item.key]=true end
    end
end
function Score.summary(wallet, levels)
    local result={levels={},maximum=0,earned=0,clearedMaximum=0,eligibleClears=0}
    for _,level in levels do
        if level.placeholder then continue end
        local c=Config.config(level)
        local r=wallet.performance.levels[tostring(level.id)] or {}
        result.levels[tostring(level.id)]={gleams=r.reward or 0,maximum=c.maximum,bestMs=r.bestMs,assistedMs=r.assistedMs}
        result.maximum+=c.maximum;result.earned+=r.reward or 0
        if r.bestMs then result.clearedMaximum+=c.maximum;result.eligibleClears+=1 end
    end
    result.mastery=result.maximum>0 and result.earned/result.maximum or 0
    result.efficiency=result.clearedMaximum>0 and result.earned/result.clearedMaximum or 0
    result.remaining=result.maximum-result.earned
    return result
end
-- Only server-verified Marketplace ownership may call this grant path.
function Score.entitlement(wallet,key)
    local changed=false
    for _,item in Spheres.items do
        if item.entitlement==key and not wallet.ownedSpheres[item.key] then
            wallet.ownedSpheres[item.key]=true;changed=true
        end
    end
    return changed
end
function Score.collection(wallet,levels)
    local active={} for _,level in levels do active[level.id]=level end
    local maximum=0 for _,level in levels do if level.available and not level.placeholder then maximum+=Config.config(level).maximum end end
    local items,nextUnlock={},nil
    for _,item in Spheres.items do
        local progress,total,requirement=Spheres.progress(item,wallet.performance,active,Config)
        local owned=Admin.owns(wallet,"Sphere",item.key)
        if item.threshold and item.threshold>maximum then requirement..=" · "..maximum.." IQ currently obtainable" end
        table.insert(items,{key=item.key,name=item.name,kind=item.kind,category=item.category,official=item.official,legacy=item.legacy,
            art=item.art,detail=item.detail,progress=progress,total=total,requirement=requirement,
            owned=owned,equipped=wallet.equippedSphere==item.key})
        if item.kind=="Milestone" and not owned and item.threshold<=maximum and not nextUnlock then nextUnlock={name=item.name,progress=progress,total=total} end
    end
    return items,nextUnlock
end
return Score
