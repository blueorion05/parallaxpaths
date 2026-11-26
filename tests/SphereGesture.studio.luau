-- Run in Edit with the production Rojo modules. Exercise the same snaps used by all three inputs.
local shared = game.ReplicatedStorage
local Gesture = require(shared.ParallaxSphereGesture)
local Frames = require(shared.ParallaxGravityOrientation)
local Shift = require(shared.ParallaxGravityShift)
local levels = require(shared.ParallaxLevelRegistry)

local count = 0
for view = 0, 3 do
    local optical = { view = view }
    assert(not select(2, Gesture.drag(optical, true, Vector2.new(0.08, 0))))
    for _, sign in {-1, 1} do
        for _, delta in {Vector2.xAxis, -Vector2.yAxis, Vector2.new(0.8, -0.65)} do
            local _, r = Gesture.drag(optical, true, delta * sign)
            assert(r.view == (view + sign) % 4 and not r.axis)
        end
    end
    for level = 13, 16 do
        local config = levels[level].gravity
        local queue = {{frame = Frames.home, name = "Ground"}}
        local seen = {[Frames.home] = true}
        local index = 1
        while index <= #queue do
            local state = queue[index]
            index += 1
            state.view, state.config, state.ready = view, config, true
            for _, axis in Frames.axisNames do
                local tangent = Gesture.tangent(view, axis)
                for _, sign in {-1, 1} do
                    local _, r = Gesture.drag(state, false, tangent * sign)
                    local id, name = Shift.nextFrame(config, state.name, state.frame, axis, sign)
                    assert(r.destination == id and r.axis == axis and r.sign == sign)
                    assert((r.reason ~= nil) == (id == nil))
                    assert(Gesture.caption(r) ~= "")
                    if id and not seen[id] then
                        seen[id] = true
                        table.insert(queue, {frame = id, name = name})
                    end
                    count += 1
                end
            end
            local home = table.clone(state)
            for _ = 1, 24 do
                local r = Gesture.home(home)
                if not r then break end
                assert(not r.reason)
                if r.axis then
                    home.frame, home.name = Shift.nextFrame(config, home.name, home.frame, r.axis, r.sign)
                else
                    home.view = r.view
                end
            end
            assert(home.view == 0 and home.frame == Frames.home)
        end
        assert(#queue == (level == 13 and 4 or 24))
    end
end
return string.format("%d signed snap outcomes, four optical views and every reachable return home passed", count)
