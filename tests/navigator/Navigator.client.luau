local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ContextActions = game:GetService("ContextActionService")
local shared = game:GetService("ReplicatedStorage")
local localPlayer = Players.LocalPlayer
local Orientation = require(shared.NavigatorOrientation)
local CameraProfile = require(shared.NavigatorCameraProfile)
local Rig = require(shared.NavigatorRig)
local Hud = require(shared.NavigatorHud)
local remote = shared:WaitForChild("NavigatorIntent")

local axis, previewSign, reduced = "Z", 1, false
local frameId, revision, view = Orientation.home, nil, 0
local role, epoch, allowed = "", nil, false
local subject, character
local subjectConnections, characterConnections = {}, {}
local lifetime = {}
local turnAt, pauseInputUntil = -math.huge, -math.huge
local displayedFrame, displayedAngle, displayedPosition, change
local controls, ui
local gamepadAxis

local function refresh()
    ui:update(frameId, axis, previewSign, view, allowed and revision ~= nil, role, reduced)
end

local function retainedInput()
    return epoch and revision ~= nil and role ~= "Owner" and role ~= "Watch"
        and not GuiService.MenuIsOpen and not Input:GetFocusedTextBox()
end

local function turn(sign)
    previewSign = sign
    refresh()
    if not retainedInput() or not allowed or os.clock() - turnAt < 0.28 then return end
    turnAt = os.clock()
    remote:FireServer("Shift", epoch, revision, axis, sign)
end

local function rotateView(sign)
    if retainedInput() then remote:FireServer("View", epoch, revision, sign) end
end

local function jump()
    if retainedInput() then remote:FireServer("Jump", epoch, revision) end
end

local function sendSocial(kind, target)
    if epoch then remote:FireServer(kind, epoch, target) end
end

local function findPeer(id)
    return type(id) == "number" and Players:GetPlayerByUserId(id) or nil
end

local function refreshSocial()
    local peers = {}
    for _, player in Players:GetPlayers() do
        if player ~= localPlayer then table.insert(peers, player) end
    end
    local other = findPeer(localPlayer:GetAttribute("NavigatorTarget"))
    local sender = findPeer(localPlayer:GetAttribute("NavigatorInvite"))
    if sender then ui:setOpen(false) end
    ui:social(peers, other and other.DisplayName, sender and sender.DisplayName, role)
end

local function toggle()
    ui.crewOpen = false
    ui:setOpen(not ui.open)
    gamepadAxis = nil
    refreshSocial()
    refresh()
end

local function selectAxis(choice)
    axis = choice
    refresh()
end

ui = Hud.new(localPlayer, {
    toggle = toggle,
    reset = function() sendSocial("Reset") end,
    axis = selectAxis,
    turn = turn,
    preview = function(sign)
        previewSign = sign
        refresh()
    end,
    view = rotateView,
    motion = function()
        reduced = not reduced
        if reduced then change = nil end
        refresh()
    end,
    crew = function()
        ui.crewOpen = not ui.crewOpen
        if ui.crewOpen then ui:setOpen(false) end
        refreshSocial()
    end,
    watch = function(id) sendSocial("Watch", id) end,
    request = function(id) sendSocial("Request", id) end,
    accept = function() sendSocial("Accept", localPlayer:GetAttribute("NavigatorInvite")) end,
    decline = function() sendSocial("Decline") end,
    stop = function() sendSocial("Stop") end,
})

local function readCharacter()
    local id, nextRevision, nextView
    if character then id, nextRevision, nextView = Orientation.decode(character:GetAttribute("NavigatorState")) end
    if id and id ~= frameId then
        if displayedFrame and not reduced then change = { from = displayedFrame, time = os.clock() } end
    end
    if id and (id ~= frameId or nextView ~= view) then
        pauseInputUntil = os.clock() + (reduced and 0 or 0.20)
    end
    frameId, revision, view = id or Orientation.home, nextRevision, nextView or 0
    allowed = character ~= nil and character:GetAttribute("NavigatorCanTurn") == true
    refresh()
end

local function disconnect(connections)
    for _, connection in connections do connection:Disconnect() end
    table.clear(connections)
end

local function connect(signal, callback)
    table.insert(lifetime, signal:Connect(callback))
end

local function bindCharacter(nextCharacter)
    disconnect(characterConnections)
    character = nextCharacter
    if character then
        for _, name in { "NavigatorState", "NavigatorCanTurn" } do
            table.insert(characterConnections, character:GetAttributeChangedSignal(name):Connect(readCharacter))
        end
    end
    displayedFrame, displayedAngle, displayedPosition, change = nil, nil, nil, nil
    readCharacter()
end

local function readActor()
    epoch = localPlayer:GetAttribute("NavigatorEpoch")
    role = localPlayer:GetAttribute("NavigatorRole") or ""
    local peer = findPeer(localPlayer:GetAttribute("NavigatorTarget"))
    local nextSubject = ((role == "Watch" or role == "Driver") and peer) or localPlayer
    if nextSubject ~= subject then
        disconnect(subjectConnections)
        subject = nextSubject
        table.insert(subjectConnections, subject.CharacterAdded:Connect(bindCharacter))
        table.insert(subjectConnections, subject.CharacterRemoving:Connect(function(leaving)
            if leaving == character then bindCharacter(nil) end
        end))
        bindCharacter(subject.Character)
    end
    refreshSocial()
    refresh()
end

for _, property in { "NavigatorEpoch", "NavigatorRole", "NavigatorTarget", "NavigatorInvite" } do
    connect(localPlayer:GetAttributeChangedSignal(property), readActor)
end
connect(Players.PlayerAdded, readActor)
connect(Players.PlayerRemoving, function() task.defer(readActor) end)
readActor()

task.spawn(function()
    local playerModule = localPlayer.PlayerScripts:WaitForChild("PlayerModule", 10)
    if not playerModule then return end
    local ok, result = pcall(function() return require(playerModule):GetControls() end)
    if ok then controls = result end
end)

local keys = Enum.KeyCode
local pickerAction = "NavigatorSelectAxis"
ContextActions:BindActionAtPriority(pickerAction, function(_, state, input)
    if not gamepadAxis or not ui.open or GuiService.MenuIsOpen or Input:GetFocusedTextBox() then
        return Enum.ContextActionResult.Pass
    end
    if state == Enum.UserInputState.Begin then
        if input.KeyCode == keys.ButtonA then
            selectAxis(Orientation.axisNames[gamepadAxis])
        elseif input.KeyCode == keys.ButtonB then
            toggle()
            GuiService.SelectedObject = nil
        else
            local delta = input.KeyCode == keys.DPadRight and 1 or -1
            gamepadAxis = (gamepadAxis - 1 + delta) % #Orientation.axisNames + 1
            GuiService.SelectedObject = ui.axes[Orientation.axisNames[gamepadAxis]]
        end
    end
    return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.High.Value + 1, keys.DPadLeft, keys.DPadRight, keys.ButtonA, keys.ButtonB)

connect(Input.InputBegan, function(input, processed)
    if GuiService.MenuIsOpen or Input:GetFocusedTextBox() then return end
    local key = input.KeyCode
    if key == keys.Space or (key == keys.ButtonA and not GuiService.SelectedObject) then
        jump()
        return
    end
    if key == keys.ButtonB and (ui.open or ui.crewOpen) then
        if gamepadAxis then return end
        ui:setOpen(false)
        ui.crewOpen = false
        GuiService.SelectedObject = nil
        refreshSocial()
        return
    end
    if processed then return end
    if key == keys.Q or key == keys.ButtonL1 then
        rotateView(-1)
    elseif key == keys.E or key == keys.ButtonR1 then
        rotateView(1)
    elseif key == keys.R or key == keys.ButtonL2 then
        turn(1)
    elseif key == keys.F or key == keys.ButtonR2 then
        turn(-1)
    elseif key == keys.X or key == keys.Y or key == keys.Z then
        selectAxis(key.Name)
    elseif key == keys.ButtonY then
        toggle()
        gamepadAxis = ui.open and table.find(Orientation.axisNames, axis) or nil
        GuiService.SelectedObject = ui.open and ui.axes[axis] or nil
    end
end)
connect(Input.JumpRequest, function()
    if Input.PreferredInput == Enum.PreferredInput.Touch then jump() end
end)

local lastInput, lastEpoch, lastRevision = Vector2.zero, nil, nil
local tickAt, sendAt = 0, 0
connect(RunService.Heartbeat, function()
    local now = os.clock()
    if now < tickAt then return end
    tickAt = now + 0.045
    if not epoch or revision == nil or role == "Owner" or role == "Watch" then
        lastEpoch, lastRevision = nil, nil
        return
    end
    if epoch ~= lastEpoch or revision ~= lastRevision then
        lastInput, lastEpoch, lastRevision = Vector2.zero, epoch, revision
    end
    local vector = Vector2.zero
    if controls and retainedInput() and now >= pauseInputUntil then
        local movement = controls:GetMoveVector()
        vector = Vector2.new(movement.X, -movement.Z)
        if vector.Magnitude > 1 then vector = vector.Unit end
        if vector.Magnitude < 0.07 then vector = Vector2.zero end
    end
    if (vector - lastInput).Magnitude <= 0.015 and (vector == Vector2.zero or now < sendAt) then return end
    lastInput, sendAt = vector, now + 0.13
    remote:FireServer("Move", epoch, revision, vector.X, vector.Y)
end)

RunService:BindToRenderStep("GravityNavigatorCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    if not root or not camera then return end
    local targetFrame = Orientation.frames[frameId].pose
    local targetAngle = CameraProfile.angle(Rig.view, view)
    if change and not reduced then
        local t = math.clamp((os.clock() - change.time) / 0.22, 0, 1)
        displayedFrame = change.from:Lerp(targetFrame, t * t * (3 - 2 * t))
        if t == 1 then change = nil end
    else
        displayedFrame = targetFrame
    end
    if not displayedAngle or reduced then displayedAngle = targetAngle end
    local delta = (targetAngle - displayedAngle + math.pi) % (2 * math.pi) - math.pi
    displayedAngle += delta * (reduced and 1 or 1 - math.exp(-dt * 15))
    displayedPosition = not displayedPosition and root.Position
        or displayedPosition:Lerp(root.Position, reduced and 1 or 1 - math.exp(-dt * 16))
    local pose, aim = Rig.camera(displayedPosition, displayedFrame, displayedAngle)
    if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end
    camera.CFrame, camera.Focus = pose, CFrame.new(aim)
    camera.FieldOfView = CameraProfile.fov(Rig.view, camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1))
end)

script.Destroying:Once(function()
    disconnect(lifetime)
    disconnect(subjectConnections)
    disconnect(characterConnections)
    ContextActions:UnbindAction(pickerAction)
    RunService:UnbindFromRenderStep("GravityNavigatorCamera")
    ui.gui:Destroy()
end)
