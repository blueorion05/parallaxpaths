-- Run in Studio Edit mode with the production Rojo sources synchronized.
local storage = game:GetService("ReplicatedStorage")
local function fresh(module)
    local copy = module:Clone()
    local result = require(copy)
    copy:Destroy()
    return result
end
local Orientation = require(storage.ParallaxGravityOrientation)
local GravityShift = fresh(storage.ParallaxGravityShift)
local Camera = require(storage.ParallaxCameraProfile)
local levels = fresh(storage.ParallaxLevelRegistry)

local cycles = {
    Z = { "Ground", "Wall", "Ceiling", "LeftWall" },
    X = { "Ground", "NorthWall", "CeilingX", "SouthWall" },
}

for axis, cycle in cycles do
    for index, name in cycle do
        local radians = (index - 1) * math.pi / 2
        local original = axis == "Z" and CFrame.Angles(0, 0, radians) or CFrame.Angles(radians, 0, 0)
        local pose = GravityShift.frame(GravityShift.id(name))
        assert(pose.UpVector:Dot(original.UpVector) > 0.99999, name)
        assert(pose.LookVector:Dot(original.LookVector) > 0.99999, name)
        for _, quarter in { -1, 1 } do
            local nextId, nextName = GravityShift.nextFrame({ plane = axis }, name, GravityShift.id(name), axis, quarter)
            assert(nextId and nextName == cycle[(index - 1 + quarter) % 4 + 1], name)
        end
    end
end

local headings, cases, poses = 0, 0, 0
local level = levels[13]
for id, frame in Orientation.frames do
    assert(frame.pose.UpVector == frame.up and frame.pose.LookVector == frame.forward)
    for view = 0, 3 do
        local theta = Camera.angle(level, view)
        local forward = GravityShift.direction(theta, id, 0, 1)
        local right = GravityShift.direction(theta, id, 1, 0)
        local pose = Camera.followPose(level, Vector3.zero, Vector3.zero, theta, frame.pose, false)
        assert(math.abs(forward:Dot(frame.up)) < 1e-6 and right:Dot(pose.RightVector) > 0.9999)
        assert(pose.LookVector:Dot(forward) > 0.8 and pose.UpVector:Dot(frame.up) > 0.8)
        poses += 1
    end
    for _, axis in Orientation.axisNames do
        for _, quarter in { -1, 1 } do
            local nextId = Orientation.rotate(id, axis, quarter)
            assert(Orientation.rotate(nextId, axis, -quarter) == id)
            local current = id
            for _ = 1, 4 do current = Orientation.rotate(current, axis, quarter) end
            assert(current == id)
            if Orientation.frames[nextId].down == frame.down then
                assert(Orientation.frames[nextId].forward ~= frame.forward)
                headings += 1
            end
            cases += 1
        end
    end
end
assert(#Orientation.frames == 24 and headings == 48 and cases == 144 and poses == 96)

local frame = Orientation.home
for _ = 1, 1000 do
    frame = Orientation.rotate(Orientation.rotate(Orientation.rotate(frame, "X", -1), "Y", 1), "Z", -1)
    local basis = Orientation.frames[frame]
    assert(basis.up:Dot(basis.forward) == 0)
end

local expectedAxes = { [13] = "Z", [14] = "XZ", [15] = "XZ", [16] = "XYZ" }
for id = 13, 16 do
    local config = levels[id].gravity
    local initial = GravityShift.id(config.default)
    local reached, queue = { [initial] = config.default }, { initial }
    local cursor = 1
    while cursor <= #queue do
        local current = queue[cursor]
        for _, axis in Orientation.axisNames do
            local allowed = expectedAxes[id]:find(axis, 1, true) ~= nil
            assert(GravityShift.axisAllowed(config, axis) == allowed)
            for _, quarter in { -1, 1 } do
                local destination, name = GravityShift.nextFrame(config, reached[current], current, axis, quarter)
                if not allowed then assert(destination == nil) end
                if destination then
                    assert(destination == Orientation.rotate(current, axis, quarter))
                    assert(GravityShift.nextFrame(config, name, destination, axis, -quarter) == current)
                    if reached[destination] == nil then
                        reached[destination] = name or false
                        table.insert(queue, destination)
                    end
                end
            end
        end
        assert(GravityShift.nextFrame(config, reached[current], current, "Z", 0) == nil)
        assert(GravityShift.nextFrame(config, reached[current], -1, "Z", 1) == nil)
        cursor += 1
    end
    assert(#queue == (id == 13 and 4 or 24), "Unexpected reachable frames in Level " .. id)
end

local folded = levels[16].gravity
local ground = GravityShift.id("Ground")
assert(not GravityShift.nextFrame(folded, "Ground", ground, "X", 1))
assert(GravityShift.up(GravityShift.nextFrame(folded, "Ground", ground, "Y", 1)) == Vector3.yAxis)
local wall = assert(GravityShift.nextFrame(folded, "Ground", ground, "Z", 1))
assert(not GravityShift.nextFrame(folded, nil, wall, "Z", 1))
local depth = assert(GravityShift.nextFrame(folded, nil, wall, "Y", 1))
assert(GravityShift.up(depth) == Vector3.zAxis)
assert(GravityShift.up(GravityShift.nextFrame(folded, nil, depth, "X", 1)) == -Vector3.yAxis)

return "Legacy cycles, all signed turns, 3,000 mixed turns, 96 camera poses, four reachable frame graphs, and the Level 16 folds passed"
