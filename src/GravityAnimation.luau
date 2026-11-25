-- Authoritative contact and velocity select the pose. The avatar's client plays it.
local GravityAnimation = {}
GravityAnimation.__index = GravityAnimation

function GravityAnimation.new(character)
    return setmetatable({
        character = character,
        nextUpdate = 0,
        grounded = false,
        jumpUntil = 0,
        landUntil = 0,
    }, GravityAnimation)
end

function GravityAnimation:update(now, velocity, up, grounded, launched)
    if launched then self.jumpUntil = now + 0.32 end
    if now < self.nextUpdate and not launched and self.grounded == grounded then return end
    self.nextUpdate = now + 0.07
    local verticalSpeed = velocity:Dot(up)
    local speed = (velocity - up * verticalSpeed).Magnitude
    local state, rate = "idle", 1
    if not grounded then
        self.landUntil = 0
        state = now < self.jumpUntil and (launched or verticalSpeed > 1) and "jump" or "fall"
    else
        self.jumpUntil = 0
        if not self.grounded and self.state and speed < 3 then
            local animate = self.character:FindFirstChild("Animate")
            local landing = animate and animate:FindFirstChild("land")
            if landing and landing:FindFirstChildWhichIsA("Animation", true) then
                self.landUntil = now + 0.2
            end
        end
        if now < self.landUntil and speed < 3 then
            state = "land"
        elseif speed >= 10 then
            state, rate = "run", math.clamp(speed / 16, 0.55, 1.8)
        elseif speed > 0.8 then
            state, rate = "walk", math.clamp(speed / 8, 0.4, 1.8)
        end
    end
    self.grounded = grounded
    if state ~= self.state or math.abs(rate - self.rate) > 0.05 then
        self.state, self.rate = state, rate
        self.character:SetAttribute("ParallaxGravityAnimation", string.format("%s:%.2f", state, rate))
    end
end

function GravityAnimation:destroy()
    self.character:SetAttribute("ParallaxGravityAnimation", nil)
end

return GravityAnimation
