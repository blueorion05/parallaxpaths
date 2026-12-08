-- Isolated persistence adapters; no real profiles or DataStore handles.
return function(t)
    local S=game.ServerScriptService
    local Policy=require(S.ParallaxAdminPolicy)
    local State=require(S.ParallaxAdminState)
    local Actions=require(S.ParallaxAdminActions)
    local Tx=require(S.ParallaxAdminTransactions)
    local Rules=require(S.ParallaxRewardRules)
    local Score=require(S.ParallaxPerformanceScore)
    local Journal=require(S.ParallaxReceiptJournal)
    local Storage=require(S.ParallaxDuoStorage)
    local config=require(S.ParallaxAdminConfig)
    local e=t.expect
    local n=0
    local function entry(action,value,key,prior)
        n+=1;local id=string.format("00000000-0000-4000-8000-%012d",n)
        return {id=id,at=1796688000,admin=101,target=202,action=action,reason="Verified compensation",
            fingerprint=id..action,args={action=action,value=value,key=key,prior=prior,reason="Verified compensation",target=202}}
    end
    local function system()
        local p,j=Storage.memory(),Storage.memory();local ps=p:store("Profiles");local js=j:store("Journal")
        local data={record={highestUnlocked=1,completed={},rewards=Rules.read(nil)}}
        ps:UpdateAsync("user_202",function()return data.record end)
        local function change(_,_,fn)
            local accepted,message,proof
            local ok,result=pcall(function()return ps:UpdateAsync("user_202",function(old)
                local w=Rules.read(old.rewards);accepted,message,proof=fn(old,w)
                if not accepted then return nil end
                old.rewards=w;w.revision+=1;return old
            end)end)
            if not ok then return false,"Unavailable",nil,true end
            if result then data.record=result end
            return accepted,message,proof
        end
        return Tx.new(js,change,function()return 1796688000 end),data,p,j,ps
    end
    local function commit(tx,d,en)return tx:commit(en,{},d,function(r,w)return Actions.reduce(en,r,w)end)end
    local function wallet(d)return Rules.read(d.record.rewards)end
    local catalogue={Sphere={["sphere.twinorbit.v1"]="Twin Orbit"},Title={["title.linkedminds"]="Linked Minds"}}
    local function c(action,value,key)return {action=action,target=202,value=value,key=key,reason="Verified issue"}end
    t.test("owner requires authoritative immutable identity",function()e.equal(Policy.role(101,101,{}),"Owner");e.equal(Policy.role(202,101,{}),nil)end)
    t.test("unknown owner fails closed including moderators",function()e.equal(Policy.role(202,nil,{202}),nil)end)
    for _,action in {"IQAdd","IQSet","Tickets","Sphere","Title","Unlock","Reverse","EndDuo","Announce"}do
        t.test("moderator cannot "..action,function()e.falsy(Policy.validate("Moderator",c(action,1,"sphere.twinorbit.v1"),catalogue,{[1]={}}))end)
    end
    t.test("moderator can request a validated ordinary-player kick",function()e.truthy(Policy.validate("Moderator",c("Kick"),catalogue,{}))end)
    for _,bad in {0,-1,1.2,math.huge,0/0,100001,"100"}do
        t.test("integer IQ validation rejects "..tostring(bad),function()e.falsy(Policy.validate("Owner",c("IQAdd",bad),catalogue,{}))end)
    end
    t.test("malformed nested arguments and forged admin flag rejected",function()local v=c("Tickets",1);v.admin=true;e.falsy(Policy.validate("Owner",v,catalogue,{}));e.falsy(Policy.validate("Owner",{reason={}},catalogue,{}))end)
    t.test("reason and supported item are required",function()local v=c("Sphere",nil,"fake");e.falsy(Policy.validate("Owner",v,catalogue,{}));v=c("Tickets",1);v.reason=" ";e.falsy(Policy.validate("Owner",v,catalogue,{}))end)
    t.test("add deduct set preserve earned evidence",function()
        local tx,d=system();e.equal(commit(tx,d,entry("IQAdd",100)).status,"Committed");e.equal(State.iq(wallet(d)),100)
        commit(tx,d,entry("IQDeduct",20));e.equal(State.iq(wallet(d)),80)
        commit(tx,d,entry("IQSet",55));local w=wallet(d);e.equal(State.iq(w),55);e.equal(w.performance.total,0);e.equal(next(w.performance.levels),nil)
    end)
    t.test("effective IQ cannot become negative",function()local tx,d=system();e.equal(commit(tx,d,entry("IQDeduct",1)).status,"Rejected");e.equal(State.iq(wallet(d)),0)end)
    t.test("adjustments never unlock milestone spheres or improve mastery",function()local tx,d=system();commit(tx,d,entry("IQSet",10000));local w=wallet(d);e.falsy(w.ownedSpheres["sphere.verdant.v1"]);e.equal(Score.summary(w,{}).mastery,0)end)
    t.test("identical transaction retries apply once across service instances",function()
        local tx,d,p,j=system();local en=entry("IQAdd",20);commit(tx,d,en);local retry=Tx.new(j:store("Journal"),tx.change,tx.stamp)
        e.equal(commit(retry,d,en).status,"Committed");e.equal(State.iq(wallet(d)),20)
    end)
    t.test("transaction ID cannot be repurposed",function()local tx,d=system();local en=entry("IQAdd",10);commit(tx,d,en);en.fingerprint="forged";e.equal(commit(tx,d,en).status,"Unavailable");e.equal(State.iq(wallet(d)),10)end)
    t.test("journal preparation failure prevents all profile mutation",function()local tx,d,p,j=system();j.failures.update=1;e.equal(commit(tx,d,entry("IQAdd",5)).status,"Unavailable");e.equal(State.iq(wallet(d)),0)end)
    t.test("profile outage reports pending and same-ID retry recovers",function()local tx,d,p=system();local en=entry("Tickets",4);p.failures.update=1;e.equal(commit(tx,d,en).status,"Pending");e.equal(State.tickets(wallet(d)),0);e.equal(commit(tx,d,en).status,"Committed");e.equal(State.tickets(wallet(d)),4)end)
    t.test("partial journal finalization recovers from durable profile proof",function()
        local tx,d,p,j=system();local en=entry("IQAdd",9);j.failAt.update=(j.calls.update or 0)+2
        e.equal(commit(tx,d,en).status,"CommittedAuditPending");e.equal(State.iq(wallet(d)),9)
        e.equal(commit(tx,d,en).status,"Committed");e.equal(State.iq(wallet(d)),9)
    end)
    t.test("IQ compensation reverses exact prior delta once",function()
        local tx,d=system();local grant=entry("IQAdd",60);commit(tx,d,grant);local rev=entry("Reverse",nil,nil,grant.id)
        e.equal(commit(tx,d,rev).status,"Committed");e.equal(State.iq(wallet(d)),0)
        e.equal(commit(tx,d,entry("Reverse",nil,nil,grant.id)).status,"Rejected")
    end)
    t.test("promotional tickets do not change purchased balance",function()
        local tx,d,p,j,ps=system();ps:UpdateAsync("user_202",function(r)r.rewards.tickets=7;return r end)
        commit(tx,d,entry("Tickets",3));e.equal(wallet(d).tickets,7);e.equal(State.tickets(wallet(d)),10)
    end)
    t.test("ticket consumption spends promo source before paid tickets",function()
        local tx,d=system();commit(tx,d,entry("Tickets",2));local w=wallet(d);w.tickets=7;State.spendTicket(w);e.equal(w.tickets,7);e.equal(State.tickets(w),8)
    end)
    t.test("unused ticket grant reversal is source exact",function()local tx,d=system();local en=entry("Tickets",2);commit(tx,d,en);e.equal(commit(tx,d,entry("Reverse",nil,nil,en.id)).status,"Committed");e.equal(State.tickets(wallet(d)),0)end)
    t.test("spent ticket grant reversal refuses to remove paid inventory",function()
        local tx,d,p,j,ps=system();local en=entry("Tickets",2);commit(tx,d,en)
        ps:UpdateAsync("user_202",function(r)local w=Rules.read(r.rewards);w.tickets=9;State.spendTicket(w);r.rewards=w;return r end)
        e.equal(commit(tx,d,entry("Reverse",nil,nil,en.id)).status,"Rejected");e.equal(wallet(d).tickets,9)
    end)
    for _,kind in {"Sphere","Title"}do
        t.test(kind.." grant has separate permanent promotional ownership",function()
            local tx,d=system();local key=kind=="Sphere" and "sphere.twinorbit.v1" or "title.linkedminds";commit(tx,d,entry(kind,nil,key))
            local w=wallet(d);e.truthy(State.owns(w,kind,key));e.falsy((kind=="Sphere" and w.ownedSpheres or w.ownedCosmetics)[key])
        end)
        t.test(kind.." reversal retains independent earned or purchased ownership",function()
            local tx,d,p,j,ps=system();local key=kind=="Sphere" and "sphere.twinorbit.v1" or "title.linkedminds";local en=entry(kind,nil,key);commit(tx,d,en)
            ps:UpdateAsync("user_202",function(r)r.rewards[kind=="Sphere" and "ownedSpheres" or "ownedCosmetics"][key]=true;return r end)
            commit(tx,d,entry("Reverse",nil,nil,en.id));e.truthy(State.owns(wallet(d),kind,key))
        end)
    end
    t.test("grant never automatically equips",function()local tx,d=system();commit(tx,d,entry("Sphere",nil,"sphere.twinorbit.v1"));e.equal(wallet(d).equippedSphere,"sphere.blue.v1")end)
    t.test("additive unlock repair fabricates no completion or IQ",function()local tx,d=system();commit(tx,d,entry("Unlock",4));e.equal(d.record.highestUnlocked,4);e.equal(next(d.record.completed),nil);e.equal(wallet(d).performance.total,0)end)
    t.test("unlock downgrade or reset is not reversible",function()local tx,d=system();local en=entry("Unlock",4);commit(tx,d,en);e.equal(commit(tx,d,entry("Reverse",nil,nil,en.id)).status,"Rejected")end)
    t.test("purchased ticket receipts remain idempotent with promotional source",function()
        local tx,d,p,j,ps=system();commit(tx,d,entry("Tickets",3));local receipts=p:store("Receipts")
        local info={PurchaseId="paid-test-1",PlayerId=202,ProductId=3737296272};local product={id=3737296272,balance="tickets",amount=1}
        e.truthy(Journal.process(ps,receipts,Rules,info,product));e.truthy(Journal.process(ps,receipts,Rules,info,product))
        local w=Rules.read(ps:GetAsync("user_202").rewards);e.equal(w.tickets,1);e.equal(State.tickets(w),4);e.equal(ps:GetAsync("user_202").receiptSequence,1)
    end)
    t.test("profile reload restores corrections and grants",function()local tx,d,p,j,ps=system();commit(tx,d,entry("IQAdd",8));commit(tx,d,entry("Title",nil,"title.linkedminds"));local w=Rules.read(ps:GetAsync("user_202").rewards);e.equal(State.iq(w),8);e.truthy(State.owns(w,"Title","title.linkedminds"))end)
    t.test("journal exposes sensitive history only to owner",function()local tx,d=system();commit(tx,d,entry("IQAdd",1));e.equal(#tx:recent("Moderator",101),0);e.equal(#tx:recent("Owner",101),1)end)
    t.test("retained transaction capacity fails closed without forgetting proofs",function()
        local tx,d,p,j,ps=system();ps:UpdateAsync("user_202",function(r)r.rewards.admin=State.read(nil);for i=1,config.profileTransactionLimit do r.rewards.admin.transactions[tostring(i)]={id=i}end return r end)
        e.equal(commit(tx,d,entry("IQAdd",1)).status,"Rejected")
    end)
    t.test("promotional Linked Minds equips and renders through normal title presentation",function()
        local tx,d=system();commit(tx,d,entry("Title",nil,"title.linkedminds"));local w=wallet(d)
        e.truthy(Rules.equipCosmetic(w,"title.linkedminds","Title"))
        e.equal(require(S.ParallaxCosmeticPresentation).title(w),"LINKED MINDS")
        e.equal(Rules.read(w).equippedCosmetics.Title,"title.linkedminds")
    end)
    t.test("last promotional sphere reversal restores valid default equipment",function()
        local tx,d,p,j,ps=system();local en=entry("Sphere",nil,"sphere.twinorbit.v1");commit(tx,d,en)
        ps:UpdateAsync("user_202",function(r)local w=Rules.read(r.rewards);e.truthy(Rules.equip(w,"sphere.twinorbit.v1"));r.rewards=w;return r end)
        commit(tx,d,entry("Reverse",nil,nil,en.id));e.equal(wallet(d).equippedSphere,"sphere.blue.v1")
    end)
    t.test("retry never regresses a committed durable journal to prepared",function()
        local tx,d=system();local en=entry("IQAdd",3);commit(tx,d,en);tx:journal(en,"Prepared")
        local row=tx:recent("Owner",101)[1];e.equal(row.status,"Committed");e.equal(#row.events,2)
    end)
    t.test("bounded audit pagination retains older records without duplicates",function()
        local tx,d=system()
        for i=1,53 do local en=entry("IQAdd",1);tx:journal(en,"Prepared")end
        local first,cursor=tx:recent("Owner",101);local second=tx:recent("Owner",101,nil,cursor)
        e.equal(#first,50);e.equal(#second,3);local seen={}for _,r in first do seen[r.id]=true end;for _,r in second do e.falsy(seen[r.id])end
    end)
end
