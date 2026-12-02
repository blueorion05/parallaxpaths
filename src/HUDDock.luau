-- Presentation only: display timestamp never participates in scoring.
local Dock={}
local function intersects(a,b)
    return a.X<b.X+b.W+6 and b.X<a.X+a.W+6 and a.Y<b.Y+b.H+6 and b.Y<a.Y+a.H+6
end
function Dock.find(area,width,height,reserved,start)
    local columns={math.floor((area.X-width)/2),8,area.X-width-8}
    for _,r in reserved do table.insert(columns,r.X+r.W+6);table.insert(columns,r.X-width-6)end
    for y=start,math.max(start,math.min(180,area.Y*.45)),8 do
        for _,x in columns do
            local r={X=x,Y=y,W=width,H=height};local free=x>=6 and x+width<=area.X-6
            for _,b in reserved do if intersects(r,b)then free=false;break end end
            if free then return r end
        end
    end
end
local function visible(v)
    while v do
        if v:IsA('GuiObject')and not v.Visible then return false end
        if (v:IsA('ScreenGui')or v:IsA('ChatWindowConfiguration')or v:IsA('ChatInputBarConfiguration'))and not v.Enabled then return false end
        v=v.Parent
    end
    return true
end
function Dock.inventory(area,phone)
    local width=phone and area.X*.4 or math.min(760,math.max(0,area.X-16))
    return {X=(area.X-width)/2,Y=math.min(120,area.Y*.20),W=width,H=area.Y}
end
function Dock.new(parent,player,read)
    local Kit=require(script.Parent.ParallaxMenuKit)
    local root=Kit.surface(parent,'AttemptTimer',UDim2.fromOffset(112,28),nil,Kit.colors.surface)
    root.BackgroundTransparency=0
    Kit.round(root,8)
    root.BackgroundColor3=Kit.colors.surface
    local stroke=root:FindFirstChildOfClass("UIStroke")
    stroke.Color,stroke.Transparency,stroke.Thickness,stroke.Parent=Kit.colors.outline,0,2,root
    local text=Kit.text(root,'Time','00:00.00',UDim2.fromScale(1,1),nil,14,Kit.colors.text,true)
    text.TextXAlignment=Enum.TextXAlignment.Center
    root.Active=false
    local elapsed=0
    local connection=game:GetService('RunService').Heartbeat:Connect(function(dt)
        elapsed+=dt;if elapsed<.05 then return end;elapsed=0
        local context=read();local host=context.panel and context.bar or parent
        root.Parent=host
        local area=host.AbsoluteSize;local origin=host.AbsolutePosition
        local reserved={}
        for _,v in context.panel and {} or context.reserved do
            if v and visible(v) and v.AbsoluteSize.X>0 then
                local p=v.AbsolutePosition-origin
                table.insert(reserved,{X=p.X,Y=p.Y,W=v.AbsoluteSize.X,H=v.AbsoluteSize.Y})
            end
        end
        local noticeReserved=table.clone(reserved)
        local feedbackArea=parent.AbsoluteSize
        local phone=game:GetService("UserInputService").TouchEnabled and feedbackArea.X<800
        local inventory=Dock.inventory(feedbackArea,phone)
        if not context.panel then table.insert(reserved,inventory)end
        table.insert(reserved,{X=0,Y=math.max(120,feedbackArea.Y*.55),W=feedbackArea.X,H=feedbackArea.Y})
        local notice=context.notices
        local completion=notice.current and tostring(notice.current.key):sub(1,11)=="completion:"
        for _,item in notice.queue do if tostring(item.key):sub(1,11)=="completion:" then completion=true end end
        local a=context.announcement
        local entryWidth=math.min(phone and 240 or 316,area.X-16)
        local entrySlot=a and a.active and not completion and not context.blocked and not context.tutorial
            and Dock.find(area,entryWidth,48,reserved,context.top or 6)
        if entrySlot then table.insert(reserved,entrySlot)end
        local r=Dock.find(area,112,28,reserved,context.panel and 6 or context.top or 6)
        if not r and entrySlot then
            table.remove(reserved,#reserved);entrySlot=nil
            r=Dock.find(area,112,28,reserved,context.panel and 6 or context.top or 6)
        end
        local start=player:GetAttribute('ParallaxAttemptStartedAt')
        local human=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
        root.Visible=start~=nil and human~=nil and human.Health>0 and not context.hidden and r~=nil
        if root.Visible then
            root.Position=UDim2.fromOffset(r.X,r.Y)
            local t=math.max(0,workspace:GetServerTimeNow()-start)
            local centiseconds=math.floor(t*100)
            text.Text=string.format('%02d:%05.2f',math.floor(centiseconds/6000),(centiseconds%6000)/100)
            table.insert(reserved,r)
        end
        -- Conservative native inventory corridor, including the hotbar. Never move CoreGui.
        local function entry()
            local a=context.announcement
            if not a then return end
            local slot=entrySlot or a.active and not context.blocked and not context.tutorial and Dock.find(area,entryWidth,48,reserved,context.top or 6)
            a:setDockAvailable(slot~=nil and slot~=false)
            if slot then a:dock(slot.X,slot.Y,slot.W);if not entrySlot then table.insert(reserved,slot)end end
        end
        local function toast()
            -- Context feedback stays at the lower left, above the native movement
            -- and Backpack lanes. Upper-right Sync keeps its independent owner.
            local slot
            local width=math.min(phone and 240 or 316,area.X-16)
            local height=notice.cardHeight or 80
            local bottomLane=phone and math.min(142,math.floor(area.Y*.37)) or 102
            for y=math.floor(area.Y-height-bottomLane),6,-8 do
                local candidate={X=8,Y=y,W=width,H=height}
                local free=true
                for _,r in noticeReserved do if intersects(candidate,r)then free=false;break end end
                if free then slot=candidate;break end
            end
            notice:suppress(context.blocked or context.tutorial or not slot)
            if slot then notice:dock(slot.X,slot.Y,slot.W);if notice.current then table.insert(reserved,slot)end end
        end
        if completion then toast();entry()else entry();toast()end
    end)
    root.Destroying:Once(function()connection:Disconnect()end)
    return root
end
return Dock
