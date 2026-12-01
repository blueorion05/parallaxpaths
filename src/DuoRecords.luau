-- PP-DUO-004. Pure, retry-safe record reducers. No client or storage dependencies.
local Records={}
Records.season="course1"
Records.sphere="sphere.twinorbit.v1"
Records.title="title.linkedminds"
function Records.team(a,b)
    assert(type(a)=="number" and type(b)=="number" and a%1==0 and b%1==0 and a>0 and b>0 and a~=b and a<2^52 and b<2^52,"Invalid team")
    return string.format("%.0f_%.0f",math.min(a,b),math.max(a,b))
end
function Records.week(timestamp)
    -- 1970-01-05 Monday 00:00 UTC. End is exclusive.
    local start=math.floor((timestamp-345600)/604800)*604800+345600
    return tostring(start),start,start+604800
end
function Records.valid(t)
    return type(t)=="table" and type(t.id)=="string" and #t.id==36 and t.id:match("^[%x%-]+$")~=nil
        and type(t.ms)=="number" and t.ms%1==0 and t.ms>0 and t.ms<2^52
        and type(t.finished)=="number" and t.finished%1==0 and t.finished>0
        and type(t.deaths)=="number" and t.deaths%1==0 and t.deaths>=0
        and type(t.pilot)=="number" and type(t.pathfinder)=="number" and t.pilot~=t.pathfinder
end
function Records.same(a,b)
    for _,k in {"id","team","pilot","pathfinder","ms","finished","deaths","week","season"}do if a[k]~=b[k]then return false end end
    return true
end
function Records.merge(old,t)
    local r=old and table.clone(old)or {schema=1,team=t.team,users={math.min(t.pilot,t.pathfinder),math.max(t.pilot,t.pathfinder)}}
    assert(r.team==t.team,"Team mismatch")
    if not r.best or t.ms<r.best.ms or (t.ms==r.best.ms and t.id<r.best.id)then r.best=t end
    if not r.latest or t.finished>r.latest.finished or (t.finished==r.latest.finished and t.id>r.latest.id)then r.latest=t end
    return r
end
function Records.reward(old,t,user)
    local r=old and table.clone(old)or {schema=1}
    if not r.orbit then r.orbitRun=t.id end
    r.orbit=true
    if t.pilot==user then r.pilot=true else assert(t.pathfinder==user);r.pathfinder=true end
    local linked=r.pilot==true and r.pathfinder==true
    if linked and not r.linked then r.linkedRun=t.id end;r.linked=linked
    if t.deaths==0 and not r.perfect then r.perfectRun=t.id end
    r.perfect=r.perfect==true or t.deaths==0
    r.lastEligible=math.max(r.lastEligible or 0,t.finished)
    return r
end
function Records.apply(wallet,rewards)
    if not rewards then return end
    if rewards.orbit then wallet.ownedSpheres[Records.sphere]=true end
    if rewards.linked then wallet.ownedCosmetics[Records.title]=true end
end
return table.freeze(Records)
