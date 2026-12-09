-- Cosmetic-only rotational spring. Never writes to the supplied gameplay frame.
-- The spring lives in a bounded rotation-vector ball, away from the pi branch cut.
local Interior = {}
local tau = 2 * math.pi
local frequency, response, maxTilt = 8, .075, .58

local function limited(v, maximum)
    local length = v.Magnitude
    return length > maximum and v * (maximum / length) or v
end

local function rotation(v)
    local length = v.Magnitude
    return length > 1e-8 and CFrame.fromAxisAngle(v / length, length) or CFrame.identity
end

function Interior.new(natural)
    return {natural = natural or CFrame.identity, tilt = Vector3.zero, velocity = Vector3.zero,
        phase = 0, dustPhase = 0}
end

function Interior.step(state, shell, dt, reduced, ambient)
    shell = shell.Rotation
    local target = Vector3.zero
    if state.shell and dt > 1e-6 and dt < .3 and not reduced then
        -- World-space incremental rotation has no Euler seams at full turns.
        local axis, angle = (shell * state.shell:Inverse()):ToAxisAngle()
        target = limited(axis * (angle / dt * response), maxTilt)
    end
    state.shell = shell
    dt = math.max(0, dt)
    if reduced then
        state.tilt, state.velocity = Vector3.zero, Vector3.zero
    else
        -- Exact critically damped solution for a constant target over this interval.
        local offset = state.tilt - target
        local impulse = state.velocity + offset * frequency
        local decay = math.exp(-frequency * dt)
        state.tilt = target + (offset + impulse * dt) * decay
        state.velocity = (state.velocity - impulse * (frequency * dt)) * decay
        if ambient then
            state.phase = (state.phase + dt * .075) % tau
            state.dustPhase = (state.dustPhase + dt * .021) % tau
        end
    end
    state.frame = rotation(state.tilt) * state.natural * CFrame.fromAxisAngle(Vector3.yAxis, state.phase)
    return state.frame, state.frame * CFrame.fromAxisAngle(Vector3.yAxis, state.dustPhase)
end

function Interior.mount(parts, layers, natural)
    local state = Interior.new(natural)
    state.layers, state.parts = layers, parts
    return state
end

function Interior.animate(state, shell, now, quality, reduced)
    local dt = state.time and math.max(0, now - state.time) or 0
    state.time = now
    local frame, dust = Interior.step(state, shell, dt, reduced, quality > 1)
    -- Follow and recovery render at input cadence; calm idle writes are capped.
    local recovering = state.tilt.Magnitude > 1e-5 or state.velocity.Magnitude > 1e-4
    if not recovering and state.nextPaint and now < state.nextPaint and state.reduced == reduced then return end
    state.nextPaint, state.reduced = now + 1 / 30, reduced
    if state.layers.Interior then state.layers.Interior:PivotTo(frame) end
    if state.layers.InteriorDust then state.layers.InteriorDust:PivotTo(dust) end
end

return Interior
