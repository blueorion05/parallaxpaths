-- Right-handed SO(3). S rotates reference world down (-Y), heading (-Z),
-- and the camera arm together. No Euler accumulation or cardinal projection.
local O = {}
O.base = CFrame.lookAt(Vector3.new(20, 15, 25), Vector3.zero)
-- Radians per sphere-radius of pointer travel. Set inputFilter to zero to
-- disable the subpixel accumulator in the pointer adapters.
O.dragSensitivity = 0.35
O.inputFilter = 0.004
O.freeGrabRadius = 0.7

local function project(p)
    local r = p.Magnitude
    local z = if r < math.sqrt(0.5) then math.sqrt(1 - r*r) else 0.5/r
    return Vector3.new(p.X, -p.Y, z).Unit
end

function O.arc(a, b)
    local from, to = project(a), project(b)
    local axis = from:Cross(to)
    if axis.Magnitude < 1e-8 then return CFrame.identity end
    return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, from:Dot(to)))
end

function O.drag(frame, a, b, freeGrab)
    return O.navigate(frame,O.base.Rotation,a,b,frame.UpVector,freeGrab)
end

function O.controlArc(a, b, freeGrab, sensitivity)
    -- A grab moves the front of the ball with the pointer: Y down in the UI,
    -- Y up in the viewport. Ordinary deltas have no screen-Z twist. Unlike
    -- surface projection, this gain/axis does not depend on where the grab began.
    -- Composing pitch/yaw still spans SO(3), including deliberate circular roll.
    local delta = b-a
    if delta.Magnitude < 1e-8 then return CFrame.identity end
    local axis=Vector3.new(delta.Y,delta.X,0).Unit
    if freeGrab then axis=O.arc(a,b):ToAxisAngle() end
    return CFrame.fromAxisAngle(axis,delta.Magnitude*O.dragSensitivity*(sensitivity or 1))
end

function O.navigate(frame,base,a,b,up,freeGrab,sensitivity)
    sensitivity=math.clamp(sensitivity or 1,0.25,2)
    if freeGrab then
        return (frame*base*O.controlArc(a,b,true,sensitivity):Inverse()*base:Inverse()):Orthonormalize()
    end
    local delta=(b-a)*O.dragSensitivity*sensitivity
    -- Heading around navigation up keeps ordinary horizontal drags level.
    -- Pitch follows the camera's right axis, with no pole clamp or preset frame.
    local yaw=CFrame.fromAxisAngle(up,-delta.X)
    local right=(yaw*frame*base).RightVector
    return (CFrame.fromAxisAngle(right,-delta.Y)*yaw*frame):Orthonormalize()
end

function O.sphere(frame, base)
    -- Camera orbit is the inverse of a grabbed world's visible rotation.
    base = (base or O.base).Rotation
    return base:Inverse()*frame:Inverse()*base
end

function O.smooth(frame, target, dt)
    local angle=O.angle(frame,target)
    return frame:Lerp(target,math.min(1-math.exp(-45*dt),4*dt/math.max(angle,1e-8))):Orthonormalize()
end

function O.pose(frame, pivot)
    return CFrame.new(pivot) * frame * O.base
end

function O.angle(a, b)
    local _, angle = (a:Inverse() * b):ToAxisAngle()
    return math.abs(angle)
end

function O.valid(frame)
    if typeof(frame) ~= "CFrame" then return false end
    for _, n in {frame:GetComponents()} do
        if n ~= n or math.abs(n) > 1e6 then return false end
    end
    if frame.Position.Magnitude > 1e-6 then return false end
    local x, y, z = frame.RightVector, frame.UpVector, -frame.LookVector
    return math.abs(x.Magnitude-1) < 1e-4 and math.abs(y.Magnitude-1) < 1e-4
        and math.abs(z.Magnitude-1) < 1e-4 and math.abs(x:Dot(y)) < 1e-4
        and x:Cross(y):Dot(z) > 0.9999
end

function O.direction(frame, input)
    local up = frame.UpVector
    local camera = frame * O.base.Rotation
    local forward = camera.LookVector - up * camera.LookVector:Dot(up)
    forward = forward.Unit -- fixed reference arm has a nonzero planar component
    local direction = forward * input.Y + forward:Cross(up) * input.X
    return direction / math.max(1, direction.Magnitude)
end

return O
