-- Lab only. A bounded camera impulse never displaces the avatar.
local Cue = {}
Cue.__index = Cue

local STRENGTH = 0.16
local DURATION = 0.18

function Cue.new()
    return setmetatable({ offset = Vector3.zero }, Cue)
end

function Cue:update(dt, root, direction, enabled)
    if not enabled or not root then
        self.root, self.direction, self.age = nil, nil, nil
        self.offset = Vector3.zero
        return self.offset
    end
    if root ~= self.root then
        self.root, self.direction, self.age = root, nil, nil
        self.offset = Vector3.zero
    end

    local moving = direction.Magnitude > 0.01
    local previous = self.direction
    self.direction = moving and direction.Unit or nil
    if moving and (not previous or self.direction:Dot(previous) < -0.5) then
        self.origin, self.age, self.axis = root.Position, 0, self.direction
    elseif not moving then
        self.age = nil
    end

    local target = Vector3.zero
    if self.age then
        self.age += dt
        local progress = (root.Position - self.origin):Dot(self.axis)
        if self.age < DURATION and progress < 0.08 then
            target = self.axis * STRENGTH * direction.Magnitude * (1 - self.age / DURATION)
        else
            self.age = nil
        end
    end
    self.offset = self.offset:Lerp(target, 1 - math.exp(-dt * 55))
    return self.offset
end

return Cue
