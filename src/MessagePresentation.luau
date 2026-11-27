-- Shared message palette and cancellable motion, independent of level themes.
local TweenService = game:GetService("TweenService")
local Message = {}
Message.colors = table.freeze({
    navy = Color3.fromRGB(5, 14, 25), cyan = Color3.fromRGB(110, 226, 247),
    gold = Color3.fromRGB(255, 207, 123), white = Color3.fromRGB(247, 251, 255),
    muted = Color3.fromRGB(207, 225, 235),
})
local Motion = {}
Motion.__index = Motion
function Message.motion()
    return setmetatable({tweens = {}}, Motion)
end
function Motion:to(node, duration, values, style)
    local tween = TweenService:Create(node, TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), values)
    self.tweens[tween] = values.Position ~= nil or node:IsA("Vector3Value")
    tween.Completed:Once(function() self.tweens[tween] = nil; tween:Destroy() end)
    tween:Play()
end
function Motion:cancel(translationOnly)
    for tween, translation in self.tweens do
        if not translationOnly or translation then tween:Cancel() end
    end
end
return Message
