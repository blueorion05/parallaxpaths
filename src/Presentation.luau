local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Presentation = {}
Presentation.__index = Presentation

-- Add approved, experience-accessible rbxassetid:// values here. Empty cues are silent.
local soundIds = {
    Rotate = "", Align = "", Bridge = "", Complete = "", Button = "",
    Enter = "", Invite = "", Accept = "",
}

function Presentation.new(gui)
    local self = setmetatable({}, Presentation)
    self.quality = 2
    self.reduceMotion = false
    self.volume = 0.6
    self.cameraSpeed = 1
    self.hints = true
    self.tweens = setmetatable({}, { __mode = "k" })
    self.sounds = {}
    self.rotors = {}
    self.hintOutlines = setmetatable({}, { __mode = "kv" })
    local group = Instance.new("SoundGroup")
    group.Name = "ParallaxCues"
    group.Parent = SoundService
    self.soundGroup = group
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
    gui.Destroying:Once(function()
        group:Destroy()
        outlines:Destroy()
        for _, rotor in self.rotors do rotor.angle:Destroy() end
    end)
    return self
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

function Presentation:cue(name)
    local id = soundIds[name]
    if not id or id == "" or self.volume == 0 then return end
    local sound = self.sounds[name]
    if not sound then
        sound = Instance.new("Sound")
        sound.Name = name
        sound.SoundId = id
        sound.SoundGroup = self.soundGroup
        sound.Parent = self.soundGroup
        self.sounds[name] = sound
    end
    self.soundGroup.Volume = self.volume
    sound:Play()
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
end

function Presentation:clearHintOutlines()
    for _, outline in self.hintOutlines do outline:Destroy() end
    table.clear(self.hintOutlines)
end

function Presentation:turnRotor(model, degrees)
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
    self:animate(state.angle, 0.42, { Value = degrees })
end

function Presentation:celebrate(goal, color)
    if not goal then return end
    self:glow(goal, color, 0.75)
    if self.reduceMotion or self.quality ~= 3 then return end
    local attachment = Instance.new("Attachment")
    attachment.Position = Vector3.new(0, 0.7, 0)
    attachment.Parent = goal
    local sparks = Instance.new("ParticleEmitter")
    sparks.Rate = 0
    sparks.Color = ColorSequence.new(color)
    sparks.LightEmission = 0.65
    sparks.Lifetime = NumberRange.new(0.35, 0.65)
    sparks.Speed = NumberRange.new(5, 10)
    sparks.SpreadAngle = Vector2.new(60, 60)
    sparks.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0),
    })
    sparks.Parent = attachment
    sparks:Emit(18)
    Debris:AddItem(attachment, 0.9)
end

function Presentation:applyQuality()
    local lighting = game:GetService("Lighting")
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
        self:wash(Color3.fromRGB(13, 23, 44), 0.62, 0.26)
        bind(character)
    end)
    self.overlay.Destroying:Once(function() connection:Disconnect() end)
    if player.Character then task.spawn(bind, player.Character) end
end

return Presentation
