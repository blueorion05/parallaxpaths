local CameraProfile = {}

function CameraProfile.angle(level, view)
    return math.rad((level.yaw or 45) + view * 90)
end

function CameraProfile.atAngle(level, focus, angle)
    local position = focus + Vector3.new(math.cos(angle) * level.radius, level.height, math.sin(angle) * level.radius)
    return CFrame.lookAt(position, focus)
end

function CameraProfile.endpoint(level, focus, view)
    return CameraProfile.atAngle(level, focus, CameraProfile.angle(level, view))
end

function CameraProfile.fov(level, aspect)
    return level.fov + (level.portraitFovBoost or 24) * math.clamp((1 - aspect) / 0.5, 0, 1)
end

CameraProfile.watch = { radius = 21, height = 13, fov = 50, camera = { weight = 1, offset = Vector3.new(0, 1, 0) } }

function CameraProfile.followTarget(level, focus, position, frame, lockOrigin)
    if not position then return focus end
    local config = level.camera or {}
    local weight = config.weight or (lockOrigin and 0.36 or level.gravity and 0.55 or 0.65)
    local offset = frame:VectorToWorldSpace(config.offset or Vector3.zero)
    local delta = (position + offset - focus) * weight
    if lockOrigin then
        local limit = config.panLimit or 12
        -- Keep both ends of the illusion on screen without hard stops in the pan.
        delta *= limit / (limit + delta.Magnitude)
    end
    return focus + delta
end

function CameraProfile.followPose(level, focus, aim, angle, frame, lockOrigin)
    if lockOrigin then
        return CFrame.lookAt(CameraProfile.atAngle(level, focus, angle).Position, aim, Vector3.yAxis)
    end
    local config = level.camera or {}
    local radius = config.radius or level.radius
    local arm = Vector3.new(math.cos(angle) * radius, config.height or level.height, math.sin(angle) * radius)
    return CFrame.lookAt(aim + frame:VectorToWorldSpace(arm), aim, frame.UpVector)
end

-- Measure both axes in vertical half-screen units. This makes the tolerance independent
-- of aspect ratio, resolution and the client-only portrait framing adjustment.
function CameraProfile.project(camera, position, fov)
    local point = camera:PointToObjectSpace(position)
    if point.Z >= -0.01 then return nil end
    local scale = -point.Z * math.tan(math.rad(fov / 2))
    return Vector2.new(point.X / scale, point.Y / scale)
end

return CameraProfile
