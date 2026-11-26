local Frames = require(script.Parent.ParallaxGravityOrientation)
local Shift = require(script.Parent.ParallaxGravityShift)

local Gesture = {}
-- Looking along a body diagonal separates the three projected roll directions by 60 degrees.
Gesture.camera = CFrame.lookAt(Vector3.one.Unit * 5.6, Vector3.zero)
local function yaw(view)
    return CFrame.Angles(0, view * math.pi / 2, 0)
end

function Gesture.pose(state)
    return yaw(state.view) * (Shift.frame(state.frame) or CFrame.identity)
end

function Gesture.tangent(view, axis)
    local normal = yaw(view):VectorToWorldSpace(Frames.axes[axis])
    local travel = normal:Cross(Gesture.camera.Position.Unit)
    return Vector2.new(travel:Dot(Gesture.camera.RightVector), -travel:Dot(Gesture.camera.UpVector)).Unit
end

local function turn(state, axis, sign)
    if not axis then
        return {kind = "Rotate", sign = sign, view = (state.view + sign) % 4}
    end
    local destination = Shift.nextFrame(state.config, state.name, state.frame, axis, sign)
    return {kind = "GravityShift", axis = axis, sign = sign, destination = destination, from = state.frame,
        reason = if not destination then "Locked turn" elseif not state.ready then "Wait for support" else nil}
end

function Gesture.drag(state, viewGrip, delta)
    local pose = Gesture.pose(state)
    if delta.Magnitude < 0.12 then return pose, nil end
    local axis, distance
    if viewGrip then
        distance = if math.abs(delta.X) >= math.abs(delta.Y) then delta.X else -delta.Y
    else
        distance = 0
        for _, candidate in Frames.axisNames do
            local along = delta:Dot(Gesture.tangent(state.view, candidate))
            if math.abs(along) > math.abs(distance) then axis, distance = candidate, along end
        end
    end
    local angle = math.clamp(distance * 2.2, -math.pi / 2, math.pi / 2)
    local normal = axis and yaw(state.view):VectorToWorldSpace(Frames.axes[axis]) or Vector3.yAxis
    return CFrame.fromAxisAngle(normal, angle) * pose,
        if math.abs(angle) >= math.pi / 4 then turn(state, axis, math.sign(distance)) else nil
end

-- Each hold advances one legal edge on the shortest path home. Re-evaluate after server acknowledgement.
function Gesture.home(state)
    if state.config and state.frame ~= Frames.home then
        local queue, seen = {{id = state.frame, name = state.name}}, {[state.frame] = true}
        local index = 1
        while index <= #queue do
            local step = queue[index]
            index += 1
            for _, axis in Frames.axisNames do
                for _, sign in {-1, 1} do
                    local id, name = Shift.nextFrame(state.config, step.name, step.id, axis, sign)
                    if id and not seen[id] then
                        local first = step.first or turn(state, axis, sign)
                        if id == Frames.home then return first end
                        seen[id] = true
                        table.insert(queue, {id = id, name = name, first = first})
                    end
                end
            end
        end
    end
    if state.view ~= 0 then return turn(state, nil, state.view == 3 and 1 or -1) end
end

function Gesture.caption(result)
    if result.reason then return result.reason end
    if result.view then return "View " .. (result.view + 1) end
    local frame = Frames.frames[result.destination]
    local heading = frame.down == Frames.frames[result.from].down
    local face = Frames.describe(heading and frame.forward or frame.down):match("^[^(]+"):gsub("%s+$", "")
    return (heading and "Face · " or "Down · ") .. face
end

return Gesture
