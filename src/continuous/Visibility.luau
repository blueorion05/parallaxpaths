-- One caller: the existing coordinated camera render step.
local Visibility={}
Visibility.__index=Visibility
function Visibility.new() return setmetatable({faded={}},Visibility) end
function Visibility:clear()
    for p,value in self.faded do if p.Parent then p.LocalTransparencyModifier=value end end
    table.clear(self.faded)
    self.root,self.camera,self.room=nil,nil,nil
end
function Visibility:update(camera,root,room,dt)
    if self.root~=root or self.camera~=camera or self.room~=room then self:clear() end
    self.root,self.camera,self.room=root,camera,room
    local active={}
    for _,p in camera:GetPartsObscuringTarget({root.Position,root.Position+Vector3.yAxis*1.5},{root.Parent}) do
        if p:IsA("BasePart") and p.CanCollide and not p:GetAttribute("OpticalClue") and not p:GetAttribute("ContinuousRoute") then
            active[p]=true
            if self.faded[p]==nil then self.faded[p]=p.LocalTransparencyModifier end
            p.LocalTransparencyModifier+=(math.max(self.faded[p],0.7)-p.LocalTransparencyModifier)*(1-math.exp(-dt*15))
        end
    end
    for p,original in self.faded do
        if not p.Parent then self.faded[p]=nil
        elseif not active[p] then
            p.LocalTransparencyModifier+=(original-p.LocalTransparencyModifier)*(1-math.exp(-dt*12))
            if math.abs(p.LocalTransparencyModifier-original)<0.005 then p.LocalTransparencyModifier=original;self.faded[p]=nil end
        end
    end
end
return Visibility
