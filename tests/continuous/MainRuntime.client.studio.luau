-- Execute on the Studio client in the production candidate, after mouse tests.
-- Uses real remotes/authority and the real avatar; respawn afterwards to reticket.
assert(game:GetService("RunService"):IsStudio())
local player = game.Players.LocalPlayer
local O = require(game.ReplicatedStorage.Continuous.Orientation)
local remotes = game.ReplicatedStorage.ParallaxRemotes
local snapshot
local connection = remotes.SphereState.OnClientEvent:Connect(function(value) snapshot = value end)
local results = {}
local function waitFor(name, predicate, timeout)
    local deadline = os.clock() + (timeout or 3)
    repeat if predicate() then return end; task.wait() until os.clock() > deadline
    error(name .. " timed out")
end
local sequence
local function packet(action, frame)
    sequence += 1
    remotes.Action:FireServer("Sphere", {action=action, epoch=snapshot.epoch, sequence=sequence, frame=frame})
    waitFor(action .. " acknowledgement", function() return snapshot.sequence >= sequence end, 1)
    assert(not snapshot.rejected, action .. " rejected")
end
local function rotate(target, cancel)
    task.wait(0.35)
    local from = snapshot.frame
    packet("Begin", from)
    assert(snapshot.holding, "Suspension was not authorized")
    for i=1,18 do
        task.wait(0.055)
        packet("Update", from:Lerp(target, i/18):Orthonormalize())
    end
    packet(if cancel then "Cancel" else "End", target)
    local expected = if cancel then from else target
    assert(O.angle(snapshot.frame, expected) < 0.001, "Release/cancel changed trusted frame")
    waitFor("physical reorientation", function()
        local root = player.Character.HumanoidRootPart
        return root:GetAttribute("ParallaxContinuousUp"):Dot(expected.UpVector) > 0.999
    end)
end
local function landing(name, frame)
    rotate(frame)
    local room = workspace.ParallaxRooms.SharedStage0
    waitFor(name .. " landing", function()
        local root = player.Character.HumanoidRootPart
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = {player.Character}
        params.CollisionGroup, params.RespectCanCollide = root.CollisionGroup, true
        local hit = workspace:Raycast(root.Position, -frame.UpVector*6, params)
        return hit and hit.Instance == room[name] and root.AssemblyLinearVelocity.Magnitude < 3
    end, 4)
    table.insert(results, "real avatar " .. name .. " gravity and landing")
end
local ok, issue = xpcall(function()
    waitFor("sphere state", function() return snapshot and snapshot.physical and snapshot.stage == 0 end)
    sequence = snapshot.sequence
    landing("Floor", CFrame.identity)
    landing("East", CFrame.Angles(0,0,math.pi/2))
    landing("Ceiling", CFrame.Angles(0,0,math.pi))
    local released = snapshot.frame
    rotate(CFrame.Angles(0,0,0.4), true)
    assert(O.angle(snapshot.frame, released) < 0.001)
    table.insert(results, "real authority cancellation retains released gravity")
    landing("Floor", CFrame.identity)
end, debug.traceback)
connection:Disconnect()
if not ok then error(issue) end
return results
