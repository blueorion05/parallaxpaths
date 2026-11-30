local Guard = {}

local function inZone(zone, position)
    local p = zone.CFrame:PointToObjectSpace(position)
    local h = zone.Size / 2
    return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

-- Optional content evidence. Sphere/gravity authorization remains universal.
function Guard.recordCrossing(data, stage, root, now)
    local config = stage.level and stage.level.crossing
    if not config then return end
    local s, support = data.continuous, data.gravitySupport
    if not s or s.hold or data.isDriver or not data.routeActive then data.opticalCrossing = nil; return end
    local state = data.opticalCrossing
    if state and state.complete then return end
    local top = support and support.CFrame:PointToObjectSpace(root.Position)
    local controller = data.gravityController
    local onDeck = support and stage.bridgeParts[support] and top.Y > support.Size.Y/2
        and top.Y < support.Size.Y/2+7 and controller and controller.up:Dot(Vector3.yAxis)>0.65
        and math.abs(top.X) <= support.Size.X/2 and math.abs(top.Z) <= support.Size.Z/2
        and support.CFrame.UpVector:Dot(Vector3.yAxis)>0.999
    if not onDeck then data.opticalCrossing = nil; return end
    if not state and inZone(stage.room[config.entry], root.Position) then
        state = { started = now }
        data.opticalCrossing = state
    end
    if state and now-state.started >= 0.25 and inZone(stage.room[config.exit], root.Position) then state.complete = true end
end

function Guard.goalSupported(data, stage, root)
    local config = stage.level and stage.level.crossing
    if not config then return true end
    local support = stage.room[config.goalSurface]
    local p = support.CFrame:PointToObjectSpace(root.Position)
    return data.gravitySupport == support and p.Y > support.Size.Y/2 and p.Y < support.Size.Y/2+7
        and math.abs(p.X) <= support.Size.X/2 and math.abs(p.Z) <= support.Size.Z/2
        and data.gravityController.up:Dot(Vector3.yAxis)>0.65
end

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
        Guard.recordCrossing(data, stage, root, now)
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
    -- Authored server metadata accommodates large shared social enclosures.
    local radius = (stage.level and stage.level.movementRadius) or 155
    if (position - stage.room.CameraFocus.Position).Magnitude > radius then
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
    if stage.level and stage.level.crossing and not (data.opticalCrossing and data.opticalCrossing.complete) then return false end
    if stage.puzzle and not stage.continuousRoutes then return data.routeActive == true and data.routeCrossed == true end
    if stage.puzzle and data.routeActive~=true then return false end
    for part in stage.bridgeParts do
        if not data.crossedBridges or not data.crossedBridges[part] then return false end
    end
    return true
end

return Guard
