local profile = require(script.Parent.NavigatorCameraProfile)

local Rig = {}
Rig.wall = 28
Rig.recoverAt = 47
Rig.view = table.freeze({ radius = 16, height = 7, yaw = 90, fov = 55, portraitFovBoost = 17 })

local function clampVector(point, limit)
    return Vector3.new(math.clamp(point.X, -limit, limit), math.clamp(point.Y, -limit, limit),
        math.clamp(point.Z, -limit, limit))
end

function Rig.camera(position, frame, angle)
    local limit = Rig.wall - 0.8
    local aim = clampVector(position + frame.UpVector * 1.4, limit - 1.3)
    local ideal = profile.followPose(Rig.view, Vector3.zero, aim, angle, frame, false)
    local arm = ideal.Position - aim
    local fraction = 1
    -- Shrink along the orbit ray. This keeps the authored heading and avoids
    -- a second collision query even while the camera is rolling.
    for _, axis in { "X", "Y", "Z" } do
        local component = arm[axis]
        if math.abs(component) > 1e-5 then
            local side = component > 0 and limit or -limit
            fraction = math.min(fraction, (side - aim[axis]) / component)
        end
    end
    return CFrame.lookAt(aim + arm * fraction, aim, frame.UpVector), aim
end

return table.freeze(Rig)
