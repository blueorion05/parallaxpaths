-- Server-only configuration. No client flag, display name or group rank grants access.
return table.freeze({
    ownerUserId = 0, -- Optional immutable override, configured by a developer, never remotely.
    moderatorUserIds = table.freeze({}),
    maxIQ = 100000, maxIQDelta = 10000, maxTickets = 100,
    profileTransactionLimit = 1000, monthlyJournalLimit = 2000,
    previewSeconds = 60, announcementCooldown = 60,
})
