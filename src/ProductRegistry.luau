-- Server-only PP-MON-001. 0 = UNCONFIGURED; never prompt ID 0.
-- Target prices are Dashboard recommendations, never checkout/display prices.
-- Keep fulfilled product IDs mapped forever, including retired products.
return {
    purchasesEnabled = false,
    ownerUserIds = {},
    welcomeBadgeId = 1732062848702578, -- Welcome!; universe 10772215833.
    currentBadgeId = 0, -- Fixed milestone: genuine solves of Levels 1–12.
    benefits = {
        vipGleamsMultiplier = 2,
        vipDailyGleams = 25, -- Flat additional daily grant, after the base multiplier.
        speedMultiplier = 1.5,
        jumpMultiplier = 1.2, -- Launch speed; height scales by its square.
    },
    products = {
        { key = "Hints", label = "5 hint tickets", id = 0, balance = "tickets", amount = 5, legacy = true },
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
    passes = {
        { key = "VIP", label = "VIP", id = 2100337602, targetPrice = 299, icon = "VIP",
            description = "Permanent VIP chat tag and nameplate, double eligible earned Gleams, an additional daily reward, and a switchable gold aura." },
        { key = "Speed", label = "Speed Coil", id = 2098807534, targetPrice = 99, icon = "SpeedCoil",
            description = "Permanent Speed Coil in your Backpack. Increases movement speed while equipped." },
        { key = "Jump", label = "Jump Coil", id = 2099725718, targetPrice = 99, icon = "JumpCoil",
            description = "Permanent Jump Coil in your Backpack. Increases jump strength in every gravity orientation while equipped." },
        { key = "Dual", label = "Dual Coil", id = 2098309544, targetPrice = 149, icon = "DualCoil",
            description = "Permanent Dual Coil in your Backpack. Combines speed and jump effects without stacking other coils." },
    },
}
