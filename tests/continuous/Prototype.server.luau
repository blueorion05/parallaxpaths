local Run = game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId == 0, "Isolated local prototype only")
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local O = require(game.ReplicatedStorage.Continuous.Orientation)
local Physics = require(script.Parent.Continuous.Physics)
local Session = require(script.Parent.Continuous.Session)
local remote = Instance.new("RemoteEvent")
remote.Name, remote.Parent = "SphereProtocol", game.ReplicatedStorage.Continuous
local room = Instance.new("Folder")
room.Name, room.Parent = "ContinuousChamber", workspace
local function platform(name, size, cf)
    local p=Instance.new("Part")
    p.Name,p.Size,p.CFrame,p.Anchored = name,size,cf,true
    p.Color,p.Material = Color3.fromRGB(205,188,151),Enum.Material.Limestone
    p.Parent=room
    return p
end
platform("Floor",Vector3.new(80,2,80),CFrame.new(0,-1,0))
platform("Ceiling",Vector3.new(80,2,80),CFrame.new(0,39,0))
platform("East",Vector3.new(2,40,80),CFrame.new(39,19,0))
platform("West",Vector3.new(2,40,80),CFrame.new(-39,19,0))
platform("North",Vector3.new(80,40,2),CFrame.new(0,19,-39))
platform("South",Vector3.new(80,40,2),CFrame.new(0,19,39))
platform("Slope",Vector3.new(18,2,20),CFrame.new(20,6,0)*CFrame.fromAxisAngle(Vector3.zAxis,math.rad(35)))
local spawn=Instance.new("SpawnLocation")
spawn.Position,spawn.Anchored,spawn.Transparency,spawn.CanCollide=Vector3.new(0,1,0),true,1,false
spawn.Parent=room
local states={}
local function status(player,s,reason)
    remote:FireClient(player,{epoch=s.protocol.epoch,sequence=s.protocol.sequence,frame=s.protocol.frame,
        holding=s.physics.holding==true,reason=reason,air=s.physics.airRemaining})
end
local function cleanup(player)
    local s=states[player]
    if s then states[player]=nil; s.physics:destroy() end
end
local function added(player)
    player.CharacterAdded:Connect(function(character)
        cleanup(player)
        local root=character:WaitForChild("HumanoidRootPart")
        character:WaitForChild("Humanoid")
        if player.Character~=character then return end
        while not root:IsDescendantOf(workspace) do task.wait() end
        local s={physics=Physics.new(character),protocol=Session.new(Http:GenerateGUID(false),os.clock()),
            move=Vector2.zero,moveAt=0,sendAt=0}
        states[player]=s
        character:FindFirstChildOfClass("Humanoid").Died:Once(function() cleanup(player) end)
        status(player,s,"ready")
    end)
    player.CharacterRemoving:Connect(function() cleanup(player) end)
end
Players.PlayerAdded:Connect(added)
for _,player in Players:GetPlayers() do added(player) end
Players.PlayerRemoving:Connect(cleanup)
remote.OnServerEvent:Connect(function(player,m)
    local s=states[player]
    if not s or type(m)~="table" then return end
    local now=os.clock()
    -- Invalid state transitions must not mutate protocol orientation.
    if m.action~="Begin" and m.action~="Update" and m.action~="End" and m.action~="Move" then return end
    if m.action=="Move" or m.action=="Begin" then
        if not O.valid(m.frame) or O.angle(m.frame,s.protocol.frame)>1e-4 then return end
    elseif not s.physics.holding then status(player,s,"not holding"); return end
    if not s.protocol:accept(m,now) then status(player,s,"rejected"); return end
    if m.action=="Begin" then
        s.move,s.jump=Vector2.zero,false
        s.physics:begin(now)
    elseif m.action=="Update" then s.physics.lastPacket=now
    elseif m.action=="End" then s.physics:finish(s.protocol.frame,now)
    elseif not s.physics.holding and typeof(m.move)=="Vector2" then
        if m.move.X==m.move.X and m.move.Y==m.move.Y and m.move.Magnitude<=1.001 then
            s.move,s.moveAt,s.jump=m.move,now,m.jump==true
        end
    end
    status(player,s)
end)
Run.PreSimulation:Connect(function(dt)
    local now=os.clock()
    for player,s in states do
        local root=s.physics.base.root
        if not root.Parent then cleanup(player); continue end
        if root:GetNetworkOwner() then root:SetNetworkOwner(nil) end
        local move=if now-s.moveAt<0.25 then O.direction(s.protocol.frame,s.move) else Vector3.zero
        s.physics:step(dt,move,s.jump,now)
        s.jump=false
        if s.physics.expired then
            s.physics.expired=nil
            s.protocol.frame=s.physics.target
            status(player,s,"hold expired")
        end
        root:SetAttribute("ContinuousUp",s.physics.base.up)
        root:SetAttribute("ContinuousHolding",s.physics.holding==true)
        if (root.Position-Vector3.new(0,18,0)).Magnitude>160 then
            cleanup(player)
            task.spawn(function() player:LoadCharacterAsync() end)
        elseif now-s.sendAt>0.1 then s.sendAt=now; status(player,s) end
    end
end)
workspace:SetAttribute("ContinuousPrototypeReady",true)
