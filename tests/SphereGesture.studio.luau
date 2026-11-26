-- Run in Studio Edit mode with the production Rojo modules.
local shared = game.ReplicatedStorage
local Gesture = require(shared.ParallaxSphereGesture)
local Frames = require(shared.ParallaxGravityOrientation)
local Shift = require(shared.ParallaxGravityShift)
local Camera = require(shared.ParallaxCameraProfile)
local levels = require(shared.ParallaxLevelRegistry)

local function angle(rotation)
    local _, radians = rotation:ToAxisAngle()
    return math.deg(math.abs(radians))
end

local zero = Vector2.zero
for _, direction in {Vector2.xAxis, Vector2.yAxis, Vector2.one.Unit} do
    local small = Gesture.step(zero, direction * 0.05)
    local large = Gesture.step(zero, direction * 0.1)
    assert(angle(small) > 2 and math.abs(angle(large) / angle(small) - 2) < 0.02)
    assert(angle(Gesture.step(direction * 0.05, zero) * small) < 0.1)
end
local loop, previous = CFrame.identity, Vector2.new(0.5, 0)
for i = 1, 120 do
    local theta = i * math.pi / 60
    local point = Vector2.new(math.cos(theta), math.sin(theta)) * 0.5
    loop = Gesture.step(previous, point) * loop
    previous = point
end
assert(angle(loop) > 30 and math.abs(loop.RightVector.Y) > 0.4, "A closed loop must produce compound roll")
local base = CFrame.lookAt(Vector3.new(7, 5, 3), Vector3.one)
local orbit = Gesture.orbit(base, Vector3.one, loop)
assert(math.abs((orbit.Position - Vector3.one).Magnitude - (base.Position - Vector3.one).Magnitude) < 0.001)
assert(orbit.LookVector:Dot((Vector3.one - orbit.Position).Unit) > 0.999)

for id = 1, 16 do
    local level = levels[id]
    local function endpoint(view, frame)
        local orientation = Shift.frame(frame) or CFrame.identity
        return Camera.followPose(level, Vector3.zero, Vector3.zero, Camera.angle(level, view),
            orientation, level.camera and level.camera.lockOrigin)
    end
    local state = {view = 0, frame = Frames.home, name = "Ground", config = level.gravity, ready = true}
    assert(Gesture.resolve(state, endpoint(0, state.frame), endpoint) == nil)
    for view = 1, 3 do
        assert(Gesture.resolve(state, endpoint(view, state.frame), endpoint).view == view)
    end
end

local level = levels[16]
local function endpoint(view, frame)
    return Camera.followPose(level, Vector3.zero, Vector3.zero, Camera.angle(level, view), Shift.frame(frame), false)
end
local state = {view = 0, frame = Frames.home, name = "Ground", config = level.gravity, ready = true}
for _, sign in {-1, 1} do
    local frame = assert(Shift.nextFrame(state.config, state.name, state.frame, "Y", sign))
    local bankedHeading = endpoint(0, frame) * CFrame.Angles(0, 0, sign * math.rad(22))
    local result = Gesture.resolve(state, bankedHeading, endpoint)
    assert(result.axis == "Y" and result.sign == sign)
    state.ready = false
    assert(not Gesture.resolve(state, bankedHeading, endpoint).axis)
    state.ready = true
end
return "Arcball proportionality, reversal, loop roll, orbit pivot, all views and Stage 16 heading overlap passed"
