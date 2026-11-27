local Progress = {}

local function levelId(value)
    local id = tonumber(value)
    if id and id >= 1 and id <= 9007199254740991 and id % 1 == 0 then
        return id
    end
end

function Progress.read(record)
    record = type(record) == "table" and record or {}
    local highest = math.max(levelId(record.highestUnlocked) or 1, levelId(record.stage) or 1)
    local completed = {}
    if type(record.completed) == "table" then
        for key, cleared in pairs(record.completed) do
            local id = levelId(key)
            if id and cleared == true then completed[id] = true end
        end
    elseif (tonumber(record.version) or 1) < 2 then
        -- The legacy game persisted reaching Stage 4, but never clearing it.
        for id = 1, math.min(highest - 1, 3) do completed[id] = true end
    end
    local skipped = {}
    if type(record.skipped) == "table" then
        for key, value in pairs(record.skipped) do
            local id = levelId(key)
            if id and value == true and not completed[id] then skipped[id] = true end
        end
    end
    local tutorials = {}
    for key, value in pairs(type(record.tutorials) == "table" and record.tutorials or {}) do
        local id = levelId(key)
        if id and id <= 4 and value == true then tutorials[id] = true end
    end
    return { highest = highest, completed = completed, skipped = skipped, tutorials = tutorials }
end

function Progress.resolve(progress, levels)
    local furthest
    local allCompleted = true
    for _, level in ipairs(levels) do
        if level.placeholder then
            -- Old reserved IDs/highest values never bypass the real predecessor.
            if furthest and progress.completed[furthest] then furthest = level.id end
        elseif level.id <= progress.highest or (furthest and progress.completed[furthest]) then
            furthest = level.id
        end
        if not level.placeholder and not progress.completed[level.id] then allCompleted = false end
    end
    return furthest, furthest ~= nil and allCompleted
end

function Progress.merge(old, snapshot, levels)
    local merged = Progress.read(old)
    merged.highest = math.max(merged.highest, snapshot.highest)
    for id in pairs(snapshot.completed) do merged.completed[id] = true end
    for id in pairs(snapshot.skipped or {}) do merged.skipped[id] = true end
    for id in pairs(snapshot.tutorials or {}) do
        if id >= 1 and id <= 4 then merged.tutorials[id] = true end
    end
    merged.highest = math.max(merged.highest, Progress.resolve(merged, levels) or 1)

    local record = type(old) == "table" and table.clone(old) or {}
    record.version = math.max(2, tonumber(record.version) or 1)
    record.stage = merged.highest -- Legacy readers still understand this field.
    record.highestUnlocked = merged.highest
    record.completed = {}
    for id in pairs(merged.completed) do record.completed[tostring(id)] = true end
    record.skipped = {}
    for id in pairs(merged.skipped) do
        if not merged.completed[id] then record.skipped[tostring(id)] = true end
    end
    record.lastPlayed = os.time()
    record.tutorials = {}
    for id in merged.tutorials do record.tutorials[tostring(id)] = true end
    return record
end

function Progress.spendSkip(record, wallet, levels, current)
    local progress = Progress.read(record)
    if Progress.resolve(progress, levels) ~= current or progress.completed[current] or wallet.skips < 1 then
        return false, "No eligible skip credit."
    end
    for index, level in ipairs(levels) do
        if level.id ~= current then continue end
        local successor = levels[index + 1]
        if not successor then return false, "No released successor." end
        if level.placeholder or successor.placeholder then return false, "Solve the puzzle to visit the welcome island." end
        wallet.skips -= 1
        record.skipped = table.clone(record.skipped or {})
        record.skipped[tostring(current)] = true
        record.stage, record.highestUnlocked = successor.id, successor.id
        return true, "Level skipped. Replay it anytime to solve it."
    end
    return false, "Level is unavailable."
end

return Progress
