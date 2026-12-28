local TweenService = game:GetService("TweenService")
local AudioController = require(game:GetService("ReplicatedStorage").ParallaxAudioController)
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local GatewayEffects = require(game:GetService("ReplicatedStorage").ParallaxGatewayEffects)
local HazardVisuals = require(game:GetService("ReplicatedStorage").ParallaxHazardVisuals)
local Presentation = {}
local LightingStandard = require(game.ReplicatedStorage.ParallaxLightingStandard)
local GleamCatalogue = require(game:GetService("ReplicatedStorage").ParallaxGleamCatalogue)
Presentation.__index = Presentation

function Presentation.new(gui)
    local self = setmetatable({}, Presentation)
    self.quality = 2
    self.reduceMotion = false
    self.volume = 0.8
    self.cameraSpeed = 1
    self.hints = true
    self.tweens = setmetatable({}, { __mode = "k" })
    self.rotors = {}
    self.hintOutlines = setmetatable({}, { __mode = "kv" })
    self.audio = AudioController.new(gui)
    self.soundGroup = self.audio.groups.SFX
    local overlay = Instance.new("Frame")
    overlay.Name = "PerspectiveWash"
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundTransparency = 1
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 0
    overlay.Parent = gui
    self.overlay = overlay
    local outlines = Instance.new("Folder")
    outlines.Name = "ParallaxLocalOutlines"
    outlines.Parent = workspace
    self.outlines = outlines
    self.gatewayEffects = GatewayEffects.new(self, workspace:WaitForChild("ParallaxRooms"))
    self.hazardVisuals = HazardVisuals.new(self, workspace.ParallaxRooms)
    self.nexusPresentation = require(game.ReplicatedStorage.ParallaxNexusPresentation).new(self,workspace.ParallaxRooms)
    gui.Destroying:Once(function()
        self.gatewayEffects:destroy()
        self.hazardVisuals:destroy()
        self.nexusPresentation:destroy()
        if self.environmentBaseline then self:applyEnvironment(nil) end
        self:clearCelebration()
        outlines:Destroy()
        for _, rotor in self.rotors do rotor.angle:Destroy() end
    end)
    return self
end

-- Per-player content lighting; restore the authored baseline on other content.
function Presentation:applyEnvironment(profile)
    LightingStandard.start()
    if self.celestialPopEnvironment then self.celestialPopEnvironment:clear() end
    local lighting = game:GetService("Lighting")
    local atmosphere = lighting:FindFirstChildOfClass("Atmosphere")
    local sky = lighting:FindFirstChildOfClass("Sky")
    if not self.environmentBaseline then
        self.environmentBaseline = { clock = lighting.ClockTime,
            atmosphere = atmosphere, density = atmosphere and atmosphere.Density,
            sky = sky, bodies = sky and sky.CelestialBodiesShown }
    end
    local original = self.environmentBaseline
    lighting.ClockTime = profile and profile.clock or original.clock
    if original.atmosphere and original.atmosphere.Parent then
        original.atmosphere.Density = profile and profile.density or original.density
    end
    if original.sky and original.sky.Parent then
        original.sky.CelestialBodiesShown = if profile then false else original.bodies
    end
    if profile and profile.celestialPop then
        self.celestialPopEnvironment = self.celestialPopEnvironment
            or require(game.ReplicatedStorage.ParallaxCelestialPopEnvironment).new()
        self.celestialPopEnvironment:apply(nil,profile.celestialPopLayout)
    end
end

function Presentation:animate(instance, duration, properties)
    local previous = self.tweens[instance]
    if previous then previous:Cancel() end
    self.tweens[instance] = nil
    if self.reduceMotion or duration == 0 then
        for key, value in pairs(properties) do instance[key] = value end
        return
    end
    local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out), properties)
    self.tweens[instance] = tween
    tween.Completed:Once(function()
        if self.tweens[instance] == tween then self.tweens[instance] = nil end
        task.defer(function() tween:Destroy() end)
    end)
    tween:Play()
    return tween
end

function Presentation:cue(name, position)
    return self.audio:cue(name, position)
end

function Presentation:wash(color, transparency, duration)
    if self.reduceMotion or self.quality == 1 then return end
    self.overlay.BackgroundColor3 = color
    self.overlay.BackgroundTransparency = transparency
    self:animate(self.overlay, duration, { BackgroundTransparency = 1 })
end

function Presentation:bridge(part, visible, reveal)
    if visible and reveal and self.quality > 1 and part.LocalTransparencyModifier > 0 then
        self:animate(part, 0.14, { LocalTransparencyModifier = 0 })
    elseif not visible or not self.tweens[part] then
        self:animate(part, 0, { LocalTransparencyModifier = visible and 0 or 1 })
    end
end

function Presentation:glow(part, color, duration, hint)
    if not hint and (self.reduceMotion or self.quality == 1) then return end
    local previous = hint and self.hintOutlines[part]
    if previous and previous.Parent then previous:Destroy() end
    local outline = Instance.new("Highlight")
    outline.DepthMode = Enum.HighlightDepthMode.Occluded
    outline.Adornee = part
    outline.FillColor, outline.OutlineColor = color, color
    outline.FillTransparency, outline.OutlineTransparency = 0.8, 0.28
    outline.Parent = self.outlines
    if hint then
        self.hintOutlines[part] = outline
    else
        self:animate(outline, duration, { FillTransparency = 1, OutlineTransparency = 1 })
    end
    Debris:AddItem(outline, duration + 0.1)
    return outline
end

function Presentation:clearHintOutlines()
    for _, outline in self.hintOutlines do outline:Destroy() end
    table.clear(self.hintOutlines)
end

function Presentation:turnRotor(model, degrees, duration)
    local state = self.rotors[model]
    if not state and degrees == 0 then return end
    if not state then
        local angle = Instance.new("NumberValue")
        local base = model:GetPivot()
        state = { angle = angle, target = 0 }
        self.rotors[model] = state
        angle.Changed:Connect(function(value)
            model:PivotTo(base * CFrame.Angles(0, math.rad(value), 0))
        end)
        model.Destroying:Once(function()
            local tween = self.tweens[angle]
            if tween then tween:Cancel() end
            angle:Destroy()
            self.rotors[model] = nil
        end)
    end
    if state.target == degrees and not self.reduceMotion then return end
    state.target = degrees
    self:animate(state.angle, duration, { Value = degrees })
end

local function burst(attachment, color, count, speed, size, light, spread)
    local sparks = Instance.new("ParticleEmitter")
    sparks.Name = "Sparks"
    sparks.Rate = 0
    sparks.Color = color
    sparks.LightEmission, sparks.LightInfluence = light, 0.28
    sparks.Lifetime = NumberRange.new(0.28, 0.56)
    sparks.Speed = speed
    sparks.Drag = 3.2
    sparks.SpreadAngle = Vector2.new(spread, spread)
    sparks.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0.09),
    })
    sparks.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.55, 0.27),
        NumberSequenceKeypoint.new(1, 1),
    })
    sparks.Parent = attachment
    sparks:Emit(count)
end

function Presentation:clearCelebration()
    if self.goalCelebration then
        self.goalCelebration:Destroy()
        self.goalCelebration = nil
    end
end

function Presentation:celebrate(goal, color, confirmed)
    if not goal then return end
    local selected = confirmed and GleamCatalogue.byKey[self.completionCosmetic]
    local cosmetic = selected and selected.kind == "Completion" and selected or nil
    if cosmetic then color = cosmetic.color end
    local still = self.reduceMotion or self.quality == 1
    if not confirmed and self.quality < 3 then
        self:glow(goal, color, 0.75)
        return
    end
    if confirmed and self.goalCelebration and self.goalCelebration.Parent then return end
    if confirmed then self.gatewayEffects:complete(goal) end

    local attachment = Instance.new("Attachment")
    attachment.Name = confirmed and "GoalCelebration" or "ParallaxCelebration"
    attachment.Position = Vector3.new(0, goal.Size.Y / 2 + 0.18, 0)
    attachment.Parent = goal
    local halo = Instance.new("Highlight")
    halo.Name = "GoalAccent"
    halo.Adornee = goal
    halo.DepthMode = Enum.HighlightDepthMode.Occluded
    halo.FillColor, halo.OutlineColor = color, color
    halo.FillTransparency, halo.OutlineTransparency = 0.92, 0.22
    halo.Parent = attachment
    if confirmed then self.goalCelebration = attachment end
    if not still then
        self:animate(halo, 0.7, { FillTransparency = 1, OutlineTransparency = 1 })
        burst(attachment, ColorSequence.new(color, cosmetic and cosmetic.color2 or Color3.fromRGB(252, 237, 190)),
            self.quality == 3 and 13 or 8, NumberRange.new(4, 8), 0.38, 0.24, 57)
        if self.quality == 3 and not cosmetic then
            burst(attachment, ColorSequence.new(Color3.fromRGB(221, 199, 158), color),
                6, NumberRange.new(2, 5), 0.24, 0.03, 73)
        end
        if cosmetic and cosmetic.key ~= "completion.sunburst" then
            burst(attachment, ColorSequence.new(cosmetic.color2, color),
                6, NumberRange.new(2, 4), 0.3, 0.25, 85)
            if cosmetic.key == "completion.constellation" and self.quality == 3 then
                burst(attachment, ColorSequence.new(color, cosmetic.color2),
                    5, NumberRange.new(6, 9), 0.2, 0.4, 120)
            end
        end
    end
    Debris:AddItem(attachment, 0.95)
end

function Presentation:applyQuality()
    local lighting = game:GetService("Lighting")
    local clouds = workspace.Terrain:FindFirstChild("ParallaxClouds")
    if clouds then clouds.Enabled = self.quality == 3 end
    local bloom = lighting:FindFirstChildOfClass("BloomEffect")
    if bloom then bloom.Enabled = self.quality >= 2 end
    local grade = lighting:FindFirstChild("ParallaxColor")
    if grade then grade.Enabled = self.quality >= 2 end
    local rays = lighting:FindFirstChildOfClass("SunRaysEffect")
    if rays then rays.Enabled = self.quality == 3 end
    local depth = lighting:FindFirstChildOfClass("DepthOfFieldEffect")
    if depth then depth.Enabled = false end
    if self.reduceMotion or self.quality == 1 then
        self:animate(self.overlay, 0, { BackgroundTransparency = 1 })
        for _, highlight in self.outlines:GetChildren() do highlight:Destroy() end
    end
end

function Presentation:bindRespawn()
    local function bind(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if humanoid then
            humanoid.Died:Once(function()
                self:wash(Color3.fromRGB(13, 23, 44), 0.57, 0.4)
            end)
        end
    end
    local player = Players.LocalPlayer
    local connection = player.CharacterAdded:Connect(function(character)
        self:clearCelebration()
        self:wash(Color3.fromRGB(13, 23, 44), 0.62, 0.26)
        bind(character)
    end)
    self.overlay.Destroying:Once(function() connection:Disconnect() end)
    if player.Character then task.spawn(bind, player.Character) end
end

return Presentation
