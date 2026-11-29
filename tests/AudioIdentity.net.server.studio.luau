local T=game:GetService("StudioTestService")
local Q=game.ReplicatedStorage.Audio004Net
local checks={}
local function check(name,ok) assert(ok,name);table.insert(checks,name) end
local function call(p,a,d)return Q:InvokeClient(p,a,d)end
local function state(p)return call(p,"state")end
task.delay(100,function()T:EndTest({timeout=true,checks=checks})end)
local ok,err=xpcall(function()
    repeat task.wait(.1) until #game.Players:GetPlayers()==2
    task.wait(5)
    local a,b=table.unpack(game.Players:GetPlayers())
    local beforeA,beforeB=state(a),state(b)
    call(a,"spin");task.wait(.6)
    check("independent player gets one gravity voice",state(a).starts==beforeA.starts+1)
    check("other player hears no private rotation",state(b).starts==beforeB.starts)
    check("idle gravity voice stops",not state(a).playing)
    call(a,"control",{action="Request",id=b.UserId});task.wait(.3)
    call(b,"control",{action="Accept",id=a.UserId});task.wait(.8)
    check("normal Guide consent roles",state(a).role=="Owner" and state(b).role=="Driver")
    local owner,driver=state(a),state(b)
    call(b,"spin");task.wait(.8)
    local afterA,afterB=state(a),state(b)
    check("one shared motion voice per listener",afterA.starts==owner.starts+1 and afterB.starts==driver.starts+1)
    check("shared subject preserved",afterA.subject==afterB.subject)
    check("both stop after settling",not afterA.playing and not afterB.playing)
    check("music continues during Guide",afterA.time>owner.time and afterB.time>driver.time)
    call(b,"control",{action="Stop"});task.wait(.4)
    check("Guide stop restores independent roles",not state(a).role and not state(b).role)
end,debug.traceback)
T:EndTest({ok=ok,error=not ok and err or nil,checks=checks})
