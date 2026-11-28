-- Server-only configuration. Adding an entry does not add an awarding hook.
-- Future hooks must consume server-verified evidence, never remote/client claims.
local Registry = {
    universeId = 10772215833,
    placeId = 127176765363804,
    entries = {
        Welcome = { id = 1732062848702578, enabled = true, name = "Welcome!",
            category = "Join", trigger = "PlayerAdded", iconImageId = 136551625143194 },
        SolveTwelve = { id = 0, enabled = false, category = "LevelCompletion",
            trigger = "ServerConfirmedClear", requiredLevels = table.freeze({1,2,3,4,5,6,7,8,9,10,11,12}),
            evidence = "Server-owned completed map; unlocks and skips are not solves" },
        DailyStreak = { id = 0, enabled = false, category = "DailyRewardStreak",
            trigger = "ServerCommittedDailyClaim", evidence = "Committed UTC streak in reward transaction" },
        Gameplay = { id = 0, enabled = false, category = "SpecialGameplay",
            trigger = "ServerValidatedAchievement", evidence = "Achievement-specific server validation" },
        Discovery = { id = 0, enabled = false, category = "ExplorationSecret",
            trigger = "ServerValidatedDiscovery", evidence = "Server-observed location and discovery conditions" },
        LimitedTime = { id = 0, enabled = false, category = "LimitedTime",
            trigger = "ServerValidatedEvent", evidence = "Server UTC event window and verified achievement" },
    },
}

function Registry.id(key)
    local entry = Registry.entries[key]
    return if entry and entry.enabled then entry.id else 0
end

-- Called only with trusted server progression, not an Action remote payload.
-- Keep the historical 1-12 milestone fixed, independent of the playable catalogue.
function Registry.hasRequiredSolves(key, progress)
    local entry = Registry.entries[key]
    if not entry or not entry.requiredLevels or type(progress) ~= "table"
        or type(progress.completed) ~= "table" then return false end
    for _, id in entry.requiredLevels do
        if progress.completed[id] ~= true then return false end
    end
    return true
end

for _, entry in Registry.entries do table.freeze(entry) end
table.freeze(Registry.entries)
return table.freeze(Registry)
