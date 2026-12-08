-- Prepared journal -> single-profile commit (proof + mutation together) -> journal result.
-- No cross-key atomicity is assumed. A retry uses the profile proof to finish the journal.
local Config=require(script.Parent.ParallaxAdminConfig)
local State=require(script.Parent.ParallaxAdminState)
local Tx={};Tx.__index=Tx
function Tx.new(store,change,stamp)
    return setmetatable({store=store,change=change,stamp=stamp or os.time},Tx)
end
function Tx:bucket(at) return os.date("!%Y-%m",at) end
function Tx:journal(entry,status,result)
    local bucket=self:bucket(entry.at)
    local accepted=false
    self.store:UpdateAsync(bucket,function(old)
        accepted=false
        local rows=table.clone(old or {})
        local previous=rows[entry.id]
        if previous then
            -- Same transaction must never describe another action or administrator.
            assert(previous.fingerprint==entry.fingerprint,"Transaction identity conflict")
            if status=="Prepared" and previous.status~="Prepared" then accepted=true;return rows end
        else
            local count=0 for _ in rows do count+=1 end
            assert(count<Config.monthlyJournalLimit,"Monthly audit capacity reached; no mutation applied")
        end
        local row={id=entry.id,at=entry.at,admin=entry.admin,target=entry.target,action=entry.action,
            category=entry.category,session=entry.session,resumedBy=entry.resumedBy,args=entry.args,reason=entry.reason,fingerprint=entry.fingerprint,status=status,result=result}
        row.events=table.clone(previous and previous.events or {})
        if not previous or previous.status~=status then table.insert(row.events,{status=status,at=self.stamp(),actor=entry.resumedBy or entry.admin})end
        rows[entry.id]=row;accepted=true;return rows
    end)
    assert(accepted,"Audit write was not accepted")
end
function Tx:commit(entry,player,data,reduce)
    local ok=pcall(self.journal,self,entry,"Prepared")
    if not ok then return {status="Unavailable",message="Audit preparation failed. Retry this transaction; no mutation was attempted.",id=entry.id} end
    local accepted,message,proof,uncertain=self.change(player,data,function(record,wallet)
        wallet.admin=State.read(wallet.admin)
        local previous=wallet.admin.transactions[entry.id]
        if previous then
            if previous.fingerprint~=entry.fingerprint then return false,"Transaction identity conflict." end
            return true,"Previously committed; no duplicate change.",previous
        end
        local count=0 for _ in wallet.admin.transactions do count+=1 end
        if count>=Config.profileTransactionLimit then return false,"Profile admin capacity reached; no mutation applied." end
        local result,issue=reduce(record,wallet)
        if not result then return false,issue end
        local p={id=entry.id,at=entry.at,admin=entry.admin,action=entry.action,target=entry.target,
            category=entry.category,resumedBy=entry.resumedBy,reason=entry.reason,fingerprint=entry.fingerprint,before=result.before,after=result.after,
            prior=entry.args.prior,key=entry.args.key,value=entry.args.value}
        wallet.admin.transactions[entry.id]=p
        return true,"Committed.",p
    end)
    -- UpdateAsync can fail after a remote commit. Never assert a negative result in that case.
    if uncertain then return {status="Pending",message="Profile result is unconfirmed. Retry this same transaction ID.",id=entry.id} end
    local logged=pcall(self.journal,self,entry,accepted and "Committed" or "Rejected",accepted and proof or {message=message})
    return {status=accepted and (logged and "Committed" or "CommittedAuditPending") or "Rejected",
        message=accepted and (logged and "Profile and audit confirmed." or "Profile committed; audit finalization pending. Retry this ID.") or message,
        id=entry.id,result=proof}
end
function Tx:recent(role,admin,month,cursor)
    local rows=self.store:GetAsync(month or self:bucket(self.stamp())) or {}
    local list={}
    for _,r in rows do
        if role=="Owner" or (r.admin==admin and r.action=="Kick") then table.insert(list,r) end
    end
    table.sort(list,function(a,b)if a.at==b.at then return a.id>b.id end;return a.at>b.at end)
    if cursor then
        local start
        for i,r in list do if r.id==cursor then start=i;break end end
        if not start then return {}end
        local remaining={}for i=start+1,#list do table.insert(remaining,list[i])end;list=remaining
    end
    local more=#list>50
    while #list>50 do table.remove(list) end
    return list,more and list[#list].id or nil
end
return Tx
