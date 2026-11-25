local storage = game:GetService("ReplicatedStorage")
local orientation = require(storage.NavigatorOrientation)
local camera = require(storage.NavigatorCameraProfile)
local rig = require(storage.NavigatorRig)
local viewProfile = { radius = 14, height = 8, yaw = 90 }
local ups, count, headingTurns = {}, 0, 0

for id, frame in orientation.frames do
    count += 1
    ups[frame.up] = (ups[frame.up] or 0) + 1
    assert(frame.up:Dot(frame.forward) == 0 and frame.right:Cross(frame.up) == -frame.forward)
    assert(frame.pose.UpVector == frame.up and frame.pose.LookVector == frame.forward)
    assert(orientation.decode(orientation.encode(id, 15, 3)) == id)
    for _, name in orientation.axisNames do
        local current = id
        for _ = 1, 4 do current = assert(orientation.rotate(current, name, 1)) end
        assert(current == id)
        local nextId = assert(orientation.rotate(id, name, 1))
        assert(nextId ~= id and orientation.rotate(nextId, name, -1) == id)
        if orientation.frames[nextId].down == frame.down then
            assert(orientation.frames[nextId].forward ~= frame.forward)
            headingTurns += 1
        end
        for view = 0, 3 do
            local angle = camera.angle(viewProfile, view)
            local forward = orientation.movement(frame, angle, 0, 1)
            local right = orientation.movement(frame, angle, 1, 0)
            local pose = camera.followPose(viewProfile, Vector3.zero, Vector3.zero, angle, frame.pose, false)
            assert(math.abs(forward:Dot(frame.up)) < 1e-6 and right:Dot(pose.RightVector) > 0.9999)
            assert(pose.LookVector:Dot(forward) > 0.8 and pose.UpVector:Dot(frame.up) > 0.8)
        end
    end
end
assert(count == 24 and headingTurns == 24)
local directions = 0
for _, headings in ups do
    assert(headings == 4)
    directions += 1
end
assert(directions == 6)

local queue, seen = { orientation.home }, { [orientation.home] = true }
local cursor = 1
while cursor <= #queue do
    for _, axis in orientation.axisNames do
        local nextId = orientation.rotate(queue[cursor], axis, 1)
        if not seen[nextId] then
            seen[nextId] = true
            table.insert(queue, nextId)
        end
    end
    cursor += 1
end
assert(#queue == 24, "Mixed-axis transitions must reach all frames")
local id = orientation.home
for _ = 1, 1000 do
    id = orientation.rotate(orientation.rotate(orientation.rotate(id, "X", -1), "Y", 1), "Z", -1)
    assert(orientation.frames[id].up:Dot(orientation.frames[id].forward) == 0)
end
assert(not orientation.rotate(orientation.home, "W", 1))
assert(not orientation.rotate(orientation.home, "X", 2))
assert(not orientation.rotate(orientation.home, Vector3.one, 1))

local poses = 0
for id, frame in orientation.frames do
    for _, axis in orientation.axisNames do
        local target = orientation.frames[orientation.rotate(id, axis, 1)]
        for _, t in { 0, 0.5, 1 } do
            local intermediate = frame.pose:Lerp(target.pose, t)
            for view = 0, 3 do
                local angle = camera.angle(rig.view, view)
                local pose, aim = rig.camera(Vector3.new(26, -26, 26), intermediate, angle)
                local p = pose.Position
                assert(math.max(math.abs(p.X), math.abs(p.Y), math.abs(p.Z)) < rig.wall)
                assert((p - aim).Magnitude > 0.9 and math.abs(pose.RightVector:Dot(pose.UpVector)) < 1e-5)
                assert(pose.UpVector:Dot(intermediate.UpVector) > 0.85, "Camera rolled to the wrong side")
                poses += 1
            end
        end
    end
end
return "24 reachable exact frames, six directions, 24 heading-only cases, 3,000 mixed turns and "
    .. poses .. " bounded camera poses passed"
