-- Temporary two-client Studio runner. Explore memory profiles only; no grants/teleports.
assert(game:GetService("RunService"):IsStudio())
local Players=game.Players
local Test=game:GetService("StudioTestService")
local R=game.ReplicatedStorage.ParallaxSyncTest
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local results={checks={},failures={},players=2}
local function check(name,ok,detail)
    table.insert(results.checks,{name=name,passed=ok==true,detail=detail})
    if not ok then table.insert(results.failures,name) end
end
local function call(p,a,d) return R:InvokeClient(p,a,d) end
local function state(p) return call(p,"state") end
local function info(p) return call(p,"scoreInfo") end
local function waitFor(fn,seconds)
    local untilTime=os.clock()+(seconds or 8)
    repeat if fn() then return true end task.wait(.1) until os.clock()>untilTime
    return false
end
local ended=false
local function finish() if ended then return end;ended=true;Test:EndTest(results) end
task.delay(160,function() results.timeout=true;finish() end)
local ok,issue=xpcall(function()
    assert(waitFor(function() return #Players:GetPlayers()==2 end,80))
    local ps=Players:GetPlayers();local a,b=ps[1],ps[2]
    assert(waitFor(function() return state(a).epoch and state(b).epoch end,20))
    call(a,"select",1);call(b,"select",1)
    assert(waitFor(function()return state(a).stage==1 and state(b).stage==1 end))
    local clear=call(a,"soloClear")
    check("unassisted physical clear earns 100",clear.ok and info(a).gleams==100,clear)
    check("other player score remains zero",info(b).gleams==0)
    call(a,"equipSphere","sphere.amber.v1")
    check("milestone ownership and equip replicate",waitFor(function()return a:GetAttribute("ParallaxSphereSkin")=="sphere.amber.v1" end))
    task.wait(2);call(a,"select",1)
    assert(waitFor(function()return state(a).stage==1 end))
    local before=state(b).frame
    call(a,"aimYaw",math.rad(-27));task.wait(.3)
    check("independent sphere and POV",O.angle(state(b).frame,before)<.001)
    check("independent sphere palettes",info(a).skin=="sphere.amber.v1" and info(b).skin=="sphere.blue.v1")
    call(b,"control",{action="Watch",id=a.UserId})
    check("Watch uses target cosmetic",waitFor(function()return state(b).watching==a.UserId and info(b).skin=="sphere.amber.v1" end))
    call(b,"control",{action="Stop"})
    check("Watch stop restores own cosmetic",waitFor(function()return not state(b).watching and info(b).skin=="sphere.blue.v1" end))
    call(b,"control",{action="Request",id=a.UserId});task.wait(.3)
    call(a,"control",{action="Accept",id=b.UserId})
    assert(waitFor(function()return state(b).role=="Owner" and state(a).role=="Driver" end))
    check("Guide uses owner's cosmetic without transferring ownership",info(a).skin=="sphere.blue.v1" and info(a).equipped=="sphere.amber.v1")
    call(a,"aimYaw",math.rad(-27));task.wait(.4)
    local room=workspace.ParallaxRooms.SharedStage1
    call(a,"walkTo",room.NearFragment.Position)
    call(a,"walkTo",room.FarFragment.Position)
    call(a,"walkTo",room.GoalPad.Position)
    check("Guide physical clear records assisted time",waitFor(function()return info(b).records["1"].assistedMs~=nil end))
    check("Guide awards no primary Gleams",info(b).gleams==0 and info(a).gleams==100)
    check("clear ends Guide and restores own skin",waitFor(function()return not state(a).role and not state(b).role and info(a).skin=="sphere.amber.v1" end))
    local old=a.Character
    old.Humanoid.Health=0
    check("death/respawn retains score and cosmetic",waitFor(function()return a.Character~=old and a.Character and a.Character:FindFirstChild("HumanoidRootPart") and info(a).gleams==100 and info(a).skin=="sphere.amber.v1" end,12))
    check("Level stat retains active context",a.leaderstats.Level.Value==state(a).stage and b.leaderstats.Level.Value==state(b).stage)
    results.final={a=info(a),b=info(b)}
end,debug.traceback)
if not ok then results.error=issue end
finish()
