-- Exact signed-axis frames. The frame is the navigation reference, while the
-- stock gravity motor can still turn the avatar toward planar movement.
local Orientation = {}
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis

local cardinal = { X, -X, Y, -Y, Z, -Z }
local axisNames = table.freeze({ "X", "Y", "Z" })
local axes = table.freeze({ X = X, Y = Y, Z = Z })
local labels = table.freeze({
    [X] = "East wall (+X)", [-X] = "West wall (−X)",
    [Y] = "Ceiling (+Y)", [-Y] = "Floor (−Y)",
    [Z] = "South wall (+Z)", [-Z] = "North wall (−Z)",
})
local short = table.freeze({ [X] = "+X", [-X] = "−X", [Y] = "+Y", [-Y] = "−Y", [Z] = "+Z", [-Z] = "−Z" })

local function axisId(vector)
    return assert(table.find(cardinal, vector), "Expected a signed cardinal axis")
end

local function key(up, forward)
    return axisId(up) * 6 + axisId(forward)
end

local frames, byAxes, turns = {}, {}, {}
for _, up in cardinal do
    for _, forward in cardinal do
        if up:Dot(forward) ~= 0 then continue end
        local right = forward:Cross(up)
        local id = #frames + 1
        byAxes[key(up, forward)] = id
        frames[id] = table.freeze({
            up = up,
            down = -up,
            forward = forward,
            right = right,
            pose = CFrame.fromMatrix(Vector3.zero, right, up, -forward),
        })
    end
end

-- World-fixed right-hand convention. Positive is counterclockwise when
-- looking from the positive end of the selected axis toward the chamber.
local function quarter(vector, axis, sign)
    local x, y, z = vector.X, vector.Y, vector.Z
    if axis == "X" then return Vector3.new(x, -sign * z, sign * y) end
    if axis == "Y" then return Vector3.new(sign * z, y, -sign * x) end
    return Vector3.new(-sign * y, sign * x, z)
end

for id, frame in frames do
    turns[id] = {}
    for _, axis in axisNames do
        local destinations = {}
        for _, sign in { -1, 1 } do
            destinations[sign] = byAxes[key(quarter(frame.up, axis, sign), quarter(frame.forward, axis, sign))]
        end
        turns[id][axis] = destinations
    end
end

Orientation.frames = table.freeze(frames)
Orientation.axes = axes
Orientation.axisNames = axisNames
Orientation.home = byAxes[key(Y, -Z)]

function Orientation.rotate(id, axis, sign)
    if type(id) ~= "number" or type(axis) ~= "string" or (sign ~= -1 and sign ~= 1) then return nil end
    local frameTurns = turns[id]
    local axisTurns = frameTurns and frameTurns[axis]
    return axisTurns and axisTurns[sign]
end

function Orientation.describe(vector)
    return labels[vector]
end

function Orientation.axisLabel(vector)
    return short[vector]
end

function Orientation.movement(frame, angle, x, forward)
    local ahead = Vector3.new(-math.cos(angle), 0, -math.sin(angle))
    local localMove = ahead * forward + ahead:Cross(Y) * x
    return frame.pose:VectorToWorldSpace(localMove / math.max(1, localMove.Magnitude))
end

function Orientation.encode(id, revision, view)
    return string.format("%d:%d:%d", id, revision, view)
end

function Orientation.decode(state)
    if type(state) ~= "string" then return nil end
    local name, serial, view = string.match(state, "^(%d+):(%d+):([0-3])$")
    local id, revision = tonumber(name), tonumber(serial)
    if not id or not frames[id] or not revision then return nil end
    return id, revision, tonumber(view)
end

return table.freeze(Orientation)
