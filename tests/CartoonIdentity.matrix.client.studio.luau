-- Run in the Play Client after installing the ephemeral review dispatcher.
local t=game.Players.LocalPlayer.PlayerGui:WaitForChild("ParallaxCartoonReview",10)
local out={}
for _,case in {
    {"menu","Shop"},{"category","Collection"},{"category","Owned cosmetics"},
    {"menu","Rewards"},{"menu","Settings"},{"menu","Sync"},
    {"menu","Hints"},{"skip"},{"confirm"},{"levels"},
    {"sync","Incoming"},{"sync","Pending"},{"sync","Watch"},{"sync","Driver"},
} do
    t:Invoke("dismiss")
    t:Invoke(case[1],case[2])
    task.wait(.25)
    local started=os.clock()
    local s=t:Invoke("state")
    while #s.missing>0 and os.clock()-started<2 do task.wait(.1);s=t:Invoke("state")end
    table.insert(out,{action=case[1],page=case[2],viewport=s.viewport,missing=s.missing,truncated=s.truncated,
        card=s.card,incoming=s.incoming,active=s.active,sphere=s.sphere,iq=s.iq})
end
t:Invoke("dismiss")
return out
