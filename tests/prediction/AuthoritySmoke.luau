-- Run from the client Command Bar in a fresh Authority Lab playtest.
local Smoke = {}

function Smoke.run()
    local player = game:GetService("Players").LocalPlayer
    local run = game:GetService("RunService")
    local input = game:GetService("UserInputService"):CreateVirtualInput()
    local shift = require(game.ReplicatedStorage.ParallaxGravityShift)
    local root = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
    local function await(test, label)
        local deadline = os.clock() + 3
        repeat
            if test() then return end
            task.wait()
        until os.clock() > deadline
        error(label)
    end
    local function press(code, duration)
        input:SendKey(true, code, false)
        task.wait(duration)
        input:SendKey(false, code, false)
    end
    await(function() return root:GetAttribute("LabSupported") end, "Land on the lab floor")
    assert(run:GetPredictionStatus(root) == Enum.PredictionStatus.Predicted, "Lab avatar is not predicted")
    for _, route in {
        {Enum.KeyCode.R, {"Wall", "Ceiling", "LeftWall", "Ground"}},
        {Enum.KeyCode.F, {"LeftWall", "Ceiling", "Wall", "Ground"}},
    } do
        for _, orientation in route[2] do
            press(route[1], 0.07)
            await(function()
                return root:GetAttribute("LabGravity") == orientation and root:GetAttribute("LabSupported")
            end, "Acquire support in " .. orientation)
            local z = root.Position.Z
            press(Enum.KeyCode.W, 0.30)
            await(function() return root.Position.Z < z - 2 end, "Move on " .. orientation)
            task.wait(0.20)
            press(Enum.KeyCode.Space, 0.07)
            local up = shift.up(orientation)
            await(function() return root.AssemblyLinearVelocity:Dot(up) > 3 end, "Jump on " .. orientation)
            await(function() return root:GetAttribute("LabSupported") end, "Land on " .. orientation)
        end
    end
    return "Both gravity cycles, walking and local-up jumps passed"
end

return Smoke
