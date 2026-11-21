-- PARALLAX PATHS v0.4.1 | Independent camera and bridge appearance; consent-based Sync.
-- Scripts are managed by Rojo; this replaces the v0.2 client.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remoteFolder = ReplicatedStorage:WaitForChild("ParallaxRemotes")
local actionRemote = remoteFolder:WaitForChild("Action")
local stateRemote = remoteFolder:WaitForChild("State")
local controlRemote = remoteFolder:WaitForChild("ControlSync")

local P = {
    navy = Color3.fromRGB(19, 32, 57),
    navyLight = Color3.fromRGB(31, 51, 80),
    mint = Color3.fromRGB(103, 247, 225),
    peach = Color3.fromRGB(255, 199, 141),
    white = Color3.fromRGB(243, 249, 255),
    muted = Color3.fromRGB(190, 208, 222),
    red = Color3.fromRGB(255, 141, 149),
}
local gui = Instance.new("ScreenGui")
gui.Name = "ParallaxHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false -- Roblox top bar/device safe area, not raw screen coordinates.
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("ParallaxHUD")
if oldGui then oldGui:Destroy() end -- Prevent double HUD on live-sync restart.
gui.Parent = playerGui

local function rounded(parent, radius, stroke)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    if stroke then
        local border = Instance.new("UIStroke")
        border.Color = stroke
        border.Transparency = 0.65
        border.Thickness = 1
        border.Parent = parent
    end
end
local function frame(parent, name, size, position, color, alpha)
    local f = Instance.new("Frame")
    f.Name, f.Size, f.Position = name, size, position
    f.BackgroundColor3 = color or P.navy
    f.BackgroundTransparency = alpha or 0
    f.BorderSizePixel = 0
    f.Parent = parent
    return f
end
local function label(parent, name, text, size, pos, textSize, color, bold)
    local obj = Instance.new("TextLabel")
    obj.Name, obj.Text, obj.Size, obj.Position = name, text, size, pos
    obj.BackgroundTransparency = 1
    obj.TextColor3 = color or P.white
    obj.TextSize = textSize
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.TextYAlignment = Enum.TextYAlignment.Center
    obj.TextTruncate = Enum.TextTruncate.AtEnd
    obj.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    obj.Parent = parent
    return obj
end
local function button(parent, name, text, size, pos, color)
    local b = Instance.new("TextButton")
    b.Name, b.Text, b.Size, b.Position = name, text, size, pos
    b.BackgroundColor3 = color or P.navyLight
    b.BorderSizePixel = 0
    b.TextColor3 = P.white
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.AutoButtonColor = true
    rounded(b, 10, P.mint)
    b.Parent = parent
    return b
end

-- Top-left compact HUD: title/stage/hint never cover the center of the puzzle.
local header = frame(gui, "CompactHeader", UDim2.fromOffset(278, 104), UDim2.fromOffset(12, 10), P.navy, 0.14)
rounded(header, 12, P.mint)
label(header, "Title", "PARALLAX PATHS", UDim2.new(1, -22, 0, 25), UDim2.fromOffset(12, 8), 16, P.white, true)
local stageLabel = label(header, "Stage", "CHAMBER 1", UDim2.new(1, -22, 0, 20), UDim2.fromOffset(12, 35), 12, P.mint, true)
local hint = label(header, "Hint", "Rotate the view to reveal the path.", UDim2.new(1, -22, 0, 37), UDim2.fromOffset(12, 59), 12, P.muted)
hint.TextWrapped = true
hint.TextTruncate = Enum.TextTruncate.None
hint.TextYAlignment = Enum.TextYAlignment.Top

local viewCard = frame(gui, "ViewBadge", UDim2.fromOffset(98, 35), UDim2.new(1, -110, 0, 10), P.navy, 0.1)
rounded(viewCard, 11, P.mint)
local viewLabel = label(viewCard, "ViewValue", "VIEW 1 / 4", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 13, P.mint, true)
viewLabel.TextXAlignment = Enum.TextXAlignment.Center

local friendsButton = button(gui, "FriendsButton", "PLAYERS", UDim2.fromOffset(98, 34), UDim2.new(1, -110, 0, 53))
local pingButton = button(gui, "PingButton", "PING  P", UDim2.fromOffset(98, 32), UDim2.new(1, -110, 0, 93))
pingButton.TextSize = 12
local seamPill = frame(gui, "SeamStatus", UDim2.fromOffset(250, 34), UDim2.new(0.5, -125, 1, -48), P.navy, 0.07)
rounded(seamPill, 10, P.peach)
seamPill.Visible = false
local seamLabel = label(seamPill, "Info", "TURN TO ALIGN", UDim2.new(1, -14, 1, 0), UDim2.fromOffset(7, 0), 12, P.peach, true)
seamLabel.TextXAlignment = Enum.TextXAlignment.Center

local left = button(gui, "RotateLeft", "Q  ↶", UDim2.fromOffset(56, 46), UDim2.new(1, -128, 1, -59))
local right = button(gui, "RotateRight", "E  ↷", UDim2.fromOffset(56, 46), UDim2.new(1, -65, 1, -59))

local controlBanner = frame(gui, "SyncBanner", UDim2.fromOffset(282, 43), UDim2.new(0, 12, 1, -57), P.navy, 0.06)
rounded(controlBanner, 10, P.mint)
controlBanner.Visible = false
local bannerText = label(controlBanner, "Status", "SYNC ACTIVE", UDim2.fromOffset(185, 40), UDim2.fromOffset(9, 1), 12, P.white, true)
local stopButton = button(controlBanner, "Stop", "STOP", UDim2.fromOffset(70, 30), UDim2.fromOffset(202, 6), Color3.fromRGB(130, 56, 73))

local toast = frame(gui, "Toast", UDim2.fromOffset(298, 38), UDim2.new(0.5, -149, 0, 118), P.navy, 0.04)
rounded(toast, 10, P.mint)
toast.Visible = false
local toastText = label(toast, "Message", "", UDim2.new(1, -16, 1, 0), UDim2.fromOffset(8, 0), 12, P.white)
toastText.TextXAlignment = Enum.TextXAlignment.Center
local toastSerial = 0
local function announce(message)
    toastSerial += 1
    local serial = toastSerial
    toastText.Text = tostring(message)
    toast.Visible = true
    task.delay(3.2, function()
        if toastSerial == serial then toast.Visible = false end
    end)
end

-- Hidden roster. Its size and position adapt to small screens.
local roster = frame(gui, "FriendsPanel", UDim2.fromOffset(265, 240), UDim2.new(1, -277, 0, 94), P.navy, 0.04)
rounded(roster, 13, P.mint)
roster.Visible = false
label(roster, "RosterTitle", "PLAYERS IN YOUR CHAMBER", UDim2.new(1, -16, 0, 25), UDim2.fromOffset(11, 6), 12, P.white, true)
local rosterInfo = label(roster, "RosterHint", "Players in your chamber", UDim2.new(1, -16, 0, 18), UDim2.fromOffset(11, 31), 11, P.muted)
local scrolling = Instance.new("ScrollingFrame")
scrolling.Name = "PlayerRows"
scrolling.Size = UDim2.new(1, -18, 1, -60)
scrolling.Position = UDim2.fromOffset(9, 53)
scrolling.BackgroundTransparency = 1
scrolling.BorderSizePixel = 0
scrolling.ScrollBarThickness = 3
scrolling.CanvasSize = UDim2.fromOffset(0, 0)
scrolling.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrolling.Parent = roster
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Vertical
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scrolling

local invite = frame(gui, "Invitation", UDim2.fromOffset(310, 160), UDim2.new(0.5, -155, 0.5, -80), P.navy, 0)
rounded(invite, 15, P.mint)
invite.Visible = false
label(invite, "Title", "CONTROL SYNC REQUEST", UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 11), 16, P.white, true)
local inviteText = label(invite, "Body", "", UDim2.new(1, -24, 0, 59), UDim2.fromOffset(12, 43), 13, P.muted)
inviteText.TextWrapped = true
inviteText.TextTruncate = Enum.TextTruncate.None
local decline = button(invite, "Decline", "DECLINE", UDim2.fromOffset(130, 36), UDim2.fromOffset(12, 110), Color3.fromRGB(111, 53, 73))
local accept = button(invite, "Accept", "ACCEPT", UDim2.fromOffset(130, 36), UDim2.new(1, -142, 0, 110), Color3.fromRGB(33, 115, 102))
local incomingOwnerId = nil

-- Four mobile-only driving buttons while controlling another player's avatar.
local touchDrive = frame(gui, "TouchDrive", UDim2.fromOffset(170, 126), UDim2.new(0, 12, 1, -193), P.navy, 0.18)
rounded(touchDrive, 12)
touchDrive.Visible = false
local touchKeys = { W = false, A = false, S = false, D = false, Space = false }
local function touchKey(text, name, position)
    local b = button(touchDrive, name, text, UDim2.fromOffset(49, 35), position)
    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            touchKeys[name] = true
        end
    end)
    b.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            touchKeys[name] = false
        end
    end)
end
touchKey("↑", "W", UDim2.fromOffset(57, 8))
touchKey("←", "A", UDim2.fromOffset(5, 46))
touchKey("↓", "S", UDim2.fromOffset(57, 46))
touchKey("→", "D", UDim2.fromOffset(109, 46))
touchKey("JUMP", "Space", UDim2.fromOffset(57, 85))

local currentStage, currentView = 1, 0
local focus, cameraCFrame = nil, nil
local seamStart, seamEnd = nil, nil
local seamLinked, seamCrossed, puzzleFinished = false, false, false

-- Shared rooms are only the geometry. POV visuals and seam colors are PRIVATE.
-- Server collision groups independently enforce which bridges each player can use.
local roomsFolder = workspace:WaitForChild("ParallaxRooms")
local AMBER = Color3.fromRGB(255, 168, 105)
local CYAN = Color3.fromRGB(83, 245, 217)
local function updateLocalPuzzleAppearance()
    local activeName = "SharedStage" .. tostring(currentStage)
    for _, room in ipairs(roomsFolder:GetChildren()) do
        if room:IsA("Model") then
            for _, part in ipairs(room:GetDescendants()) do
                if part:IsA("BasePart") then
                    local requiredView = part:GetAttribute("RequiredView")
                    if typeof(requiredView) == "number" then
                        part.LocalTransparencyModifier =
                            (room.Name == activeName and requiredView == currentView) and 0 or 1
                    end
                end
            end
            if room.Name == activeName then
                local color = seamLinked and CYAN or AMBER
                for _, name in ipairs({"SeamStart", "SeamEnd"}) do
                    local marker = room:FindFirstChild(name)
                    if marker and marker:IsA("BasePart") then
                        marker.Color = color -- Local change, not broadcast to peers.
                    end
                end
            end
        end
    end
end

roomsFolder.ChildAdded:Connect(function(room)
    room.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("BasePart") then
            task.defer(updateLocalPuzzleAppearance)
        end
    end)
    task.defer(updateLocalPuzzleAppearance)
end)
for _, room in ipairs(roomsFolder:GetChildren()) do
    room.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("BasePart") then
            task.defer(updateLocalPuzzleAppearance)
        end
    end)
end

local role, partnerId = nil, nil -- role is "Owner" (being driven) or "Driver".
local watchingId = nil -- client-only camera spectate of a chamber teammate.
local syncExpiresAt = 0
local controls = nil
local function getControls()
    if controls then return controls end
    local playerScripts = player:FindFirstChild("PlayerScripts")
    local module = playerScripts and playerScripts:FindFirstChild("PlayerModule")
    if not module then return nil end
    local ok, result = pcall(function() return require(module):GetControls() end)
    if ok then controls = result end
    return controls
end
local function setControlsEnabled(enabled)
    local c = getControls()
    if c then
        if enabled then c:Enable() else c:Disable() end
    end
end

local shortHints = {
    [1] = "Find the hidden bridge by rotating your view.",
    [2] = "Cross one bridge, then rotate for the next.",
    [3] = "Reach the golden portal to enter the next puzzle.",
    [4] = "Line up the glowing markers to cross the seam.",
}

local function updateControls()
    setControlsEnabled(role == nil and watchingId == nil)
    controlBanner.Visible = role ~= nil or watchingId ~= nil
    touchDrive.Visible = role == "Driver" and UserInputService.TouchEnabled
    seamPill.Visible = currentStage == 4 and watchingId == nil
    stopButton.Text = watchingId and "EXIT" or "STOP"
    if role == "Driver" then
        bannerText.Text = "DRIVING " .. (Players:GetPlayerByUserId(partnerId) and Players:GetPlayerByUserId(partnerId).DisplayName or "FRIEND")
    elseif role == "Owner" then
        bannerText.Text = "FRIEND IS DRIVING"
    elseif watchingId then
        local target = Players:GetPlayerByUserId(watchingId)
        bannerText.Text = "WATCHING " .. (target and string.upper(target.DisplayName) or "PLAYER")
    end
    for k in pairs(touchKeys) do touchKeys[k] = false end
end

local function refreshRoster()
    for _, obj in ipairs(scrolling:GetChildren()) do
        if obj:IsA("GuiObject") then obj:Destroy() end
    end
    local count = 0
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local stats = other:FindFirstChild("leaderstats")
            local stageStat = stats and stats:FindFirstChild("Stage")
            local sameStage = stageStat and stageStat.Value == currentStage
            if sameStage then
                count += 1
                local entry = frame(scrolling, "Member" .. other.UserId,
                    UDim2.new(1, -4, 0, 53), UDim2.fromOffset(0, 0), P.navyLight, 0.08)
                rounded(entry, 8)
                entry.LayoutOrder = count
                label(entry, "Name", other.DisplayName, UDim2.new(1, -12, 0, 20), UDim2.fromOffset(8, 2), 12, P.white, true)
                local controlButton = button(entry, "Drive", "LET DRIVE",
                    UDim2.new(0.60, -10, 0, 25), UDim2.fromOffset(6, 24))
                local watchButton = button(entry, "Watch", "WATCH",
                    UDim2.new(0.40, -4, 0, 25), UDim2.new(0.60, 0, 0, 24))
                controlButton.TextSize = 11
                watchButton.TextSize = 11
                controlButton.Activated:Connect(function()
                    if role or watchingId then
                        announce("Exit your current mode before requesting control.")
                    else
                        controlRemote:FireServer("Request", other.UserId)
                        roster.Visible = false
                    end
                end)
                watchButton.Activated:Connect(function()
                    if role then
                        announce("End Control Sync before watching a teammate.")
                    else
                        watchingId = other.UserId
                        cameraCFrame = nil
                        roster.Visible = false
                        updateControls()
                        announce("Watching " .. other.DisplayName .. ". Press EXIT to return.")
                    end
                end)
            end
        end
    end
    if count == 0 then
        local noPlayers = label(scrolling, "Empty", "No one else in this chamber yet.",
            UDim2.new(1, -4, 0, 45), UDim2.fromOffset(0, 0), 12, P.muted)
        noPlayers.TextWrapped = true
    end
    rosterInfo.Text = count .. " other player(s) in your chamber"
end

friendsButton.Activated:Connect(function()
    roster.Visible = not roster.Visible
    if roster.Visible then refreshRoster() end
end)
stopButton.Activated:Connect(function()
    if watchingId then
        watchingId = nil
        cameraCFrame = nil
        updateControls()
        announce("Returned to your own character.")
    else
        controlRemote:FireServer("Stop")
    end
end)
pingButton.Activated:Connect(function()
    controlRemote:FireServer("Ping")
end)
accept.Activated:Connect(function()
    if incomingOwnerId then controlRemote:FireServer("Accept", incomingOwnerId) end
    incomingOwnerId = nil
    invite.Visible = false
end)
decline.Activated:Connect(function()
    if incomingOwnerId then controlRemote:FireServer("Decline", incomingOwnerId) end
    incomingOwnerId = nil
    invite.Visible = false
end)

local function rotate(direction)
    if watchingId then
        announce("Press EXIT to leave watch mode before rotating.")
        return
    end
    if role == "Owner" then
        announce("Your friend is steering. Press STOP to regain control.")
        return
    end
    actionRemote:FireServer("Rotate", direction)
end
left.Activated:Connect(function() rotate(-1) end)
right.Activated:Connect(function() rotate(1) end)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Q then
        rotate(-1)
    elseif input.KeyCode == Enum.KeyCode.E then
        rotate(1)
    elseif input.KeyCode == Enum.KeyCode.P then
        controlRemote:FireServer("Ping")
    end
end)

controlRemote.OnClientEvent:Connect(function(event, payload)
    if type(event) ~= "string" or typeof(payload) ~= "table" then return end
    if event == "Notice" then
        announce(payload.message or "")
    elseif event == "Invite" then
        if role then
            controlRemote:FireServer("Decline", payload.ownerId)
            return
        end
        incomingOwnerId = payload.ownerId
        inviteText.Text = (payload.ownerName or "A player") .. " wants you to temporarily control their character. You can stop at any time."
        invite.Visible = true
        task.delay(payload.seconds or 20, function()
            if invite.Visible and incomingOwnerId == payload.ownerId then
                incomingOwnerId = nil
                invite.Visible = false
            end
        end)
    elseif event == "Started" then
        if watchingId then watchingId = nil; cameraCFrame = nil end
        syncExpiresAt = os.clock() + (tonumber(payload.seconds) or 90)
        invite.Visible = false
        incomingOwnerId = nil
        roster.Visible = false
        role = payload.role
        partnerId = payload.partnerId
        updateControls()
        announce("Control Sync active — STOP to release.")
    elseif event == "Stopped" then
        role, partnerId = nil, nil
        syncExpiresAt = 0
        updateControls()
        announce(payload.message or "Control Sync ended.")
    elseif event == "Ping" then
        if typeof(payload.position) ~= "Vector3" or type(payload.senderName) ~= "string" then return end
        local marker = Instance.new("Part")
        marker.Name = "TeammatePing"
        marker.Size = Vector3.new(0.2, 0.2, 0.2)
        marker.Position = payload.position
        marker.Anchored = true
        marker.CanCollide = false
        marker.CanTouch = false
        marker.CanQuery = false
        marker.Transparency = 1
        marker.Parent = workspace
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "PingLabel"
        billboard.Adornee = marker
        billboard.AlwaysOnTop = true
        billboard.Size = UDim2.fromOffset(150, 43)
        billboard.MaxDistance = 150
        billboard.Parent = marker
        local pill = frame(billboard, "Pill", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), P.navy, 0.12)
        rounded(pill, 12, P.mint)
        local sender = label(pill, "Sender", "● " .. string.sub(payload.senderName, 1, 22) .. " PINGED HERE",
            UDim2.new(1, -12, 1, 0), UDim2.fromOffset(6, 0), 12, P.mint, true)
        sender.TextXAlignment = Enum.TextXAlignment.Center
        task.delay(2.8, function() if marker.Parent then marker:Destroy() end end)
    end
end)

stateRemote.OnClientEvent:Connect(function(data)
    if typeof(data) ~= "table" or typeof(data.focus) ~= "Vector3" then return end
    local changed = currentStage ~= data.stage
    currentStage, currentView, focus = data.stage, data.view, data.focus
    seamStart = typeof(data.seamStart) == "Vector3" and data.seamStart or nil
    seamEnd = typeof(data.seamEnd) == "Vector3" and data.seamEnd or nil
    seamLinked, seamCrossed, puzzleFinished = data.seamLinked == true, data.seamCrossed == true, data.completed == true
    updateLocalPuzzleAppearance()
    if changed then
        cameraCFrame = nil
        roster.Visible = false
        if watchingId then
            watchingId = nil
            updateControls()
        end
    end
    local title = ({[1]="01 • HIDDEN PATH", [2]="02 • TWO VIEWS", [3]="MONUMENT PLAZA", [4]="03 • IMPOSSIBLE SEAM"})[currentStage]
    stageLabel.Text = title or "CHAMBER " .. tostring(currentStage)
    viewLabel.Text = "VIEW " .. (currentView + 1) .. " / 4"
    seamPill.Visible = currentStage == 4 and watchingId == nil
    if puzzleFinished then
        hint.Text = "Puzzle complete! You mastered the impossible seam."
    elseif seamCrossed then
        hint.Text = "Across the seam! Reach the golden goal."
    else
        hint.Text = shortHints[currentStage] or "Explore the chamber."
    end
    if roster.Visible then refreshRoster() end
end)

-- Match camera-position geometry in v0.2 Stage4 to preserve the illusion.
-- Spectate is a local-only alternate camera, not remote control.
-- Use a narrower FOV instead of moving Stage4's camera off its alignment ray.
local cameraDistance = {[1]=55, [2]=76, [3]=61, [4]=82}
local cameraHeight = {[1]=45, [2]=57, [3]=47, [4]=68}
local cameraFov = {[1]=48, [2]=50, [3]=48, [4]=36}
RunService:BindToRenderStep("ParallaxCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if not focus then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    camera.CameraType = Enum.CameraType.Scriptable
    if watchingId then
        local target = Players:GetPlayerByUserId(watchingId)
        local stats = target and target:FindFirstChild("leaderstats")
        local targetStage = stats and stats:FindFirstChild("Stage")
        local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if not target or not targetStage or targetStage.Value ~= currentStage or not targetRoot then
            watchingId = nil
            cameraCFrame = nil
            updateControls()
            announce("Spectate ended: teammate left the chamber or respawned.")
        else
            local lookAt = targetRoot.Position + Vector3.new(0, 2, 0)
            local desiredWatch = CFrame.lookAt(lookAt + Vector3.new(16, 12, 16), lookAt)
            local alphaWatch = math.clamp(dt * 6, 0, 1)
            cameraCFrame = cameraCFrame and cameraCFrame:Lerp(desiredWatch, alphaWatch) or desiredWatch
            camera.CFrame = cameraCFrame
            camera.Focus = CFrame.new(lookAt)
            camera.FieldOfView += (50 - camera.FieldOfView) * alphaWatch
            return
        end
    end
    local theta = math.rad(45 + currentView * 90)
    local d = cameraDistance[currentStage] or 70
    local h = cameraHeight[currentStage] or 50
    local cameraPos = focus + Vector3.new(math.cos(theta)*d, h, math.sin(theta)*d)
    local desired = CFrame.lookAt(cameraPos, focus)
    local alpha = math.clamp(dt * 7, 0, 1)
    cameraCFrame = cameraCFrame and cameraCFrame:Lerp(desired, alpha) or desired
    camera.CFrame = cameraCFrame
    camera.Focus = CFrame.new(focus)
    camera.FieldOfView += ((cameraFov[currentStage] or 48) - camera.FieldOfView) * alpha
    if currentStage == 4 and seamStart and seamEnd then
        local a, visibleA = camera:WorldToViewportPoint(seamStart)
        local b, visibleB = camera:WorldToViewportPoint(seamEnd)
        if visibleA and visibleB then
            local gap = (Vector2.new(a.X,a.Y) - Vector2.new(b.X,b.Y)).Magnitude
            if seamCrossed then
                seamLabel.Text, seamLabel.TextColor3 = "SEAM CROSSED • FIND THE GOAL", P.mint
            elseif seamLinked and gap < 14 then
                seamLabel.Text, seamLabel.TextColor3 = "ALIGNED! STEP ON THE CYAN TILE", P.mint
            else
                seamLabel.Text, seamLabel.TextColor3 = string.format("ROTATE TO ALIGN • %.0f PX", gap), P.peach
            end
        else
            seamLabel.Text, seamLabel.TextColor3 = "LOOK FOR THE GOLD MARKERS", P.peach
        end
    end
end)

-- Drivers send input intent, never world positions; the server computes direction
-- from the authorized shared camera view and moves the target Humanoid.
local accumulator = 0
local displayedSeconds = -1
RunService.Heartbeat:Connect(function(dt)
    if role then
        local remaining = math.max(0, math.ceil(syncExpiresAt - os.clock()))
        if remaining ~= displayedSeconds then
            displayedSeconds = remaining
            if role == "Driver" then
                bannerText.Text = "DRIVING • " .. remaining .. "S LEFT"
            elseif role == "Owner" then
                bannerText.Text = "FRIEND DRIVING • " .. remaining .. "S"
            end
        end
    else
        displayedSeconds = -1
    end
    if role ~= "Driver" then return end
    accumulator += dt
    if accumulator < 0.075 then return end
    accumulator = 0
    local function down(key, code)
        return touchKeys[key] or (UserInputService:GetFocusedTextBox() == nil and UserInputService:IsKeyDown(code))
    end
    local x = (down("D",Enum.KeyCode.D) and 1 or 0) - (down("A",Enum.KeyCode.A) and 1 or 0)
    local z = (down("W",Enum.KeyCode.W) and 1 or 0) - (down("S",Enum.KeyCode.S) and 1 or 0)
    local jump = down("Space", Enum.KeyCode.Space)
    controlRemote:FireServer("Drive", x, z, jump)
end)

local function connectStageWatcher(other)
    task.spawn(function()
        local stats = other:WaitForChild("leaderstats", 12)
        local stageStat = stats and stats:WaitForChild("Stage", 12)
        if stageStat then
            stageStat.Changed:Connect(function()
                if roster.Visible then refreshRoster() end
            end)
        end
        if roster.Visible then refreshRoster() end
    end)
end
Players.PlayerAdded:Connect(connectStageWatcher)
Players.PlayerRemoving:Connect(function()
    if roster.Visible then task.defer(refreshRoster) end
end)
for _, other in ipairs(Players:GetPlayers()) do connectStageWatcher(other) end

local function updateSizes()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local screen = camera.ViewportSize
    local width = math.min(278, math.max(190, screen.X - 150))
    header.Size = UDim2.fromOffset(width, 104)
    roster.Size = UDim2.fromOffset(math.min(265, screen.X-24), math.min(240, math.max(150, screen.Y-145)))
    roster.Position = UDim2.new(1, -math.min(265, screen.X-24)-12, 0, 94)
    if screen.X < 550 then
        header.Size = UDim2.fromOffset(math.min(222,screen.X-145), 95)
        hint.TextSize = 11
        controlBanner.Size = UDim2.fromOffset(248, 43)
        bannerText.Size = UDim2.fromOffset(153, 40)
        stopButton.Position = UDim2.fromOffset(168, 6)
    end
end
updateSizes()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateSizes)
end
player.CharacterAdded:Connect(function()
    actionRemote:FireServer("Sync")
    task.defer(function() setControlsEnabled(role == nil) end)
end)
actionRemote:FireServer("Sync")
