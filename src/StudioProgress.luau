-- PP-DEV-001. Progress only, in a fixed Studio namespace. Never a production adapter.
local Run=game:GetService("RunService")
local Storage=game:GetService("ServerStorage")
local DataStore=game:GetService("DataStoreService")
local Http=game:GetService("HttpService")
local Progress=require(script.Parent.ParallaxProgression)
local Studio={}
Studio.__index=Studio
local STORE_NAME="ParallaxPaths_STUDIO_Progress_v1"
Studio.storeName=STORE_NAME

function Studio.manualPolicy(isStudio,placeId,attributes)
    if not isStudio or placeId~=127176765363804 or attributes.ParallaxStudioProfile~="Manual" then return false end
    -- Fixtures always win, even when Manual is saved in the development place.
    for name,value in attributes do
        if value~=nil and (name:sub(1,12)=="ParallaxTest" or name=="ParallaxMonetizationTest") then return false end
    end
    return true
end

function Studio.open(levels)
    if not Studio.manualPolicy(Run:IsStudio(),game.PlaceId,Storage:GetAttributes()) then return nil end
    local slot=Storage:GetAttribute("ParallaxStudioProfileSlot") or "manual"
    if not (type(slot)=="string" and #slot>=1 and #slot<=16 and slot:match("^[%w_%-]+$")) then
        warn("[PARALLAX STUDIO] Invalid profile slot; using ephemeral memory")
        return nil
    end
    return setmetatable({store=DataStore:GetDataStore(STORE_NAME,"place_"..game.PlaceId),
        slot=slot,owner=Http:GenerateGUID(false),levels=levels,entries={},pending={},workers={}},Studio)
end

function Studio:key(player)
    assert(Run:IsStudio(),"Studio only")
    return self.slot.."/user_"..player.UserId
end

function Studio:load(player)
    assert(Run:IsStudio(),"Studio only")
    local key=self:key(player)
    -- Claim a session fence. Older Studio sessions cannot overwrite this session.
    local value=self.store:UpdateAsync(key,function(old)
        old=type(old)=="table" and old or {}
        return {schema=1,owner=self.owner,generation=tonumber(old.generation) or 0,
            progress=type(old.progress)=="table" and old.progress or nil,active=old.active}
    end)
    self.entries[key]={generation=value.generation}
    return Progress.read(value.progress),value.active
end

function Studio:payload(data)
    -- Targets never become saved progression or saved active destinations.
    return {progress=Progress.merge(nil,data.studioTarget and data.studioNormalProgress or data.progress,self.levels),
        active=data.duoPrototype and 0 or (data.studioTarget and data.studioResumeStage or data.stage)}
end

function Studio:write(key,payload)
    assert(Run:IsStudio(),"Studio only")
    local entry=assert(self.entries[key],"Studio profile was not loaded")
    local generation=entry.generation
    local accepted=false
    self.store:UpdateAsync(key,function(old)
        accepted=false
        if type(old)~="table" or old.owner~=self.owner or old.generation~=generation then return nil end
        accepted=true
        return {schema=1,owner=self.owner,generation=generation,
            progress=payload.progress,active=payload.active}
    end)
    assert(accepted,"Studio profile changed in another session; restart Play before saving")
end

function Studio:queue(player,data)
    if not Run:IsStudio() or not self.entries[self:key(player)] then return end
    local key=self:key(player)
    if self.entries[key].resetting then return end
    self.pending[key]=self:payload(data)
    if self.workers[key] then return end
    self.workers[key]=true
    task.spawn(function()
        task.wait(2) -- Coalesce nearby clears, entries and tutorial changes.
        while self.pending[key] do
            local payload=self.pending[key]
            self.pending[key]=nil
            local ok,issue=pcall(self.write,self,key,payload)
            if not ok then
                warn("[PARALLAX STUDIO] Development save failed:",issue)
                if not self.pending[key] then self.pending[key]=payload end
                self.workers[key]=nil
                player:SetAttribute("ParallaxStudioProgressStatus","Save failed; use /pp save to retry")
                return
            end
            player:SetAttribute("ParallaxStudioProgressStatus","Saved")
            if self.pending[key] then task.wait(2) end
        end
        self.workers[key]=nil
    end)
end

function Studio:flush(player,data)
    assert(Run:IsStudio(),"Studio only")
    assert(self.entries[self:key(player)],"Development persistence is unavailable; restart Play after fixing API access")
    self:queue(player,data)
    local key=self:key(player)
    local deadline=os.clock()+18
    repeat task.wait(.05) until not self.workers[key] or os.clock()>deadline
    assert(not self.workers[key] and not self.pending[key],"Development save did not finish")
end

function Studio:reset(player)
    assert(Run:IsStudio(),"Studio only")
    local key=self:key(player)
    local entry=assert(self.entries[key],"Studio profile was not loaded")
    entry.resetting=true
    local deadline=os.clock()+18
    repeat task.wait(.05) until not self.workers[key] or os.clock()>deadline
    if self.workers[key] then entry.resetting=nil;error("Wait for the current save before resetting") end
    self.pending[key]=nil
    local generation=entry.generation+1
    local accepted=false
    local ok,issue=pcall(function() self.store:UpdateAsync(key,function(old)
        accepted=false
        if type(old)~="table" or old.owner~=self.owner or old.generation~=entry.generation then return nil end
        accepted=true
        return {schema=1,owner=self.owner,generation=generation,active=1,
            progress=Progress.merge(nil,Progress.read(nil),self.levels)}
    end) end)
    entry.resetting=nil
    assert(ok,issue)
    assert(accepted,"Development reset refused: another Studio session owns this profile")
    entry.generation=generation
end

return Studio
