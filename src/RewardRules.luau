local Rewards = {}
local Hints = require(script.Parent.ParallaxPuzzleHints)
local Score = require(script.Parent.ParallaxPerformanceScore)
local LevelRewards = require(game.ReplicatedStorage.ParallaxLevelRewards)
local Spheres = require(game.ReplicatedStorage.ParallaxSphereCatalogue)
local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("ParallaxGleamCatalogue"))

Rewards.starterSphere = "sphere.blue.v1"
Rewards.auroraSphere = "sphere.aurora.v1"
local AudioCatalogue = require(game.ReplicatedStorage.ParallaxAudioCatalogue)
local preferences = { quality = 2, reduceMotion = false, cameraSpeed = 1, hints = true }
for key,value in AudioCatalogue.defaults do preferences[key]=value end
Rewards.preferences = table.freeze(preferences)

function Rewards.validPreference(key, value)
    if key == "quality" then return value == 1 or value == 2 or value == 3 end
    if key == "cameraSpeed" then return value == 0.7 or value == 1 or value == 1.5 end
    if AudioCatalogue.defaults[key] ~= nil then return AudioCatalogue.validPreference(key,value) end
    return (key == "hints" or key == "reduceMotion") and type(value) == "boolean"
end
Rewards.hintCost = 1
Rewards.daySeconds = 86400
Rewards.gleamTitleCost = 35
Rewards.clearGleams = 0
Rewards.challengeGleams = 0

local function integer(value, fallback)
    return type(value) == "number" and value >= 0 and value <= 2 ^ 52 and value % 1 == 0 and value or fallback
end

function Rewards.read(raw)
    raw = type(raw) == "table" and raw or {}
    local data = table.clone(raw)
    for _, key in { "tickets", "skips", "pranks", "revision", "claims", "lastDay", "challengeDay", "seenRelease", "lastBonus", "gleams" } do
        data[key] = integer(raw[key], 0)
    end
    data.legacyGleams = integer(raw.legacyGleams, raw.performanceSeasons == nil and integer(raw.gleams, 0) or 0)
    data.performanceSeasons = table.clone(type(raw.performanceSeasons)=="table" and raw.performanceSeasons or {})
    data.performance = Score.read(data.performanceSeasons[LevelRewards.season])
    data.performanceSeasons[LevelRewards.season] = data.performance
    data.gleams = data.performance.total
    data.hints = {}
    for id, tier in pairs(type(raw.hints) == "table" and raw.hints or {}) do
        if type(id) == "string" and integer(tonumber(id), 0) >= 4 and integer(tier, 0) >= 1 and tier <= 3 then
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
    local sphereItem = Spheres.byKey[raw.equippedSphere]
    local validSphere = sphereItem ~= nil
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
        -- Preserve a legacy global mute when introducing the separate channels.
        if raw.preferences.volume == 0 and raw.preferences.masterVolume == nil then data.preferences.audioMuted = true end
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
    Score.unlock(data)
    return data
end

function Rewards.day(now)
    return math.floor(now / Rewards.daySeconds)
end

function Rewards.equip(data, id)
    local item = Spheres.byKey[id]
    if not item or data.ownedSpheres[id] ~= true then
        return false, "This sphere is locked."
    end
    if data.equippedSphere == id then return false end
    data.equippedSphere = id
    return true, "Sphere equipped."
end

-- All retired grant/spend entry points fail closed, including stale clients.
function Rewards.claim() return false, "Daily rewards are paused." end
function Rewards.onClear() return false end
function Rewards.firstClear() return false end
function Rewards.buyTitle() return false, "IQ are a permanent performance score." end
function Rewards.buyGleams() return false, "IQ cannot be spent." end
function Rewards.applyClears(data,pending) return Score.applyPending(data,pending) end
function Rewards.grantReceipt(data,field,amount)
    -- Keep immutable historical receipt slots/mappings. Paid credits never rank.
    if field=="gleams" then data.legacyGleams+=amount else data[field]+=amount end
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
    local entry = Hints.get(id)
    if not entry or type(tier) ~= "number" then return false, "Verified guidance is unavailable for this level." end
    count = #entry.text -- Never trust a caller-supplied count.
    local key = tostring(id)
    local unlocked = data.hints[key] or 0
    if tier < 1 or tier > count or tier > unlocked + 1 or tier % 1 ~= 0 then
        return false, "Unlock the earlier hint first."
    end
    if tier <= unlocked then return false, "Already unlocked." end
    if data.tickets < Rewards.hintCost then return false, "This new hint tier requires 1 Hint Ticket." end
    data.tickets -= Rewards.hintCost
    data.hints[key] = tier
    return true, "Hint unlocked."
end

function Rewards.hasTrial(data, item, now)
    return (data.trials[item] or 0) > now
end

return Rewards
