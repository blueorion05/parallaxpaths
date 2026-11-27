-- Studio-only live-VM instrumentation. Install temporarily, remove by Stop.
-- Observes the one production controller; does not change inputs or physics.
assert(game:GetService("RunService"):IsStudio())
local P=require(game.ServerScriptService.Continuous.Physics)
local R=require(game.ServerScriptService.Continuous.Runtime)
local step,message=P.step,R.message
local physics,data
local events,samples={},{}
local last=0
local function bounded(list,value)
    table.insert(list,value)
    if #list>120 then table.remove(list,1) end
end
P.step=function(self,...)
    physics=self
    local support,launched=step(self,...)
    if os.clock()-last>.1 then
        last=os.clock()
        local b=self.base
        local hit,normal=b:probeSupport()
        bounded(samples,{time=last,position=tostring(b.root.Position),velocity=tostring(b.root.AssemblyLinearVelocity),
            up=tostring(b.up),state=b.humanoid:GetState().Name,support=tostring(self.support),normal=tostring(normal),
            hit=hit and hit.Instance.Name,distance=hit and hit.Distance,air=self.airRemaining,holding=self.holding,
            launched=launched,motor=b.motor.Enabled,deadline=self.deadline,packet=self.lastPacket,
            drift=self.holding and (b.root.Position-self.hold.Position).Magnitude or nil})
    end
    return support,launched
end
R.message=function(d,root,m,now)
    data=d
    local ok,reason=message(d,root,m,now)
    bounded(events,{action=m.action,sequence=m.sequence,accepted=ok,reason=reason,time=now,
        support=physics and tostring(physics.support),air=physics and physics.airRemaining,
        holding=physics and physics.holding})
    return ok,reason
end
local q=Instance.new("BindableFunction");q.Name="Query";q.Parent=script
q.OnInvoke=function()
    local b=physics and physics.base
    local bodies,controllers=0,0
    for _,v in b and b.root.Parent:GetDescendants() or {} do
        if v.Name=="ParallaxGravityBody" then bodies+=1 end
        if v.Name=="ParallaxGravity" then controllers+=1 end
    end
    return game.HttpService:JSONEncode({events=events,samples=samples,bodies=bodies,controllers=controllers,
        input=data and data.gravityInput,progress=data and data.progress,wallet=data and data.wallet,
        notice=data and data.continuous and data.continuous.notice,
        health=b and b.humanoid.Health,anchored=b and b.root.Anchored})
end
