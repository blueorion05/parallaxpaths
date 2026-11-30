-- Server-only initial-spawn staging. Never pauses, offsets or resets a scored run.
local Players=game:GetService("Players")
local Gate={}
Gate.__index=Gate

function Gate.new(folder)
    local self=setmetatable({records={}},Gate)
    local remote=Instance.new("RemoteEvent")
    remote.Name,remote.Parent="JoinPresentation",folder
    remote.OnServerEvent:Connect(function(player,action,...)
        if select("#",...)~=0 or (action~="Begin" and action~="Finish") then return end
        local r=self.records[player]
        if not r or r.released then return end
        if not r.began then
            r.began=os.clock()
            player:SetAttribute("ParallaxJoinGateDeadline",workspace:GetServerTimeNow()+30.75)
            -- Presentation fail-open is 30s including reveal. Allow delivery/frame slack.
            task.delay(30.75,function() self:release(player,r,"Presentation timeout") end)
        end
        if action=="Finish" and not r.requested then
            r.requested=true
            task.delay(math.max(0,r.began+5-os.clock()),function() self:release(player,r,"Revealed") end)
        end
    end)
    Players.PlayerRemoving:Connect(function(player) self.records[player]=nil end)
    return self
end

function Gate:attach(player,data,activate)
    local r={data=data,activate=activate}
    self.records[player]=r
    data.joinStaging=true
    player:SetAttribute("ParallaxJoinGateReleased",false)
    -- Broken/missing bootstrap recovery. A client starting after this skips the stale cover.
    task.delay(45,function()
        if not r.began then self:release(player,r,"Bootstrap timeout") end
    end)
end

function Gate:blocked(player)
    local r=self.records[player]
    return r~=nil and not r.released
end

function Gate:hold(player,root)
    local r=self.records[player]
    if not r or r.released then return false end
    r.root=root
    root.Anchored=true
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    player:SetAttribute("ParallaxAttemptStartedAt",nil)
    return true
end

function Gate:release(player,r,reason)
    if self.records[player]~=r or r.released or player.Parent~=Players then return end
    -- Once per connection, before ANY Score.begin. Later requests cannot touch a run.
    r.released=true
    r.data.joinStaging=nil
    if r.root and r.root.Parent then
        r.root.AssemblyLinearVelocity=Vector3.zero
        r.root.AssemblyAngularVelocity=Vector3.zero
        r.root.Anchored=false
    end
    player:SetAttribute("ParallaxJoinGateReleased",true)
    player:SetAttribute("ParallaxJoinGateReason",reason)
    r.activate()
end

return Gate
