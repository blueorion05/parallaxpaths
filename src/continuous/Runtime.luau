-- Progress, rewards, entry and consent remain in ServerMain. Physical gravity
-- is the shared controller, including the unregistered development area.
local Storage=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local PhysicsService=game:GetService("PhysicsService")
local Session=require(script.Parent.Session)
local O=require(Storage.Continuous.Orientation)
local Camera=require(Storage.Continuous.Camera)
local Catalogue=require(Storage.Continuous.OpticalCatalogue)
local Physics=require(script.Parent.Physics)
local Policy=require(Storage.Continuous.GravityPolicy)
local Runtime={}

function Runtime.physicalLevel(level)
    return Policy.usesPhysics(level)
end

function Runtime.enabled(level)
    return Policy.usesSphere(level)
end

function Runtime.groups(legacy)
    local function register(n) if not PhysicsService:IsCollisionGroupRegistered(n) then PhysicsService:RegisterCollisionGroup(n) end end
    for mask=0,7 do register("ParallaxContinuous"..mask) end
    for index=1,3 do register("ParallaxOptical"..index) end
    for mask=0,7 do
        local name="ParallaxContinuous"..mask
        PhysicsService:CollisionGroupSetCollidable(name,"Default",true)
        for other=0,7 do PhysicsService:CollisionGroupSetCollidable(name,"ParallaxContinuous"..other,false) end
        for _,old in legacy do PhysicsService:CollisionGroupSetCollidable(name,old,false) end
        for index=1,3 do
            PhysicsService:CollisionGroupSetCollidable(name,"ParallaxOptical"..index,bit32.band(mask,2^(index-1))~=0)
        end
    end
    for index=1,3 do
        local name="ParallaxOptical"..index
        PhysicsService:CollisionGroupSetCollidable(name,"Default",false)
        for _,old in legacy do PhysicsService:CollisionGroupSetCollidable(name,old,false) end
        for other=1,3 do PhysicsService:CollisionGroupSetCollidable(name,"ParallaxOptical"..other,false) end
    end
end

function Runtime.compile(room,level)
    if level.puzzle and level.puzzle.rotor then
        local rotor=room[level.puzzle.rotor]
        local pivot=rotor:GetPivot()
        room:SetAttribute("ContinuousRotorBase",pivot)
        for _,p in rotor:GetDescendants() do
            if p:IsA("BasePart") then p:SetAttribute("ContinuousRotorPoint",pivot:PointToObjectSpace(p.Position)) end
        end
    end
    local routes=Catalogue.compile(room,level)
    assert(#routes<=3,"Continuous collision mask capacity exceeded")
    local parts={}
    for index,puzzle in routes do
        for _,p in puzzle.route:GetChildren() do
            p:SetAttribute("ContinuousRoute",index)
            p:SetAttribute("RequiredView",nil)
            if puzzle.parts[p] then
                p.CollisionGroup="ParallaxOptical"..index
                p.CanCollide,p.CanQuery,p.CanTouch=true,true,false
                parts[p]=true
            end
        end
    end
    if level.puzzle then
        local trim=room:FindFirstChild("PerspectiveRouteTrim")
        if trim then for _,p in trim:GetDescendants() do if p:IsA("BasePart") then p:SetAttribute("ContinuousRoute",1) end end end
    end
    return routes,parts
end

function Runtime.release(data,now,commit)
    local s=data.continuous
    local hold=s and s.hold
    if not hold then return end
    if s.physics then
        -- Cancellation, timeout and handoff retain the last released gravity.
        s.physics:finish(nil,now)
        s.protocol.frame=s.physics.target
        s.hold=nil
        s.lastEnd,s.released=now,true
        return
    end
    if not commit and hold.frame then s.protocol.frame=hold.frame end
    if hold.air then s.air=math.max(0,s.air-(now-hold.started)) end
    hold.attachment:Destroy()
    if hold.humanoid.Parent then
        hold.humanoid.EvaluateStateMachine=hold.stateMachine
        hold.humanoid.AutoRotate=hold.autoRotate
        hold.humanoid.Jump=false
    end
    if hold.root.Parent and not hold.root.Anchored then
        pcall(function() if s.serverOwned then hold.root:SetNetworkOwner(nil) else hold.root:SetNetworkOwnershipAuto() end end)
    end
    s.hold=nil
    s.lastEnd,s.released=now,true
end

function Runtime.destroy(data)
    if data.duoCapture then data.duoCapture:destroy() end
    local s=data.continuous
    Runtime.release(data,os.clock())
    if s and s.physics then
        if data.gravityController==s.physics.base then data.gravityController=nil end
        s.physics:destroy()
        if s.physics.base.root.Parent then s.physics.base.root:SetAttribute("ParallaxContinuousUp",nil) end
    end
    data.continuous=nil
end

function Runtime.reset(data,root,level)
    Runtime.destroy(data)
    root:SetAttribute("ParallaxContinuousFrame",nil)
    root:SetAttribute("ParallaxAudioGrounded",false)
    root:SetAttribute("ParallaxAudioJump",nil)
    local physical=Runtime.physicalLevel(level)
    data.continuous={protocol=Session.new(Http:GenerateGUID(false),os.clock()),mask=0,active={},scores={},air=1.25,lastEnd=-100}
    if physical then
        data.continuous.physics=Physics.new(root.Parent)
        -- Alias the SAME production assembly for movement validation, animation,
        -- network ownership and the existing health/recovery lifecycle.
        data.gravityController=data.continuous.physics.base
        root:SetAttribute("ParallaxContinuousUp",Vector3.yAxis)
    end
    root:SetAttribute("ParallaxContinuousFrame",CFrame.identity)
end

function Runtime.reticket(data)
    local s=data and data.continuous
    if not s then return end
    Runtime.release(data,os.clock())
    local frame=s.protocol.frame
    s.protocol=Session.new(Http:GenerateGUID(false),os.clock())
    s.protocol.frame=frame
end

function Runtime.snapshot(data)
    local s=data and data.continuous
    if not s then return nil end
    return {stage=data.stage,epoch=s.protocol.epoch,sequence=s.protocol.sequence,frame=s.protocol.frame,
        active=s.active,scores=s.scores,mask=s.mask,holding=s.hold~=nil,
        physical=s.physics~=nil,up=s.physics and s.physics.base.up,
        air=s.physics and s.physics.airRemaining or s.air,rejected=s.rejected,notice=s.notice}
end

function Runtime.feedback(data, reason)
    local s = data.continuous
    s.notice = {id = (s.notice and s.notice.id or 0) + 1, reason = reason}
end

function Runtime.message(data,root,message,now)
    local s=data.continuous
    if not s or type(message)~="table" or not table.find({"Begin","Update","End","Cancel"},message.action) then return false end
    local action=message.action
    if action=="Begin" then
        if not O.valid(message.frame) or (message.frame.RightVector-s.protocol.frame.RightVector).Magnitude>1e-4
            or (message.frame.UpVector-s.protocol.frame.UpVector).Magnitude>1e-4 then return false end
        message.frame=s.protocol.frame
    elseif action=="Cancel" then
        if not s.hold or not O.valid(message.frame) then return false end
        -- Cancellation never proposes orientation. Use trusted state so that
        -- an in-flight Update/ack cannot prevent the player from cancelling.
        message.frame=s.protocol.frame
    elseif not s.hold then return false end
    if not s.protocol:accept(message,now) then return false end
    if action=="Begin" then
        -- Completion prevents repeat rewards, not post-clear locomotion.
        if s.hold then return false, "AlreadyHolding" end
        if now-s.lastEnd<0.25 then return false, "Cooldown" end
        if data.skipPending then return false, "Unavailable" end
        local humanoid=root.Parent:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health<=0 or root.Anchored then return false end
        if s.physics then
            if s.physics.base.root~=root then return false, "Unavailable" end
            local accepted, reason = s.physics:begin(now)
            if not accepted then return false, reason end
            s.hold={root=root,position=s.physics.hold.Position}
            data.jumpUntil=nil
            return true
        end
        local air=humanoid.FloorMaterial==Enum.Material.Air
        if air and s.air<=0 then return false end
        local attachment=Instance.new("Attachment")
        attachment.Name,attachment.Parent="ParallaxSphereHold",root
        local position=Instance.new("AlignPosition")
        position.Mode=Enum.PositionAlignmentMode.OneAttachment
        position.Attachment0,position.Position=attachment,root.Position
        position.ApplyAtCenterOfMass=true
        position.MaxForce,position.MaxVelocity,position.Responsiveness=root.AssemblyMass*math.max(1,workspace.Gravity)*8,30,80
        position.Parent=attachment
        local force=Instance.new("VectorForce")
        force.Attachment0,force.RelativeTo,force.ApplyAtCenterOfMass=attachment,Enum.ActuatorRelativeTo.World,true
        force.Force,force.Parent=Vector3.yAxis*workspace.Gravity*root.AssemblyMass,attachment
        local orientation=Instance.new("AlignOrientation")
        orientation.Mode,orientation.Attachment0=Enum.OrientationAlignmentMode.OneAttachment,attachment
        orientation.CFrame,orientation.MaxTorque,orientation.Responsiveness=root.CFrame.Rotation,100000,30
        orientation.Parent=attachment
        s.hold={attachment=attachment,root=root,humanoid=humanoid,frame=s.protocol.frame,position=root.Position,started=now,lastPacket=now,
            deadline=now+(if air then s.air else 12),air=air,stateMachine=humanoid.EvaluateStateMachine,autoRotate=humanoid.AutoRotate}
        humanoid.EvaluateStateMachine,humanoid.AutoRotate=false,false
        humanoid:Move(Vector3.zero,false)
        humanoid.Jump=false
        root:SetNetworkOwner(nil)
        data.jumpUntil=nil
    elseif action=="End" or action=="Cancel" then
        if action=="End" and s.physics then s.physics:finish(s.protocol.frame,now) end
        Runtime.release(data,now,action=="End")
    elseif s.hold then
        if s.physics then s.physics.lastPacket=now else s.hold.lastPacket=now end
    end
    return true
end

function Runtime.motion(data,dt,direction,jump,now,speed)
    local s=data.continuous
    assert(s and s.physics,"Continuous physics was not authorized at entry")
    local support,launched
    if data.duoCapture then support,launched=data.duoCapture:step(dt,now)
    else support,launched=s.physics:step(dt,direction,jump,now,speed,data.allowedJump or 1)end
    if s.physics.seat then s.protocol.frame=s.physics.frame end
    -- Cosmetic evidence only: the audio client never infers contact from world Y.
    local audioRoot=s.physics.base.root
    local grounded=support~=nil
    if audioRoot:GetAttribute("ParallaxAudioGrounded")~=grounded then
        audioRoot:SetAttribute("ParallaxAudioGrounded",grounded)
    end
    if launched then audioRoot:SetAttribute("ParallaxAudioJump",workspace:GetServerTimeNow()) end
    if s.physics.expired then
        Runtime.feedback(data, s.physics.expired)
        s.physics.expired=nil
        Runtime.release(data,now)
    end
    s.physics.base.root:SetAttribute("ParallaxContinuousUp",s.physics.base.up)
    return support,launched
end

function Runtime.seamError(data,stage,root)
    local s=data.continuous
    if not s then return nil end
    local pose=Camera.pose(stage.level,stage.room.CameraFocus.Position,root.Position,s.protocol.frame,data.seamCrossed)
    local a,b=stage.room.SeamStart.Position,stage.room.SeamEnd.Position
    if not require(Storage.ParallaxCameraProfile).project(pose,a,stage.level.fov)
        or not require(Storage.ParallaxCameraProfile).project(pose,b,stage.level.fov) then return nil end
    local da,db=a-pose.Position,b-pose.Position
    if da.Magnitude<0.1 or db.Magnitude<da.Magnitude+0.1 then return nil end
    return math.deg(math.acos(math.clamp(da.Unit:Dot(db.Unit),-1,1)))
end

function Runtime.step(data,stage,root,now)
    local s=data.continuous
    if not s then return false end
    local oldMask,oldRoute=s.mask,data.routeActive
    local humanoid=root.Parent:FindFirstChildOfClass("Humanoid")
    if s.physics then
        -- Physical support/budget/watchdog are owned by the shared adapter.
        s.air=s.physics.airRemaining
    elseif s.hold then
        local h=s.hold
        if h.root~=root or not humanoid or humanoid.Health<=0 or now>h.deadline
            or now-h.lastPacket>0.6 or (root.Position-h.position).Magnitude>6 then Runtime.release(data,now) end
        s.groundSince=nil
    elseif humanoid and humanoid.FloorMaterial~=Enum.Material.Air then
        s.groundSince=s.groundSince or now
        if now-s.groundSince>0.35 and now-s.lastEnd>0.5 then s.air=1.25 end
    else s.groundSince=nil end
    local level=data.duoProfile or stage.level
    local pose=Camera.pose(level,data.duoFocus or stage.room.CameraFocus.Position,root.Position,s.protocol.frame,data.seamCrossed)
    s.mask=0
    for index,puzzle in data.duoRoutes or stage.continuousRoutes do
        local permitted=not data.isDriver
        if stage.puzzle then
            permitted=permitted and (data.routeObserved or (not data.finished
                and require(script.Parent.Parent.ParallaxPuzzleRules).near(stage.puzzle.observation,root.Position,Vector3.new(2,3,2))))
        end
        local score,active=Catalogue.evaluate(puzzle,level,pose,data.dialTurned,data.dialMoving,s.active[index])
        active=active and permitted==true
        s.scores[index],s.active[index]=math.clamp(1-score/4,0,1),active
        if active then s.mask+=2^(index-1) end
    end
    if stage.puzzle then
        data.routeActive=s.active[1]==true
        if data.routeActive then data.routeObserved=true end
        if not data.routeActive and stage.level.crossing then data.opticalCrossing=nil end
    end
    root:SetAttribute("ParallaxContinuousFrame",s.protocol.frame)
    return oldMask~=s.mask or oldRoute~=data.routeActive
end
return Runtime
