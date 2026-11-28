-- A profile has one in-flight slot. A separate immutable ledger entry per purchase
-- lets us retire that slot without forgetting any acknowledged purchase IDs.
local Journal = {}

-- One durable per-account pending slot serializes receipts across servers.
-- Reward + applied marker commit together in the existing profile. Only then
-- does the permanent receipt ledger become done; clearing the slot is last.
-- A crash at any boundary can therefore resume without duplicating a grant.

local function accountKey(userId)
    return "user_" .. userId
end

local function same(a, b)
    return a and a.id == b.id and a.sequence == b.sequence
end

local function settle(profileStore, receiptStore, rewards, userId, slot)
    local key = accountKey(userId)
    local entry = receiptStore:UpdateAsync(slot.id, function(old)
        return old or { userId = userId, productId = slot.productId, sequence = slot.sequence, done = false }
    end)
    if not entry or entry.userId ~= userId or entry.productId ~= slot.productId then return false end
    local finalized = false
    if not entry.done then
        if entry.sequence ~= slot.sequence then return false end
        local applied = profileStore:UpdateAsync(key, function(old)
            if not old or not same(old.pendingReceipt, slot) then return nil end
            if old.pendingReceipt.applied then return old end
            local record = table.clone(old)
            local wallet = rewards.read(old.rewards)
            rewards.grantReceipt(wallet, slot.balance, slot.amount)
            wallet.revision += 1
            record.rewards = wallet
            record.pendingReceipt = table.clone(old.pendingReceipt)
            record.pendingReceipt.applied = true
            return record
        end)
        if not applied then return false end
        entry = receiptStore:UpdateAsync(slot.id, function(old)
            if not old or old.sequence ~= slot.sequence or old.userId ~= userId then return nil end
            finalized = not old.done
            local complete = table.clone(old)
            complete.done = true
            return complete
        end)
        if not entry or not entry.done then return false end
    end
    local record = profileStore:UpdateAsync(key, function(old)
        if not old or not same(old.pendingReceipt, slot) then return nil end
        local clean = table.clone(old)
        clean.pendingReceipt = nil
        return clean
    end)
    return true, record, finalized
end

function Journal.process(profileStore, receiptStore, rewards, info, product)
    if type(info.PurchaseId) ~= "string" or #info.PurchaseId < 1 or #info.PurchaseId > 50
        or type(info.PlayerId) ~= "number" or info.PlayerId <= 0 or info.PlayerId % 1 ~= 0
        or not product or product.id ~= info.ProductId
        or not table.find({ "gleams", "tickets", "skips", "pranks" }, product.balance)
        or type(product.amount) ~= "number" or product.amount < 1 or product.amount >= 2 ^ 52
        or product.amount % 1 ~= 0 then return false end
    local previous = receiptStore:GetAsync(info.PurchaseId)
    if previous and previous.done then
        if previous.userId ~= info.PlayerId or previous.productId ~= info.ProductId then return false end
        return true, profileStore:GetAsync(accountKey(info.PlayerId)), false
    end
    for _ = 1, 2 do
        local record = profileStore:UpdateAsync(accountKey(info.PlayerId), function(old)
            if old and old.pendingReceipt then return old end
            local updated = table.clone(old or {})
            local sequence = (updated.receiptSequence or 0) + 1
            updated.receiptSequence = sequence
            updated.pendingReceipt = { id = info.PurchaseId, productId = info.ProductId,
                sequence = sequence, balance = product.balance, amount = product.amount }
            return updated
        end)
        local pending = record and record.pendingReceipt
        if not pending then return false end
        local granted, latest, finalized = settle(profileStore, receiptStore, rewards, info.PlayerId, pending)
        if not granted then return false end
        if pending.id == info.PurchaseId then
            return pending.productId == info.ProductId, latest, finalized
        end
    end
    return false
end

return Journal
