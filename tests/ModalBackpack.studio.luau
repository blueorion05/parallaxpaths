local Guard=require(game.ReplicatedStorage.ParallaxModalBackpack)
local function fixture(initial)
    local event=Instance.new("BindableEvent")
    local service={value=initial}
    function service:GetCoreGuiEnabled() if self.failRead then error("not ready") end;return self.value end
    function service:SetCoreGuiEnabled(_,value) self.value=value end
    return Guard.new(service,event.Event),service,event
end
for _,initial in {true,false}do
    local g,s,e=fixture(initial)
    g:setBlocked(true);assert(not s.value)
    g:setBlocked(true);g:setBlocked(true);assert(not s.value) -- overlapping modals keep one capture
    s:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,true);e:Fire(.3);task.wait();assert(not s.value)
    g:setBlocked(false);assert(not s.value);e:Fire(.3);task.wait();assert(s.value==initial)
    g:setBlocked(true);g:destroy();assert(s.value==initial);e:Destroy()
end
local g,s,e=fixture(true);s.failRead=true;g:setBlocked(true);assert(s.value)
s.failRead=false;g:setBlocked(true);assert(not s.value);g:destroy();assert(s.value);e:Destroy()
return {passed=3,cases={"restore enabled","preserve disabled and overlap/respawn re-enable","failed initialization read and teardown"}}
