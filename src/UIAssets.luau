-- Official cartoon artwork; verified image content IDs, never Decal IDs.
local Assets = {}
Assets.icons = table.freeze({
    Reset = "rbxassetid://92065398069155", -- ResetView.png; approved PP-UI-019
    Gift = "rbxassetid://132929258397666", -- DailyRewards.png
    Shop = "rbxassetid://108345167300272", -- Shop.png
    Friends = "rbxassetid://134921619500587", -- Sync.png
    Left = "rbxassetid://110360431253700", -- PreviousLevel.png
    Right = "rbxassetid://122088622558903", -- NextLevel.png
    Settings = "rbxassetid://71810146330394", -- Settings.png
    Hint = "rbxassetid://79097212420002", -- Hint.png
    Skip = "rbxassetid://131742485710942", -- Skip.png
    IQ = "rbxassetid://93956240787238", -- IQBrain.png
    StarterSphere = "rbxassetid://111614283038162", -- StarterBlueSphere.png
})

-- Optical presentation in square slots; offsets are fractions of the slot.
-- Measure the primary object, not its orbit, rays or sparkles. Artwork is intact.
Assets.presentation = table.freeze({
    Reset = table.freeze({scale=1.22,x=.013,y=-.020}),
    Gift = table.freeze({ scale = .96, x = 0, y = 0 }),
    Shop = table.freeze({ scale = 1, x = 0, y = 0 }),
    Friends = table.freeze({ scale = 1, x = 0, y = 0 }),
    Left = table.freeze({ scale = .96, x = 0, y = 0 }),
    Right = table.freeze({ scale = .96, x = 0, y = 0 }),
    Settings = table.freeze({ scale = 0.96, x = 0, y = 0 }),
    Hint = table.freeze({ scale = 1.18, x = 0, y = -.01 }),
    Skip = table.freeze({ scale = 0.98, x = 0, y = 0 }),
    IQ = table.freeze({ scale = .96, x = 0, y = 0 }),
    StarterSphere = table.freeze({ scale = 1.10, x = .025, y = .015 }),
})

-- Replace image only after official artwork is approved. Blank retains current art.
-- Optical offsets apply to the complete original image inside a square slot.
Assets.slots=table.freeze({
    HintTicket={image="rbxassetid://88547067653182",fallback="Ticket",scale=1,x=0,y=0},
    SkipCredit={image="rbxassetid://105316065766967",fallback="Credit",scale=1,x=0,y=0},
    AuroraSphere={image="rbxassetid://107321491679500",fallback="Aurora",scale=1.2,x=0,y=0},
    CompletionEmblem={image="rbxassetid://115628813469594",fallback="Completion",scale=1.12,x=0,y=0},
    RewardChest={image="",fallback="Chest",scale=1,x=0,y=0},
    Trail={image="",fallback="TrailMark",scale=1,x=0,y=0},
    Title={image="",fallback="TitleMark",scale=1,x=0,y=0},
    VIPEmblem={image="rbxassetid://120832468153421",fallback="VIP",scale=1,x=0,y=0},
    SpeedCoil={image="rbxassetid://73041759254171",fallback="Coil",scale=1.08,x=0,y=0},
    JumpCoil={image="rbxassetid://73173018622966",fallback="Coil",scale=1.08,x=0,y=0},
    DualCoil={image="rbxassetid://79330270226509",fallback="Coil",scale=1.08,x=0,y=0},
    ConfettiCharges={image="",fallback="Gift",scale=1,x=0,y=0},
    Passes={image="",fallback="Coil",scale=1,x=0,y=0},
    Social={image="",fallback="Friends",scale=1,x=0,y=0},
    Watch={image="rbxassetid://103987222540017",fallback="Watch",scale=1.06,x=0,y=0},
    Guide={image="rbxassetid://134974613461062",fallback="Drive",scale=1.1,x=0,y=0},
    Stop={image="",fallback="Stop",scale=1,x=0,y=0},
    Exit={image="",fallback="Back",scale=1,x=0,y=0},
    PendingRequest={image="rbxassetid://134974613461062",fallback="Drive",scale=1.1,x=0,y=0},
})
Assets.aliases=table.freeze({Ticket="HintTicket",Credit="SkipCredit",Aurora="AuroraSphere",
    Completion="CompletionEmblem",Chest="RewardChest",VIP="VIPEmblem",Drive="Guide"})
function Assets.slot(kind) return Assets.slots[Assets.aliases[kind] or kind] end

-- Approved-artwork handoff: edit the referenced slot.image after upload.
Assets.productSlots=table.freeze({VIP="VIPEmblem",Speed="SpeedCoil",Jump="JumpCoil",Dual="DualCoil",Hints="HintTicket",Skip="SkipCredit"})

-- PP-SPHERE-003: upload_image returned Image content assets (verified via Assets API).
Assets.spheres=table.freeze({
    StarterBlue="rbxassetid://78906462204101",
    Amber="rbxassetid://119971134194051",
    Jade="rbxassetid://89722294945767",
    Frostbite="rbxassetid://84893525549260",
    Magma="rbxassetid://91913820463149",
    TwinOrbit="rbxassetid://85562278220212",
    Aurora="rbxassetid://78136967356206",
    OceanHeart="rbxassetid://77047063150709",
    RoyalAmethyst="rbxassetid://131892422424115",
    CelestialRoyal="rbxassetid://138766257852671",
    RoyalBlossom="rbxassetid://97670049788749",
    ImperialPearl="rbxassetid://125867547013012",
    CyberCore="rbxassetid://102427855751138",
    Prismatic="rbxassetid://122031872570019",
    Mastermind="rbxassetid://132817755579250",
    Singularity="rbxassetid://92893595575665",
    Sakura="rbxassetid://82209629539899",
    CandyPop="rbxassetid://92441067198248",
})
function Assets.ready()
    for _, id in Assets.icons do if id == "" then return false end end
    return true
end

return table.freeze(Assets)
