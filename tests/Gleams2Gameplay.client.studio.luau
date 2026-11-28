-- Install beside CoilTraversal.client.studio.luau as PPTraversalBase in ReplicatedStorage.
-- Uses that established route harness; no CFrame/velocity/evidence assignment.
assert(game:GetService("RunService"):IsStudio())
local H=require(script.Parent.PPTraversalBase)
local R=game.ReplicatedStorage.ParallaxRemotes
local player=game.Players.LocalPlayer
local selectBase,equipBase,runBase=H.select,H.equip,H.run
function H:equip(key)
    if key~="None" then return equipBase(self,key) end
    task.wait(.35);R.Operations:FireServer("EquipCoil","None")
    self:wait("unboosted",function()
        return not player.Character:FindFirstChildOfClass("Tool") and player.Character.Humanoid.WalkSpeed==16
    end)
end
function H:select(id)
    -- Unequip before the NEW attempt begins; taint cannot be cleared mid-attempt.
    self:sync();self:equip("None");selectBase(self,id)
    if self.pause then task.wait(self.pause) end
end
function H:rotate(target,air)
    if not air then task.wait(.4) end
    local from=self.snap.frame
    self:packet("Begin",from)
    local origin=self.root.Position -- Measure acknowledged hold, excluding pre-Begin falling.
    for i=1,6 do self:packet("Update",from:Lerp(target,i/6):Orthonormalize()) end
    local drift=(self.root.Position-origin).Magnitude
    assert(drift<6,"Acknowledged hold exceeded server displacement bound")
    self.measure.maxHoldDrift=math.max(self.measure.maxHoldDrift or 0,drift)
    self:packet("End",target)
    self:wait("released gravity",function() return self.root:GetAttribute("ParallaxContinuousUp"):Dot(target.UpVector)>.999 end)
end
function H:jump() end
function H:midair() end
function H:performance(id,key,pause)
    self.pause=pause
    local result=runBase(self,id,key or "None")
    self.pause=nil
    if result.ok then
        self:wait("saved performance",function()
            local r=self.ops.performance and self.ops.performance.levels[tostring(id)]
            return r and ((key and key~="None") and r.assistedMs or r.bestMs)
        end)
        result.record=table.clone(self.ops.performance.levels[tostring(id)])
        result.gleams=self.ops.gleams
    end
    return result
end
return H
