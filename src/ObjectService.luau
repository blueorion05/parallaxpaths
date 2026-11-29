-- Server-owned private geometry and bounded object interaction. No avatar transport.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Math=require(game.ReplicatedStorage.ParallaxObjectMath)
local Service={};Service.__index=Service
function Service.new(context,remotes)
    local self=setmetatable({context=context,stages={},entries={},characters={}},Service)
    self.folder=Instance.new("Folder");self.folder.Name="ParallaxObjectInstances";self.folder.Parent=workspace
    self.remote=Instance.new("RemoteEvent");self.remote.Name="ObjectControl";self.remote.Parent=remotes
    self.remote.OnServerEvent:Connect(function(player,message,...) if select("#",...)==0 then self:receive(player,message) end end)
    local function character(player,char)
        if self.characters[player] then self.characters[player]:Disconnect() end
        for _,entries in self.entries do for _,entry in entries do self:excludeCharacter(entry,player,char) end end
        self.characters[player]=char.DescendantAdded:Connect(function(part)
            if not part:IsA("BasePart") then return end
            for owner,entries in self.entries do if owner~=player then for _,entry in entries do self:excludePart(entry,player,part) end end end
        end)
    end
    local function join(player)
        player.CharacterAdded:Connect(function(char) self:close(player,"Respawned");character(player,char) end)
        player.CharacterRemoving:Connect(function()
            self:close(player,"Character removed")
            for _,entries in self.entries do for _,entry in entries do
                local links=entry.links[player];if links then links:Destroy();entry.links[player]=nil end
            end end
        end)
        if player.Character then character(player,player.Character) end
    end
    Players.PlayerAdded:Connect(join)
    Players.PlayerRemoving:Connect(function(player)
        self:remove(player)
        if self.characters[player] then self.characters[player]:Disconnect();self.characters[player]=nil end
    end)
    for _,player in Players:GetPlayers() do join(player) end
    Run.PreSimulation:Connect(function(dt) self:step(math.min(dt,.1)) end)
    return self
end
function Service:excludePart(entry,player,part)
    if player==entry.player then return end
    local folder=entry.links[player]
    if not folder then folder=Instance.new("Folder");folder.Name="CollisionExclusions";folder.Parent=entry.model;entry.links[player]=folder end
    for _,link in folder:GetChildren() do
        if not link.Part0 or not link.Part1 or not link.Part0.Parent or not link.Part1.Parent then link:Destroy() end
    end
    for _,solid in entry.solids do
        local link=Instance.new("NoCollisionConstraint");link.Part0,link.Part1=solid.part,part;link.Parent=folder
    end
end
function Service:excludeCharacter(entry,player,char)
    if entry.links[player] then entry.links[player]:Destroy();entry.links[player]=nil end
    if player==entry.player then return end
    for _,part in char:GetDescendants() do if part:IsA("BasePart") then self:excludePart(entry,player,part) end end
end
function Service:prepare(stage)
    if not stage.level.objects then return end
    local record={};self.stages[stage]=record
    for _,config in stage.level.objects do
        assert(type(config.id)=="string" and config.id~="" and not record[config.id],"Invalid object ID")
        assert(type(config.axes)=="table" and next(config.axes),"Object axes are required")
        assert(Math.finite(config.radius) and config.radius>=1 and config.radius<=32,"Invalid object interaction range")
        assert(Math.valid(config.initial,config.axes) and config.rate>0 and config.rate<=180,"Invalid object angles/rate")
        for axis,limits in config.axes do assert(table.find(Math.axes,axis) and Math.finite(limits.min) and Math.finite(limits.max)
            and limits.min>=-360 and limits.max<=360 and limits.min<=limits.max,"Invalid object limits") end
        local original=assert(stage.room:FindFirstChild(config.model),"Missing object model")
        local control=assert(stage.room:FindFirstChild(config.control,true),"Missing object control")
        assert(original:IsA("Model") and control:IsA("BasePart") and not control:IsDescendantOf(original),"Use a model and a separate stationary control")
        local template=original:Clone()
        record[config.id]={template=template,control=control,config=config}
        for _,part in original:GetDescendants() do if part:IsA("BasePart") then
            part.Transparency=1;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false
        end end
        original:SetAttribute("ObjectTemplate",true)
        local prompt=Instance.new("ProximityPrompt")
        prompt.Name="ObjectControlPrompt";prompt.ActionText=config.actionText or "Rotate object";prompt.ObjectText=config.label or config.id
        prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
        prompt.RequiresLineOfSight=false;prompt.MaxActivationDistance=config.radius;prompt.HoldDuration=0;prompt.Parent=control
        prompt.Triggered:Connect(function(player) self:open(player,config.id) end)
    end
    stage.room.Destroying:Once(function()
        for _,item in record do item.template:Destroy() end
        self.stages[stage]=nil
    end)
end
function Service:attach(player,stage)
    self:remove(player)
    local record=self.stages[stage]
    if not record then return end
    local entries={};self.entries[player]=entries
    for id,item in record do
        local model=item.template:Clone();model.Name="Object_"..player.UserId.."_"..id
        model:SetAttribute("ObjectOwnerId",player.UserId);model:SetAttribute("ObjectId",id)
        local initial=Math.copy(item.config.initial)
        local base=model:GetPivot()*Math.rotation(initial):Inverse()
        local box,size=model:GetBoundingBox()
        local entry={player=player,stage=stage,config=item.config,control=item.control,model=model,base=base,
            angles=initial,target=Math.copy(initial),solids={},links={},bounds=base:ToObjectSpace(box),size=size}
        -- Bounding box was measured at initial pose; retain its object-local frame.
        entry.bounds=model:GetPivot():ToObjectSpace(box)
        for _,part in model:GetDescendants() do if part:IsA("BasePart") and part.CanCollide then
            table.insert(entry.solids,{part=part,localFrame=model:GetPivot():ToObjectSpace(part.CFrame)})
        end end
        entries[id]=entry
        for _,other in Players:GetPlayers() do if other.Character then self:excludeCharacter(entry,other,other.Character) end end
        model.Parent=self.folder
        self:paint(entry)
    end
end
function Service:remove(player)
    self:close(player,"Level changed")
    for _,entry in self.entries[player] or {} do entry.model:Destroy() end
    self.entries[player]=nil
end
function Service:active(player)
    for _,entry in self.entries[player] or {} do if entry.session then return true end end
    return false
end
function Service:usable(player,entry)
    local data,stage,allowed=self.context(player)
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    return allowed and stage==entry.stage and root and hum and hum.Health>0 and not root.Anchored
        and (root.Position-entry.control.Position).Magnitude<=entry.config.radius+2,root,data
end
function Service:occupied(entry,pose)
    local char=entry.player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root then return true end
    local p=(pose*entry.bounds):PointToObjectSpace(root.Position)
    local data=self.context and self.context(entry.player)
    local radius=data and data.gravityController and data.gravityController.height or 0
    local half=entry.size/2+Vector3.one*math.max(3.2,radius+.5)
    return math.abs(p.X)<=half.X and math.abs(p.Y)<=half.Y and math.abs(p.Z)<=half.Z
end
function Service:clear(entry,pose)
    if self:occupied(entry,pose) then return false,"Step clear of the monument before rotating." end
    local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.RespectCanCollide=true
    local roots={entry.stage.room}
    for _,other in self.entries[entry.player] or {} do if other~=entry then table.insert(roots,other.model) end end
    params.FilterDescendantsInstances=roots
    for _,solid in entry.solids do
        local cf=pose*solid.localFrame
        local size=solid.part.Size
        local inset=Vector3.new(math.min(.04,size.X*.1),math.min(.04,size.Y*.1),math.min(.04,size.Z*.1))
        for _,hit in workspace:GetPartBoundsInBox(cf,size-inset,params) do
            local seam=table.find(entry.config.seams or {},hit.Name)
                and cf.UpVector:Dot(hit.CFrame.UpVector)>.999
                and math.abs((cf.Position+cf.UpVector*solid.part.Size.Y/2-hit.Position-hit.CFrame.UpVector*hit.Size.Y/2):Dot(cf.UpVector))<.04
            if not seam and Math.overlap(cf,solid.part.Size,hit.CFrame,hit.Size) then return false,"The monument is blocked." end
        end
    end
    return true
end
function Service:paint(entry)
    local connected=Math.connected(entry.angles,entry.config)
    entry.model:SetAttribute("ObjectYaw",entry.angles.yaw)
    entry.model:SetAttribute("ObjectPitch",entry.angles.pitch)
    entry.model:SetAttribute("ObjectRoll",entry.angles.roll)
    entry.model:SetAttribute("ObjectConnected",connected)
    if entry.connected~=connected then
        entry.connected=connected
        for _,p in entry.model:GetDescendants() do if p:IsA("BasePart") and p.Name=="MatchingEntranceEdge" then
            p.Color=connected and Color3.fromRGB(129,245,213) or Color3.fromRGB(244,184,51)
        end end
    end
end
function Service:send(entry,event,notice)
    local s=entry.session
    if not s then return end
    self.remote:FireClient(entry.player,{event=event or "State",id=entry.config.id,label=entry.config.label,
        epoch=s.epoch,sequence=s.sequence,angles=Math.copy(entry.angles),axes=entry.config.axes,
        basis=entry.base.Rotation,
        connected=entry.connected,holding=s.holding,notice=notice,instruction=entry.config.instruction})
end
function Service:open(player,id)
    local entry=self.entries[player] and self.entries[player][id]
    if not entry or not self:usable(player,entry) then return end
    if self:occupied(entry,entry.model:GetPivot()) then return end
    self:close(player,"Control changed")
    entry.session={epoch=Http:GenerateGUID(false),sequence=0,holding=false,last=os.clock(),opened=os.clock(),tokens=40,refill=os.clock()}
    entry.target=Math.copy(entry.angles)
    self:send(entry,"Open")
end
function Service:close(player,reason)
    for _,entry in self.entries[player] or {} do if entry.session then
        self:send(entry,"Close",reason)
        entry.session=nil;entry.target=Math.copy(entry.angles)
    end end
end
function Service:receive(player,m)
    if type(m)~="table" or type(m.id)~="string" then return end
    local entry=self.entries[player] and self.entries[player][m.id]
    local s=entry and entry.session
    if not s or m.epoch~=s.epoch or not Math.finite(m.sequence) or m.sequence%1~=0
        or m.sequence<=s.sequence or m.sequence>s.sequence+10000 then return end
    local now=os.clock();s.tokens=math.min(40,s.tokens+(now-s.refill)*30);s.refill=now
    if s.tokens<1 then return end;s.tokens-=1
    if not self:usable(player,entry) then self:close(player,"Control is out of reach.");return end
    if not table.find({"Begin","Update","End","Cancel","Close","KeepAlive"},m.action) then return end
    if m.action=="Begin" and s.holding then return end
    if (m.action=="Update" or m.action=="End") and (not s.holding or not Math.valid(m.angles,entry.config.axes)) then return end
    s.sequence=m.sequence;s.last=now
    if m.action=="Close" then self:close(player,"Released");return
    elseif m.action=="Begin" then s.holding=true
    elseif m.action=="Update" or m.action=="End" then entry.target=Math.copy(m.angles);s.holding=m.action~="End"
    elseif m.action=="Cancel" then s.holding=false;entry.target=Math.copy(entry.angles) end
    self:send(entry)
end
function Service:step(dt)
    for _,player in Players:GetPlayers() do
        local data,stage=self.context(player)
        local entries=self.entries[player]
        local first=entries and next(entries) and select(2,next(entries))
        if stage and stage.level.objects and (not first or first.stage~=stage) then self:attach(player,stage)
        elseif first and first.stage~=stage then self:remove(player) end
    end
    for player,entries in self.entries do for _,entry in entries do
        local s=entry.session
        if not s then continue end
        if not self:usable(player,entry) or os.clock()-s.last>5 or os.clock()-s.opened>120 then self:close(player,"Control ended.");continue end
        local nextAngles=Math.step(entry.angles,entry.target,entry.config.rate,dt)
        local from=entry.model:GetPivot();local pose=entry.base*Math.rotation(nextAngles)
        if (from.Position-pose.Position).Magnitude>.01 then self:close(player,"Invalid pivot");continue end
        local maxDelta=0
        for _,axis in Math.axes do maxDelta+=math.abs(nextAngles[axis]-entry.angles[axis]) end
        local valid,notice=true,nil
        for i=1,math.max(1,math.ceil(maxDelta/2)) do
            local fraction=i/math.max(1,math.ceil(maxDelta/2))
            local sample={}
            for _,axis in Math.axes do sample[axis]=entry.angles[axis]+(nextAngles[axis]-entry.angles[axis])*fraction end
            valid,notice=self:clear(entry,entry.base*Math.rotation(sample))
            if not valid then break end
        end
        if valid then
            entry.angles=nextAngles;entry.model:PivotTo(pose);self:paint(entry)
            if maxDelta>.001 then entry.notice=nil end
        else
            entry.target=Math.copy(entry.angles);s.holding=false
            entry.notice,entry.noticeUntil=notice,os.clock()+2
        end
        if os.clock()>=(s.nextSend or 0) then
            s.nextSend=os.clock()+.1
            self:send(entry,nil,os.clock()<(entry.noticeUntil or 0) and entry.notice or nil)
        end
    end end
end
return Service
