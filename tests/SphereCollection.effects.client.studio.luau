-- Ephemeral appearance retention tests, without changing player preferences.
local R=game.ReplicatedStorage
local Renderer=require(R.Continuous.Renderer)
local Toon=require(R.Continuous.ToonSphere)
local host=Instance.new("Frame")
host.Visible=false;host.Size=UDim2.fromOffset(94,94);host.Parent=game.Players.LocalPlayer.PlayerGui.ParallaxHUD
local result={skins=0,checks=0,buildSeconds={}}
for _,item in require(R.ParallaxSphereCatalogue).items do
    if item.official then
        local start=os.clock();local renderer=Renderer.new(host,item.key)
        assert(renderer.sculpted,item.name)
        result.buildSeconds[item.name]=os.clock()-start
        for _,mode in {{quality=3,reduced=true},{quality=1,reduced=false}} do
            renderer.quality=mode.quality;renderer.reduceMotion=mode.reduced
            renderer:paint(CFrame.Angles(.1,.2,.3),false,false,false)
            assert(renderer.sculpted.parts.ToonBody.Transparency==0);result.checks+=1
            for _,p in renderer.sculpted.fx do assert(p.Transparency==1);result.checks+=1 end
        end
        renderer:destroy();result.skins+=1
    end
end
host:Destroy();task.wait(.1);result.resources=Toon.stats()
return result
