local Theme=require(game:GetService("ReplicatedStorage").ParallaxTheme)
-- Opt-in reader; no course overlay and no client completion or reward submission.
local Kit=require(game.ReplicatedStorage.ParallaxMenuKit)
local Players=game:GetService("Players")
local GuiService=game:GetService("GuiService")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local player=Players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("ParallaxRemotes"):WaitForChild("DuoRecords")
local navy=Theme.colors.surface;local gold=Theme.colors.gold;local white=Theme.colors.text
local function label(parent,name,value,size,pos,fontSize)
    local t=Instance.new("TextLabel");t.Name=name;t.Text=value;t.Size=size;t.Position=pos
    t.BackgroundTransparency=1;t.TextColor3=white;Theme.typography(t,fontSize or 14,(fontSize or 14)>=18)
    t.TextXAlignment=Enum.TextXAlignment.Left;t.TextTruncate=Enum.TextTruncate.AtEnd;t.Parent=parent;return t
end
local function button(parent,name,value,size,pos,fn)
    return Kit.action(parent,name,value,size,pos,fn,"primary")
end
local function time(ms)return string.format("%02d:%06.3f",math.floor(ms/60000),(ms%60000)/1000)end
local gui=Instance.new("ScreenGui");gui.Name="ParallaxTeamRecords";gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.ResetOnSpawn=false;gui.DisplayOrder=42;gui.Parent=player:WaitForChild("PlayerGui")
local root=Instance.new("Frame");root.Name="SafeRoot";root.Size=UDim2.fromScale(1,1);root.BackgroundTransparency=1;root.Parent=gui
local panel=Instance.new("Frame");panel.Name="Records";panel.AnchorPoint=Vector2.one/2;panel.Position=UDim2.fromScale(.5,.5);panel.BackgroundColor3=navy;panel.BorderSizePixel=0;panel.Visible=false;panel.Parent=root
Theme.outline(panel)
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=panel
panel:GetPropertyChangedSignal("Visible"):Connect(function()player:SetAttribute("ParallaxRecordsOpen",panel.Visible)end)
player:GetAttributeChangedSignal("ParallaxRecordsOpen"):Connect(function()if not player:GetAttribute("ParallaxRecordsOpen")then panel.Visible=false end end)
label(panel,"Title","TWIN PATHS · TEAM RECORDS",UDim2.new(1,-80,0,28),UDim2.fromOffset(16,9),18).TextColor3=gold
local close=button(panel,"Close","Close",UDim2.fromOffset(60,36),UDim2.new(1,-72,0,7),function()panel.Visible=false;GuiService.SelectedObject=nil end)
local view="All-Time";local pending=false;local queued;local lastRequest=-10;local requestView;local cached={};local cachedAt={};local tabButtons={};local boardGui;local boardSummary;local boardPart
local status=label(panel,"Status","",UDim2.new(1,-32,0,36),UDim2.fromOffset(16,90),12);status.TextWrapped=true;status.TextTruncate=Enum.TextTruncate.None
local coverage=label(panel,"Coverage","",UDim2.new(1,-32,0,42),UDim2.fromOffset(16,126),11);coverage.TextWrapped=true;coverage.TextTruncate=Enum.TextTruncate.None
local list=Instance.new("ScrollingFrame");list.Name="Teams";list.Position=UDim2.fromOffset(12,173);list.Size=UDim2.new(1,-24,1,-228);list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=4;list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.CanvasSize=UDim2.new();list.Parent=panel
local layout=Instance.new("UIListLayout");layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Padding=UDim.new(0,5);layout.Parent=list
local lookup=Instance.new("TextBox");lookup.Name="PartnerUserId";lookup.PlaceholderText="Partner UserId";lookup.Text="";lookup.ClearTextOnFocus=false;lookup.Size=UDim2.new(.45,-16,0,38);lookup.Position=UDim2.new(0,16,1,-46);lookup.BackgroundColor3=Theme.colors.inset;lookup.TextColor3=white;lookup.PlaceholderColor3=Theme.colors.muted;lookup.TextSize=14;lookup.Font=Theme.fonts.bodyEnum;lookup.Parent=panel;Theme.outline(lookup)
local function request(nextView,partner)
    if nextView~=view then
        for _,o in list:GetChildren()do if o~=layout then o:Destroy()end end
        coverage.Text=""
    end
    view=nextView
    if pending or os.clock()-lastRequest<3 then queued={view=nextView,partner=partner};status.Text="Loading verified records…";return end
    queued=nil
    view=nextView;requestView=nextView;pending=true;lastRequest=os.clock();status.Text="Loading verified records…"
    remote:FireServer(nextView,partner)
    task.delay(18,function()if pending and requestView==nextView then pending=false;status.Text="Records unavailable. Refresh to retry."end end)
end
local function render(data)
    for name,b in tabButtons do b.BackgroundColor3=(name==view or name=="Friends"and view=="Mine") and Theme.colors.primary or Theme.colors.surface end
    for _,o in list:GetChildren()do if o~=layout then o:Destroy()end end
    local week=view=="Weekly"and (os.date("!%d %b %Y",data.weekStart or 0).." – "..os.date("!%d %b %Y",(data.weekEnd or 1)-1).." UTC")or view=="Mine"and "Your partner bests"or view
    status.Text=data.status=="Unavailable"and data.message or week..(data.memory and " · Studio memory preview"or "")..(data.status=="Repairing"and " · ranking repair pending"or "")
    coverage.Text=data.coverage or ""
    local rows=data.rows or {}
    if #rows==0 and data.status~="Unavailable"then label(list,"Empty","No verified team records yet.",UDim2.new(1,-8,0,42),UDim2.new(),14)end
    for index,row in rows do
        local frame=Instance.new("Frame");frame.Name="Team"..index;frame.Size=UDim2.new(1,-6,0,76);frame.BackgroundColor3=Theme.colors.surface;frame.BorderSizePixel=0;frame.LayoutOrder=index;frame.Parent=list;Kit.round(frame)
        label(frame,"Rank",row.rank and "#"..row.rank or "PAIR",UDim2.fromOffset(48,28),UDim2.fromOffset(8,8),13).TextColor3=gold
        for n,id in row.users do
            local name=row.names and row.names[n]or "User "..id
            local b=button(frame,"Player"..n,"@"..name,UDim2.new(1,-176,0,25),UDim2.fromOffset(58,4+(n-1)*26),function()pcall(function()GuiService:InspectPlayerFromUserId(id)end)end)
            b.TextXAlignment=Enum.TextXAlignment.Left;b.BackgroundTransparency=1;b.TextTruncate=Enum.TextTruncate.AtEnd;b.Font=Theme.fonts.bodyEnum
        end
        label(frame,"Best",time(row.ms),UDim2.fromOffset(102,32),UDim2.new(1,-108,0,12),17).TextColor3=gold
        label(frame,"Latest","Latest "..os.date("!%d %b %Y %H:%M UTC",row.latest.finished).." · "..time(row.latest.ms).." · "..row.latest.deaths.." deaths",UDim2.new(1,-16,0,18),UDim2.fromOffset(8,55),11)
    end
end
for i,name in {"All-Time","Weekly","Friends"}do
    tabButtons[name]=button(panel,name,name,UDim2.new(1/3,-12,0,38),UDim2.new((i-1)/3,8,0,47),function()request(name)end)
end
button(panel,"FindPartner","Find pair",UDim2.new(.27,-8,0,38),UDim2.new(.45,0,1,-46),function()
    local id=tonumber(lookup.Text);if not id or id%1~=0 or id<=0 or id>=2^52 or id==player.UserId then status.Text="Enter your partner’s numeric Roblox UserId.";return end
    request("Partner",id)
end)
button(panel,"MyTeams","My teams",UDim2.new(.28,-16,0,38),UDim2.new(.72,0,1,-46),function()request("Mine")end)
local function open(nextView)
    if player:GetAttribute("ParallaxDuoBusy")then return end
    panel.Visible=true;view=nextView or view
    if cached[view]then render(cached[view])end
    request(view)
    if Input.PreferredInput==Enum.PreferredInput.Gamepad then GuiService.SelectedObject=close end
end
remote.OnClientEvent:Connect(function(kind,data)
    if type(data)~="table"then return end
    cached[kind]=data
    cachedAt[kind]=os.clock()
    if kind==requestView then pending=false;if panel.Visible and view==kind then render(data)end end
    if kind=="All-Time"and boardSummary then
        local lines={};for i,row in data.rows or {}do if i>5 then break end
            table.insert(lines,string.format("#%d  %s + %s\n       %s",row.rank,row.names[1],row.names[2],time(row.ms)))
        end
        boardSummary.Text=#lines>0 and table.concat(lines,"\n\n")or data.status=="Unavailable"and "Records temporarily unavailable"or "Your first shared record starts here."
    end
end)
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt;if elapsed<.3 then return end;elapsed=0
    if queued and not panel.Visible then queued=nil
    elseif queued and not pending and os.clock()-lastRequest>=3 then local q=queued;request(q.view,q.partner)end
    panel.Size=UDim2.fromOffset(math.min(580,root.AbsoluteSize.X-20),math.min(440,root.AbsoluteSize.Y-12))
    status.Position=UDim2.fromOffset(16,88);status.Size=UDim2.new(1,-32,0,18)
    coverage.Position=UDim2.fromOffset(16,106);coverage.Size=UDim2.new(1,-32,0,28)
    list.Position=UDim2.fromOffset(12,139);list.Size=UDim2.new(1,-24,1,-190)
    if not boardPart or not boardPart.Parent then
        boardPart=workspace:FindFirstChild("DuoRecordsPanel",true)
        if boardGui then boardGui:Destroy();boardGui=nil end
        if boardPart then
            boardGui=Instance.new("SurfaceGui");boardGui.Name="TwinPathsRecordsBoard";boardGui.Adornee=boardPart;boardGui.Face=Enum.NormalId.Front;boardGui.CanvasSize=Vector2.new(725,600);boardGui.LightInfluence=0;boardGui.MaxDistance=70;boardGui.Parent=gui
            local paper=Instance.new("Frame");paper.Name="CartoonSurface";paper.Size=UDim2.fromScale(1,1);paper.BackgroundColor3=Theme.colors.surface;paper.BorderSizePixel=0;paper.Parent=boardGui
            label(boardGui,"Heading","TWIN PATHS",UDim2.fromOffset(650,55),UDim2.fromOffset(34,15),38).TextColor3=gold
            label(boardGui,"Subheading","ALL-TIME · TWO PLAYERS, ONE TEAM",UDim2.fromOffset(650,30),UDim2.fromOffset(34,73),18)
            boardSummary=label(boardGui,"Summary","Approach to load team records",UDim2.fromOffset(650,365),UDim2.fromOffset(34,118),23);boardSummary.TextWrapped=true;boardSummary.TextTruncate=Enum.TextTruncate.None
            for i,name in {"All-Time","Weekly","Friends"}do button(boardGui,name,name,UDim2.fromOffset(207,48),UDim2.fromOffset(34+(i-1)*224,522),function()open(name)end)end
            local prompt=Instance.new("ProximityPrompt");prompt.Name="ViewTeamRecords";prompt.ActionText="View records";prompt.ObjectText="Twin Paths";prompt.MaxActivationDistance=22;prompt.RequiresLineOfSight=false;prompt.Parent=boardPart
            prompt.Triggered:Connect(function()open("All-Time")end)
        end
    end
    local body=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local near=body and boardPart and (body.Position-boardPart.Position).Magnitude<35
    local busy=player:GetAttribute("ParallaxDuoBusy")~=nil
    if panel.Visible and (not near or busy or GuiService.MenuIsOpen)then panel.Visible=false;GuiService.SelectedObject=nil end
    if boardGui then
        boardGui.Enabled=not busy
        local prompt=boardPart:FindFirstChild("ViewTeamRecords");if prompt then prompt.Enabled=not busy end
        if near and not busy and not panel.Visible and not pending and (not cachedAt["All-Time"]or os.clock()-cachedAt["All-Time"]>120)and os.clock()-lastRequest>3 then request("All-Time")end
    end
end)
Input.InputBegan:Connect(function(input,processed)
    if panel.Visible and not processed and (input.KeyCode==Enum.KeyCode.ButtonB or input.KeyCode==Enum.KeyCode.Escape)then panel.Visible=false;GuiService.SelectedObject=nil end
end)
