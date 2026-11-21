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
    return level.fov + (level.portraitFovBoost or 0) * math.clamp((1 - aspect) / 0.5, 0, 1)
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
