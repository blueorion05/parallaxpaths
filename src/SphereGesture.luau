local Frames = require(script.Parent.ParallaxGravityOrientation)
local Shift = require(script.Parent.ParallaxGravityShift)

local Gesture = {}

-- Project onto a sphere with a hyperbolic continuation outside its center.
-- Consecutive shortest rotations compose on SO(3), including roll around loops.
local function project(point)
    local radius = point.Magnitude
    local z = if radius < math.sqrt(0.5) then math.sqrt(1 - radius * radius) else 0.5 / radius
    return Vector3.new(point.X, -point.Y, z).Unit
end

function Gesture.step(previous, current)
    local a, b = project(previous), project(current)
    local axis = a:Cross(b)
    local length = axis.Magnitude
    if length < 1e-8 then return CFrame.identity end
    return CFrame.fromAxisAngle(axis / length, math.atan2(length, a:Dot(b)))
end

function Gesture.orbit(base, pivot, rotation)
    local basis = base.Rotation
    local orbit = basis * rotation:Inverse() * basis:Inverse()
    return CFrame.new(pivot) * orbit * (base - pivot)
end

function Gesture.resolve(state, pose, endpoint)
    local function distance(a, b)
        local _, angle = (a.Rotation:Inverse() * b.Rotation):ToAxisAngle()
        return math.abs(angle)
    end
    local views = {}
    for view = 0, 3 do
        views[view] = endpoint(view, state.frame)
    end
    local best, result = distance(pose, views[state.view]), nil
    for view = 0, 3 do
        if view == state.view then continue end
        local score = distance(pose, views[view])
        if score < best then
            best, result = score, {view = view}
        end
    end
    if state.config and state.ready then
        for _, axis in Frames.axisNames do
            for _, sign in {-1, 1} do
                local frame = Shift.nextFrame(state.config, state.name, state.frame, axis, sign)
                if frame then
                    local candidate = endpoint(state.view, frame)
                    -- A heading turn around the current up axis can render
                    -- exactly like a view change. A slight bank makes both
                    -- outcomes reachable, including Stage 16's optical bridge.
                    for view = 0, 3 do
                        if distance(candidate, views[view]) < math.rad(2) then
                            candidate *= CFrame.Angles(0, 0, sign * math.rad(22))
                            break
                        end
                    end
                    local score = distance(pose, candidate)
                    if score < best - 1e-5 then
                        best, result = score, {axis = axis, sign = sign}
                    end
                end
            end
        end
    end
    return result
end

return Gesture
