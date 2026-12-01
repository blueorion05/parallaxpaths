-- Restrained client-only station accents; all occupancy authority is server-side.
local Presentation={};Presentation.__index=Presentation
function Presentation.new(presentation,rooms)
    local self=setmetatable({presentation=presentation,rooms=rooms,pods={},elapsed=0},Presentation)
    self.link=game:GetService("RunService").Heartbeat:Connect(function(dt)
        self.elapsed+=dt;if self.elapsed<.1 then return end;self.elapsed=0
        if os.clock()>(self.scanAt or 0) then
            self.scanAt=os.clock()+2;self.pods={}
            local room=rooms:FindFirstChild("SharedStage0")
            if room then for _,p in room:GetDescendants() do if p:IsA("BasePart") and p:GetAttribute("DuoPod") then
                table.insert(self.pods,{part=p,orbit=p.Parent:FindFirstChild("OrbitMotif"),field=p.Parent:FindFirstChild("ContainmentField"),light=p:FindFirstChild("DuoAccentLight")})
            end end end
        end
        local camera=workspace.CurrentCamera;local now=workspace:GetServerTimeNow()
        for _,entry in self.pods do
            local p=entry.part;local near=p.Parent and camera and (p.Position-camera.CFrame.Position).Magnitude<65
            local active=p:GetAttribute("DuoOccupant")~=nil
            local motion=near and not presentation.reduceMotion and presentation.quality>1
            if entry.light then entry.light.Enabled=near and presentation.quality>1;entry.light.Brightness=active and (motion and .5+math.sin(now*2)*.08 or .5) or .15 end
            if entry.field then entry.field.Transparency=active and .82 or 1 end
            if entry.orbit and motion and p:GetAttribute("DuoPod")=="Pilot" then
                local base=entry.orbit:GetAttribute("DuoOrbitBase")
                if base then entry.orbit:PivotTo(base*CFrame.Angles(0,now*.22,0)) end
            end
        end
    end)
    return self
end
function Presentation:destroy()
    self.link:Disconnect();for _,p in self.pods do if p.light then p.light.Enabled=false end end
end
return Presentation
