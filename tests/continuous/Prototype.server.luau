local Run = game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId == 0, "Isolated local prototype only")
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local O = require(game.ReplicatedStorage.Continuous.Orientation)
local Skins = require(game.ReplicatedStorage.Continuous.Skins)
local Physics = require(script.Parent.Continuous.Physics)
local Session = require(script.Parent.Continuous.Session)
local pilotId=workspace:GetAttribute("ContinuousPilotLevel")
local pilotLevel,pilotPuzzle,pilotRoom,pilotBridgeParts
local Camera,Optics
if pilotId then
    assert(pilotId==1 or pilotId==13,"Only the two isolated pilots are authorized here")
    Camera=require(game.ReplicatedStorage.Continuous.Camera)
    Optics=require(game.ReplicatedStorage.Continuous.Optics)
    for _,level in require(game.ReplicatedStorage.ParallaxLevelRegistry) do if level.id==pilotId then pilotLevel=level end end
    pilotRoom=game.ServerStorage.ParallaxStages[pilotLevel.template]:Clone()
    pilotRoom.Name,pilotRoom.Parent="ContinuousPilotRoom",workspace
    if pilotId==1 then
        local config=pilotLevel.opticalBridges[1]
        pilotPuzzle={pairs={},tolerance=config.tolerance}
        for _,pair in config.pairs do table.insert(pilotPuzzle.pairs,{pilotRoom:FindFirstChild(pair[1],true),pilotRoom:FindFirstChild(pair[2],true)}) end
        pilotBridgeParts={}
        local service=game:GetService("PhysicsService")
        for _,name in {"ContinuousSolid","ContinuousOpen","ContinuousClosed"} do
            if not service:IsCollisionGroupRegistered(name) then service:RegisterCollisionGroup(name) end
        end
        for _,a in {"ContinuousOpen","ContinuousClosed"} do
            for _,b in {"ContinuousOpen","ContinuousClosed"} do service:CollisionGroupSetCollidable(a,b,false) end
            service:CollisionGroupSetCollidable(a,"Default",true)
            service:CollisionGroupSetCollidable(a,"ContinuousSolid",a=="ContinuousOpen")
        end
        service:CollisionGroupSetCollidable("ContinuousSolid","Default",false)
        for _,p in pilotRoom[config.route]:GetChildren() do
            p:SetAttribute("ContinuousBridge",true)
            if p.CanCollide then p.CollisionGroup="ContinuousSolid"; pilotBridgeParts[p]=true end
        end
    end
end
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
if not pilotId then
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
end
local states={}
local function status(player,s,reason)
    local now=os.clock()
    if now-(s.lastStatus or -100)<0.045 then return end
    s.lastStatus=now
    remote:FireClient(player,{epoch=s.protocol.epoch,sequence=s.protocol.sequence,frame=s.protocol.frame,
        holding=s.physics.holding==true,reason=reason,air=s.physics.airRemaining,
        alignment=s.alignment,bridge=s.bridge==true,completed=s.completed==true,sphereId=s.equippedSphereId})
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
        if pilotRoom then
            root.CFrame=pilotRoom.StartPad.CFrame+Vector3.yAxis*4
            root.AssemblyLinearVelocity=Vector3.zero
        end
        local s={physics=Physics.new(character),protocol=Session.new(Http:GenerateGUID(false),os.clock()),
            move=Vector2.zero,moveAt=0,sendAt=0,crossed={},
            equippedSphereId=Skins.equip(player.UserId,Skins.defaultId)}
        if pilotPuzzle then
            for _,part in character:GetDescendants() do if part:IsA("BasePart") then part.CollisionGroup="ContinuousClosed" end end
        end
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
    elseif m.action=="End" then s.physics:finish(if pilotLevel and not pilotLevel.gravity then CFrame.identity else s.protocol.frame,now)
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
        local move=Vector3.zero
        if now-s.moveAt<0.25 then
            move=if pilotLevel then Camera.direction(s.protocol.frame,pilotLevel,s.move,s.physics.base.up)
                else O.direction(s.protocol.frame,s.move)
        end
        local support=s.physics:step(dt,move,s.jump,now)
        s.jump=false
        if pilotPuzzle then
            local pose=Camera.pose(pilotLevel,pilotRoom.CameraFocus.Position,root.Position,s.protocol.frame)
            local score,active=Optics.evaluate(pilotPuzzle,pose,pilotLevel.fov,s.bridge)
            s.alignment=math.clamp(1-score/4,0,1)
            if active~=s.bridge then
                s.bridge=active
                for _,part in root.Parent:GetDescendants() do
                    if part:IsA("BasePart") then part.CollisionGroup=if active then "ContinuousOpen" else "ContinuousClosed" end
                end
            end
            if s.bridge and support and pilotBridgeParts[support] and not s.physics.holding then s.crossed[support]=true end
            local crossed=true
            for part in pilotBridgeParts do if not s.crossed[part] then crossed=false end end
            if crossed and not s.physics.holding and (root.Position-pilotRoom.GoalPad.Position).Magnitude<7 then s.completed=true end
        elseif pilotRoom then
            local up=s.physics.base.up
            if support==pilotRoom.WallPath and up:Dot(-Vector3.xAxis)>0.9
                and (root.Position-pilotRoom.Traverse.Position).Magnitude<12 and not s.physics.holding then s.traversed=true end
            if s.traversed and support==pilotRoom.WallPath and up:Dot(-Vector3.xAxis)>0.9
                and (root.Position-pilotRoom.GoalPad.Position).Magnitude<7 and not s.physics.holding then s.completed=true end
        end
        if s.physics.expired then
            s.physics.expired=nil
            -- A timeout cancels the uncommitted proposal, retaining authorized gravity.
            if not pilotLevel or pilotLevel.gravity then s.protocol.frame=s.physics.target end
            status(player,s,"hold expired")
        end
        root:SetAttribute("ContinuousUp",s.physics.base.up)
        root:SetAttribute("ContinuousHolding",s.physics.holding==true)
        local center=if pilotRoom then pilotRoom.CameraFocus.Position else Vector3.new(0,18,0)
        if (root.Position-center).Magnitude>160 or (pilotRoom and root.Position.Y<pilotRoom.FallZone.Position.Y) then
            cleanup(player)
            task.spawn(function() player:LoadCharacterAsync() end)
        elseif now-s.sendAt>0.1 then s.sendAt=now; status(player,s) end
    end
end)
workspace:SetAttribute("ContinuousPrototypeReady",true)
