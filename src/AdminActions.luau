-- Pure reducers, run against the latest profile inside its existing UpdateAsync.
local State=require(script.Parent.ParallaxAdminState)
local Config=require(script.Parent.ParallaxAdminConfig)
local Actions={}
function Actions.summary(record,wallet)
    local effective,earned,adjustment=State.iq(wallet)
    return {earnedIQ=earned,adjustment=adjustment,effectiveIQ=effective,tickets=State.tickets(wallet),
        highest=record.highestUnlocked or record.stage or 1}
end
function Actions.reduce(entry,record,wallet)
    wallet.admin=State.read(wallet.admin)
    local c=entry.args;local a=entry.action
    local before=Actions.summary(record,wallet)
    if a=="IQAdd" or a=="IQDeduct" or a=="IQSet" then
        local delta=a=="IQSet" and c.value-before.effectiveIQ or (a=="IQDeduct" and -c.value or c.value)
        local adjustment=wallet.admin.adjustment+delta
        if before.earnedIQ+adjustment<0 or before.earnedIQ+adjustment>Config.maxIQ or math.abs(adjustment)>Config.maxIQ then
            return nil,"Effective IQ would exceed safe limits."
        end
        wallet.admin.adjustment=adjustment
    elseif a=="Tickets" or a=="Sphere" or a=="Title" then
        wallet.admin.grants[entry.id]={kind=a,key=c.key,quantity=c.value,remaining=a=="Tickets" and c.value or nil}
    elseif a=="Unlock" then
        record.highestUnlocked=math.max(record.highestUnlocked or 1,c.value)
        record.stage=math.max(record.stage or 1,c.value)
        record.skipped=table.clone(record.skipped or {})
        if not (record.completed or {})[tostring(c.value)] then record.skipped[tostring(c.value)]=true end
    elseif a=="Reverse" then
        local previous=wallet.admin.transactions[c.prior]
        if not previous or previous.reversedBy then return nil,"That adjustment is missing or already reversed." end
        if table.find({"IQAdd","IQDeduct","IQSet"},previous.action) then
            local delta=previous.after.adjustment-previous.before.adjustment
            if before.effectiveIQ-delta<0 or before.effectiveIQ-delta>Config.maxIQ then return nil,"Reversal exceeds IQ limits. Use a separate reasoned correction." end
            wallet.admin.adjustment-=delta
        elseif table.find({"Sphere","Title","Tickets"},previous.action) then
            local g=wallet.admin.grants[c.prior]
            if not g or g.reversed then return nil,"Grant is unavailable or already reversed." end
            if g.kind=="Tickets" and g.remaining~=g.quantity then return nil,"Promotional tickets have been consumed. Full reversal is unsafe; inspect remaining tickets and use a separate compensation grant." end
            g=table.clone(g);g.reversed=entry.id;wallet.admin.grants[c.prior]=g
            if g.kind=="Sphere" and wallet.equippedSphere==g.key and not State.owns(wallet,"Sphere",g.key) then wallet.equippedSphere="sphere.blue.v1" end
            if g.kind=="Title" and wallet.equippedCosmetics.Title==g.key and not State.owns(wallet,"Title",g.key) then wallet.equippedCosmetics.Title="" end
        else return nil,"This action cannot be reversed. Progression downgrades are excluded." end
        previous=table.clone(previous);previous.reversedBy=entry.id;wallet.admin.transactions[c.prior]=previous
    else return nil,"Unsupported profile mutation." end
    local after=Actions.summary(record,wallet)
    if a=="Sphere" or a=="Title" then
        before.itemOwned=State.owns({ownedSpheres=wallet.ownedSpheres,ownedCosmetics=wallet.ownedCosmetics,admin={grants=(function()
            local g=table.clone(wallet.admin.grants);g[entry.id]=nil;return g
        end)()}},a,c.key)
        after.itemOwned=State.owns(wallet,a,c.key)
    end
    return {before=before,after=after}
end
return Actions
