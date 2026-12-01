-- Shared message palette and cancellable motion, independent of level themes.
local TweenService = game:GetService("TweenService")
local Message = {}
local C=require(script.Parent.ParallaxTheme).colors
Message.colors = table.freeze({
    navy = C.base, cyan = C.sky,
    gold = C.reward, white = C.onPanel,
    muted = C.panelMuted,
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
