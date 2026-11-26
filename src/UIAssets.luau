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

function Assets.ready()
    for _, id in Assets.icons do if id == "" then return false end end
    return true
end

return table.freeze(Assets)
