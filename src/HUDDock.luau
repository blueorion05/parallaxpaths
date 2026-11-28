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
function Dock.new(parent,player,read)
    local Kit=require(script.Parent.ParallaxMenuKit)
    local root=Kit.surface(parent,'AttemptTimer',UDim2.fromOffset(132,32),nil,Kit.colors.base)
    Kit.round(root,16)
    local text=Kit.text(root,'Time','00:00.00',UDim2.fromScale(1,1),nil,16,Kit.colors.text,true)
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
        local r=Dock.find(area,132,32,reserved,context.panel and 6 or context.top or 6)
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
        local toast=Dock.find(area,math.min(316,area.X-16),context.notices.cardHeight or 80,reserved,context.top or 6)
        context.notices:suppress(context.blocked or context.tutorial or not toast)
        if toast then context.notices:dock(toast.X,toast.Y,toast.W)end
    end)
    root.Destroying:Once(function()connection:Disconnect()end)
    return root
end
return Dock
