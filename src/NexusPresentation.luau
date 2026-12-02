-- Local, throttled preference-aware lamps. Seats need no manual prompts.
local Run=game:GetService("RunService")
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
            elseif p:IsA("BasePart")and p:GetAttribute("NexusSeat")then table.insert(self.seats,p)
            end
        end end
    end
    local camera=workspace.CurrentCamera
    for _,l in self.lights do
        l.Enabled=l.Parent~=nil and camera~=nil and self.presentation.quality>1
            and (camera.CFrame.Position-l.Parent.Position).Magnitude<55
    end
    -- A warm brass edge quietly marks occupied upholstery without another label,
    -- light, particle effect or interaction step. Existing materials carry it.
    for _,seat in self.seats do
        local ref=seat:FindFirstChild("SeatTrim")
        local trim=ref and ref.Value
        if trim then
            local target=seat:GetAttribute("OccupantUserId") and Color3.fromRGB(235,193,105) or seat:GetAttribute("IdleTrimColor")
            trim.Color=trim.Color:Lerp(target,.8)
        end
    end
end
function Nexus:destroy()
    self.connection:Disconnect()
    for _,l in self.lights do if l.Parent then l.Enabled=false end end
    for _,seat in self.seats do local ref=seat:FindFirstChild("SeatTrim")
        if ref and ref.Value then ref.Value.Color=seat:GetAttribute("IdleTrimColor") end
    end
    table.clear(self.lights);table.clear(self.seats)
end
return Nexus
