-- Shared deterministic camera. The server reconstructs this from its own room
-- and avatar positions; only the validated SO(3) rotation is submitted.
local O=require(script.Parent.Orientation)
local Policy=require(script.Parent.GravityPolicy)
local Camera={}
function Camera.aim(pose,position,navigationUp)
    local arm=position-pose.Position
    if arm.Magnitude<1e-5 then return pose end
    local forward=arm.Unit
    local reference=pose.LookVector:Cross(navigationUp)
    local right=forward:Cross(navigationUp)
    if reference.Magnitude>1e-5 and right.Magnitude>1e-5 then
        reference=reference.Unit
        local roll=math.atan2(pose.LookVector:Dot(reference:Cross(pose.RightVector)),reference:Dot(pose.RightVector))
        right=CFrame.fromAxisAngle(forward,roll)*right.Unit
    else
        right=forward:Cross(pose.UpVector)
        if right.Magnitude<1e-5 then right=pose.RightVector end
    end
    return CFrame.fromMatrix(pose.Position,right.Unit,right.Unit:Cross(forward),-forward)
end
function Camera.base(level)
    local angle=math.rad(level.yaw or 45)
    local arm=Vector3.new(math.cos(angle)*level.radius,level.height,math.sin(angle)*level.radius)
    return CFrame.lookAt(arm,Vector3.zero)
end
function Camera.pose(level,focus,position,frame,followAfterTransfer)
    local base=Camera.base(level)
    local config=level.camera or {}
    if config.lockOrigin and not followAfterTransfer then
        local pose=CFrame.new(focus)*frame*base
        -- Keep the optical ray origin on its authored orbit while tracking the
        -- avatar. Construct the aim in the camera basis, retaining its roll.
        local delta=(position-focus)*(config.weight or 0.36)
        local limit=config.panLimit or 12
        local aim=focus+delta*(limit/(limit+delta.Magnitude))
        local navigationUp=if Policy.usesPhysics(level) or level.gravity then frame.UpVector else Vector3.yAxis
        return Camera.aim(pose,aim,navigationUp),aim
    end
    return CFrame.new(position)*frame*base,position
end
function Camera.drag(frame,level,a,b,freeGrab,sensitivity)
    local base=Camera.base(level).Rotation
    local up=if Policy.usesPhysics(level) or level.gravity then frame.UpVector else Vector3.yAxis
    return O.navigate(frame,base,a,b,up,freeGrab,sensitivity)
end
function Camera.direction(frame,level,input,up)
    local pose=frame*Camera.base(level).Rotation
    local forward=pose.LookVector-up*pose.LookVector:Dot(up)
    if forward.Magnitude<0.001 then forward=pose.UpVector-up*pose.UpVector:Dot(up) end
    forward=forward.Unit
    local direction=forward*input.Y+forward:Cross(up)*input.X
    return direction/math.max(1,direction.Magnitude)
end
return Camera
