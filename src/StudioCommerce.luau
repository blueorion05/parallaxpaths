-- Explicit server-only opt-in. Never creates persistent stores or real entitlements.
local Run = game:GetService("RunService")
local Storage = game:GetService("ServerStorage")
local Studio = {}
local active
local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in value do result[key] = copy(item) end
    return result
end
function Studio.new(memoryProfiles)
    if not Run:IsStudio() or memoryProfiles ~= true
        or Storage:GetAttribute("ParallaxMonetizationTest") ~= true then return nil end
    local records = {}
    active = {ownership={}, events={}, receipts={}}
    active.store = {
        GetAsync=function(_, key) return copy(records[key]) end,
        UpdateAsync=function(_, key, transform)
            local nextRecord = transform(copy(records[key]))
            if nextRecord then records[key] = copy(nextRecord) end
            return copy(nextRecord)
        end,
    }
    return active
end
function Studio.record(mode, kind, value)
    if not Run:IsStudio() or not mode then return end
    table.insert(mode.events, {kind=kind,value=copy(value)})
    if #mode.events > 100 then table.remove(mode.events,1) end
end
function Studio.inspect()
    if not Run:IsStudio() then return nil end
    return active -- Server test inspection only; never replicated or remotely writable.
end
return Studio
