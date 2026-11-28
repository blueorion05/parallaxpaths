-- Temporary Studio client fixture; operates through the production input APIs.
if not game:GetService("RunService"):IsStudio() then return end
local player=game.Players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("Mon2MultiplayerTest",15)
if not remote then return end
local h=require(game.ReplicatedStorage.Mon2CoilHarnessTest)
local baselineCamera,coil
local function checked(fn)
    local ok,issue=xpcall(fn,debug.traceback)
    if not ok then remote:FireServer("Failure",issue) end
end
remote.OnClientEvent:Connect(function(event)
    checked(function()
        if event=="Rotate" then
            h:rotate(CFrame.Angles(0,0,math.pi/2));h:settle("wall landing")
            remote:FireServer("Rotated",{up=player.Character.HumanoidRootPart:GetAttribute("ParallaxContinuousUp")})
        elseif event=="Observe" then
            remote:FireServer("Observed",{cameraDot=baselineCamera.LookVector:Dot(workspace.CurrentCamera.CFrame.LookVector)})
        elseif event=="Reequip" then
            h.root=player.Character:WaitForChild("HumanoidRootPart")
            h:sync();h:equip(coil)
            remote:FireServer("Respawned",{expiry=h.ops.trial[coil]})
        end
    end)
end)
checked(function()
    h:wait("assigned coil",function() return player:GetAttribute("Mon2TestCoil")~=nil end,15)
    coil=player:GetAttribute("Mon2TestCoil")
    h:sync();h.measure={}
    for _=1,6 do
        if (h.ops.trial[coil] or 0)>0 then break end
        task.wait(.5)
        game.ReplicatedStorage.ParallaxRemotes.Operations:FireServer("BuyGleamsItem","trial."..coil:lower())
        task.wait(.3)
    end
    assert((h.ops.trial[coil] or 0)>0,game:GetService("HttpService"):JSONEncode({stage=h.state.stage,gleams=h.ops.gleams,save=h.ops.save,trial=h.ops.trial,tutorial=player:GetAttribute("ParallaxTutorialActive")}))
    h:select(3);h:equip(coil);task.wait(.6)
    baselineCamera=workspace.CurrentCamera.CFrame
    remote:FireServer("Ready",{coil=coil,expiry=h.ops.trial[coil]})
end)
