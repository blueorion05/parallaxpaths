local Orientation = require(game:GetService("ReplicatedStorage"):WaitForChild("ParallaxGravityOrientation"))
local GravityShift = {}

local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
local names = {
    Ground = Orientation.home,
    Wall = Orientation.id(-X, -Z),
    Ceiling = Orientation.id(-Y, -Z),
    LeftWall = Orientation.id(X, -Z),
    NorthWall = Orientation.id(Z, Y),
    CeilingX = Orientation.id(-Y, Z),
    SouthWall = Orientation.id(-Z, -Y),
}
local cycles = {
    Z = { "Ground", "Wall", "Ceiling", "LeftWall" },
    X = { "Ground", "NorthWall", "CeilingX", "SouthWall" },
}
local namesByFrame = {}
for name, id in names do namesByFrame[id] = name end

function GravityShift.id(orientation)
    return names[orientation]
end

local function resolve(orientation)
    return Orientation.frames[names[orientation] or orientation]
end

function GravityShift.up(orientation)
    local frame = resolve(orientation)
    return frame and frame.up
end

function GravityShift.isCardinal(vector)
    return typeof(vector) == "Vector3" and Orientation.axisLabel(vector) ~= nil
end

function GravityShift.frame(orientation)
    local frame = resolve(orientation)
    return frame and frame.pose
end

function GravityShift.direction(theta, orientation, x, forward)
    return Orientation.movement(resolve(orientation), theta, x, forward)
end

function GravityShift.transition(config, orientation, key)
    if key ~= 1 and key ~= -1 then return nil end
    local cycle = cycles[config.plane]
    local index = cycle and table.find(cycle, orientation)
    return index and cycle[(index - 1 + key) % #cycle + 1]
end

function GravityShift.degrees(config, orientation)
    local cycle = cycles[config.plane]
    local index = cycle and table.find(cycle, orientation)
    return index and (index - 1) * 90
end

function GravityShift.axisAllowed(config, axis)
    if config.axes then
        return type(axis) == "string" and Orientation.axes[axis] ~= nil and config.axes[axis] == true
    end
    return axis == config.plane and cycles[axis] ~= nil
end

function GravityShift.nextFrame(config, orientation, frame, axis, quarter)
    if not GravityShift.axisAllowed(config, axis) then return nil end
    local rotated = Orientation.rotate(frame, axis, quarter)
    if config.axes then
        if not rotated then return nil end
        local from, to = Orientation.frames[frame].up, Orientation.frames[rotated].up
        if config.folds and from ~= to then
            local joined = false
            for _, fold in config.folds do
                if (fold[1] == from and fold[2] == to) or (fold[2] == from and fold[1] == to) then
                    joined = true
                    break
                end
            end
            if not joined then return nil end
        end
        return rotated, namesByFrame[rotated]
    end
    if frame ~= names[orientation] then return nil end
    local destination = GravityShift.transition(config, orientation, quarter)
    if destination and rotated == names[destination] then return rotated, destination end
    return nil
end

function GravityShift.turnLabel(frame, destination)
    local current, target = Orientation.frames[frame], Orientation.frames[destination]
    if not target then return "Unavailable" end
    if current.down == target.down then return "Face " .. Orientation.axisLabel(target.forward) end
    return "Down " .. Orientation.axisLabel(target.down)
end

return GravityShift
