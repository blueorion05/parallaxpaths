local S=require(game.ServerScriptService.ParallaxObjectService)
local player={}
local now=os.clock()
local entry={config={axes={yaw={min=-180,max=180}}},angles={pitch=0,yaw=90,roll=0},target={pitch=0,yaw=90,roll=0},
    session={epoch="owner-ticket",sequence=0,holding=false,last=now,refill=now,tokens=40}}
local service=setmetatable({entries={[player]={Gate=entry}},usable=function()return true end,send=function()end},{__index=S})
local function send(action,sequence,angles,epoch)
    S.receive(service,player,{id="Gate",action=action,sequence=sequence,angles=angles,epoch=epoch or "owner-ticket"})
end
send("Begin",1,nil,"foreign-ticket");assert(entry.session.sequence==0)
send("Begin",0/0);assert(entry.session.sequence==0)
send("Begin",1);assert(entry.session.holding)
for _,angles in {{pitch=0,yaw=181,roll=0},{pitch=1,yaw=0,roll=0},{pitch=0,yaw=0/0,roll=0}} do
    send("Update",2,angles);assert(entry.target.yaw==90 and entry.session.sequence==1)
end
send("Update",2,{pitch=0,yaw=0,roll=0});assert(entry.target.yaw==0 and entry.angles.yaw==90)
send("Cancel",3);assert(entry.target.yaw==90 and not entry.session.holding)
send("Update",2,{pitch=0,yaw=-90,roll=0});assert(entry.target.yaw==90)
for i=4,150 do send("KeepAlive",i) end
assert(entry.session.sequence<150 and entry.angles.yaw==90)
return "PASS: owner epoch, replay, malformed/nonfinite/axis/limit rejection, cancellation and rate budget"
