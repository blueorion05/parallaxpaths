-- Server-side protocol state. Camera position, force and scores are never inputs.
local O = require(game.ReplicatedStorage.Continuous.Orientation)
local Session = {}
Session.__index = Session

function Session.new(epoch, now)
    return setmetatable({epoch=epoch, sequence=0, frame=CFrame.identity, at=now,
        allowance=0.35, packets=24, refill=now}, Session)
end

function Session:accept(message, now)
    if type(message) ~= "table" then return false end
    self.packets = math.min(24, self.packets + math.max(0, now-self.refill)*24)
    self.refill = now
    if self.packets < 1 then return false end
    self.packets -= 1
    if message.epoch ~= self.epoch or type(message.sequence) ~= "number"
        or message.sequence%1 ~= 0 or message.sequence <= self.sequence
        or message.sequence > self.sequence+10000 or not O.valid(message.frame) then return false end
    local allowance = math.min(0.6, self.allowance+math.max(0, now-self.at)*12)
    local angle = O.angle(self.frame, message.frame)
    if angle > allowance then return false end
    self.allowance, self.at = allowance-angle, now
    self.sequence, self.frame = message.sequence, message.frame
    return true
end

return Session
