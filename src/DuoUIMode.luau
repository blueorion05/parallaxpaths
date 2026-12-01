-- One client UI mode owns Solo visibility, hit testing and transient social UI.
local RunService=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local Mode={};Mode.__index=Mode
function Mode.new(config)
    local self=setmetatable({config=config,saved={},buttons={},active=false},Mode)
    self.link=RunService.PreRender:Connect(function()if self.active then self:enforce()end end)
    return self
end
function Mode:enforce()
    for root in self.saved do if root.Parent then root.Visible=false end end
    for b in self.buttons do if b.Parent then b.Interactable=false;b.Selectable=false;b.Active=false end end
    local settings=self.config.settings
    if settings.Parent then settings.Size=UDim2.fromOffset(44,44);settings.Position=UDim2.new(1,-4,.5,0);settings.AnchorPoint=Vector2.new(1,.5)end
    local selected=GuiService.SelectedObject
    if selected and self.buttons[selected]then GuiService.SelectedObject=nil end
end
function Mode:set(active)
    if self.active==active then return end
    self.active=active
    local c=self.config
    if active then
        self.settingsState={parent=c.settings.Parent,position=c.settings.Position,size=c.settings.Size,anchor=c.settings.AnchorPoint}
        c.settings.Parent=c.settingsRoot
        for _,root in c.roots do
            self.saved[root]=root.Visible
            local function capture(b)
                if b:IsA("GuiButton")then self.buttons[b]={b.Interactable,b.Selectable,b.Active}end
            end
            capture(root);for _,v in root:GetDescendants()do capture(v)end
        end
        c.social:setSuppressed(true);c.onEnter();self:enforce()
    else
        for root,visible in self.saved do if root.Parent then root.Visible=visible end end
        for b,props in self.buttons do if b.Parent then b.Interactable,b.Selectable,b.Active=table.unpack(props)end end
        local s=self.settingsState
        if c.settings.Parent and s.parent.Parent then c.settings.Parent=s.parent;c.settings.Position=s.position;c.settings.Size=s.size;c.settings.AnchorPoint=s.anchor end
        self.saved={};self.buttons={};c.social:setSuppressed(false)
    end
end
function Mode:destroy()self:set(false);self.link:Disconnect()end
return Mode
