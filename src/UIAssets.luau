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

-- Replace image only after official artwork is approved. Blank retains current art.
-- Optical offsets apply to the complete original image inside a square slot.
Assets.slots=table.freeze({
    HintTicket={image="",fallback="Ticket",scale=1,x=0,y=0},
    SkipCredit={image="rbxassetid://84566399044110",fallback="Credit",scale=1,x=0,y=0},
    AuroraSphere={image="",fallback="Aurora",scale=1,x=0,y=0},
    CompletionEmblem={image="",fallback="Completion",scale=1,x=0,y=0},
    RewardChest={image="",fallback="Chest",scale=1,x=0,y=0},
    GleamsSmall={image="rbxassetid://80340790692211",fallback="Gem",scale=1,x=0,y=0},
    GleamsMedium={image="rbxassetid://105803289932238",fallback="Gem",scale=1,x=0,y=0},
    GleamsLarge={image="rbxassetid://117748573663370",fallback="Gem",scale=1,x=0,y=0},
    GleamsPremium={image="rbxassetid://120404999852279",fallback="Gem",scale=1,x=0,y=0},
    GleamsVault={image="rbxassetid://73486432100281",fallback="Gem",scale=1,x=0,y=0},
    GleamsTreasury={image="rbxassetid://137300165985317",fallback="Gem",scale=1,x=0,y=0},
    Trail={image="",fallback="TrailMark",scale=1,x=0,y=0},
    Title={image="",fallback="TitleMark",scale=1,x=0,y=0},
    VIPEmblem={image="rbxassetid://93973402875757",fallback="VIP",scale=1,x=0,y=0},
    SpeedCoil={image="rbxassetid://90053784398361",fallback="Coil",scale=1,x=0,y=0},
    JumpCoil={image="rbxassetid://92892854102516",fallback="Coil",scale=1,x=0,y=0},
    DualCoil={image="rbxassetid://127098438879245",fallback="Coil",scale=1,x=0,y=0},
    ConfettiCharges={image="",fallback="Gift",scale=1,x=0,y=0},
    Passes={image="",fallback="Coil",scale=1,x=0,y=0},
    Social={image="",fallback="Friends",scale=1,x=0,y=0},
    Watch={image="",fallback="Watch",scale=1,x=0,y=0},
    Guide={image="",fallback="Drive",scale=1,x=0,y=0},
    Stop={image="",fallback="Stop",scale=1,x=0,y=0},
    Exit={image="",fallback="Back",scale=1,x=0,y=0},
    PendingRequest={image="",fallback="Drive",scale=1,x=0,y=0},
})
Assets.aliases=table.freeze({Ticket="HintTicket",Credit="SkipCredit",Aurora="AuroraSphere",
    Completion="CompletionEmblem",Chest="RewardChest",VIP="VIPEmblem",Drive="Guide"})
function Assets.slot(kind) return Assets.slots[Assets.aliases[kind] or kind] end

-- Approved-artwork handoff: edit the referenced slot.image after upload.
Assets.productSlots=table.freeze({VIP="VIPEmblem",Speed="SpeedCoil",Jump="JumpCoil",Dual="DualCoil",
    GleamsSmall="GleamsSmall",GleamsMedium="GleamsMedium",GleamsLarge="GleamsLarge",
    GleamsPremium="GleamsPremium",GleamsVault="GleamsVault",GleamsTreasury="GleamsTreasury",Skip="SkipCredit"})

function Assets.ready()
    for _, id in Assets.icons do if id == "" then return false end end
    return true
end

return table.freeze(Assets)
