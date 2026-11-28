local Rewards = {}
local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("ParallaxGleamCatalogue"))

Rewards.starterSphere = "sphere.blue.v1"
Rewards.auroraSphere = "sphere.aurora.v1"
Rewards.intro = {
    { tickets = 1 }, { gleams = 15 }, { tickets = 1 }, { gleams = 25 },
    { tickets = 2 }, { gleams = 50 }, { sphere = Rewards.auroraSphere },
}
Rewards.weekly = {
    { gleams = 15 }, { gleams = 20 }, { tickets = 1 }, { gleams = 25 },
    { gleams = 30 }, { tickets = 1 }, { gleams = 75 },
}
Rewards.preferences = table.freeze({ quality = 2, reduceMotion = false, volume = 60, cameraSpeed = 1, hints = true })

function Rewards.validPreference(key, value)
    if key == "quality" then return value == 1 or value == 2 or value == 3 end
    if key == "cameraSpeed" then return value == 0.7 or value == 1 or value == 1.5 end
    if key == "volume" then
        return type(value) == "number" and value >= 0 and value <= 100 and value % 20 == 0
    end
    return (key == "hints" or key == "reduceMotion") and type(value) == "boolean"
end
Rewards.hintCost = 1
Rewards.daySeconds = 86400
Rewards.gleamTitleCost = 35
Rewards.clearGleams = 10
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
    data.vipAura = raw.vipAura ~= false
    local spheres = type(raw.ownedSpheres) == "table" and raw.ownedSpheres or {}
    data.ownedSpheres = table.clone(spheres)
    data.ownedSpheres[Rewards.starterSphere] = true
    local sphereItem = Catalogue.byKey[raw.equippedSphere]
    local validSphere = raw.equippedSphere == Rewards.auroraSphere or (sphereItem and sphereItem.kind == "Sphere")
    data.equippedSphere = validSphere and spheres[raw.equippedSphere] == true and raw.equippedSphere or Rewards.starterSphere
    data.ownedCosmetics = table.clone(type(raw.ownedCosmetics) == "table" and raw.ownedCosmetics or {})
    if data.title then data.ownedCosmetics["title.trailblazer"] = true end
    if data.gleamTitle then data.ownedCosmetics["title.gleamkeeper"] = true end
    data.equippedCosmetics = {}
    local equipped = type(raw.equippedCosmetics) == "table" and raw.equippedCosmetics or {}
    for _, kind in {"Title", "Trail", "Completion"} do
        local key = equipped[kind]
        if kind == "Title" and key == nil then
            key = data.gleamTitle and "title.gleamkeeper" or (data.title and "title.trailblazer") or ""
        end
        local item = Catalogue.byKey[key]
        data.equippedCosmetics[kind] = item and item.kind == kind and data.ownedCosmetics[key] == true and key or ""
    end
    data.weeklyClaims = integer(raw.weeklyClaims, 0)
    data.introHistory = {}
    if type(raw.introHistory) == "table" then
        for index = math.max(1, #raw.introHistory - 6), #raw.introHistory do
            local day = integer(raw.introHistory[index])
            if day then table.insert(data.introHistory, day) end
        end
    end
    data.preferences = table.clone(Rewards.preferences)
    if type(raw.preferences) == "table" then
        for key in Rewards.preferences do
            if Rewards.validPreference(key, raw.preferences[key]) then data.preferences[key] = raw.preferences[key] end
        end
    end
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

function Rewards.streak(data, day, history)
    history = history or data.claimHistory
    local expected = data.lastDay
    if expected < day - 1 or expected > day then return 0 end
    local streak = 0
    for index = #history, 1, -1 do
        if history[index] ~= expected then break end
        streak += 1
        expected -= 1
    end
    return streak
end

function Rewards.calendar(data, day)
    if data.ownedSpheres[Rewards.auroraSphere] == true then
        local completed = data.weeklyClaims % #Rewards.weekly
        local index = if data.lastDay == day then (data.weeklyClaims - 1) % #Rewards.weekly + 1 else completed + 1
        -- Show the introductory milestone for the rest of the day it was earned.
        if data.weeklyClaims > 0 or data.lastDay ~= day then
            return Rewards.weekly, index, if data.lastDay == day then index else completed
        end
    end
    local streak = Rewards.streak(data, day, data.introHistory)
    return Rewards.intro, math.clamp(streak + (data.lastDay < day and 1 or 0), 1, 7), streak
end

-- Receipts and admin grants deliberately bypass this gameplay multiplier.
function Rewards.earnedGleams(amount, multiplier)
    return math.floor(amount * (multiplier or 1))
end

function Rewards.dailyReward(reward, multiplier, bonus)
    local effective = table.clone(reward)
    effective.gleams = Rewards.earnedGleams(reward.gleams or 0, multiplier) + (bonus or 0)
    return effective
end

function Rewards.claim(data, now, multiplier, bonus)
    local day = Rewards.day(now)
    if data.lastDay >= day then return false, "Already claimed today." end
    local schedule, index, streak = Rewards.calendar(data, day)
    local reward = Rewards.dailyReward(schedule[index], multiplier, bonus)
    if schedule == Rewards.intro then
        if streak == 0 then table.clear(data.introHistory) end
        table.insert(data.introHistory, day)
    else
        data.weeklyClaims += 1
    end
    data.claims += 1
    data.lastDay = day
    table.insert(data.claimHistory, day)
    if #data.claimHistory > 7 then table.remove(data.claimHistory, 1) end
    data.tickets += reward.tickets or 0
    data.gleams += reward.gleams or 0
    if reward.sphere then data.ownedSpheres[reward.sphere] = true end
    return true, "Daily reward claimed.", reward
end

function Rewards.equip(data, id)
    local item = Catalogue.byKey[id]
    if (id ~= Rewards.starterSphere and id ~= Rewards.auroraSphere and not (item and item.kind == "Sphere")) or data.ownedSpheres[id] ~= true then
        return false, "This sphere is locked."
    end
    if data.equippedSphere == id then return false end
    data.equippedSphere = id
    return true, "Sphere equipped."
end

function Rewards.challengeMode(day)
    return day % 2 == 0 and "Replay a solved level" or "Solve any level"
end

function Rewards.onClear(data, now, replay, multiplier)
    local day = Rewards.day(now)
    if data.challengeDay >= day or (day % 2 == 0 and not replay) then return false end
    data.challengeDay = day
    data.gleams += Rewards.earnedGleams(Rewards.challengeGleams, multiplier)
    return true
end

function Rewards.firstClear(data, id, multiplier)
    local key = tostring(id)
    if data.gleamClears[key] then return false end
    data.gleamClears[key] = true
    data.gleams += Rewards.earnedGleams(Rewards.clearGleams, multiplier)
    return true
end

function Rewards.applyClears(data, pending)
    local awarded = 0
    for id, multiplier in pending do
        if Rewards.firstClear(data, id, type(multiplier) == "number" and multiplier or 1) then awarded += 1 end
    end
    return awarded
end

function Rewards.buyTitle(data)
    if data.gleamTitle then return false, "Gleamkeeper is already owned." end
    if data.gleams < Rewards.gleamTitleCost then return false, "Keep exploring to earn more Gleams." end
    data.gleams -= Rewards.gleamTitleCost
    data.gleamTitle = true
    data.ownedCosmetics["title.gleamkeeper"] = true
    data.equippedCosmetics.Title = "title.gleamkeeper"
    return true, "Gleamkeeper title unlocked."
end

function Rewards.buyGleams(data, key, now, ownedPasses)
    local item = Catalogue.byKey[key]
    if not item or not item.cost then return false, "Item unavailable." end
    if item.kind == "Trial" then
        local blocked, reason = Catalogue.trialCovered(data, ownedPasses, item.coil, now)
        if blocked then return false, reason end
    elseif (item.kind == "Sphere" and data.ownedSpheres[key] == true) or data.ownedCosmetics[key] == true then
        return false, "Already owned."
    end
    if data.gleams < item.cost then return false, "Not enough Gleams." end
    data.gleams -= item.cost
    if item.kind == "Trial" then
        data.trials[item.coil] = now + item.seconds -- Absolute expiry; never refreshed by lifecycle events.
        return true, item.name .. " started. Equip it in your Backpack."
    elseif item.kind == "Sphere" then data.ownedSpheres[key] = true
    else data.ownedCosmetics[key] = true end
    return true, item.name .. " unlocked permanently."
end

function Rewards.equipCosmetic(data, key, kind)
    if kind ~= "Title" and kind ~= "Trail" and kind ~= "Completion" then return false, "Invalid cosmetic type." end
    if key ~= "" then
        local item = Catalogue.byKey[key]
        if not item or item.kind ~= kind or data.ownedCosmetics[key] ~= true then return false, "This cosmetic is locked." end
    end
    if data.equippedCosmetics[kind] == key then return false end
    data.equippedCosmetics[kind] = key
    return true, key == "" and "Cosmetic unequipped." or "Cosmetic equipped."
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
