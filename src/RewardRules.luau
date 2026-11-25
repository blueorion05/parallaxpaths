local Rewards = {}

Rewards.schedule = {
    { tickets = 2 }, { tickets = 1 },
    { tickets = 2, trial = "Speed", duration = 900 },
    { tickets = 1 }, { tickets = 2, trial = "Jump", duration = 900 },
    { tickets = 1, pranks = 1 }, { tickets = 3, trial = "Dual", duration = 900, title = true },
}
Rewards.hintCost = 1
Rewards.daySeconds = 86400
Rewards.gleamTitleCost = 35
Rewards.clearGleams = 10
Rewards.dailyGleams = 5
Rewards.challengeGleams = 5

local function integer(value, fallback)
    return type(value) == "number" and value >= 0 and value <= 2 ^ 52 and value % 1 == 0 and value or fallback
end

function Rewards.read(raw)
    raw = type(raw) == "table" and raw or {}
    local data = table.clone(raw)
    for _, key in { "tickets", "skips", "pranks", "revision", "claims", "lastDay", "challengeDay", "seenRelease", "lastBonus", "gleams" } do
        data[key] = integer(raw[key], 0)
    end
    data.hints = {}
    for id, tier in pairs(type(raw.hints) == "table" and raw.hints or {}) do
        if type(id) == "string" and integer(tonumber(id), 0) >= 9 and integer(tier, 0) >= 1 and tier <= 3 then
            data.hints[id] = tier
        end
    end
    data.trials = {}
    for _, key in { "Speed", "Jump", "Dual" } do
        data.trials[key] = integer(type(raw.trials) == "table" and raw.trials[key], 0)
    end
    data.title = raw.title == true
    data.gleamTitle = raw.gleamTitle == true
    data.gleamClears = table.clone(type(raw.gleamClears) == "table" and raw.gleamClears or {})
    data.optIn = raw.optIn == true
    data.claimHistory = {}
    if type(raw.claimHistory) == "table" then
        for index = math.max(1, #raw.claimHistory - 6), #raw.claimHistory do
            local day = integer(raw.claimHistory[index])
            if day then table.insert(data.claimHistory, day) end
        end
    end
    data.pendingPrank = type(raw.pendingPrank) == "table" and raw.pendingPrank or nil
    if data.pendingPrank and (type(data.pendingPrank.token) ~= "string" or not integer(data.pendingPrank.expires)) then
        data.pendingPrank = nil
    end
    return data
end

function Rewards.day(now)
    return math.floor(now / Rewards.daySeconds)
end

function Rewards.nextReward(data)
    return Rewards.schedule[data.claims % #Rewards.schedule + 1]
end

function Rewards.streak(data, day)
    local expected = data.lastDay
    if expected < day - 1 or expected > day then return 0 end
    local streak = 0
    for index = #data.claimHistory, 1, -1 do
        if data.claimHistory[index] ~= expected then break end
        streak += 1
        expected -= 1
    end
    return streak
end

function Rewards.claim(data, now)
    local day = Rewards.day(now)
    if data.lastDay >= day then return false, "Already claimed today." end
    local reward = Rewards.nextReward(data)
    data.claims += 1
    data.lastDay = day
    table.insert(data.claimHistory, day)
    if #data.claimHistory > 7 then table.remove(data.claimHistory, 1) end
    data.tickets += reward.tickets
    data.gleams += Rewards.dailyGleams
    data.pranks += reward.pranks or 0
    if reward.trial then data.trials[reward.trial] = now + reward.duration end
    if reward.title then data.title = true end
    return true, "Daily reward claimed."
end

function Rewards.challengeMode(day)
    return day % 2 == 0 and "Replay a solved level" or "Solve any level"
end

function Rewards.onClear(data, now, replay)
    local day = Rewards.day(now)
    if data.challengeDay >= day or (day % 2 == 0 and not replay) then return false end
    data.challengeDay = day
    data.tickets += 1
    data.gleams += Rewards.challengeGleams
    return true
end

function Rewards.firstClear(data, id)
    local key = tostring(id)
    if data.gleamClears[key] then return false end
    data.gleamClears[key] = true
    data.gleams += Rewards.clearGleams
    return true
end

function Rewards.applyClears(data, pending)
    local awarded = 0
    for id in pending do
        if Rewards.firstClear(data, id) then awarded += 1 end
    end
    return awarded
end

function Rewards.buyTitle(data)
    if data.gleamTitle then return false, "Gleamkeeper is already owned." end
    if data.gleams < Rewards.gleamTitleCost then return false, "Keep exploring to earn more Gleams." end
    data.gleams -= Rewards.gleamTitleCost
    data.gleamTitle = true
    return true, "Gleamkeeper title unlocked."
end

function Rewards.hint(data, id, tier, count)
    local key = tostring(id)
    local unlocked = data.hints[key] or 0
    if tier < 1 or tier > count or tier > unlocked + 1 or tier % 1 ~= 0 then
        return false, "Unlock the earlier hint first."
    end
    if tier <= unlocked then return false, "Already unlocked." end
    if data.tickets < Rewards.hintCost then return false, "Claim a daily reward to earn more tickets." end
    data.tickets -= Rewards.hintCost
    data.hints[key] = tier
    return true, "Hint unlocked."
end

function Rewards.hasTrial(data, item, now)
    return (data.trials[item] or 0) > now
end

return Rewards
