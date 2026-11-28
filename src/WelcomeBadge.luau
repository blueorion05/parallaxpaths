-- Independent of progression and initialization; native Roblox notification only.
local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Welcome = {}
Welcome.__index = Welcome

function Welcome.new(id, dependencies)
    local deps = dependencies or {}
    return setmetatable({id=id,service=deps.service or BadgeService,
        spawn=deps.spawn or task.spawn, wait=deps.wait or task.wait,
        connected=deps.connected or function(player) return player.Parent == Players end,
        studio=if deps.studio == nil then RunService:IsStudio() else deps.studio,
        pending=setmetatable({}, {__mode="k"})}, Welcome)
end

function Welcome:join(player)
    if self.studio or type(self.id) ~= "number" or self.id <= 0 or self.pending[player] then return end
    self.pending[player] = true
    self.spawn(function()
        local success = false
        for attempt = 1, 3 do
            if not self.connected(player) then break end
            local ok, owned = pcall(self.service.UserHasBadgeAsync, self.service, player.UserId, self.id)
            if ok and owned then success = true; break end
            if ok and owned == false and self.connected(player) then
                local infoOK, info = pcall(self.service.GetBadgeInfoAsync, self.service, self.id)
                if infoOK and type(info) == "table" then
                    if not info.IsEnabled then break end
                    if self.connected(player) then
                        local awarded, result = pcall(self.service.AwardBadgeAsync, self.service, player.UserId, self.id)
                        if awarded and result == true then success = true; break end
                    end
                end
            end
            if attempt < 3 and self.connected(player) then self.wait(attempt * 2) end
        end
        if not success and self.connected(player) then warn("Welcome badge could not be confirmed this session") end
        -- Retain the session guard. A later join retries; respawns never duplicate work.
    end)
end

return Welcome
