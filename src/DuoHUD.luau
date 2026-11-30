-- Session-only UI. Display clock never supplies timing or completion to the server.
local HUD={};HUD.__index=HUD
local function text(parent,name,value,size,pos,font)
    local p=Instance.new("TextLabel");p.Name=name;p.Text=value;p.Size=size;p.Position=pos;p.BackgroundTransparency=1
    p.Font=font or Enum.Font.Gotham;p.TextSize=12;p.TextColor3=Color3.fromRGB(237,238,228);p.TextXAlignment=Enum.TextXAlignment.Left;p.TextTruncate=Enum.TextTruncate.AtEnd;p.Parent=parent;return p
end
local function panel(parent,name,size,pos)
    local p=Instance.new("Frame");p.Name=name;p.Size=size;p.Position=pos;p.BackgroundColor3=Color3.fromRGB(18,36,57);p.BackgroundTransparency=.08;p.BorderSizePixel=0;p.ZIndex=35;p.Parent=parent
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,12);c.Parent=p;return p
end
local function button(parent,name,value,size,pos,callback)
    local b=Instance.new("TextButton");b.Name=name;b.Text=value;b.Size=size;b.Position=pos;b.BackgroundColor3=Color3.fromRGB(46,91,112)
    b.TextColor3=Color3.fromRGB(250,237,211);b.TextSize=12;b.Font=Enum.Font.GothamBold;b.BorderSizePixel=0;b.Selectable=true;b.Parent=parent
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,9);c.Parent=b;b.Activated:Connect(callback);return b
end
local function clock(t)
    t=math.max(0,t or 0);return string.format("%02d:%06.3f",math.floor(t/60),t%60)
end
function HUD.new(root,read,leave,replay)
    local self=setmetatable({},HUD)
    self.card=panel(root,"DuoTeamTimer",UDim2.fromOffset(380,64),UDim2.new(.5,0,0,6));self.card.AnchorPoint=Vector2.new(.5,0)
    self.time=text(self.card,"TeamTime","00:00.000",UDim2.fromOffset(112,25),UDim2.fromOffset(10,6),Enum.Font.GothamBold);self.time.TextSize=17
    self.checkpoint=text(self.card,"Checkpoint","Checkpoint 0 / 10",UDim2.fromOffset(120,21),UDim2.fromOffset(10,35))
    self.names=text(self.card,"TeamNames","",UDim2.new(1,-202,1,-10),UDim2.fromOffset(123,5));self.names.TextWrapped=true;self.names.TextTruncate=Enum.TextTruncate.None
    self.exit=button(self.card,"LeaveDuo","Leave Duo",UDim2.fromOffset(74,44),UDim2.new(1,-80,0,10),leave)
    self.victory=panel(root,"DuoVictory",UDim2.fromOffset(414,212),UDim2.fromScale(.5,.5));self.victory.AnchorPoint=Vector2.one/2
    text(self.victory,"Title","TWIN PATHS COMPLETE",UDim2.new(1,-28,0,30),UDim2.fromOffset(14,13),Enum.Font.GothamBold).TextSize=19
    self.result=text(self.victory,"Result","",UDim2.new(1,-28,0,93),UDim2.fromOffset(14,52));self.result.TextWrapped=true;self.result.TextSize=15
    self.returnButton=button(self.victory,"ReturnToNexus","Return to Nexus",UDim2.new(.48,-14,0,44),UDim2.fromOffset(14,154),leave)
    self.replayButton=button(self.victory,"ReplayTogether","Replay Together",UDim2.new(.52,-14,0,44),UDim2.new(.48,0,0,154),replay)
    self.link=game:GetService("RunService").Heartbeat:Connect(function()
        local s=read();local visible=s~=nil and not game:GetService("GuiService").MenuIsOpen
        self.card.Visible=visible;self.victory.Visible=visible and s.phase=="Complete"
        if not s then return end
        self.card.Size=UDim2.fromOffset(math.min(380,root.AbsoluteSize.X-16),64)
        self.victory.Size=UDim2.fromOffset(math.min(414,root.AbsoluteSize.X-16),212)
        self.time.Text=s.finalTime and clock(s.finalTime) or s.startTime and clock(workspace:GetServerTimeNow()-s.startTime) or "Loading view"
        self.checkpoint.Text="Checkpoint "..(s.checkpoint or 0).." / 10"
        self.names.Text="Pilot · "..(s.pilotName or "").."\nPathfinder · "..(s.pathfinderName or "")
        if s.phase=="Recovering" then self.checkpoint.Text="Recovering · CP "..(s.checkpoint or 0) end
        self.result.Text=(s.pilotName or "").." + "..(s.pathfinderName or "").."\n"..clock(s.finalTime).." · "..(s.deaths or 0).." deaths\n10 checkpoints cleared"
        self.replayButton.Text=s.replayMine and "Waiting for partner" or s.replayPartner and "Agree to replay" or "Replay Together"
    end)
    return self
end
function HUD:destroy()self.link:Disconnect();self.card:Destroy();self.victory:Destroy()end
return HUD
