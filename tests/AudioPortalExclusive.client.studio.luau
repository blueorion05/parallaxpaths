-- Temporary client fixture, not mapped by Rojo.
local A=require(game.ReplicatedStorage.ParallaxAudioController)
local C=require(game.ReplicatedStorage.ParallaxAudioCatalogue)
local a
repeat task.wait(.1);a=A.get() until a and a.current and not a.fade
local events={}
game.SoundService.DescendantAdded:Connect(function(s)
    if s:IsA("Sound") and (s.Name=="Portal" or s.Name=="Complete") then
        table.insert(events,{name=s.Name,time=os.clock(),id=s.SoundId})
    end
end)
local q=Instance.new("BindableFunction");q.Name="Audio006QA";q.Parent=game.Players.LocalPlayer.PlayerGui
q.OnInvoke=function(action,arg)
    if action=="select" then game.ReplicatedStorage.ParallaxRemotes.Action:FireServer("SelectLevel",arg);return true end
    if action=="duplicate" then return not a:portal(a.lastPortal) end
    if action=="state" then
        local portal=a.templates.Chime6
        return {counts=table.clone(a.counts),key=a.current.key,time=a.current.sound.TimePosition,events=table.clone(events),
            lastPortal=a.lastPortal,loaded=portal and portal.IsLoaded,length=portal and portal.TimeLength}
    end
end
assert(not C.cues.Enter and not C.cues.Respawn)
for name,spec in C.cues do
    for _,key in spec.assets do assert(key~="Chime6" or name=="Portal","asset must be portal-only") end
end
