-- Official Parallax Paths artwork. Empty strings mean upload authorization is
-- pending, never invented IDs. IDs are recorded in assets/ui/manifest.json.
local Assets = {}
Assets.icons = table.freeze({
    Gift = "rbxassetid://72907113044358", -- DailyRewards.png
    Shop = "rbxassetid://104760660343956", -- Shop.png
    Friends = "rbxassetid://93556758911855", -- Sync.png
    Left = "rbxassetid://118934093638667", -- PreviousLevel.png
    Right = "rbxassetid://140627179471375", -- NextLevel.png
    Settings = "rbxassetid://105334980266915", -- Settings.png
    Hint = "rbxassetid://81719347308728", -- Hint.png
    Skip = "rbxassetid://117009789734268", -- Skip.png
    Gem = "rbxassetid://72959246940595", -- Gleams.png
    StarterSphere = "rbxassetid://114219391307927", -- StarterBlueSphere.png
})

-- Optical presentation in square slots; offsets are fractions of the slot.
-- Measure the primary object, not its orbit, rays or sparkles. Artwork is intact.
Assets.presentation = table.freeze({
    Gift = table.freeze({ scale = 1.04, x = 0.01, y = 0 }),
    Shop = table.freeze({ scale = 1.10, x = 0.01, y = 0.02 }),
    Friends = table.freeze({ scale = 1.14, x = 0, y = -0.02 }),
    Left = table.freeze({ scale = 1.02, x = 0, y = 0 }),
    Right = table.freeze({ scale = 1.02, x = 0, y = 0 }),
    Settings = table.freeze({ scale = 0.96, x = 0, y = 0 }),
    Hint = table.freeze({ scale = 1.16, x = 0, y = -0.025 }),
    Skip = table.freeze({ scale = 0.98, x = 0, y = 0 }),
    Gem = table.freeze({ scale = 1.18, x = 0, y = -0.025 }),
    StarterSphere = table.freeze({ scale = 1.12, x = 0.035, y = 0.025 }),
})

function Assets.ready()
    for _, id in Assets.icons do if id == "" then return false end end
    return true
end

return table.freeze(Assets)
