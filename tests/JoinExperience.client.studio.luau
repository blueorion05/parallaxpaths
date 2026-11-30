-- Run only in a Studio CLIENT after the real join. No profile/remote writes.
assert(game:GetService("RunService"):IsStudio(), "Studio only")
local p=game.Players.LocalPlayer
local Join=require(game.ReplicatedFirst.ParallaxJoinExperience)
local Run=game:GetService("RunService")
local savedMotion=p:GetAttribute("ParallaxJoinReduceMotion")
local results={}
for _,scenario in {{name="Fast",delay=0,reduced=false},{name="Slow",delay=7,reduced=false},
    {name="Reduced",delay=0,reduced=true}} do
    p:SetAttribute("ParallaxJoinFinished",nil)
    p:SetAttribute("ParallaxJoinReduceMotion",scenario.reduced)
    local start=os.clock()
    local sample
    local moving=false
    local phases={}
    local observer=Run.RenderStepped:Connect(function()
        local gui=p.PlayerGui:FindFirstChild("ParallaxJoin")
        local orbit=gui and gui:FindFirstChild("Orbit",true)
        if gui then
            local phase=gui:GetAttribute("Phase")
            if phase and not phases[phase] then phases[phase]=os.clock()-start end
        end
        if orbit and gui:GetAttribute("Phase")=="Loading" then
            if sample and math.abs(orbit.Rotation-sample)>.01 then moving=true end
            sample=orbit.Rotation
        end
    end)
    local transitioned=false
    Join.run({ready=function() return os.clock()-start>=scenario.delay end,
        beforeExit=function(view)
            assert(view.gui:GetAttribute("Phase")=="TransitionReady")
            transitioned=true
        end})
    observer:Disconnect()
    local duration=os.clock()-start
    local clean=p.PlayerGui:FindFirstChild("ParallaxJoin")==nil
    local motionOK=scenario.reduced and not moving or not scenario.reduced and moving
    assert(clean and transitioned and motionOK,scenario.name.." cleanup/transition/motion")
    local expected=math.max(4.5,scenario.delay)+.5
    assert(duration>=expected and duration<expected+.5,scenario.name.." duration")
    table.insert(results,{name=scenario.name,duration=duration,clean=clean,
        transition=transitioned,motionObserved=moving,reduced=scenario.reduced,phases=phases})
end
p:SetAttribute("ParallaxJoinReduceMotion",savedMotion)
return results
