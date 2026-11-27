-- PP-CHAR-FIX-001. Temporary LocalScript in PlayerScripts, Studio only.
-- Read-only taps on the live script VM (MCP requires use a separate module cache).
-- Query via script.Query:Invoke(); AlignSequence is only for coordinating an
-- external production-packet route fixture with subsequent native gestures.
assert(game:GetService("RunService"):IsStudio())
local H=require(game.ReplicatedStorage.Continuous.HoldPresentation)
local N=require(game.ReplicatedStorage.Continuous.Navigator)
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local player=game.Players.LocalPlayer
local data={holds=0,updates=0,maxEntryError=0,maxHeldError=0,maxDrift=0,removed={},captures={}}
local hold,nav
local prepare,update,tick=H.prepare,H.update,N.tick
H.prepare=function(self,character,camera,held)
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local entering=held and not self.held and root and camera
    local expected=entering and camera.CFrame.Rotation:Inverse()*(self.pose or root.CFrame).Rotation
    prepare(self,character,camera,held)
    hold=self
    if entering and self.visual then
        data.holds+=1
        data.maxEntryError=math.max(data.maxEntryError,O.angle(expected,self.relative))
        local hidden={}
        for p,v in self.hidden do if p.Transparency<1 and v>.001 then table.insert(hidden,p:GetFullName()) end end
        table.insert(data.captures,hidden)
    end
end
H.update=function(self,character,camera,held,...)
    update(self,character,camera,held,...)
    if held and self.visual then
        data.updates+=1
        data.maxHeldError=math.max(data.maxHeldError,O.angle(camera.CFrame.Rotation:Inverse()*self.pose.Rotation,self.relative))
        data.maxDrift=math.max(data.maxDrift,(self.pose.Position-self.position).Magnitude)
    end
end
N.tick=function(self,...) nav=self return tick(self,...) end
local character=player.Character or player.CharacterAdded:Wait()
local baseline={}
for _,v in character:GetDescendants() do
    if v:IsA("BasePart") or v:IsA("JointInstance") or v:IsA("WeldConstraint")
        or v:IsA("AnimationConstraint") or v:IsA("RigidConstraint") then baseline[v]=v.Parent end
end
local removed=character.DescendantRemoving:Connect(function(v)
    if baseline[v] then table.insert(data.removed,v.ClassName..":"..v.Name) end
end)
local query=Instance.new("BindableFunction")
query.Name="Query"
query.OnInvoke=function(action,sequence)
    if action=="AlignSequence" and nav then nav.sequence=math.max(nav.sequence,sequence) end
    local c=player.Character
    local counts,hidden,changed={},{},{}
    for _,v in c:GetDescendants() do
        counts[v.ClassName]=(counts[v.ClassName] or 0)+1
        if v:IsA("BasePart") and v.Transparency<1 and v.LocalTransparencyModifier>.001 then table.insert(hidden,v:GetFullName()) end
    end
    for v,parent in baseline do if v.Parent~=parent then table.insert(changed,v.ClassName..":"..v.Name) end end
    return game:GetService("HttpService"):JSONEncode({data=data,counts=counts,hidden=hidden,changed=changed,
        health=c.Humanoid.Health,holding=hold and hold.held or false,proxy=hold and hold.visual~=nil or false,
        cameraDistance=(workspace.CurrentCamera.CFrame.Position-c.HumanoidRootPart.Position).Magnitude})
end
query.Parent=script
script.Destroying:Connect(function()
    H.prepare,H.update,N.tick=prepare,update,tick
    removed:Disconnect()
end)
