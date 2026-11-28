-- A single aggregate modal owner preserves the previous native Backpack setting.
local Backpack = {}
Backpack.__index = Backpack
function Backpack.new(service, heartbeat)
    local self=setmetatable({service=service,blocked=false},Backpack)
    local elapsed=0
    self.connection=(heartbeat or game:GetService("RunService").Heartbeat):Connect(function(dt)
        if self.blocked or self.previous~=nil then
            elapsed+=dt
            if elapsed>=0.2 then
                elapsed=0
                self:setBlocked(self.blocked) -- Reconcile CoreGui resets without privileged signals.
            end
        end
    end)
    return self
end
function Backpack:setBlocked(blocked)
    if self.destroyed then return end
    self.blocked=blocked
    if blocked then
        local ok,current=pcall(self.service.GetCoreGuiEnabled,self.service,Enum.CoreGuiType.Backpack)
        if not ok then return end -- Never overwrite a setting we could not capture.
        if self.previous==nil then self.previous=current end
        if current then pcall(self.service.SetCoreGuiEnabled,self.service,Enum.CoreGuiType.Backpack,false) end
    elseif self.previous~=nil then
        local ok=pcall(self.service.SetCoreGuiEnabled,self.service,Enum.CoreGuiType.Backpack,self.previous)
        if ok then self.previous=nil end
    end
end
function Backpack:destroy()
    self:setBlocked(false)
    self.destroyed=true
    self.connection:Disconnect()
end
return Backpack
