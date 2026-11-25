-- Execute in the lab's Edit DataModel. Read NavigatorMultiplayerResult afterwards.
local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning() and game.PlaceId == 0)
assert(workspace:FindFirstChild("NavigatorChamber") and not game.ServerStorage:FindFirstChild("ParallaxStages"))

local clientSource = [=[
local players = game:GetService("Players")
local player = players.LocalPlayer
local r = game.ReplicatedStorage
local o = require(r.NavigatorOrientation)
local f = r:WaitForChild("NavigatorMultiplayerFixture")
local intent = r:WaitForChild("NavigatorIntent")
local function packet(kind, token, a, b, c)
    intent:FireServer(kind, token or player:GetAttribute("NavigatorEpoch"), a, b, c)
end
local function state(character)
    return o.decode(character:GetAttribute("NavigatorState"))
end
local function press(key)
    local input = game.UserInputService:CreateVirtualInput()
    input:SendKey(true, key, false)
    task.wait(0.07)
    input:SendKey(false, key, false)
end
f.OnClientInvoke = function(kind, a, b, c, d)
    if kind == "Press" then
        for _, key in a do press(Enum.KeyCode[key]) end
        task.wait(0.36)
    elseif kind == "Walk" then
        task.spawn(function()
            local _, revision = state(player.Character)
            for _ = 1, 24 do
                packet("Move", nil, revision, 0, a)
                task.wait(0.067)
            end
            packet("Move", nil, revision, 0, 0)
        end)
    elseif kind == "Observe" then
        local target = players:GetPlayerByUserId(a)
        local character = target.Character
        local tracks = character.Humanoid.Animator:GetPlayingAnimationTracks()
        return { focus = workspace.CurrentCamera.Focus.Position, frame = state(player.Character),
            locomotion = character:GetAttribute("ParallaxGravityAnimation"),
            tracks = #tracks, subject = character.HumanoidRootPart.Position }
    else
        packet(kind, d, a, b, c)
        task.wait(0.36)
    end
end

local pack = player:WaitForChild("PlayerGui")
pack:WaitForChild("GravityNavigator", 12)
local deadline = os.clock() + 10
repeat task.wait() until player:GetAttribute("NavigatorEpoch") or os.clock() > deadline
f:InvokeServer("Ready")
]=]

local serverSource = [=[
local test = game:GetService("StudioTestService")
local players = game:GetService("Players")
local r = game.ReplicatedStorage
local o = require(r.NavigatorOrientation)
local f = r.NavigatorMultiplayerFixture
local ready = {}
f.OnServerInvoke = function(player, name)
    if name == "Ready" then ready[player] = true end
end
local ended = false
task.delay(125, function() if not ended then test:EndTest({ error = "Studio test timeout" }) end end)

local function waitFor(predicate, message, seconds)
    local untilTime = os.clock() + (seconds or 7)
    repeat
        if predicate() then return end
        task.wait(0.06)
    until os.clock() > untilTime
    error(message)
end
local function state(player)
    return o.decode(player.Character:GetAttribute("NavigatorState"))
end
local function role(player)
    return player:GetAttribute("NavigatorRole")
end
local function act(player, kind, a, b, c, token)
    return f:InvokeClient(player, kind, a, b, c, token)
end
local function root(player) return player.Character.HumanoidRootPart end
local function rotate(player, target, axis, sign, token)
    local old, serial = state(target)
    act(player, "Shift", serial, axis, sign, token)
    assert(state(target) == o.rotate(old, axis, sign), "Expected shift did not commit")
end

local ok, output = pcall(function()
    local a, b
    waitFor(function()
        local all = players:GetPlayers()
        a, b = all[1], all[2]
        return a and b and ready[a] and ready[b]
    end, "Two clients were not ready", 70)
    local g = workspace.Gravity
    assert(state(a) == o.home and state(b) == o.home)
    local group = root(a).CollisionGroup
    assert(group == root(b).CollisionGroup
        and not game:GetService("PhysicsService"):CollisionGroupsAreCollidable(group, group))
    rotate(a, a, "X", 1)
    rotate(a, a, "X", 1)
    waitFor(function() return root(a).Position.Y > 24 and root(a).CFrame.UpVector.Y < -0.96 end,
        "Player A did not land on the ceiling")
    assert(root(b).Position.Y < -24 and root(b).CFrame.UpVector.Y > 0.96 and state(b) == o.home)
    assert(root(a):GetNetworkOwner() == nil and root(b):GetNetworkOwner() == nil and workspace.Gravity == g)
    assert(not a:FindFirstChild("leaderstats") and not b:FindFirstChild("leaderstats"))

    act(b, "Accept", a.UserId)
    assert(role(a) == "" and role(b) == "" and not root(b).Anchored)
    local before = state(a)
    act(b, "Shift", select(2, state(a)), "Z", 1, a:GetAttribute("NavigatorEpoch"))
    assert(state(a) == before and state(b) == o.home)
    act(a, "Request", b.UserId)
    assert(b:GetAttribute("NavigatorInvite") == a.UserId and role(a) == "")
    act(b, "Accept", a.UserId)
    assert(role(a) == "Owner" and role(b) == "Driver" and root(b).Anchored)
    local oldToken = b:GetAttribute("NavigatorEpoch")
    local destination = o.rotate(before, "X", 1)
    local helperInput = pcall(act, b, "Press", { "X", "R" })
    helperInput = helperInput and state(a) == destination
    if not helperInput then
        assert(state(a) == before, "The helper selected the wrong axis")
        rotate(b, a, "X", 1)
    end
    assert(state(b) == o.home)
    act(b, "Stop")
    assert(role(a) == "" and role(b) == "" and not root(b).Anchored and state(b) == o.home)

    act(a, "Request", b.UserId)
    act(b, "Accept", a.UserId)
    assert(role(b) == "Driver")
    local current, serial = state(a)
    act(b, "Shift", serial, "Y", 1, oldToken)
    assert(state(a) == current, "A stale Drive token reached the next session")
    act(a, "Stop")
    assert(role(a) == "" and role(b) == "")

    waitFor(function() return root(a).Position.Z > 24 and root(a).CFrame.UpVector.Z < -0.96 end,
        "The driven avatar did not land on the south wall")
    act(b, "Watch", a.UserId)
    assert(role(b) == "Watch" and state(b) == o.home)
    local observer = act(b, "Observe", a.UserId)
    local position = root(a).Position
    local direction = position:Dot(o.frames[state(a)].forward) > 0 and -1 or 1
    act(a, "Walk", direction)
    waitFor(function() return (root(a).Position - position).Magnitude > 3 end, "Watched player did not move")
    task.wait(0.28)
    local moving = act(b, "Observe", a.UserId)
    local trackState = moving.locomotion and moving.locomotion:match("^%a+")
    local trackCount = moving.tracks
    -- Studio may throttle the nonfocused client. Let its replica and camera
    -- catch up independently of the server's movement observation.
    for _ = 1, 9 do
        if (moving.subject - observer.subject).Magnitude > 1
            and (moving.focus - observer.focus).Magnitude > 0.75 then break end
        task.wait(0.26)
        moving = act(b, "Observe", a.UserId)
    end
    local subjectTravel = (moving.subject - observer.subject).Magnitude
    local focusTravel = (moving.focus - observer.focus).Magnitude
    local serverTravel = (root(a).Position - position).Magnitude
    act(b, "Stop")
    assert(role(b) == "" and state(b) == o.home and workspace.Gravity == g)
    return { independent = true, ceilingAndFloor = true, passThrough = true, consent = true,
        helperVirtualInput = helperInput, staleSessionRejected = true, watch = true,
        watchFollowed = subjectTravel > 1 and focusTravel > 0.75, subjectTravel = subjectTravel,
        watchTravel = focusTravel, serverTravel = serverTravel,
        observerAnimation = trackState or "unavailable", observerTracks = trackCount }
end)
ended = true
test:EndTest(ok and output or { error = tostring(output) })
]=]

local shared = game:GetService("ReplicatedStorage")
assert(not shared:FindFirstChild("NavigatorMultiplayerFixture"))
local remote = Instance.new("RemoteFunction")
remote.Name, remote.Parent = "NavigatorMultiplayerFixture", shared
local function fixture(class, name, parent, source)
    local script = Instance.new(class)
    script.Name, script.Source, script.Parent = name, source, parent
    return script
end
local c = fixture("LocalScript", "NavigatorMultiplayerClient", game.StarterPlayer.StarterPlayerScripts, clientSource)
local s = fixture("Script", "NavigatorMultiplayerServer", game.ServerScriptService, serverSource)
workspace:SetAttribute("NavigatorMultiplayerResult", "Running")
task.spawn(function()
    local ok, result = pcall(function()
        return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, "Navigator Lab")
    end)
    c:Destroy()
    s:Destroy()
    remote:Destroy()
    workspace:SetAttribute("NavigatorMultiplayerResult", game.HttpService:JSONEncode(ok and result or { error = tostring(result) }))
end)
return "Navigator two-client test started"
