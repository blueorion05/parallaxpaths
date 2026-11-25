-- Run from the client Command Bar in a local Studio fixture.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Benchmark = {}

function Benchmark.run(rounds, reset, output, network)
    local player = game:GetService("Players").LocalPlayer
    local input = UserInputService:CreateVirtualInput()
    local wasPressed
    local captured
    local connection = UserInputService.InputBegan:Connect(function(event)
        if event.KeyCode == Enum.KeyCode.W then captured = os.clock() end
    end)
    local function key(code, down)
        input:SendKey(down, code, false)
    end
    local function sample(duration, fn)
        local start = os.clock()
        repeat
            local dt = RunService.RenderStepped:Wait()
            fn(os.clock() - start, dt)
        until os.clock() - start >= duration
    end
    local function measure(row, keyName, condition, elapsed)
        if condition and row[keyName] == nil then row[keyName] = elapsed end
    end
    local ok, issue = pcall(function()
        for i = 1, rounds do
            -- Alternating mode order limits drift between A and B.
            local root, axis, mode = reset(i)
            task.wait(network and 0.60 or 0.43)
            local renderPosition = root:GetRenderCFrame().Position
            local physicsPosition = root.CFrame.Position
            local cameraPosition = workspace.CurrentCamera.Focus.Position
            local row = { mode = mode, initialSpeed = root.AssemblyLinearVelocity:Dot(axis) }
            output[i] = row
            captured = nil
            local dispatched = os.clock()
            key(Enum.KeyCode.W, true)
            wasPressed = Enum.KeyCode.W
            sample(0.65, function(_, dt)
                local elapsed = os.clock() - (captured or dispatched)
                local renderDistance = (root:GetRenderCFrame().Position - renderPosition):Dot(axis)
                local physicsDistance = (root.CFrame.Position - physicsPosition):Dot(axis)
                local velocity = root.AssemblyLinearVelocity:Dot(axis)
                local focus = (workspace.CurrentCamera.Focus.Position - cameraPosition):Dot(axis)
                row.frameMax = math.max(row.frameMax or 0, dt)
                measure(row, "velocity", velocity >= 0.35, elapsed)
                measure(row, "transform02", physicsDistance >= 0.02, elapsed)
                measure(row, "transform18", physicsDistance >= 0.18, elapsed)
                measure(row, "render02", renderDistance >= 0.02, elapsed)
                measure(row, "render18", renderDistance >= 0.18, elapsed)
                measure(row, "camera", focus >= 0.02, elapsed)
                measure(row, "speed90", velocity >= 14.4, elapsed)
            end)
            local reversed = os.clock()
            key(Enum.KeyCode.W, false)
            key(Enum.KeyCode.S, true)
            wasPressed = Enum.KeyCode.S
            sample(0.50, function()
                local velocity = root.AssemblyLinearVelocity:Dot(axis)
                measure(row, "reverse", velocity <= -1, os.clock() - reversed)
            end)
            key(Enum.KeyCode.S, false)
            wasPressed = nil
            local released = os.clock()
            local releaseSpeed = root.AssemblyLinearVelocity:Dot(axis)
            sample(0.55, function()
                local velocity = root.AssemblyLinearVelocity:Dot(axis)
                measure(row, "slowing", velocity >= releaseSpeed + 0.5, os.clock() - released)
                measure(row, "stop", math.abs(velocity) <= 1, os.clock() - released)
            end)
            local proxy = player.PlayerScripts:FindFirstChild("ParallaxInputTraceSnapshot")
            row.captured = captured ~= nil
            if proxy and captured then
                for _, event in proxy:Invoke() do
                    if event.time < captured or event.time >= reversed then continue end
                    measure(row, "dispatch", event.name == "move.send", event.time - captured)
                    measure(row, "animation", event.name == "animation.play"
                        and (event.detail == "walk" or event.detail == "run"), event.time - captured)
                end
            end
        end
    end)
    if wasPressed then key(wasPressed, false) end
    connection:Disconnect()
    if not ok then error(issue) end
end

return Benchmark
