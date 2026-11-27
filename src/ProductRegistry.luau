-- Server-only. Configure real Creator Dashboard IDs after approval and test in a separate experience.
return {
    purchasesEnabled = false,
    ownerUserIds = {},
    currentBadgeId = 0, -- Fixed milestone: genuine solves of Levels 1–12.
    products = {
        { key = "Hints", label = "5 hint tickets", id = 0, balance = "tickets", amount = 5 },
        { key = "Skip", label = "1 skip credit", id = 0, balance = "skips", amount = 1 },
        { key = "Pranks", label = "3 confetti charges", id = 0, balance = "pranks", amount = 3 },
    },
    gleamPacks = {
        { key = "GleamsSmall", label = "Small pack", id = 0, balance = "gleams" },
        { key = "GleamsMedium", label = "Medium pack", id = 0, balance = "gleams" },
        { key = "GleamsLarge", label = "Large pack", id = 0, balance = "gleams" },
        { key = "GleamsPremium", label = "Premium pack", id = 0, balance = "gleams" },
    },
    passes = {
        { key = "Speed", label = "Speed Coil", id = 0 },
        { key = "Jump", label = "Jump Coil", id = 0 },
        { key = "Dual", label = "Dual Coil", id = 0 },
        { key = "VIP", label = "VIP Explorer", id = 0 },
    },
}
