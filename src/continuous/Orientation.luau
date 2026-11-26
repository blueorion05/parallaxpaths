-- Right-handed SO(3). S rotates reference world down (-Y), heading (-Z),
-- and the camera arm together. No Euler accumulation or cardinal projection.
local O = {}
O.base = CFrame.lookAt(Vector3.new(20, 15, 25), Vector3.zero)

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

function O.drag(frame, a, b)
    local camera = frame * O.base.Rotation
    return (camera * O.arc(a, b):Inverse() * camera:Inverse() * frame):Orthonormalize()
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
