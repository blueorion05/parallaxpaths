-- Presentation packets never authorize movement, optical support or progress.
local O=require(script.Parent.Continuous.Orientation)
local Framing=require(script.Parent.Continuous.Framing)
local Stream={}
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<1e6 end
function Stream.valid(p,root)
    if type(p)~="table" or typeof(p.pose)~="CFrame" or typeof(p.focus)~="CFrame"
        or not O.valid(p.frame) or not finite(p.fov) or p.fov<Framing.minFov or p.fov>100
        or type(p.sequence)~="number" or p.sequence%1~=0 or p.sequence<1 or p.sequence>2^52 then return false end
    for _,cf in {p.pose,p.focus} do
        for _,n in {cf:GetComponents()} do if not finite(n) then return false end end
        if not O.valid(cf.Rotation) or (cf.Position-root.Position).Magnitude>512 then return false end
    end
    return true
end
function Stream.new() return setmetatable({packets={}},{__index=Stream}) end
function Stream:clear() self.packets={};self.sequence=nil;self.epoch=nil;self.character=nil end
function Stream:push(p,now)
    if self.epoch~=p.epoch or self.character~=p.character then
        self:clear();self.epoch=p.epoch;self.character=p.character
    end
    if self.sequence and p.sequence<=self.sequence then return end
    self.sequence=p.sequence;p.received=now
    table.insert(self.packets,p)
    if #self.packets>8 then table.remove(self.packets,1) end
end
function Stream:sample(now)
    local ps=self.packets
    local last=ps[#ps]
    if not last or now-last.received>0.75 then return nil end
    local at=now-0.075
    for i=2,#ps do
        local a,b=ps[i-1],ps[i]
        if b.received>=at then
            if (a.pose.Position-b.pose.Position).Magnitude>28 then return b end
            local t=math.clamp((at-a.received)/math.max(0.001,b.received-a.received),0,1)
            return {pose=a.pose:Lerp(b.pose,t),focus=a.focus:Lerp(b.focus,t),fov=a.fov+(b.fov-a.fov)*t,
                frame=a.frame:Lerp(b.frame,t),holding=b.holding,character=b.character,
                active=b.active,routeActive=b.routeActive,dialTurned=b.dialTurned}
        end
    end
    return last
end
return Stream
