local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Simulation = require(ReplicatedStorage:WaitForChild("AuthoritySimulation"))
local Shift = require(ReplicatedStorage:WaitForChild("ParallaxGravityShift"))
local Trace = require(ReplicatedStorage:WaitForChild("ParallaxInputTrace"))
local player = Players.LocalPlayer
local chamber = workspace:WaitForChild("AuthorityLabChamber")
local connection
local root
local roll
local animator, clips, lastClip

local function unbind()
    if connection then connection:Disconnect() end
    connection, root, roll = nil, nil, nil
    animator, clips, lastClip = nil, nil, nil
end

local function bind(character)
    local newRoot = character:WaitForChild("HumanoidRootPart")
    local body = character:WaitForChild("ParallaxGravityBody")
    local attachment = newRoot:WaitForChild("ParallaxGravity")
    attachment:WaitForChild("LinearVelocity")
    attachment:WaitForChild("AlignOrientation")
    attachment:WaitForChild("VectorForce")
    local context = player:WaitForChild("Phase12Inputs")
    if player.Character ~= character then return end
    unbind()
    root = newRoot
    connection = Simulation.bind(root, context, chamber, attachment, body, function() return false end)
    if Trace.enabled then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local stock = character:WaitForChild("Animate", 10)
        if player.Character ~= character or root ~= newRoot or not stock then return end
        animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        clips = {}
        for _, clip in stock:GetDescendants() do
            if clip:IsA("Animation") then
                local id = clip.AnimationId:match("%d+$")
                if id then clips[id] = clip.Parent.Name end
            end
        end
    end
end

player.CharacterAdded:Connect(bind)
player.CharacterRemoving:Connect(unbind)
if player.Character then task.spawn(bind, player.Character) end
local stats = Instance.new("BindableFunction")
stats.Name = "Phase12AuthorityStats"
stats.OnInvoke = function()
    return { prediction = root and RunService:GetPredictionStatus(root).Name }
end
stats.Parent = script.Parent

RunService:BindToRenderStep("Phase12Camera", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if not root or not root.Parent then return end
    local camera = workspace.CurrentCamera
    local orientation = Shift.frame(root:GetAttribute("LabGravity")) or CFrame.identity
    roll = (roll or orientation):Lerp(orientation, 1 - math.exp(-11 * dt))
    local target = root.Position
    local offset = roll:VectorToWorldSpace(Vector3.new(12, 8, 18))
    camera.CameraType = Enum.CameraType.Scriptable
    camera.CFrame = CFrame.lookAt(target + offset, target, roll.UpVector)
    camera.Focus = CFrame.new(target)
    if animator and clips then
        local state, weight = nil, 0.02
        for _, track in animator:GetPlayingAnimationTracks() do
            local id = track.Animation and track.Animation.AnimationId:match("%d+$")
            if id and clips[id] and track.WeightCurrent > weight then
                state, weight = clips[id], track.WeightCurrent
            end
        end
        if state and state ~= lastClip then Trace.mark("animation.play", state) end
        lastClip = state
    end
end)
