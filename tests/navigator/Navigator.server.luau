local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local shared = game:GetService("ReplicatedStorage")
assert(RunService:IsStudio() and game.PlaceId == 0 and workspace:FindFirstChild("NavigatorChamber"),
    "Run the Navigator in its installed local lab")
assert(workspace.AuthorityMode == Enum.AuthorityMode.Automatic)

local Orientation = require(shared.NavigatorOrientation)
local Camera = require(shared.NavigatorCameraProfile)
local Rig = require(shared.NavigatorRig)
local Controller = require(script.Parent.NavigatorGravityController)
local Animation = require(script.Parent.NavigatorGravityAnimation)
local group = "NavigatorAvatars"
local shiftCooldown, moveTimeout, jumpBuffer = 0.30, 0.25, 0.12

if not PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:RegisterCollisionGroup(group) end
PhysicsService:CollisionGroupSetCollidable(group, group, false)
Players.CharacterAutoLoads = false

local intent = Instance.new("RemoteEvent")
intent.Name, intent.Parent = "NavigatorIntent", shared
local states, sessions, invites, watchers, loading = {}, {}, {}, {}, {}
local nextEpoch = 0

local function issueEpoch(data, role, target)
    nextEpoch += 1
    data.epoch, data.lastPacket, data.lastSocial = nextEpoch, -math.huge, -math.huge
    data.player:SetAttribute("NavigatorRole", role)
    data.player:SetAttribute("NavigatorTarget", target and target.UserId or nil)
    data.player:SetAttribute("NavigatorEpoch", data.epoch)
end

local function publish(data)
    data.character:SetAttribute("NavigatorState", Orientation.encode(data.frame, data.revision, data.view))
end

local function ready(data)
    return data and data.player.Character == data.character and data.root:IsDescendantOf(workspace)
        and data.humanoid.Health > 0 and not loading[data.player]
end

local function clearMotion(data)
    data.input, data.lastInput = Vector2.zero, -math.huge
    data.jumpUntil = nil
end

local function endDrive(player)
    local session = sessions[player]
    if not session then return end
    local owner, driver = session.owner, session.driver
    sessions[owner.player], sessions[driver.player] = nil, nil
    clearMotion(owner)
    clearMotion(driver)
    if driver.root.Parent then
        driver.root.Anchored = session.wasAnchored
        if not driver.root.Anchored then driver.root:SetNetworkOwner(nil) end
    end
    issueEpoch(owner, "", nil)
    issueEpoch(driver, "", nil)
end

local function endWatch(player)
    if not watchers[player] then return end
    watchers[player] = nil
    if states[player] then issueEpoch(states[player], "", nil) end
end

local function clearInvite(player)
    invites[player] = nil
    player:SetAttribute("NavigatorInvite", nil)
end

local function detach(player)
    local data = states[player]
    if not data then return end
    endDrive(player)
    endWatch(player)
    for watcher, subject in watchers do
        if subject == player then endWatch(watcher) end
    end
    clearInvite(player)
    for driver, invite in invites do
        if invite.owner == data then clearInvite(driver) end
    end
    states[player] = nil
    player:SetAttribute("NavigatorEpoch", nil)
    data.groupConnection:Disconnect()
    data.animation:destroy()
    data.controller:destroy()
end

local function respawn(player)
    if loading[player] or player.Parent ~= Players then return end
    loading[player] = true
    detach(player)
    task.spawn(function()
        local ok, problem = pcall(player.LoadCharacterAsync, player)
        if not ok and player.Parent == Players then warn("Navigator character load failed", problem) end
        loading[player] = nil
    end)
end

local function setAvatarGroup(instance)
    if instance:IsA("BasePart") then instance.CollisionGroup = group end
end

local function mount(player, character)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not root or not humanoid or player.Character ~= character then return end
    local deadline = os.clock() + 5
    while not root:IsDescendantOf(workspace) and player.Character == character and os.clock() < deadline do
        task.wait()
    end
    if player.Character ~= character or not root:IsDescendantOf(workspace) then return end
    detach(player)
    local ordinal = table.find(Players:GetPlayers(), player) or 1
    root.Anchored = true
    character:PivotTo(CFrame.new(((ordinal - 1) % 5 - 2) * 3, -Rig.wall + 5, 3))
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    for _, descendant in character:GetDescendants() do setAvatarGroup(descendant) end
    local data = {
        player = player, character = character, root = root, humanoid = humanoid,
        groupConnection = character.DescendantAdded:Connect(setAvatarGroup),
        controller = Controller.new(character, humanoid, root),
        animation = Animation.new(character),
        frame = Orientation.home, view = 0, revision = 0,
        lastShift = -math.huge, lastJump = -math.huge,
    }
    states[player] = data
    clearMotion(data)
    root.Anchored = false
    root:SetNetworkOwner(nil)
    issueEpoch(data, "", nil)
    character:SetAttribute("NavigatorCanTurn", true)
    publish(data)
end

local function connectPlayer(player)
    player.CharacterAdded:Connect(function(character) mount(player, character) end)
    player.CharacterRemoving:Connect(function(character)
        if states[player] and states[player].character == character then detach(player) end
    end)
    if player.Character then task.spawn(mount, player, player.Character) else respawn(player) end
end
Players.PlayerAdded:Connect(connectPlayer)
Players.PlayerRemoving:Connect(detach)
for _, player in Players:GetPlayers() do connectPlayer(player) end

local function peer(actor, userId)
    if type(userId) ~= "number" or userId % 1 ~= 0 or math.abs(userId) >= 2 ^ 52 then return nil end
    local other = Players:GetPlayerByUserId(userId)
    local data = other and states[other]
    if other ~= actor.player and ready(data) then return data end
    return nil
end

local function social(kind, actor, userId, now)
    local player = actor.player
    if kind == "Stop" then
        endDrive(player)
        endWatch(player)
        clearInvite(player)
        return
    end
    if now - actor.lastSocial < 0.24 then return end
    actor.lastSocial = now
    if kind == "Decline" then clearInvite(player); return end
    local other = peer(actor, userId)
    if not other or sessions[other.player] or sessions[player] or watchers[player] then return end
    if kind == "Watch" then
        clearMotion(actor)
        watchers[player] = other.player
        issueEpoch(actor, "Watch", other.player)
    elseif kind == "Request" then
        if watchers[other.player] then return end
        local invite = { owner = actor, ownerEpoch = actor.epoch, driverEpoch = other.epoch, untilTime = now + 15 }
        invites[other.player] = invite
        other.player:SetAttribute("NavigatorInvite", player.UserId)
        task.delay(15, function()
            if invites[other.player] == invite then clearInvite(other.player) end
        end)
    elseif kind == "Accept" then
        local invite = invites[player]
        if not invite or invite.owner ~= other or now > invite.untilTime
            or invite.ownerEpoch ~= other.epoch or invite.driverEpoch ~= actor.epoch or watchers[other.player] then return end
        clearInvite(player)
        local session = { owner = other, driver = actor, wasAnchored = actor.root.Anchored, expires = now + 90 }
        sessions[other.player], sessions[player] = session, session
        clearMotion(other)
        clearMotion(actor)
        actor.root.AssemblyLinearVelocity = Vector3.zero
        actor.root.Anchored = true
        issueEpoch(other, "Owner", player)
        issueEpoch(actor, "Driver", other.player)
    end
end

local socialActions = table.freeze({ Stop = true, Decline = true, Watch = true, Request = true, Accept = true })
local function validComponent(value)
    return type(value) == "number" and value == value and math.abs(value) <= 1
end

local function withinRoom(position)
    return math.abs(position.X) <= Rig.recoverAt and math.abs(position.Y) <= Rig.recoverAt
        and math.abs(position.Z) <= Rig.recoverAt
end

intent.OnServerEvent:Connect(function(player, kind, epoch, a, b, c, ...)
    local actor = states[player]
    if not ready(actor) or epoch ~= actor.epoch or type(kind) ~= "string" or select("#", ...) > 0 then return end
    local now = os.clock()
    if socialActions[kind] and b == nil and c == nil then
        social(kind, actor, a, now)
        return
    end
    if kind == "Reset" and a == nil and b == nil and c == nil then
        if not sessions[player] then respawn(player) end
        return
    end

    local session = sessions[player]
    if watchers[player] or (session and session.owner == actor) then return end
    local target = session and session.owner or actor
    if not ready(target) or target.root.Anchored or a ~= target.revision or not withinRoom(target.root.Position) then return end
    if kind == "Move" then
        if not validComponent(b) or not validComponent(c) or now - actor.lastPacket < 0.039 then return end
        actor.lastPacket = now
        target.input, target.lastInput = Vector2.new(b, c), now
    elseif kind == "Jump" and b == nil and c == nil then
        if now - target.lastJump < 0.20 then return end
        target.lastJump, target.jumpUntil = now, now + jumpBuffer
    elseif kind == "View" and c == nil and (b == -1 or b == 1) then
        if now - (target.lastView or -math.huge) < 0.18 then return end
        target.lastView, target.view = now, (target.view + b) % 4
        target.revision += 1
        clearMotion(target)
        publish(target)
    elseif kind == "Shift" then
        local destination = Orientation.rotate(target.frame, b, c)
        if not destination or now - target.lastShift < shiftCooldown or not target.controller:canShift() then return end
        local frame = Orientation.frames[destination]
        local controller = target.controller
        if frame.up ~= controller.up then
            if not controller:shift(frame.up) then return end
        else
            -- Heading-only turns use the airborne budget but preserve all
            -- landing and jump state because down has not changed.
            controller.airShifts += 1
        end
        controller.facing = frame.forward
        target.frame, target.lastShift = destination, now
        target.revision += 1
        clearMotion(target)
        publish(target)
    end
end)

RunService.PreSimulation:Connect(function()
    local now = os.clock()
    for player, data in states do
        if data.humanoid.Health <= 0 or not withinRoom(data.root.Position) then
            respawn(player)
            continue
        end
        if not ready(data) then continue end
        local session = sessions[player]
        if session and now >= session.expires then endDrive(player) end
        if data.root.Anchored then continue end
        if data.root:GetNetworkOwner() then data.root:SetNetworkOwner(nil) end
        local keys = now - data.lastInput <= moveTimeout and data.input or Vector2.zero
        local frame = Orientation.frames[data.frame]
        local angle = Camera.angle(Rig.view, data.view)
        local direction = Orientation.movement(frame, angle, keys.X, keys.Y)
        local controller = data.controller
        if direction.Magnitude < 0.01 then controller.facing = frame.forward end
        local jump = data.jumpUntil and now <= data.jumpUntil
        local support, launched = controller:step(direction, jump, 16)
        if launched or (data.jumpUntil and now > data.jumpUntil) then data.jumpUntil = nil end
        local allowed = controller:canShift()
        if allowed ~= data.turnAllowed then
            data.turnAllowed = allowed
            data.character:SetAttribute("NavigatorCanTurn", allowed)
        end
        data.animation:update(now, data.root.AssemblyLinearVelocity, frame.up, support ~= nil, launched)
    end
end)
