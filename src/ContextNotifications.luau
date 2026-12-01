local Theme=require(game:GetService("ReplicatedStorage").ParallaxTheme)
-- Local, passive feedback. No input bindings, focus changes or remote requests.
local Run=game:GetService("RunService")
local Kit=require(script.Parent.ParallaxMenuKit)
local Interface=require(script.Parent.ParallaxInterface)
local Notice={}
Notice.__index=Notice
local styles={
    success={Kit.colors.primary,"Check"},
    information={Kit.colors.blue,"Hint"}, rewards={Kit.colors.reward,"Completion"},
    warning={Kit.colors.orange,"Hint"}, error={Kit.colors.danger,"Close"},
}
function Notice.new(parent,reduced)
    local card=Kit.surface(parent,"ContextNotification",UDim2.fromOffset(316,76),nil,Kit.colors.base,"CanvasGroup")
    card.AnchorPoint=Vector2.zero
    card.BackgroundTransparency,card.Visible,card.Active,card.ZIndex=0,false,false,25
    Kit.round(card,12)
    local accent=Kit.surface(card,"Accent",UDim2.new(0,3,1,-22),UDim2.fromOffset(0,10))
    local title=Kit.text(card,"Title","",UDim2.new(1,-62,0,23),UDim2.fromOffset(49,11),15,Kit.colors.onPanel,true)
    local copy=Kit.text(card,"Detail","",UDim2.new(1,-62,0,29),UDim2.fromOffset(49,34),13,Kit.colors.panelMuted)
    local track=Kit.surface(card,"Lifetime",UDim2.new(1,-24,0,2),UDim2.new(0,12,1,-7),Kit.colors.inset)
    local fill=Kit.surface(track,"Remaining",UDim2.fromScale(1,1))
    local self=setmetatable({root=card,title=title,copy=copy,accent=accent,fill=fill,
        queue={},seen={},suppressed=true,reduced=reduced,motion=Kit.motion(card,reduced),position=UDim2.fromOffset(12,-12)},Notice)
    self.connection=Run.Heartbeat:Connect(function() self:tick() end)
    card.Destroying:Once(function() self.connection:Disconnect() end)
    return self
end
-- Compatibility hook: HUDDock is the sole owner of notice position and size.
function Notice:layout() end
function Notice:dropTransient(prefixes)
    local function discard(item)
        for _,prefix in prefixes do if tostring(item.key):sub(1,#prefix)==prefix then return true end end
        return false
    end
    local retained={};for _,item in self.queue do if not discard(item)then table.insert(retained,item)end end;self.queue=retained
    if self.current and discard(self.current)then
        self.generation=(self.generation or 0)+1;self.motion:play(0,1,nil)
        self.current,self.exiting=nil,nil;self.root.Visible=false
    end
end
function Notice:push(title,detail,kind,key,duration)
    kind=styles[kind] and kind or "information"
    key=key or title
    local now=os.clock()
    if now-(self.seen[key] or -100)<(kind=="success" and 12 or 4) then return false end
    local count=0;local oldest,oldestTime=nil,math.huge
    for k,t in self.seen do count+=1;if t<oldestTime then oldest,oldestTime=k,t end end
    if count>=64 and oldest then self.seen[oldest]=nil end
    self.seen[key]=now
    -- Prune dedupe history too, not just the pending queue.
    for k,t in self.seen do if now-t>30 then self.seen[k]=nil end end
    local item={title=title,detail=detail or "",kind=kind,key=key,duration=duration or 2.8}
    if #self.queue>=4 then
        if kind=="error" or kind=="warning" then table.remove(self.queue,1) else return false end
    end
    table.insert(self.queue,item)
    self:tick()
    return true
end
function Notice:clear(keepHistory)
    local waiting={}
    for _,item in self.queue do if tostring(item.key):sub(1,11)=="completion:" then table.insert(waiting,item) end end
    if self.current and tostring(self.current.key):sub(1,11)=="completion:" then
        self.queue=waiting;return
    end
    self.generation=(self.generation or 0)+1
    self.motion:play(0,1,nil)
    self.current,self.exiting=nil,nil
    self.queue=waiting;if not keepHistory then table.clear(self.seen) end
    self.root.Visible=false
end
function Notice:dock(x,y,width)
    if self.current and self.current.detail~="" and self.root.Size.X.Offset~=width then
        local measured=game:GetService("TextService"):GetTextSize(self.current.detail,13,Theme.fonts.bodyEnum,Vector2.new(math.max(80,width-(self.detailInset or 62)),1000)).Y
        self.cardHeight=math.max(80,math.ceil(measured*1.08)+48)
        self.copy.Size=UDim2.new(1,-(self.detailInset or 62),0,math.max(29,math.ceil(measured*1.08)+2))
    end
    self.root.AnchorPoint=Vector2.zero
    self.position=UDim2.fromOffset(x,y)
    self.root.Position=self.position
    self.root.Size=UDim2.fromOffset(width,self.cardHeight or 80)
end
function Notice:suppress(value)
    self.suppressed=value
    self.root.Visible=self.current~=nil and not value
end
function Notice:tick()
    local now=os.clock()
    local delta=now-(self.lastTick or now);self.lastTick=now
    if self.suppressed then if self.current then self.started+=delta end;return end
    if not self.current and #self.queue>0 and not self.suppressed then
        local item=table.remove(self.queue,1)
        self.current,self.started=item,now
        local style=styles[item.kind]
        local completion=tostring(item.key):sub(1,11)=="completion:"
        self.title.FontFace=completion and Theme.fonts.heading or Theme.fonts.strong
        self.title.TextSize=completion and 18 or 15
        self.title.Position=UDim2.fromOffset(completion and 62 or 49,11)
        self.title.Size=UDim2.new(1,completion and -74 or -62,0,23)
        self.detailInset=completion and 96 or 62
        self.copy.Position=UDim2.fromOffset(completion and 84 or 49,34)
        if self.rewardBrain then self.rewardBrain:Destroy();self.rewardBrain=nil end
        if completion then self.rewardBrain=Interface.icon(self.root,"IQ",style[1],20,UDim2.fromOffset(61,35))end
        self.title.Text,self.copy.Text=item.title,item.detail
        self.accent.BackgroundColor3,self.fill.BackgroundColor3=style[1],style[1]
        if self.icon then self.icon:Destroy() end
        self.icon=Interface.icon(self.root,completion and "Completion" or style[2],style[1],completion and 44 or 25,UDim2.fromOffset(completion and 8 or 13,item.detail~="" and 21 or 13))
        local measured=game:GetService("TextService"):GetTextSize(item.detail,13,Theme.fonts.bodyEnum,Vector2.new(math.max(80,self.root.Size.X.Offset-self.detailInset),1000)).Y
        self.cardHeight=item.detail~="" and math.max(80,math.ceil(measured*1.08)+48) or 52
        self.copy.Size=UDim2.new(1,-self.detailInset,0,math.max(29,math.ceil(measured*1.08)+2))
        self.root.Size=UDim2.fromOffset(self.root.Size.X.Offset,self.cardHeight)
        self.root.GroupTransparency,self.root.Visible=1,true
        self.root.Position=self.position
        self.motion:play(.18,0,nil)
    end
    if not self.current or self.exiting then return end
    local fraction=math.clamp(1-(now-self.started)/self.current.duration,0,1)
    self.fill.Size=UDim2.fromScale(fraction,1)
    if fraction>0 then return end
    self.exiting=true
    local generation=self.generation
    self.motion:play(.18,1,nil,nil,function()
        if self.generation~=generation then return end
        self.current,self.exiting=nil,nil;self.root.Visible=false
    end)
end
return Notice
