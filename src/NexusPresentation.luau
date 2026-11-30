-- Local, throttled social prompt wording and three preference-aware lamps.
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Nexus={};Nexus.__index=Nexus
function Nexus.new(presentation,rooms)
    local self=setmetatable({presentation=presentation,rooms=rooms,elapsed=0,lights={},seats={}},Nexus)
    self.connection=Run.Heartbeat:Connect(function(dt)
        self.elapsed+=dt;if self.elapsed<.25 then return end;self.elapsed=0
        self:step()
    end)
    return self
end
function Nexus:step()
    local room=self.rooms:FindFirstChild("SharedStage0")
    if room~=self.room or os.clock()>(self.scanAt or 0) then
        self.scanAt=os.clock()+2
        self.room=room;self.lights={};self.seats={}
        if room then for _,p in room:GetDescendants()do
            if p:IsA("PointLight")and p.Name=="NexusAccentLight"then table.insert(self.lights,p)
            elseif p:IsA("BasePart")and p:GetAttribute("NexusSeat")then table.insert(self.seats,p) end
        end end
    end
    local player=Players.LocalPlayer
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local camera=workspace.CurrentCamera
    for _,l in self.lights do
        l.Enabled=l.Parent~=nil and camera~=nil and self.presentation.quality>1
            and (camera.CFrame.Position-l.Parent.Position).Magnitude<55
    end
    for _,seat in self.seats do
        local prompt=seat:FindFirstChild("SocialSeat")
        if prompt then
            local owner=seat:GetAttribute("OccupantUserId")
            prompt.Enabled=owner==nil or owner==player.UserId
            prompt.ActionText=owner==player.UserId and "Stand" or "Sit"
            if owner==nil and root then
                local up=root:GetAttribute("ParallaxContinuousUp") or Vector3.yAxis
                if up:Dot(seat.CFrame.UpVector)<.96 then prompt.ActionText="Match gravity to sit" end
            end
        end
    end
end
function Nexus:destroy()
    self.connection:Disconnect()
    for _,l in self.lights do if l.Parent then l.Enabled=false end end
    table.clear(self.lights);table.clear(self.seats)
end
return Nexus
