local Players = game:GetService("Players")
local InputTrace = require(game:GetService("ReplicatedStorage"):WaitForChild("ParallaxInputTrace"))
local player = Players.LocalPlayer
local attribute = "ParallaxGravityAnimation"
local states = { "idle", "walk", "run", "jump", "fall", "land" }
local looped = { idle = true, walk = true, run = true, fall = true }

local character
local characterConnections = {}
local tracks, currentTrack
local animate, wasEnabled, playedConnection

local function release()
    if playedConnection then
        playedConnection:Disconnect()
        playedConnection = nil
    end
    if tracks then
        for _, track in tracks do
            track:Stop(0)
            track:Destroy()
        end
    end
    if animate and animate.Parent then animate.Enabled = wasEnabled end
    tracks, currentTrack, animate = nil, nil, nil
end

local function prepare()
    local scriptToSuspend = character:FindFirstChild("Animate")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if not scriptToSuspend or not scriptToSuspend:IsA("BaseScript") or not animator
        or not character:IsDescendantOf(workspace) then return false end

    local loaded, owned, stockIds = {}, {}, {}
    for _, instance in scriptToSuspend:GetDescendants() do
        if instance:IsA("Animation") then stockIds[instance.AnimationId] = true end
    end
    for _, state in states do
        local folder = scriptToSuspend:FindFirstChild(state)
        local clip = folder and folder:FindFirstChildWhichIsA("Animation", true)
        if clip and clip.AnimationId ~= "" then
            local ok, track = pcall(animator.LoadAnimation, animator, clip)
            if ok then
                track.Name = "ParallaxGravity_" .. state
                track.Looped = looped[state] == true
                track.Priority = state == "idle" and Enum.AnimationPriority.Idle
                    or Enum.AnimationPriority.Movement
                loaded[state], owned[track] = track, true
            end
        end
    end
    if not next(loaded) then return false end

    local function stopStock(track)
        if track.Name=="ParallaxSocialSit" then return end
        local sit=scriptToSuspend:FindFirstChild("sit")
        local clip=sit and sit:FindFirstChildWhichIsA("Animation",true)
        if character:GetAttribute("ParallaxSeated") and clip and track.Animation
            and track.Animation.AnimationId==clip.AnimationId then return end
        if not owned[track] and track.Animation and stockIds[track.Animation.AnimationId] then
            track:Stop(0.1)
        end
    end
    tracks, animate, wasEnabled = loaded, scriptToSuspend, scriptToSuspend.Enabled
    animate.Enabled = false
    playedConnection = animator.AnimationPlayed:Connect(stopStock)
    for _, track in animator:GetPlayingAnimationTracks() do stopStock(track) end
    return true
end

local function update()
    local value = character and character:GetAttribute(attribute)
    if not value then
        release()
        return
    end
    if not tracks and not prepare() then return end
    if character:GetAttribute("ParallaxSeated") then
        if currentTrack then currentTrack:Stop(.15);currentTrack=nil end
        return
    end

    local state, speed = value:match("^(%a+):([%d.]+)$")
    local rate = tonumber(speed) or 1
    local track = tracks[state]
    if not track and state == "run" then
        track, rate = tracks.walk, math.min(1.8, rate * 2)
    elseif not track and state == "walk" then
        track, rate = tracks.run, math.max(0.4, rate / 2)
    elseif not track and state == "jump" then
        track = tracks.fall
    elseif not track and state == "land" then
        track = tracks.idle
    end
    if currentTrack ~= track then
        if currentTrack then currentTrack:Stop(0.13) end
        currentTrack = track
        if track then
            track:Play(0.13, 1, rate)
            InputTrace.mark("animation.play", state)
        end
    elseif track and math.abs(track.Speed - rate) > 0.05 then
        track:AdjustSpeed(rate)
    end
end

local function watch(newCharacter)
    for _, connection in characterConnections do connection:Disconnect() end
    table.clear(characterConnections)
    release()
    character = newCharacter
    if not character then return end
    table.insert(characterConnections, character:GetAttributeChangedSignal(attribute):Connect(update))
    table.insert(characterConnections, character:GetAttributeChangedSignal("ParallaxSeated"):Connect(update))
    table.insert(characterConnections, character.DescendantAdded:Connect(function(instance)
        if not tracks and (instance:IsA("Animator") or instance:IsA("Animation") or instance.Name == "Animate") then
            update()
        end
    end))
    update()
end

player.CharacterAdded:Connect(watch)
player.CharacterRemoving:Connect(function(leaving)
    if leaving == character then watch(nil) end
end)
watch(player.Character)
