local Run = game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId == 0, "Isolated local prototype only")
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local O = require(game.ReplicatedStorage.Continuous.Orientation)
local Skins = require(game.ReplicatedStorage.Continuous.Skins)
local Physics = require(script.Parent.Continuous.Physics)
local Session = require(script.Parent.Continuous.Session)
local Runtime = require(script.Parent.Continuous.Runtime)
local pilotId=workspace:GetAttribute("ContinuousPilotLevel")
local pilotLevel,pilotRoutes,pilotRoom,pilotBridgeParts
local Camera,Optics
if pilotId then
    assert(table.find({1,2,7,10,13},pilotId),"Unsupported isolated pilot")
    Camera=require(game.ReplicatedStorage.Continuous.Camera)
    Optics=require(game.ReplicatedStorage.Continuous.Optics)
    for _,level in require(game.ReplicatedStorage.ParallaxLevelRegistry) do if level.id==pilotId then pilotLevel=level end end
    pilotRoom=game.ServerStorage.ParallaxStages[pilotLevel.template]:Clone()
    pilotRoom.Name,pilotRoom.Parent="ContinuousPilotRoom",workspace
    if pilotId~=13 then
        pilotRoutes=require(game.ReplicatedStorage.Continuous.OpticalCatalogue).compile(pilotRoom,pilotLevel)
        pilotBridgeParts={}
        local service=game:GetService("PhysicsService")
        local function register(name) if not service:IsCollisionGroupRegistered(name) then service:RegisterCollisionGroup(name) end end
        for mask=0,3 do register("ContinuousMask"..mask) end
        for index,puzzle in pilotRoutes do
            local group="ContinuousDeck"..index
            register(group)
            service:CollisionGroupSetCollidable(group,"Default",false)
            for mask=0,3 do service:CollisionGroupSetCollidable("ContinuousMask"..mask,group,bit32.band(mask,2^(index-1))~=0) end
            for _,p in puzzle.route:GetChildren() do
                p:SetAttribute("ContinuousBridge",true)
                p:SetAttribute("ContinuousRoute",index)
                if p.CanCollide then p.CollisionGroup=group; pilotBridgeParts[p]=true end
            end
        end
        for a=0,3 do
            service:CollisionGroupSetCollidable("ContinuousMask"..a,"Default",true)
            for b=0,3 do service:CollisionGroupSetCollidable("ContinuousMask"..a,"ContinuousMask"..b,false) end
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
        alignment=s.alignment,alignments=s.alignments,authorized=s.authorized,bridge=s.bridge==true,completed=s.completed==true,sphereId=s.equippedSphereId})
end
local function cleanup(player)
    local s=states[player]
    if s then
        states[player]=nil
        if s.added then s.added:Disconnect() end
        if s.died then s.died:Disconnect() end
        if s.healthChanged then s.healthChanged:Disconnect() end
        if s.continuous then Runtime.destroy(s) else s.physics:destroy() end
    end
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
        local s={
            move=Vector2.zero,moveAt=0,sendAt=0,crossed={},
            equippedSphereId=Skins.equip(player.UserId,Skins.defaultId)}
        if not pilotId then
            -- The same Runtime API used by ServerMain, with no catalogue entry
            -- or progression. The Playground supplies only chamber/input fixtures.
            s.stage=17
            Runtime.reset(s,root,{id=17})
            s.physics,s.protocol=s.continuous.physics,s.continuous.protocol
        else
            s.physics=Physics.new(character)
            s.protocol=Session.new(Http:GenerateGUID(false),os.clock())
        end
        if pilotRoutes then
            s.alignments,s.authorized,s.mask={},{},0
            local function assign(part) if part:IsA("BasePart") then part.CollisionGroup="ContinuousMask"..s.mask end end
            for _,part in character:GetDescendants() do assign(part) end
            s.added=character.DescendantAdded:Connect(assign)
        end
        states[player]=s
        -- Match the main runtime's gravity lifecycle: EvaluateStateMachine=false
        -- suppresses automatic Dead, so Died alone cannot recover this avatar.
        local recovering=false
        local function onDeath()
            if recovering or player.Character~=character then return end
            recovering=true
            cleanup(player)
            task.delay(1.8,function()
                if player.Parent==Players and player.Character==character then player:LoadCharacterAsync() end
            end)
        end
        local humanoid=character:FindFirstChildOfClass("Humanoid")
        s.died=humanoid.Died:Connect(onDeath)
        s.healthChanged=humanoid.HealthChanged:Connect(function(health) if health<=0 then onDeath() end end)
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
    if m.action~="Begin" and m.action~="Update" and m.action~="End" and m.action~="Cancel" and m.action~="Move" then return end
    if s.continuous and m.action~="Move" then
        if m.action=="Begin" then s.move,s.jump=Vector2.zero,false end
        local accepted=Runtime.message(s,s.physics.base.root,m,now)
        status(player,s,if accepted then nil else "rejected")
        return
    end
    if m.action=="Move" or m.action=="Begin" then
        if not O.valid(m.frame) or (m.frame.RightVector-s.protocol.frame.RightVector).Magnitude>1e-4
            or (m.frame.UpVector-s.protocol.frame.UpVector).Magnitude>1e-4 then return end
        -- Axis-angle extraction can report a tiny angle even for identical
        -- float matrices. Match bases, then retain the exact authorized frame;
        -- movement packets cannot accumulate orientation changes outside a hold.
        m.frame=s.protocol.frame
    elseif not s.physics.holding then status(player,s,"not holding"); return end
    if not s.protocol:accept(m,now) then status(player,s,"rejected"); return end
    if m.action=="Begin" then
        s.beginFrame=s.protocol.frame
        s.move,s.jump=Vector2.zero,false
        s.physics:begin(now)
    elseif m.action=="Update" then s.physics.lastPacket=now
    elseif m.action=="End" then s.physics:finish(if pilotLevel and not pilotLevel.gravity then CFrame.identity else s.protocol.frame,now)
    elseif m.action=="Cancel" then s.physics:finish(nil,now);s.protocol.frame=s.beginFrame or s.protocol.frame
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
        local support=if s.continuous then Runtime.motion(s,dt,move,s.jump,now,16)
            else s.physics:step(dt,move,s.jump,now)
        s.jump=false
        if pilotRoutes then
            local pose=Camera.pose(pilotLevel,pilotRoom.CameraFocus.Position,root.Position,s.protocol.frame)
            local mask=0
            for index,puzzle in pilotRoutes do
                local score,active=Optics.evaluate(puzzle,pose,pilotLevel.fov,s.authorized[index])
                s.alignments[index]=math.clamp(1-score/4,0,1)
                s.authorized[index]=active
                if active then mask+=2^(index-1) end
                if active and support and puzzle.parts[support] and not s.physics.holding then s.crossed[support]=true end
            end
            s.bridge=mask~=0
            if mask~=s.mask then
                s.mask=mask
                for _,part in root.Parent:GetDescendants() do
                    if part:IsA("BasePart") then part.CollisionGroup="ContinuousMask"..mask end
                end
            end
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
