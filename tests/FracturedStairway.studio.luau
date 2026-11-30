-- Installed geometry and the entire authored pitch sweep; no runtime modifications.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local registryCopy=game.ReplicatedStorage.ParallaxLevelRegistry:Clone();registryCopy.Parent=game.ReplicatedStorage
local registry=require(registryCopy);registryCopy:Destroy()
assert(#registry>=8 and registry[8].objects[1].axes.pitch and not registry[8].objects[1].axes.yaw)
for i=1,7 do assert(game.ServerStorage.ParallaxStages:FindFirstChild("Stage"..i)) end
local room=game.ServerStorage.ParallaxStages.Stage8:Clone();room.Parent=workspace
local ok,result=xpcall(function()
    local M=require(game.ReplicatedStorage.ParallaxObjectMath)
    local stair=room.PivotStaircase;local initial=stair:GetPivot();local base=stair:GetAttribute("AlignedPivot")
    local solids,obstacles={},{}
    for _,p in room:GetDescendants() do if p:IsA("BasePart") then
        assert(p.Anchored)
        if p.CanCollide then
            if p:IsDescendantOf(stair) then table.insert(solids,{p,initial:ToObjectSpace(p.CFrame)}) else table.insert(obstacles,p) end
        end
    end end
    local samples=0
    for pitch=0,55,.25 do
        local pose=base*CFrame.Angles(math.rad(pitch),0,0)
        for _,s in solids do for _,p in obstacles do
            assert(not M.overlap(pose*s[2],s[1].Size,p.CFrame,p.Size),"Sweep blocked: "..pitch.." "..s[1].Name.." "..p.Name)
        end end
        samples+=1
    end
    assert(#solids==1 and solids[1][1].Name=="StairSupport")
    assert(room.CelestialRuins.GoldenObjectSphere.Shape==Enum.PartType.Ball)
    assert(not room:FindFirstChild("DestinationRoof") and not room:FindFirstChild("PortalBaffle"))
    for i=1,3 do local p=room["JumpPlatform"..i];assert(p.Size.X>=14 and p.Size.Z>=14 and p.Position.Y+p.Size.Y/2==24+i*2) end
    return {passed=true,sweptPoses=samples,solidColliders=#solids,levels=8}
end,debug.traceback)
room:Destroy();assert(ok,result);return result
