local Progress = require("../src/Progression")
-- Historical numeric IDs are data-compatibility fixtures, independent of content.
local levels = {}
for id = 1, 6 do table.insert(levels, { id = id }) end
local registry = {}
for id = 1, 16 do table.insert(registry, { id = id }) end

local function expect(highest, allCompleted, progress, catalogue)
    local actualHighest, actualAllCompleted = Progress.resolve(progress, catalogue or levels)
    assert(actualHighest == highest, string.format("Expected Continue at %d, got %s", highest, tostring(actualHighest)))
    assert(actualAllCompleted == allCompleted, "Unexpected completion status")
end

local fresh = Progress.read(nil)
expect(1, false, fresh)
assert(next(fresh.completed) == nil)

local legacy = { version = 1, stage = 4, other = "keep" }
local progress = Progress.read(legacy)
expect(4, false, progress)
assert(progress.completed[1] and progress.completed[2] and progress.completed[3])
assert(not progress.completed[4])

progress.completed[4] = true
expect(5, false, progress)
progress.completed[5] = true
expect(6, false, progress)
progress.completed[6] = true
expect(6, true, progress)
local saved = Progress.merge(legacy, progress, levels)
assert(saved.stage == 6 and saved.highestUnlocked == 6 and saved.version == 2)
assert(saved.other == "keep" and saved.completed["6"] == true)

local replaySave = Progress.merge(saved, fresh, levels)
expect(6, true, Progress.read(replaySave))
assert(replaySave.completed["6"])

local concurrent = Progress.merge(replaySave, { highest = 5, completed = { [20] = true } }, levels)
assert(concurrent.completed["20"] and concurrent.completed["6"])
assert(concurrent.highestUnlocked == 6)

local future = table.clone(levels)
table.insert(future, { id = 100 })
local returning = Progress.read(saved)
expect(7, false, returning, registry)
local current = Progress.merge(saved, returning, registry)
assert(current.highestUnlocked == 7 and current.completed["6"])
expect(8, false, { highest = 7, completed = { [7] = true } }, registry)
local v06Completed = {}
for id = 1, 8 do v06Completed[tostring(id)] = true end
local v06Save = { version = 2, stage = 8, highestUnlocked = 8, completed = v06Completed }
expect(9, false, Progress.read(v06Save), registry)
local resumed = Progress.merge(v06Save, fresh, registry)
assert(resumed.highestUnlocked == 9 and resumed.completed["8"] and not resumed.completed["9"])
expect(100, false, returning, future)
assert(returning.highest == 6 and not returning.completed[100])
assert(Progress.merge(saved, returning, future).highestUnlocked == 100)
expect(6, false, Progress.read({ version = 2, stage = 6, completed = {} }), future)

local unavailable = Progress.read(saved)
expect(4, true, unavailable, { levels[1], levels[2], levels[3], levels[4] })
assert(unavailable.highest == 6 and unavailable.completed[6])
local invalid = Progress.read({ stage = "bad", highestUnlocked = math.huge,
    completed = { ["2.5"] = true, ["-1"] = true, ["3"] = false } })
expect(1, false, invalid)
assert(next(invalid.completed) == nil)

print("Parallax progression checks passed")
