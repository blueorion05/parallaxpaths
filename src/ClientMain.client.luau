-- PARALLAX PATHS | Client camera and HUD (prototype v0.1)
-- Runs in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")

local gui = Instance.new("ScreenGui")
gui.Name = "ParallaxHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10
gui.Parent = player:WaitForChild("PlayerGui")

local function textLabel(name, size, position, color, textSize)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.6
    label.TextSize = textSize
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = gui
    return label
end

local title = textLabel("GameTitle", UDim2.new(0, 360, 0, 46), UDim2.new(0, 24, 0, 20), Color3.fromRGB(255, 240, 196), 29)
title.Text = "PARALLAX PATHS"
local stageLabel = textLabel("Stage", UDim2.new(0, 500, 0, 34), UDim2.new(0, 26, 0, 68), Color3.fromRGB(225, 246, 255), 21)
local hint = textLabel("Hint", UDim2.new(0.84, 0, 0, 70), UDim2.new(0, 26, 0, 110), Color3.fromRGB(255, 255, 255), 17)
hint.TextWrapped = true
hint.TextYAlignment = Enum.TextYAlignment.Top
local viewLabel = textLabel("View", UDim2.new(0, 200, 0, 36), UDim2.new(1, -224, 0, 30), Color3.fromRGB(164, 247, 239), 24)
viewLabel.TextXAlignment = Enum.TextXAlignment.Right

local function rotateButton(name, labelText, xOffset)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.fromOffset(84, 72)
    button.AnchorPoint = Vector2.new(1, 1)
    button.Position = UDim2.new(1, xOffset, 1, -36)
    button.BackgroundColor3 = Color3.fromRGB(24, 47, 77)
    button.BackgroundTransparency = 0.12
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 20
    button.Text = labelText
    button.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 18)
    corner.Parent = button
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(123, 242, 231)
    stroke.Thickness = 2
    stroke.Parent = button
    return button
end

local left = rotateButton("RotateLeft", "Q / ↶", -128)
local right = rotateButton("RotateRight", "E / ↷", -30)

local focus = nil
local currentStage = 1
local currentView = 0
local cameraCFrame = nil

local hints = {
    [1] = "Turn your point of view until the missing bridge appears. Then reach the glowing goal.",
    [2] = "Two bridges, two views! Cross to the middle island before rotating again.",
    [3] = "Prototype complete! More impossible puzzles are coming.",
}

local function rotate(direction)
    actionRemote:FireServer("Rotate", direction)
end

left.Activated:Connect(function()
    rotate(-1)
end)
right.Activated:Connect(function()
    rotate(1)
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.Q then
        rotate(-1)
    elseif input.KeyCode == Enum.KeyCode.E then
        rotate(1)
    end
end)

stateRemote.OnClientEvent:Connect(function(data)
    if typeof(data) ~= "table" or typeof(data.focus) ~= "Vector3" then
        return
    end
    local stageChanged = currentStage ~= data.stage
    currentStage = data.stage
    currentView = data.view
    focus = data.focus
    if stageChanged then
        cameraCFrame = nil
    end
    stageLabel.Text = currentStage == 3 and "THE END — DEMO COMPLETE" or ("CHAMBER " .. currentStage .. " / 2")
    viewLabel.Text = "VIEW " .. (currentView + 1) .. " / 4"
    hint.Text = hints[currentStage] or "Explore the chamber."
end)

RunService:BindToRenderStep("ParallaxCamera", Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
    if not focus then
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    camera.CameraType = Enum.CameraType.Scriptable
    local theta = math.rad(45 + currentView * 90)
    local distance = currentStage == 2 and 112 or 82
    local cameraPos = focus + Vector3.new(math.cos(theta) * distance, 68, math.sin(theta) * distance)
    local desired = CFrame.lookAt(cameraPos, focus)
    if not cameraCFrame then
        cameraCFrame = desired
    else
        cameraCFrame = cameraCFrame:Lerp(desired, math.clamp(deltaTime * 7, 0, 1))
    end
    camera.CFrame = cameraCFrame
    camera.Focus = CFrame.new(focus)
end)

player.CharacterAdded:Connect(function()
    actionRemote:FireServer("Sync")
end)

actionRemote:FireServer("Sync")
