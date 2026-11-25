local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Simulation = require(ReplicatedStorage.AuthoritySimulation)
local Shift = require(ReplicatedStorage.ParallaxGravityShift)
local Controller = require(script.Parent.GravityController)
local Animation = require(script.Parent.GravityAnimation)
local AuthorityAnimation = require(script.Parent.AuthorityAnimation)

assert(RunService:IsStudio() and game.PlaceId == 0, "Run only in a local Studio place")
assert(workspace.AuthorityMode == Enum.AuthorityMode.Server, "Enable Workspace.AuthorityMode.Server in the isolated lab")
Players.CharacterAutoLoads = false
PhysicsService:RegisterCollisionGroup("Phase12Avatars")
PhysicsService:CollisionGroupSetCollidable("Phase12Avatars", "Phase12Avatars", false)
local chamber = Instance.new("Model")
chamber.Name = "AuthorityLabChamber"
chamber.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local function surface(name, center, size)
    local part = Instance.new("Part")
    part.Name, part.Position, part.Size = name, center, size
    part.Anchored = true
    part.Parent = chamber
end
surface("Floor", Vector3.new(0, -1, 0), Vector3.new(28, 2, 100))
surface("East", Vector3.new(13, 9, 0), Vector3.new(2, 20, 100))
surface("West", Vector3.new(-13, 9, 0), Vector3.new(2, 20, 100))
surface("Ceiling", Vector3.new(0, 19, 0), Vector3.new(28, 2, 100))
chamber.Parent = workspace

local active = {}
local shiftsLocked = ServerStorage:GetAttribute("LabRejectShift") == true
ServerStorage:GetAttributeChangedSignal("LabRejectShift"):Connect(function()
    shiftsLocked = ServerStorage:GetAttribute("LabRejectShift") == true
end)
local function rejectShifts()
    -- Lab probe for rollback, controlled from the server Command Bar.
    return shiftsLocked
end
local function add(player)
    local context = Instance.new("InputContext")
    context.Name = "Phase12Inputs"
    context.Priority = 100
    context.Sink = true
    for _, definition in Simulation.keys do
        local action = Instance.new("InputAction")
        action.Name = definition[1]
        action.Type = Enum.InputActionType.Bool
        local binding = Instance.new("InputBinding")
        binding.KeyCode = definition[2]
        binding.Parent = action
        action.Parent = context
    end
    context.Parent = player

    player.CharacterAdded:Connect(function(character)
        local root = character:WaitForChild("HumanoidRootPart")
        local humanoid = character:WaitForChild("Humanoid")
        character:PivotTo(CFrame.new((player.UserId % 4) - 2, 6, 0))
        for _, part in character:GetDescendants() do
            if part:IsA("BasePart") then part.CollisionGroup = "Phase12Avatars" end
        end
        character.DescendantAdded:Connect(function(part)
            if part:IsA("BasePart") then part.CollisionGroup = "Phase12Avatars" end
        end)
        local controller = Controller.new(character, humanoid, root)
        local animation = Animation.new(character)
        task.spawn(AuthorityAnimation.attach, character, humanoid)
        local connection = Simulation.bind(root, context, chamber, controller.attachment, controller.body, rejectShifts)
        active[player] = { root = root, animation = animation, connection = connection }
        root:SetAttribute("LabReady", true)
    end)
    player.CharacterRemoving:Connect(function()
        local state = active[player]
        if state then
            state.connection:Disconnect()
            active[player] = nil
        end
    end)
    player:LoadCharacterAsync()
end
Players.PlayerAdded:Connect(add)
for _, player in Players:GetPlayers() do task.spawn(add, player) end

RunService.PostSimulation:Connect(function()
    for player, state in active do
        local root = state.root
        if not root.Parent then continue end
        local up = Shift.up(root:GetAttribute("LabGravity") or "Ground")
        local velocity = root.AssemblyLinearVelocity
        local supported = root:GetAttribute("LabSupported") == true
        local launchTime = root:GetAttribute("LabLaunchTime")
        local launched = launchTime ~= nil and launchTime ~= state.lastLaunch
        state.lastLaunch = launchTime
        state.animation:update(os.clock(), velocity, up, supported, launched)
        if not state.respawning and root.Position.Magnitude > 70 then
            state.respawning = true
            task.defer(function() if player.Parent then player:LoadCharacterAsync() end end)
        end
    end
end)
