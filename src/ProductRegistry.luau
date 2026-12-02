-- Server-only PP-MON-001. 0 = UNCONFIGURED; never prompt ID 0.
-- Target prices are Dashboard recommendations, never checkout/display prices.
-- Keep fulfilled product IDs mapped forever, including retired products.
local Badges = require(script.Parent.ParallaxBadgeRegistry)
return {
    purchasesEnabled = true,
    ownerUserIds = {},
    welcomeBadgeId = Badges.id("Welcome"), -- Compatibility aliases; configure BadgeRegistry.
    currentBadgeId = Badges.id("SolveTwelve"), -- Fixed genuine-solve milestone, disabled.
    benefits = {
        vipGleamsMultiplier = 1,
        vipDailyGleams = 0, -- Flat additional daily grant, after the base multiplier.
        speedMultiplier = 1.5,
        jumpMultiplier = 1.2, -- Launch speed; height scales by its square.
    },
    products = {
        { key = "Hints", label = "Hint Ticket", id = 3737296272, balance = "tickets", amount = 1, icon = "Ticket", description = "One saved Hint Ticket for optional clues in Levels 4 and later. No IQ required." },
        { key = "Skip", label = "Skip Level", id = 3737168417, balance = "skips", amount = 1, targetPrice = 19,
            icon = "Credit", description = "One saved Skip Credit. Unlock the immediate next released level; the skipped level stays unsolved. No use at the latest level." },
        { key = "Pranks", label = "3 confetti charges", id = 0, balance = "pranks", amount = 3, legacy = true },
    },
    gleamPacks = {
        { key = "GleamsSmall", label = "Pocket of Gleams", id = 3737168212, balance = "gleams", amount = 100, targetPrice = 19, icon = "GleamsSmall", description = "Adds 100 Gleams. Repeatable purchase; VIP does not multiply purchased Gleams." },
        { key = "GleamsMedium", label = "Pouch of Gleams", id = 3737168251, balance = "gleams", amount = 300, targetPrice = 49, icon = "GleamsMedium", description = "Adds 300 Gleams. Repeatable purchase; VIP does not multiply purchased Gleams." },
        { key = "GleamsLarge", label = "Bag of Gleams", id = 3737168296, balance = "gleams", amount = 750, targetPrice = 99, icon = "GleamsLarge", description = "Adds 750 Gleams. Repeatable purchase; VIP does not multiply purchased Gleams." },
        { key = "GleamsPremium", label = "Chest of Gleams", id = 3737168332, balance = "gleams", amount = 1750, targetPrice = 199, icon = "GleamsPremium", description = "Adds 1,750 Gleams. Repeatable purchase; VIP does not multiply purchased Gleams." },
        { key = "GleamsVault", label = "Vault of Gleams", id = 3737168362, balance = "gleams", amount = 5000, targetPrice = 499, icon = "GleamsVault", description = "Adds 5,000 Gleams. Repeatable purchase; VIP does not multiply purchased Gleams." },
        { key = "GleamsTreasury", label = "Treasury of Gleams", id = 3737168388, balance = "gleams", amount = 12000, targetPrice = 999, icon = "GleamsTreasury", description = "Adds 12,000 Gleams. Repeatable purchase; VIP does not multiply purchased Gleams." },
    },
    spherePasses = {
        -- Verified in universe 10772215833 on 2 December 2026. Display Roblox's client quote.
        {key="SphereCyberCore",label="Cyber Core",id=2104547288,sphere="sphere.cybercore.v1",targetPrice=79,description="Permanent Cyber Core cosmetic sphere."},
        {key="SpherePrismatic",label="Prismatic",id=2107522873,sphere="sphere.prismatic.v1",targetPrice=129,description="Permanent Prismatic cosmetic sphere."},
        {key="SphereMastermind",label="Mastermind",id=2108290759,sphere="sphere.mastermind.v1",targetPrice=149,description="Permanent Mastermind cosmetic sphere. No IQ benefit."},
        {key="SphereSingularity",label="Singularity",id=2105735275,sphere="sphere.singularity.v1",targetPrice=199,description="Permanent Singularity cosmetic sphere. No gravity changes."},
        {key="SphereSakura",label="Sakura",id=2108656646,sphere="sphere.sakura.v1",targetPrice=99,description="Permanent Sakura cosmetic sphere."},
        {key="SphereCandyPop",label="Candy Pop",id=2108368760,sphere="sphere.candypop.v1",targetPrice=49,description="Permanent Candy Pop cosmetic sphere."},
        {key="SphereSolar",label="Solar Sphere",id=0,sphere="sphere.premium1.v2",description="Exclusive Solar cosmetic sphere."},
        {key="SphereLunar",label="Lunar Sphere",id=0,sphere="sphere.premium2.v2",description="Exclusive Lunar cosmetic sphere."},
    },
    passes = {
        { key = "VIP", label = "VIP", id = 2100337602, targetPrice = 299, icon = "VIP",
            description = "Permanent VIP chat tag, nameplate and switchable gold aura. Performance IQ has no paid multiplier." },
        { key = "Speed", label = "Speed Coil", id = 2098807534, targetPrice = 99, icon = "SpeedCoil",
            description = "Permanent Speed Coil in your Backpack. Increases movement speed while equipped." },
        { key = "Jump", label = "Jump Coil", id = 2099725718, targetPrice = 99, icon = "JumpCoil",
            description = "Permanent Jump Coil in your Backpack. Increases jump strength in every gravity orientation while equipped." },
        { key = "Dual", label = "Dual Coil", id = 2098309544, targetPrice = 149, icon = "DualCoil",
            description = "Permanent Dual Coil in your Backpack. Combines speed and jump effects without stacking other coils." },
    },
}
