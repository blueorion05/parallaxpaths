local Guard = {}

local function standingOn(stage, root, group)
    local params = stage.supportQueries[group]
    if not params then
        params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = { stage.room }
        params.CollisionGroup = group
        params.RespectCanCollide = true
        stage.supportQueries[group] = params
    end
    local hit = workspace:Raycast(root.Position, Vector3.new(0, -5.2, 0), params)
    return hit and hit.Instance or nil
end

function Guard.reset(data, root)
    data.motion = { position = root.Position, time = os.clock(), slack = 8, grace = os.clock() + 0.35 }
    if data.gravityController then data.motion.velocity = root.AssemblyLinearVelocity end
end

local function checkGravity(data, stage, root, motion, now)
    local position, velocity = root.Position, root.AssemblyLinearVelocity
    local speed = velocity.Magnitude
    if speed > 280 or speed ~= speed then return false, "Gravity velocity" end
    local dt = now - motion.time
    local distance = (position - motion.position).Magnitude
    -- Gravity changes direction, so measure total displacement against the
    -- velocities on either side of the sample rather than rotating a speed limit.
    local observedSpeed = math.max(speed, motion.velocity.Magnitude)
    if distance > observedSpeed * dt + 0.5 * workspace.Gravity * dt ^ 2 + 3 then
        return false, "Gravity displacement"
    end
    if dt >= 0.075 then
        motion.position, motion.time, motion.velocity = position, now, velocity
    end
    local support = data.gravitySupport
    if data.continuous and data.continuous.physics then
        if support and not data.continuous.hold and stage.bridgeParts[support] then
            local index=support:GetAttribute("ContinuousRoute")
            if index and data.continuous.active[index] then
                data.crossedBridges=data.crossedBridges or {}
                data.crossedBridges[support]=true
            end
        end
        return true
    end
    if data.gravityController.up == Vector3.yAxis and support then
        if stage.bridgeParts[support] then
            data.crossedBridges = data.crossedBridges or {}
            data.crossedBridges[support] = true
        elseif stage.gravity.bridgeLanding and support == stage.room[stage.gravity.bridgeLanding]
            and Guard.crossed(data, stage) then
            data.gravityBridgeCrossed = true
        end
    end
    return true
end

function Guard.check(data, stage, root, group)
    local now = os.clock()
    local position = root.Position
    local motion = data.motion
    if not motion or (root.Anchored and data.isDriver) then return false end
    if (position - stage.room.CameraFocus.Position).Magnitude > 155 then
        return false, "Outside chamber"
    end
    if data.gravityController then
        return checkGravity(data, stage, root, motion, now)
    end
    local delta = position - motion.position
    local dt = now - motion.time
    local speed = data.allowedSpeed or 16
    local distance = Vector3.new(delta.X, 0, delta.Z).Magnitude
    local support = standingOn(stage, root, group)
    local violation
    if distance > speed * math.min(dt, 0.65) + motion.slack + 1.5 then
        violation = "Horizontal displacement"
    elseif delta.Y > 10 + math.min(dt, 0.5) * 48 then
        violation = "Vertical displacement"
    elseif now > motion.grace and motion.groundY and position.Y > motion.groundY + (data.allowedRise or 12) then
        violation = "Unsupported ascent"
    end

    if violation then return false, violation end
    if dt >= 0.075 or distance > 2 then
        motion.slack = math.clamp(motion.slack + speed * 1.1 * dt - distance, 0, 8)
        motion.position, motion.time = position, now
    end
    if support then
        motion.groundY, motion.airSince = position.Y, nil
        if stage.bridgeParts[support] then
            if data.continuous then
                local humanoid=root.Parent:FindFirstChildOfClass("Humanoid")
                local index=support:GetAttribute("ContinuousRoute")
                if data.continuous.hold or not humanoid or humanoid.FloorMaterial==Enum.Material.Air
                    or not data.continuous.active[index] then return true end
            end
            data.crossedBridges = data.crossedBridges or {}
            data.crossedBridges[support] = true
        elseif stage.puzzle and support.Parent == stage.puzzle.route and data.routeActive then
            data.routeCrossed = true
        end
    elseif not motion.airSince or root.AssemblyLinearVelocity.Y < -12 then
        motion.airSince = now
    elseif now > motion.grace and now - motion.airSince > 1.8 then
        return false, "Unsupported movement"
    end
    return true
end

function Guard.crossed(data, stage)
    if stage.puzzle and not stage.continuousRoutes then return data.routeActive == true and data.routeCrossed == true end
    if stage.puzzle and data.routeActive~=true then return false end
    for part in stage.bridgeParts do
        if not data.crossedBridges or not data.crossedBridges[part] then return false end
    end
    return true
end

return Guard
