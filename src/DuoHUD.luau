-- Compact mode-specific UI. The display never supplies server timing or proof.
local HUD={};HUD.__index=HUD
local GuiService=game:GetService("GuiService")
local function text(parent,name,size,pos,bold)
    local p=Instance.new("TextLabel");p.Name=name;p.Size=size;p.Position=pos;p.BackgroundTransparency=1
    p.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham;p.TextSize=12;p.TextColor3=Color3.fromRGB(239,233,215)
    p.TextXAlignment=Enum.TextXAlignment.Left;p.TextTruncate=Enum.TextTruncate.AtEnd;p.Parent=parent;return p
end
local function panel(parent,name)
    local p=Instance.new("Frame");p.Name=name;p.BackgroundColor3=Color3.fromRGB(18,35,47);p.BackgroundTransparency=.06;p.BorderSizePixel=0;p.ZIndex=35;p.Visible=false;p.Parent=parent
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,10);c.Parent=p
    local border=Instance.new("UIStroke");border.Color=Color3.fromRGB(149,133,96);border.Transparency=.45;border.Thickness=1;border.Parent=p;return p
end
local function button(parent,name,value,callback)
    local b=Instance.new("TextButton");b.Name=name;b.Text=value;b.BackgroundColor3=Color3.fromRGB(48,76,87)
    b.TextColor3=Color3.fromRGB(246,233,202);b.TextSize=12;b.Font=Enum.Font.GothamBold;b.BorderSizePixel=0;b.Selectable=true;b.Parent=parent
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,8);c.Parent=b;b.Activated:Connect(callback);return b
end
local function clock(t)
    t=math.max(0,t or 0);return string.format("%02d:%06.3f",math.floor(t/60),t%60)
end
function HUD.new(root,read,leave,replay,top)
    local self=setmetatable({},HUD);top=top or root
    self.card=panel(top,"DuoTeamTimer");self.card.AnchorPoint=Vector2.new(.5,.5);self.card.Position=UDim2.new(.5,-28,.5,0)
    self.time=text(self.card,"TeamTime",UDim2.fromOffset(102,22),UDim2.fromOffset(10,4),true);self.time.TextSize=16
    self.checkpoint=text(self.card,"Checkpoint",UDim2.fromOffset(62,20),UDim2.fromOffset(115,5),true)
    self.names=text(self.card,"Partner",UDim2.fromOffset(200,20),UDim2.fromOffset(180,5))
    self.exit=button(self.card,"LeaveDuo","Leave Duo",leave);self.exit.Size=UDim2.fromOffset(82,44);self.exit.AnchorPoint=Vector2.new(1,.5);self.exit.Position=UDim2.new(1,-3,.5,0)
    self.victory=panel(root,"DuoVictory");self.victory.AnchorPoint=Vector2.one/2;self.victory.Position=UDim2.fromScale(.5,.5)
    local title=text(self.victory,"Title",UDim2.new(1,-28,0,26),UDim2.fromOffset(14,12),true);title.Text="TWIN PATHS COMPLETE";title.TextSize=18
    self.result=text(self.victory,"Result",UDim2.new(1,-28,0,156),UDim2.fromOffset(14,43));self.result.TextWrapped=true;self.result.TextTruncate=Enum.TextTruncate.None;self.result.TextSize=13
    self.result.TextYAlignment=Enum.TextYAlignment.Top
    self.returnButton=button(self.victory,"ReturnToNexus","Return to Nexus",leave)
    self.returnButton.Size=UDim2.new(.48,-14,0,44);self.returnButton.Position=UDim2.new(0,14,1,-53)
    self.replayButton=button(self.victory,"ReplayTogether","Replay Together",replay)
    self.replayButton.Size=UDim2.new(.52,-14,0,44);self.replayButton.Position=UDim2.new(.48,0,1,-53)
    self.returnButton.NextSelectionRight=self.replayButton;self.replayButton.NextSelectionLeft=self.returnButton
    self.link=game:GetService("RunService").Heartbeat:Connect(function()
        local s=read();local visible=s~=nil and not GuiService.MenuIsOpen
        self.card.Visible=visible and s.phase~="Complete";self.victory.Visible=visible and s.phase=="Complete"
        if not s then return end
        local width=math.max(210,math.min(560,top.AbsoluteSize.X-64))
        local narrow=width<440;self.card.Size=UDim2.fromOffset(width,narrow and math.min(60,math.max(52,top.AbsoluteSize.Y-2))or 48)
        local queued=s.phase=="Entering"or s.phase=="Waiting"or s.phase=="Starting"
        self.time.Text=queued and (s.countdown and "START "..s.countdown or s.phase=="Entering"and "ENTERING"or "WAITING")
            or s.finalTime and clock(s.finalTime)or s.startTime and clock(workspace:GetServerTimeNow()-s.startTime)or "Loading"
        self.checkpoint.Text=queued and "POD"or s.phase=="Recovering"and "RESET"or string.format("%d/10",s.checkpoint or 0)
        local partner=s.partnerName or (queued and "Partner needed"or "")
        self.names.Text=(s.role=="Pilot"and "PILOT"or "PATH").." · "..partner
        self.names.Position=UDim2.fromOffset(narrow and 10 or 180,narrow and 32 or 14)
        self.names.Size=UDim2.fromOffset(math.max(20,width-(narrow and 104 or 276)),19)
        self.time.Position=UDim2.fromOffset(10,narrow and 4 or 13)
        self.checkpoint.Position=UDim2.fromOffset(117,narrow and 5 or 14)
        self.exit.Text=queued and "Exit Pod"or "Leave Duo"
        self.victory.Size=UDim2.fromOffset(math.min(460,root.AbsoluteSize.X-20),math.min(230,root.AbsoluteSize.Y-12))
        self.result.Size=UDim2.new(1,-28,1,-101)
        local c=s.competition or {};local lines={(s.pilotName or "").." + "..(s.pathfinderName or ""),clock(s.finalTime).." · "..(s.deaths or 0).." team deaths"}
        if c.status=="Saved"then
            table.insert(lines,c.previousMs and "Previous pair best "..clock(c.previousMs/1000)or "First verified pair record")
            table.insert(lines,c.improved and ("NEW TEAM BEST"..(c.improvementMs and c.improvementMs>0 and " · −"..clock(c.improvementMs/1000)or ""))or "Pair best "..clock(c.bestMs/1000))
            local rewards=c.rewards and c.rewards[tostring(game.Players.LocalPlayer.UserId)]
            local names={}
            if rewards then
                if rewards.orbitRun==s.id then table.insert(names,"Twin Orbit Sphere")end
                if rewards.linkedRun==s.id then table.insert(names,"Linked Minds title")end
                if rewards.perfectRun==s.id then table.insert(names,"Perfect Synchrony")end
            end
            if #names>0 then table.insert(lines,"Unlocked: "..table.concat(names," · "))end
            table.insert(lines,"Record saved · "..((s.deaths or 0)==0 and "Deathless verified"or "Checkpoint recoveries included"))
        else table.insert(lines,c.message or "Awaiting record confirmation")end
        self.result.Text=table.concat(lines,"\n")
        self.replayButton.Text=s.replayMine and "Waiting for partner"or s.replayPartner and "Agree to replay"or "Replay Together"
        if s.phase~=self.lastPhase and s.phase=="Complete"and game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Gamepad then GuiService.SelectedObject=self.returnButton end
        self.lastPhase=s.phase
    end)
    return self
end
function HUD:destroy()self.link:Disconnect();self.card:Destroy();self.victory:Destroy()end
return HUD
