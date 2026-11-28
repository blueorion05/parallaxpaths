-- Compact entry channel. HUDDock owns geometry; this component only fades.
local Run=game:GetService("RunService")
local Kit=require(script.Parent.ParallaxMenuKit)
local Arrival={}
Arrival.__index=Arrival
function Arrival.new(parent,reduced,completion)
    local root=Kit.surface(parent,completion and "LevelCompletion" or "LevelArrival",UDim2.fromOffset(316,48),nil,Kit.colors.surface,"CanvasGroup")
    root.BackgroundTransparency,root.Visible,root.Active,root.ZIndex=.28,false,false,24
    Kit.round(root,9)
    local stroke=Instance.new("UIStroke")
    stroke.Color,stroke.Transparency,stroke.Parent=Kit.colors.cyan,.78,root
    local number=Kit.text(root,"LevelNumber","",UDim2.new(1,-24,0,12),UDim2.fromOffset(12,5),10,Kit.colors.cyan,true)
    local title=Kit.text(root,"LevelName","",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,18),15,Kit.colors.text,true)
    local world=Kit.text(root,"WorldName","",UDim2.fromScale(1,1),nil,11,Kit.colors.muted)
    world.Visible=false
    local self=setmetatable({root=root,motion=root,number=number,title=title,world=world,
        reducedMotion=reduced,completion=completion==true,serial=0,elapsed=0,docked=false},Arrival)
    self.connection=Run.Heartbeat:Connect(function(dt)
        if not self.active then return end
        local shown=not self.suppressed and self.docked
        root.Visible=shown
        if not shown then return end
        self.elapsed+=dt
        if self.elapsed<.18 then
            root:SetAttribute("Phase","Entrance");root.GroupTransparency=1-self.elapsed/.18
        elseif self.elapsed<2.6 then
            root:SetAttribute("Phase","Display");root.GroupTransparency=0
        elseif self.elapsed<2.8 then
            root:SetAttribute("Phase","Exit");root.GroupTransparency=(self.elapsed-2.6)/.2
        else
            self:cancel()
            if self.onFinished then self.onFinished()end
        end
    end)
    root.Destroying:Once(function()self.connection:Disconnect()end)
    return self
end
function Arrival:cancel()
    self.serial+=1;self.active=false;self.root.Visible=false
    self.root:SetAttribute("Phase","Hidden")
end
function Arrival:layout(area)
    self.width=math.max(1,math.min(316,area.X-16))
end
function Arrival:dock(x,y,width)
    self.docked=true
    self.root.Position,self.root.Size=UDim2.fromOffset(x,y),UDim2.fromOffset(width,48)
end
function Arrival:setDockAvailable(value)
    self.docked=value;self.root.Visible=self.active==true and not self.suppressed and value
end
function Arrival:suppress(value)
    self.suppressed=value;self.root.Visible=self.active==true and not value and self.docked
end
function Arrival:applyMotionPreference()end -- Fade-only for both preferences.
function Arrival:show(level,details)
    if self.active and self.root:GetAttribute("LevelId")==level.id then return end
    self:cancel();details=details or {}
    self.number.Text=self.completion and "LEVEL COMPLETE" or string.format("LEVEL %02d",level.id)
    self.title.Text=self.completion and (details.resultText or level.name) or level.name
    self.root:SetAttribute("LevelId",level.id);self.root:SetAttribute("Sequence",self.serial)
    self.elapsed,self.active,self.root.GroupTransparency=0,true,1
    self.root.Visible=self.docked and not self.suppressed
end
return Arrival
