-- Lab rig animation from accepted physics, outside fixed simulation and replay.
local Animation = {}

function Animation.attach(character, humanoid)
    local animator = humanoid:WaitForChild("Animator", 10)
    local stock = character:WaitForChild("Animate", 10)
    if not animator or not stock or not character.Parent then return end

    if stock:IsA("BaseScript") then stock.Enabled = false end
    for _, child in stock:GetChildren() do
        if child:IsA("BaseScript") then child.Enabled = false end
    end

    local tracks = {}
    for _, state in {"idle", "walk", "run", "jump", "fall", "land"} do
        local folder = stock:FindFirstChild(state)
        local clip = folder and folder:FindFirstChildWhichIsA("Animation", true)
        if clip then
            local ok, track = pcall(animator.LoadAnimation, animator, clip)
            if ok then
                track.Name = "Lab_" .. state
                track.Looped = state ~= "jump" and state ~= "land"
                track.Priority = state == "idle" and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Movement
                tracks[state] = track
            end
        end
    end
    for _, track in animator:GetPlayingAnimationTracks() do track:Stop(0.12) end

    local active
    local function update()
        local state, rate = (character:GetAttribute("ParallaxGravityAnimation") or ""):match("^(%a+):([%d.]+)$")
        local track = tracks[state] or (state == "run" and tracks.walk)
            or (state == "walk" and tracks.run) or (state == "jump" and tracks.fall) or tracks.idle
        if active ~= track then
            if active then active:Stop(0.12) end
            active = track
            if track then track:Play(0.12, 1, tonumber(rate) or 1) end
        elseif track then
            track:AdjustSpeed(tonumber(rate) or 1)
        end
    end
    character:GetAttributeChangedSignal("ParallaxGravityAnimation"):Connect(update)
    update()
end

return Animation
