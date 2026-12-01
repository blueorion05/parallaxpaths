-- Authorized pod transition on the existing continuous body. No second rig.
local Capture={};Capture.__index=Capture
function Capture.canEnter(data,pod)
    local physics=data.continuous and data.continuous.physics
    if not physics or physics.seat or data.duoCapture then return false end
    local base=physics.base
    local destination=pod.Position+pod.CFrame.UpVector*(base.height+.05)
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={base.root.Parent};params.RespectCanCollide=true;params.CollisionGroup=base.body.CollisionGroup
    local delta=destination-base.root.Position
    local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Exclude;overlap.FilterDescendantsInstances={base.root.Parent}
    overlap.RespectCanCollide=true;overlap.CollisionGroup=base.body.CollisionGroup
    if #workspace:GetPartBoundsInRadius(destination,base.height-.12,overlap)>0 then return false end
    if delta.Magnitude>.05 and workspace:Spherecast(base.root.Position,base.height-.12,delta,params)then return false end
    return true
end
function Capture.new(data,pod,recover)
    local physics=data.continuous.physics;local base=physics.base
    local p=Instance.new("AlignPosition");p.Name="DuoPodPosition";p.Mode=Enum.PositionAlignmentMode.OneAttachment
    p.Attachment0=base.attachment;p.ApplyAtCenterOfMass=true;p.MaxForce=base.root.AssemblyMass*math.max(1,workspace.Gravity)*12
    local destination=pod.Position+pod.CFrame.UpVector*(base.height+.05)
    p.MaxVelocity=16;p.Responsiveness=28;p.Position=destination+(base.root.AssemblyCenterOfMass-base.root.Position);p.Parent=base.attachment
    local self=setmetatable({data=data,physics=physics,pod=pod,position=p,frame=pod.CFrame.Rotation,
        collision=base.body.CanCollide,phase="Entering",deadline=os.clock()+6,recover=recover,destination=destination},Capture)
    data.duoCapture=self;base.body.CanCollide=false;base.motor.Enabled=false
    local velocity=base.root.AssemblyLinearVelocity
    if velocity.Magnitude>8 then base.root.AssemblyLinearVelocity=velocity.Unit*8 end
    base.root.Parent:SetAttribute("ParallaxDuoCapture","Entering")
    return self
end
function Capture:ready()
    local root=self.physics.base.root
    return self.phase=="Waiting" and not self.destroyed and (root.Position-self.destination).Magnitude<.4
        and root.AssemblyLinearVelocity.Magnitude<1.4 and root.CFrame.UpVector:Dot(self.frame.UpVector)>.995
end
function Capture:exit()
    if self.destroyed then return end
    self.phase="Exiting";self.deadline=os.clock()+6
    self.destination=self.pod.Position+self.pod.CFrame:VectorToWorldSpace(Vector3.new(0,self.physics.base.height+.05,-10))
    self.physics.base.root.Parent:SetAttribute("ParallaxDuoCapture","Exiting")
end
function Capture:destroy()
    if self.destroyed then return end
    self.destroyed=true;self.position:Destroy()
    local p=self.physics;local b=p.base
    b.body.CanCollide=self.collision;b.motor.Enabled=true
    if b.root.Parent then b.root.Parent:SetAttribute("ParallaxDuoCapture",nil)end
    if self.data.duoCapture==self then self.data.duoCapture=nil end
end
function Capture:step(dt,now)
    local p=self.physics;local b=p.base
    -- Recompute while the rig rotates; its assembly COM offset rotates too.
    self.position.Position=self.destination+(b.root.AssemblyCenterOfMass-b.root.Position)
    b.force.Force=Vector3.yAxis*workspace.Gravity*b.root.AssemblyMass
    p.frame=p.frame:Lerp(self.frame,1-math.exp(-dt*14)):Orthonormalize();p.target=self.frame
    b.up,b.facing=p.frame.UpVector,p.frame.LookVector;b.orientation.CFrame=p.frame
    self.data.continuous.protocol.frame=p.frame
    local settled=(b.root.Position-self.destination).Magnitude<.25 and b.root.AssemblyLinearVelocity.Magnitude<1.2
        and b.root.CFrame.UpVector:Dot(self.frame.UpVector)>.995
    if self.phase=="Entering" and settled then
        self.phase="Waiting";b.root.Parent:SetAttribute("ParallaxDuoCapture","Waiting")
    elseif self.phase=="Entering" and now>self.deadline then self:exit()
    elseif self.phase=="Exiting" and settled then
        local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Exclude;overlap.FilterDescendantsInstances={b.root.Parent}
        overlap.RespectCanCollide=true;overlap.CollisionGroup=b.body.CollisionGroup
        if #workspace:GetPartBoundsInRadius(b.root.Position,b.height-.12,overlap)==0 then
            p.frame,p.target=self.frame,self.frame;self:destroy();self.data.continuous.released=true
        elseif now>self.deadline then self:destroy();if self.recover then task.defer(self.recover)end end
    elseif self.phase=="Exiting" and now>self.deadline then
        self:destroy();if self.recover then task.defer(self.recover)end
    end
    return self.phase=="Waiting" and self.pod.Parent:FindFirstChild("RoundedFoundation")or nil,false
end
return Capture
