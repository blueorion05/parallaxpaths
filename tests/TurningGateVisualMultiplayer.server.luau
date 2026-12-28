assert(game:GetService("RunService"):IsStudio())
local Test=game:GetService("StudioTestService")
local RPC=game.ReplicatedStorage.ObjectControlQA
local results={checks={}}
local function check(name,condition,detail)
    table.insert(results.checks,{name=name,passed=condition==true,detail=detail})
    assert(condition,name)
end
local function call(p,...) return RPC:InvokeClient(p,...) end
local function state(p) return call(p,"state") end
task.delay(240,function() Test:EndTest({timeout=true,partial=results}) end)
local ok,issue=xpcall(function()
    local untilTime=os.clock()+70
    repeat task.wait(.1) until #game.Players:GetPlayers()==2 or os.clock()>untilTime
    assert(#game.Players:GetPlayers()==2)
    local a,b=table.unpack(game.Players:GetPlayers())
    task.wait(5)
    local start=os.clock()
    task.wait(65)
    results.entryObservationSeconds=os.clock()-start
    results.entryVisual={a=call(a,"visual"),b=call(b,"visual")}
    check("both clients mount own craft only for 65 seconds",results.entryVisual.a.ownCraft and results.entryVisual.b.ownCraft and results.entryVisual.a.roomCraft and results.entryVisual.b.roomCraft and results.entryVisual.a.foreignCraft==0 and results.entryVisual.b.foreignCraft==0)
    check("two clients enter with independent 90-degree gates",state(a).yaw==90 and state(b).yaw==90)
    call(a,"pedestal");call(b,"pedestal")
    call(b,"blueYaw",.3)
    local af,bf=state(a),state(b)
    call(a,"open");call(a,"sweep",0)
    local openA=state(a)
    call(a,"close")
    local aa,bb=state(a),state(b)
    check("only owner A actual gate rotates",math.abs(aa.yaw)<.2 and bb.yaw==90)
    check("personal gravity and sphere frames preserved",aa.frame.UpVector:Dot(af.frame.UpVector)>.9999 and aa.frame.LookVector:Dot(af.frame.LookVector)>.9999
        and bb.frame.LookVector:Dot(bf.frame.LookVector)>.9999 and bb.up:Dot(bf.up)>.9999)
    check("foreign gate hidden independently",aa.hidden==1 and bb.hidden==1)
    check("foreign gate casts no local shadow",aa.foreignShadow==false and bb.foreignShadow==false)
    call(b,"open")
    check("foreign session ticket rejected",call(b,"stale",openA.epoch))
    call(b,"close")
    local av,bv=call(a,"visual"),call(b,"visual")
    check("A cosmetics follow continuous full-range rotation",av.maxPositionError<.005 and av.maxAngleError<.002 and not av.error and av.foreignCraft==0)
    check("B cosmetics remain in independent orientation",bv.maxPositionError<.005 and bv.foreignCraft==0 and not bv.error)
    results.afterASweep={a=av,b=bv}
    call(a,"finish")
    check("A crosses its open gate through B's closed colliders and reaches Level8",state(a).stage==8)
    check("B remains independent and receives no clear or reward",state(b).stage==7 and state(b).yaw==90 and state(b).iq==0)
    call(b,"open");call(b,"sweep",180);call(b,"close")
    check("180-degree reverse orientation also connects",math.abs(state(b).yaw-180)<.2)
    results.afterBSweep=call(b,"visual")
    check("B cosmetics follow both rotation directions",results.afterBSweep.maxPositionError<.005 and results.afterBSweep.maxAngleError<.002 and not results.afterBSweep.error)
    call(b,"finish")
    check("B reverse passage completes and reaches Level8",state(b).stage==8)
end,debug.traceback)
results.ok=ok;results.error=not ok and issue or nil
Test:EndTest(results)
