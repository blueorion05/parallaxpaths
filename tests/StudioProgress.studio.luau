-- Contracts with a fake isolated store; never makes a DataStore request.
local Studio=require(game.ServerScriptService.ParallaxStudioProgress)
local Progress=require(game.ServerScriptService.ParallaxProgression)
local levels=require(game.ReplicatedStorage.ParallaxLevelRegistry)
assert(not Studio.manualPolicy(false,127176765363804,{ParallaxStudioProfile="Manual"}))
assert(not Studio.manualPolicy(true,0,{ParallaxStudioProfile="Manual"}))
assert(not Studio.manualPolicy(true,127176765363804,{}))
assert(Studio.manualPolicy(true,127176765363804,{ParallaxStudioProfile="Manual"}))
for _,name in {"ParallaxTestStage","ParallaxTestGleams","ParallaxTestOwner","ParallaxMonetizationTest"} do
    assert(not Studio.manualPolicy(true,127176765363804,{ParallaxStudioProfile="Manual",[name]=true}))
end
local records,calls={},{}
local store={UpdateAsync=function(_,key,callback)
    table.insert(calls,key)
    local nextRecord=callback(records[key])
    if nextRecord then records[key]=nextRecord end
    return records[key]
end}
local function session(owner)
    return setmetatable({store=store,slot="contracts",owner=owner,levels=levels,entries={},pending={},workers={}},Studio)
end
local player={UserId=19,SetAttribute=function() end}
local a=session("A")
local progress,active=a:load(player)
assert(progress.highest==1 and active==nil)
progress.completed[1]=true;progress.highest=2
local data={progress=progress,stage=2}
a:write(a:key(player),a:payload(data))
local b=session("B")
local restored,savedActive=b:load(player)
assert(restored.completed[1] and restored.highest==2 and savedActive==2)
assert(not pcall(a.write,a,a:key(player),a:payload(data)),"Old session overwrote new session")
data.progress=restored;data.stage=7;data.studioTarget=true;data.studioResumeStage=2
data.studioNormalProgress=Progress.read(Progress.merge(nil,restored,levels))
data.progress={highest=7,completed={[7]=true},skipped={},tutorials={}}
local target=b:payload(data)
assert(target.active==2 and target.progress.completed["1"] and not target.progress.completed["7"])
b:write(b:key(player),target)
b:reset(player)
local c=session("C")
local clean,cleanActive=c:load(player)
assert(clean.highest==1 and not next(clean.completed) and cleanActive==1)
for _,key in calls do assert(key=="contracts/user_19") end
assert(not records["contracts/user_19"].progress.rewards)
return {result="PASS",checks={"published/wrong-place/default gates","fixture precedence","progress and active restoration",
    "session fence","target isolation","reset generation","progress-only whitelist"}}
