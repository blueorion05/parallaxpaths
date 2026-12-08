-- A dedicated, lazy-built administrative surface. Authority remains entirely on the server.
local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local Theme=require(script.Parent.ParallaxTheme)
local Panel={};Panel.__index=Panel
local C={base=Color3.fromRGB(20,30,47),surface=Color3.fromRGB(30,44,63),inset=Color3.fromRGB(40,57,77),
    text=Color3.fromRGB(247,239,218),muted=Color3.fromRGB(184,202,216),cyan=Color3.fromRGB(127,218,230),
    gold=Color3.fromRGB(236,199,126),danger=Color3.fromRGB(255,164,155)}
local sections={"Overview","Players","IQ & Progress","Inventory & Rewards","Duo Management","Developer Tools","Moderation","Audit Logs"}
local function round(o,r)local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 10);c.Parent=o end
local function frame(parent,name,color)
    local o=Instance.new("Frame");o.Name=name;o.BorderSizePixel=0;o.BackgroundColor3=color or C.surface;o.Parent=parent;return o
end
local function text(parent,name,value,height,size,color)
    local o=Instance.new("TextLabel");o.Name=name;o.BackgroundTransparency=1;o.Size=UDim2.new(1,0,0,height or 28)
    o.Text=value;o.TextSize=size or 14;o.FontFace=Theme.fonts.body;o.TextColor3=color or C.text;o.TextWrapped=true
    o.TextXAlignment=Enum.TextXAlignment.Left;o.TextYAlignment=Enum.TextYAlignment.Center;o.Parent=parent;return o
end
local function button(parent,name,value,callback,color)
    local o=Instance.new("TextButton");o.Name=name;o.Text=value;o.TextSize=14;o.FontFace=Theme.fonts.strong
    o.TextColor3=color or C.text;o.TextWrapped=true;o.BackgroundColor3=C.inset;o.BorderSizePixel=0
    o.Size=UDim2.new(1,0,0,44);o.AutoButtonColor=true;o.Selectable=true;o.Parent=parent;round(o,8)
    local stroke=Instance.new("UIStroke");stroke.Color=C.cyan;stroke.Thickness=2;stroke.Enabled=false;stroke.Parent=o
    o.SelectionGained:Connect(function()stroke.Enabled=true end);o.SelectionLost:Connect(function()stroke.Enabled=false end)
    o.Activated:Connect(callback);return o
end
local function list(parent,gap,horizontal)
    local l=Instance.new("UIListLayout");l.Padding=UDim.new(0,gap or 8);l.SortOrder=Enum.SortOrder.LayoutOrder
    if horizontal then l.FillDirection=Enum.FillDirection.Horizontal end;l.Parent=parent;return l
end
local function scroll(parent,name)
    local o=Instance.new("ScrollingFrame");o.Name=name;o.BorderSizePixel=0;o.BackgroundTransparency=1;o.ScrollBarThickness=4
    o.ScrollBarImageColor3=C.muted;o.CanvasSize=UDim2.new();o.AutomaticCanvasSize=Enum.AutomaticSize.Y;o.Parent=parent
    o.Selectable=true;list(o,8);local p=Instance.new("UIPadding");p.PaddingRight=UDim.new(0,8);p.Parent=o;return o
end
local function renderValue(v)
    if v==nil then return "Unavailable"end
    if type(v)=="boolean"then return v and "Yes" or "No"end
    if type(v)=="table"then
        local parts={} for k,x in v do
            if type(x)~="table"then table.insert(parts,tostring(k)..": "..tostring(x))end
        end;table.sort(parts);return #parts>0 and table.concat(parts,"  ·  ") or "None recorded"
    end
    return tostring(v)
end
function Panel.new(player,remote)
    local self=setmetatable({player=player,remote=remote,page="Overview",form={},sequence=0},Panel)
    -- No UI is created for unauthorized users. Retry boundedly for asynchronous owner lookup.
    task.spawn(function()
        local attempt=0
        while player.Parent do
            attempt+=1
            local ok,r=pcall(function()return remote:InvokeServer("Access")end)
            if ok and r.role then self.role=r.role;self.memory=r.memory;self.authorized=true;self:build();return end
            task.wait(attempt<3 and 5 or 60)
        end
    end)
    return self
end
function Panel:request(verb,packet,callback)
    if self.loading then self.status.Text="A request is in progress. Please wait.";return end
    self.loading=true;self.status.Text="Loading authoritative server state…"
    local sequence=self.sequence
    task.spawn(function()
        local ok,result=pcall(function()return self.remote:InvokeServer(verb,packet)end)
        self.loading=false
        if not self.gui.Parent or sequence~=self.sequence then return end
        if not ok then self.status.Text="Connection interrupted. Retain the transaction ID and retry; the result may be pending.";return end
        self.status.Text=result.message or ((result.status or "Refreshed").." · "..os.date("!%H:%M:%S").." UTC")
        if result.status=="Forbidden" or (result.role and result.role~=self.role) then self:revoke();return end
        if callback then callback(result)end
    end)
end
function Panel:build()
    local gui=Instance.new("ScreenGui");gui.Name="ParallaxAdminControl";gui.ResetOnSpawn=false;gui.DisplayOrder=40
    gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=self.player:WaitForChild("PlayerGui");self.gui=gui
    self.root=frame(gui,"SafeArea");self.root.Size=UDim2.fromScale(1,1);self.root.BackgroundTransparency=1
    self.access=button(self.root,"AdminButton","Admin",function()self:open()end,C.cyan)
    self.access.Size=UDim2.fromOffset(80,44);self.access.AnchorPoint=Vector2.new(0,1);self.access.Position=UDim2.new(0,12,1,-12)
    local window=frame(self.root,"Window",C.base);self.window=window;round(window,14)
    window.SelectionGroup=true
    for _,direction in {"Up","Down","Left","Right"}do window["SelectionBehavior"..direction]=Enum.SelectionBehavior.Stop end
    window.AnchorPoint=Vector2.new(.5,.5);window.Position=UDim2.fromScale(.5,.5);window.Visible=false;window.Active=true
    self.title=text(window,"Title","Admin Control Center",30,22);self.title.FontFace=Theme.fonts.heading;self.title.Position=UDim2.fromOffset(18,12);self.title.Size=UDim2.new(1,-160,0,30)
    self.scope=text(window,"Scope",self.role.." · Current server"..(self.memory and " · Studio" or ""),22,12,C.muted);self.scope.Position=UDim2.fromOffset(18,43);self.scope.Size=UDim2.new(1,-160,0,22)
    self.closeButton=button(window,"Close","Close",function()self:close()end);self.closeButton.Size=UDim2.fromOffset(78,44);self.closeButton.Position=UDim2.new(1,-94,0,15)
    self.nav=scroll(window,"Navigation");self.body=scroll(window,"Content")
    self.sectionsButton=button(window,"Sections","Sections",function()self.navExpanded=not self.navExpanded;self.resize()end,C.cyan)
    self.sectionsButton.Size=UDim2.fromOffset(90,44);self.sectionsButton.Position=UDim2.fromOffset(14,6);self.sectionsButton.Visible=false
    self.status=text(window,"Status","Select a section. All information is current-server scoped.",42,12,C.muted)
    self.status.Position=UDim2.new(0,18,1,-48);self.status.Size=UDim2.new(1,-36,0,42)
    for _,name in sections do
        if self.role=="Moderator" and table.find({"IQ & Progress","Inventory & Rewards","Developer Tools"},name) then continue end
        button(self.nav,name,name,function()self:show(name)end)
    end
    local function resize()
        -- Reserve the native Backpack toolbar below the management surface.
        local size=self.root.AbsoluteSize;local width=math.min(1040,size.X-24);local height=math.min(720,size.Y-76)
        window.Size=UDim2.fromOffset(width,height)
        window.Position=UDim2.new(.5,0,.5,-28)
        local short=height<420
        local compact=width<760 and not short;local layout=self.nav:FindFirstChildOfClass("UIListLayout")
        layout.FillDirection=compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self.nav.AutomaticCanvasSize=compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y;self.nav.CanvasSize=UDim2.new()
        self.nav.ScrollingDirection=compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self.short=short;self.sectionsButton.Visible=short;self.scope.Visible=not short
        self.title.Text=short and ("Admin: "..self.page) or "Admin Control Center"
        self.title.TextSize=short and 18 or 22
        self.title.Position=UDim2.fromOffset(short and 116 or 18,12)
        self.title.Size=UDim2.new(1,short and -224 or -160,0,30)
        self.closeButton.Position=UDim2.new(1,-94,0,short and 8 or 15)
        self.nav.Position=UDim2.fromOffset(16,short and 60 or 78)
        self.nav.Size=short and UDim2.new(1,-32,1,-112) or compact and UDim2.new(1,-32,0,50) or UDim2.new(0,178,1,-138)
        self.nav.Visible=not short or self.navExpanded==true;self.body.Visible=not (short and self.navExpanded)
        for _,o in self.nav:GetChildren()do if o:IsA("GuiButton")then o.Size=compact and UDim2.fromOffset(150,44) or UDim2.new(1,-6,0,44)end end
        local bodyTop=short and 60 or compact and 138 or 78
        self.body.Position=UDim2.fromOffset((compact or short) and 18 or 212,bodyTop)
        self.body.Size=UDim2.new(1,(compact or short) and -36 or -230,1,-bodyTop-(short and 48 or 56))
    end
    self.resize=resize
    self.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize);resize()
    self.player:GetAttributeChangedSignal("ParallaxAdminOpen"):Connect(function()
        if self.player:GetAttribute("ParallaxAdminOpen")~=true and self.window.Visible then self:close()end
    end)
    Gui.MenuOpened:Connect(function()self:close();self.access.Visible=false end)
    Gui.MenuClosed:Connect(function()self.access.Visible=self.authorized==true end)
    Input.InputBegan:Connect(function(input,processed)
        if self.window.Visible and input.KeyCode==Enum.KeyCode.ButtonB and not Input:GetFocusedTextBox()then self:close()
        elseif not processed and input.KeyCode==Enum.KeyCode.F8 and not Input:GetFocusedTextBox()then if self.window.Visible then self:close()else self:open()end end
    end)
    gui.Destroying:Once(function()self.player:SetAttribute("ParallaxAdminOpen",false);task.spawn(function()pcall(function()self.remote:InvokeServer("Panel",false)end)end)end)
    task.spawn(function()
        while gui.Parent do
            task.wait(15)
            if window.Visible and not self.loading and not self.pending then
                local ok,r=pcall(function()return self.remote:InvokeServer("Overview")end)
                if ok and (r.status=="Forbidden" or (r.role and r.role~=self.role)) then self:revoke()
                elseif ok and r.role then
                    self.overview=r
                    if self.page=="Overview" and not Input:GetFocusedTextBox() and not self.form.reason and not self.form.key then
                        self:render();self.scope.Text=self.role.." · Current server · refreshed "..os.date("!%H:%M:%S",r.refreshed).." UTC"
                    end
                end
            end
        end
    end)
end
function Panel:open()
    if not self.authorized or Gui.MenuIsOpen or self.player:GetAttribute("ParallaxJoinFinished")~=true then return end
    self.window.Visible=true;self.access.Visible=false;self.player:SetAttribute("ParallaxAdminOpen",true)
    self.selectedBefore=Gui.SelectedObject;Gui.SelectedObject=Input.PreferredInput==Enum.PreferredInput.Gamepad and self.closeButton or nil
    self:request("Panel",true,function(r)if r.status=="Ready"then task.delay(.2,function()self:refresh()end)end end)
end
function Panel:revoke()
    self.authorized=false;self:close();self.access.Visible=false
    self.overview,self.inspector,self.audit,self.pending=nil,nil,nil,nil
    self.status.Text="Administrator access changed. Rejoin after ownership is verified."
end
function Panel:close()
    if not self.window.Visible then return end
    self.window.Visible=false;self.access.Visible=self.authorized==true and not Gui.MenuIsOpen;self.player:SetAttribute("ParallaxAdminOpen",false)
    self.sequence+=1
    if self.highlight then self.highlight:Destroy();self.highlight=nil end
    if Gui.SelectedObject and Gui.SelectedObject:IsDescendantOf(self.window)then Gui.SelectedObject=self.selectedBefore and self.selectedBefore.Parent and self.selectedBefore or nil end
    task.spawn(function()
        local ok,r=pcall(function()return self.remote:InvokeServer("Panel",false)end)
        if not ok or r.status=="Throttled"then task.wait(1);pcall(function()self.remote:InvokeServer("Panel",false)end)end
    end)
end
function Panel:refresh()
    self:request("Overview",nil,function(r)
        if not r.role then return end
        self.overview=r
        if self.target then task.delay(.2,function()self:inspect(self.target)end)else self:render()end
    end)
end
function Panel:inspect(id)
    self.target=id
    self:request("Inspect",id,function(r)self.inspector=r;self:render()end)
end
function Panel:show(name)
    if self.loading then return end
    self.page=name;self.navExpanded=false;self.pending=nil;self.picker=nil;self.form={};self.result=nil;self:render()
    if name=="Audit Logs"then self:loadAudit()end
end
function Panel:clear()
    for _,o in self.body:GetChildren()do if o:IsA("GuiObject")then o:Destroy()end end
    self.body.CanvasPosition=Vector2.zero
    for _,o in self.nav:GetChildren()do if o:IsA("TextButton")then o.BackgroundColor3=o.Name==self.page and C.inset:Lerp(C.cyan,.18) or C.inset;o.TextColor3=o.Name==self.page and C.cyan or C.text end end
end
function Panel:heading(value)text(self.body,"Heading",value,34,20,C.gold)end
function Panel:note(value,color)text(self.body,"Note",value,0,14,color or C.muted).AutomaticSize=Enum.AutomaticSize.Y end
function Panel:row(label,value)
    local r=frame(self.body,"Detail",C.surface);r.Size=UDim2.new(1,0,0,52);round(r,8)
    local l=text(r,"Label",label,20,12,C.muted);l.Position=UDim2.fromOffset(12,4);l.Size=UDim2.new(1,-24,0,20)
    local v=text(r,"Value",renderValue(value),24,14);v.Position=UDim2.fromOffset(12,24);v.Size=UDim2.new(1,-24,0,24);v.TextTruncate=Enum.TextTruncate.AtEnd
end
function Panel:field(key,label,placeholder)
    text(self.body,"FieldLabel",label,24,13,C.muted)
    local box=Instance.new("TextBox");box.Name=key;box.Size=UDim2.new(1,0,0,44);box.BackgroundColor3=C.inset;box.BorderSizePixel=0
    box.TextColor3=C.text;box.PlaceholderColor3=C.muted;box.TextSize=14;box.FontFace=Theme.fonts.body;box.TextXAlignment=Enum.TextXAlignment.Left
    box.ClearTextOnFocus=false;box.Text=self.form[key] or "";box.PlaceholderText=placeholder or "";box.Parent=self.body;round(box,8)
    local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,12);pad.PaddingRight=UDim.new(0,12);pad.Parent=box
    box:GetPropertyChangedSignal("Text"):Connect(function()self.form[key]=box.Text end);return box
end
function Panel:selectTarget()
    self:row("Selected player",self.inspector and self.inspector.name and (self.inspector.name.." · "..self.inspector.id) or "Select a connected player in Players")
    button(self.body,"ChoosePlayer","Choose player",function()self:show("Players")end,C.cyan)
end
function Panel:chooseItem(kind)
    local catalogue=self.overview and self.overview.catalogue and self.overview.catalogue[kind] or {}
    button(self.body,"ChooseItem",catalogue[self.form.key] or "Choose a supported "..string.lower(kind),function()self.picker=self.picker and nil or kind;self:render()end,C.cyan)
    if self.picker then
        local keys={}for key in catalogue do table.insert(keys,key)end;table.sort(keys)
        for _,key in keys do button(self.body,key,catalogue[key].." · "..key,function()self.form.key=key;self.picker=nil;self:render()end)end
    end
end
function Panel:commandForm(action)
    if self.role~="Owner" and action~="Kick"then return end
    self.form.action=action
    if self.memory then self:note("Studio: grants are memory-only in Ephemeral. Manual mode refuses changes. Test use makes the affected attempt noncompetitive.",C.gold)end
    if action=="IQAdd" or action=="IQDeduct" or action=="IQSet" or action=="Tickets" or action=="Unlock" then self:field("value",action=="Unlock" and "Released level ID" or action=="IQSet" and "Effective IQ target" or "Quantity","Whole number")end
    if action=="Sphere" or action=="Title" then self:chooseItem(action)end
    if action=="Announce" then self:field("key","Server announcement","3–160 characters; filtered by Roblox")end
    if action=="Reverse" then
        self:field("prior","Original transaction ID","Select from the adjustment history below")
        for _,t in self.inspector and self.inspector.adminTransactions or {} do
            if not t.reversedBy and t.action~="Unlock" and t.action~="Reverse" then button(self.body,t.id,t.action.." · "..os.date("!%d %b %H:%M",t.at).." · "..t.id,function()self.form.prior=t.id;self:render()end)end
        end
    end
    self:field("reason","Reason (required)","Describe the correction or administrative need")
    button(self.body,"Preview","Review proposed action",function()
        local c={action=action,target=action~="Announce" and self.target or nil,reason=self.form.reason,
            value=tonumber(self.form.value),key=self.form.key,prior=self.form.prior}
        self:request("Preview",c,function(r)if r.status=="Preview"then self.pending=r;self:render()end end)
    end,C.gold)
end
function Panel:loadAudit(cursor)
    self:request("Audit",{month=self.form.month~="" and self.form.month or nil,cursor=cursor},function(r)self.audit=r.rows;self.auditNext=r.next;self:render()end)
end
function Panel:render()
    if not self.window.Visible then return end
    self.resize();self:clear();if not self.short then self:heading(self.page)end
    if self.pending then
        local p=self.pending
        self:note("Review "..p.action.." · "..(p.memory and "memory-only test" or "durable transaction"),C.gold)
        self:row("Transaction ID",p.id);self:row("Reason",p.reason)
        for _,phase in {"before","after"}do
            self:heading(phase=="before" and "Current state" or "Proposed state")
            local values=p.preview[phase] or {};local keys={}for k in values do table.insert(keys,k)end;table.sort(keys)
            for _,key in keys do self:row(key,values[key])end
        end
        button(self.body,"Confirm","Confirm "..p.action,function()
            self:request("Commit",{id=p.id,confirm=true},function(r)
                self.result=r
                if table.find({"Pending","Unavailable","CommittedAuditPending","Throttled"},r.status)then self.status.Text=(r.message or r.status).." · ID "..p.id;return end
                self.pending=nil;self:render()
                if self.target then task.delay(.8,function()self:inspect(self.target)end)end
            end)
        end,C.gold)
        button(self.body,"CancelReview","Cancel review",function()self.pending=nil;self:render()end)
        return
    end
    if self.result then self:note((self.result.status or "Result")..": "..(self.result.message or "").." · "..(self.result.id or ""),C.cyan)end
    local o=self.overview
    if not o then self:note("Load current-server data to begin.");button(self.body,"Refresh","Refresh server",function()self:refresh()end);return end
    if self.page=="Overview" then
        self:note("Current server only. Global analytics are unavailable.")
        self:row("Connected / Solo / active pairs / queued",#o.players.." / "..o.solo.." / "..#o.sessions.." / "..o.queued)
        self:row("Server uptime",o.uptime.." seconds");self:row("JobId",o.jobId);self:row("Persistence",o.persistence);self:row("Competition",o.competition);self:row("Health",o.health)
        button(self.body,"Refresh","Refresh server",function()self:refresh()end)
        self:heading("Recent actions")
        for i,r in o.recent do if i>5 then break end;self:row(r.action.." · "..r.status,r.reason)end
        if #o.recent==0 then self:note("No permitted actions in the current monthly journal.")end
        if self.role=="Owner"then self:heading("Server announcement");self:commandForm("Announce")end
    elseif self.page=="Players" then
        self:field("search","Search connected username or UserId","Exact username, part of username, or immutable UserId")
        button(self.body,"Search","Search current server",function()self:render()end)
        local query=string.lower(self.form.search or "")
        for _,u in o.players do
            if query=="" or string.find(string.lower(u.name),query,1,true) or tostring(u.id)==query then
                button(self.body,"Player"..u.id,u.name.." · "..u.id.." · "..u.mode,function()self:inspect(u.id)end)
            end
        end
        if self.inspector and self.inspector.name then
            local v=self.inspector;self:heading(v.displayName or v.name);self:row("Username / UserId",v.name.." / "..v.id);self:row("Mode / active level",v.mode.." / "..tostring(v.stage));self:row("Highest unlocked",v.highest)
            self:row("Completed levels",v.completed);self:row("Skipped or repaired unlocks",v.skipped)
            if v.iq then self:row("Earned / adjustment / effective IQ",v.iq.earnedIQ.." / "..v.iq.adjustment.." / "..v.iq.effectiveIQ);self:row("Hint Tickets",v.iq.tickets)end
            if v.spheres then
                self:row("Equipped sphere",v.equippedSphere);self:row("Equipped title",v.equippedTitle)
                self:heading("Owned spheres");for key,owned in v.spheres do if owned then self:note(key)end end
                self:heading("Owned titles");for key,owned in v.titles do if owned then self:note(key)end end
                self:heading("Verified pass cache");for key,e in v.entitlements do self:row(key,e.owned and "Ownership verified by server" or "Not verified owned")end
                self:row("Trial expiries (UTC epoch)",v.trials);self:row("Duo achievements",v.achievements)
                if v.performance then self:heading("Solo performance");for id,r in v.performance.levels do self:row("Level "..id,(r.bestMs and (r.bestMs/1000).."s best" or "No eligible best").." · "..r.gleams.." earned IQ")end end
            end
            if v.duo then self:row("Duo",v.duo)end
            self:note("Snapshot at "..os.date("!%H:%M:%S",v.refreshed).." UTC; refresh before acting. "..(v.save and "Profile loaded." or "Saving unavailable."))
            button(self.body,"RefreshPlayer","Refresh player",function()self:inspect(v.id)end,C.cyan)
        end
    elseif self.page=="IQ & Progress" or self.page=="Inventory & Rewards" then
        self:selectTarget()
        if self.inspector and self.inspector.iq then
            local v=self.inspector.iq;self:row("Earned / adjustment / effective IQ",v.earnedIQ.." / "..v.adjustment.." / "..v.effectiveIQ);self:row("Hint Tickets",v.tickets)
        end
        local actions=self.page=="IQ & Progress" and {{"IQAdd","Add IQ adjustment"},{"IQDeduct","Deduct IQ adjustment"},{"IQSet","Set effective IQ"},{"Unlock","Repair level unlock"},{"Reverse","Reverse prior adjustment"}} or {{"Tickets","Grant Hint Tickets"},{"Sphere","Grant sphere skin"},{"Title","Grant title"},{"Reverse","Reverse prior grant"}}
        local chosen=self.form.action or actions[1][1]
        for _,a in actions do button(self.body,a[1],(chosen==a[1] and "Selected: " or "")..a[2],function()self.form={action=a[1]};self:render()end,chosen==a[1] and C.cyan or C.text)end
        self:note(self.page=="IQ & Progress" and "Earned Solo IQ, per-level bests, skill mastery and IQ skin thresholds use legitimate performance only. Unlock repairs grant access without timed completions or IQ." or "Promotional sources remain separate from Roblox ownership. Grants do not equip an item. Consumed ticket grants cannot be reversed.")
        self:commandForm(chosen)
    elseif self.page=="Duo Management" then
        if #o.sessions==0 then self:note("No active Duo sessions in this server.")end
        for _,s in o.sessions do
            self:row(s.pilotName.." + "..s.pathfinderName,s.state.." · checkpoint "..s.checkpoint.." · "..math.floor(s.seconds or 0).."s · deaths "..s.deaths)
            self:row("Recovery / competition",(s.recovering and "Recovering" or "Normal").." / "..renderValue(s.competition))
            if self.role=="Owner"then button(self.body,"Session"..s.id,"Select session to end safely",function()self.target=s.pilot;self.form.action="EndDuo";self:render()end,C.gold)end
        end
        if self.form.action=="EndDuo" then self:commandForm("EndDuo")end
        button(self.body,"RefreshDuo","Refresh sessions",function()self:refresh()end)
        if self.role=="Owner"then
            self:heading("Competition inspector")
            for _,view in {"All-Time","Weekly"}do button(self.body,view,"Inspect "..view,function()self:request("Records",{view=view},function(r)self.records=r;self:render()end)end)end
            self:field("pairA","Pair UserId A","Immutable positive UserId");self:field("pairB","Pair UserId B","Immutable positive UserId")
            button(self.body,"InspectPair","Read canonical pair best",function()self:request("Records",{view="Pair",a=tonumber(self.form.pairA),b=tonumber(self.form.pairB)},function(r)self.records=r;self:render()end)end)
            if self.records then
                self:note(self.records.coverage or self.records.message or self.records.status)
                if self.records.currentServerPending then self:row("Current-server delivery jobs",self.records.currentServerPending)end
                for _,job in self.records.pendingSample or {}do self:row("Pending outbox sample",job.team.." · "..job.id)end
                for _,r in self.records.rows or {} do self:row("Team "..r.team,(r.ms/1000).." seconds")end
                local r=self.records.canonical;if r then self:row("Canonical team",r.team);self:row("Verified best",r.best and r.best.ms/1000);self:row("Latest",r.latest)end
            end
        end
    elseif self.page=="Developer Tools" then
        self:selectTarget();if self.inspector and self.inspector.diagnostics then for key,v in self.inspector.diagnostics do self:row(key,v)end end
        button(self.body,"RefreshDiagnostics","Refresh diagnostics",function()if self.target then self:inspect(self.target)end end)
        button(self.body,"Visualize","Toggle local character outline",function()
            if self.highlight then self.highlight:Destroy();self.highlight=nil;return end
            local target=self.target and Players:GetPlayerByUserId(self.target)
            if target and target.Character then local h=Instance.new("Highlight");h.Name="AdminLocalDebug";h.Adornee=target.Character;h.FillTransparency=1;h.OutlineColor=C.cyan;h.Parent=self.gui;self.highlight=h end
        end)
        self:note("Debug outlines are local and do not change physics. Temporary IQ, skins and Hint Tickets use the reward forms in Ephemeral only. Test attempts cannot score.",C.gold)
        self:field("level","Ephemeral non-scoring level navigation","Released level ID")
        button(self.body,"TestLevel","Load test level for yourself",function()self:request("TestLevel",tonumber(self.form.level))end,C.gold)
        self:heading("Ephemeral Duo recovery")
        self:commandForm("TestRecovery")
    elseif self.page=="Moderation" then
        self:selectTarget();self:note("Kick one ordinary connected player. Administrators are protected. No bans or mass actions.")
        self:commandForm("Kick")
    elseif self.page=="Audit Logs" then
        self:note(self.role=="Owner" and "Sensitive mutation history · 50 entries per page. Prepared entries may require retrying the original transaction." or "Your permitted moderation history only.")
        self:field("month","UTC journal month","YYYY-MM; blank for current month")
        button(self.body,"RefreshAudit","Read audit journal",function()self:loadAudit()end)
        for _,r in self.audit or {} do
            self:row(r.action.." · "..r.status,os.date("!%d %b %H:%M:%S",r.at).." UTC · admin "..r.admin.." · target "..tostring(r.target or "server"))
            self:note(r.reason);self:note("Transaction "..r.id)
            if r.result and r.result.before then self:row("Before",r.result.before);self:row("After",r.result.after)end
            if self.role=="Owner" and r.status=="Prepared" then button(self.body,"Resume"..r.id,"Review recovery of this transaction",function()
                self:request("Resume",{month=os.date("!%Y-%m",r.at),id=r.id},function(result)if result.status=="Preview"then self.pending=result;self.target=result.target;self:render()end end)
            end,C.gold)end
        end
        if not self.audit or #self.audit==0 then self:note("No permitted journal entries loaded.")end
        if self.auditNext then button(self.body,"OlderAudit","Read older entries",function()self:loadAudit(self.auditNext)end)end
    end
end
return Panel
