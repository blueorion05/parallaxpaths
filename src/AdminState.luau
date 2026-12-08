-- Source-separated projections. Never persist promotional ownership into earned/purchased maps.
local State = {}
function State.read(raw)
    raw = type(raw)=="table" and raw or {}
    return {schema=1, adjustment=type(raw.adjustment)=="number" and raw.adjustment or 0,
        transactions=table.clone(raw.transactions or {}), grants=table.clone(raw.grants or {})}
end
function State.owns(wallet, kind, key)
    local base = kind=="Sphere" and wallet.ownedSpheres or wallet.ownedCosmetics
    if base and base[key]==true then return true end
    for _,g in (wallet.admin and wallet.admin.grants or {}) do
        if g.kind==kind and g.key==key and not g.reversed then return true end
    end
    return false
end
function State.owned(wallet, kind)
    local result=table.clone((kind=="Sphere" and wallet.ownedSpheres or wallet.ownedCosmetics) or {})
    for _,g in (wallet.admin and wallet.admin.grants or {}) do
        if g.kind==kind and not g.reversed then result[g.key]=true end
    end
    return result
end
function State.tickets(wallet)
    local count=wallet.tickets
    for _,g in (wallet.admin and wallet.admin.grants or {}) do
        if g.kind=="Tickets" and not g.reversed then count+=g.remaining end
    end
    return count
end
function State.spendTicket(wallet)
    -- Consume promotional tickets first; receipts and purchased balance are independent.
    local ids={} for id,g in (wallet.admin and wallet.admin.grants or {}) do
        if g.kind=="Tickets" and not g.reversed and g.remaining>0 then table.insert(ids,id) end
    end
    table.sort(ids)
    if ids[1] then
        local g=table.clone(wallet.admin.grants[ids[1]]);g.remaining-=1;wallet.admin.grants[ids[1]]=g
    else wallet.tickets-=1 end
end
function State.iq(wallet)
    local earned=wallet.performance.total
    local adjustment=wallet.admin and wallet.admin.adjustment or 0
    return math.max(0,earned+adjustment),earned,adjustment
end
return State
