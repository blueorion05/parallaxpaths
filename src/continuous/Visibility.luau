-- One caller: the existing coordinated camera render step.
local Visibility={}
local ObjectIsolation=require(game.ReplicatedStorage.ParallaxObjectIsolation)
Visibility.__index=Visibility
local function intersects(part,from,to)
    local origin=part.CFrame:PointToObjectSpace(from)
    local delta=part.CFrame:VectorToObjectSpace(to-from)
    local half=part.Size/2+Vector3.one*2
    local enter,leave=0,1
    for _,axis in {"X","Y","Z"} do
        local o,d,h=origin[axis],delta[axis],half[axis]
        if math.abs(d)<1e-6 then
            if math.abs(o)>h then return false end
        else
            local a,b=(-h-o)/d,(h-o)/d
            enter,leave=math.max(enter,math.min(a,b)),math.min(leave,math.max(a,b))
            if enter>leave then return false end
        end
    end
    return true
end
function Visibility.new()
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Include
    return setmetatable({faded={},overlap=overlap},Visibility)
end
function Visibility:clear()
    for _,link in self.decorLinks or {}do link:Disconnect()end
    self.decorLinks=nil
    for p,value in self.faded do if p.Parent then p.LocalTransparencyModifier=value end end
    table.clear(self.faded)
    self.root,self.camera,self.room,self.obscured=nil,nil,nil,nil
    self.decor,self.decorActive,self.nextDecor=nil,nil,nil
end
function Visibility:update(camera,root,room,dt,visual)
    local relevant=ObjectIsolation.include(room,root.Parent)
    ObjectIsolation.viewOwner=ObjectIsolation.owner(root.Parent)
    if self.objectRevision~=ObjectIsolation.revision or self.objectCount~=#relevant then
        self:clear();self.objectRevision=ObjectIsolation.revision;self.objectCount=#relevant
    end
    if self.root~=root or self.camera~=camera or self.room~=room then self:clear() end
    self.root,self.camera,self.room=root,camera,room
    if not self.decorLinks then
        self.decorLinks={}
        local function changed(p)
            if p:IsA("BasePart")then self.decor=nil;self.nextDecor=0 end
        end
        for _,container in relevant do
            table.insert(self.decorLinks,container.DescendantAdded:Connect(changed))
            table.insert(self.decorLinks,container.DescendantRemoving:Connect(changed))
        end
    end
    if not self.decor then
        self.decor={}
        for _,container in relevant do for _,p in container:GetDescendants() do
            if p:IsA("BasePart") and not p.CanQuery and p.Transparency<1 then table.insert(self.decor,p) end
        end end
    end
    local active={}
    local up=root:GetAttribute("ParallaxContinuousUp") or Vector3.yAxis
    local points={root.Position,root.Position+up*1.5}
    -- Clear the whole displayed silhouette, including accessories and held
    -- limbs, before the camera considers a coherent close-range avatar fade.
    visual=visual or root.Parent
    for _,p in visual:GetDescendants() do
        if p:IsA("BasePart") and p.Transparency<1 and #points<32 then table.insert(points,p.Position) end
    end
    local ignored=ObjectIsolation.exclude(root.Parent);table.insert(ignored,visual)
    -- Intentional seated contact must retain the occupied furniture's appearance.
    -- The server supplies an exact furniture reference; other blockers still fade.
    local reference=root.Parent:FindFirstChild("ParallaxSeatFurniture")
    local furniture=root.Parent:GetAttribute("ParallaxSeated") and reference and reference.Value
    if furniture then table.insert(ignored,furniture) end
    local blockers=camera:GetPartsObscuringTarget(points,ignored)
    -- Nonqueryable facade decoration is intentionally absent from engine casts.
    -- Cache it and test a padded avatar sightline at 10 Hz without enabling queries.
    if os.clock()>=(self.nextDecor or 0) then
        self.nextDecor=os.clock()+.1
        self.decorActive={}
        local from,to=camera.CFrame.Position,root.Position+up
        for _,p in self.decor do
            if p.Parent and not (furniture and p:IsDescendantOf(furniture)) and intersects(p,from,to) then table.insert(self.decorActive,p) end
        end
    end
    for _,p in self.decorActive or {} do if not (furniture and p:IsDescendantOf(furniture)) then table.insert(blockers,p) end end
    -- A fixed optical origin cannot be slid out of a wall without changing the
    -- puzzle rays. Fade camera-containing geometry locally as well as blockers.
    self.overlap.FilterDescendantsInstances=relevant
    local containing={}
    for _,p in workspace:GetPartBoundsInBox(camera.CFrame,Vector3.one*2,self.overlap) do
        table.insert(blockers,p);containing[p]=true
    end
    self.obscured=false
    for _,p in blockers do
        if p:IsA("BasePart") and ObjectIsolation.contains(p,relevant) and p.Transparency<1
            and not p:GetAttribute("OpticalClue") and not p:GetAttribute("ContinuousRoute") then
            active[p]=true
            self.obscured=true
            if self.faded[p]==nil then self.faded[p]=p.LocalTransparencyModifier end
            -- Remove camera-containing architecture immediately, including the
            -- near plane during a zone blend. Other sightline blockers ease out.
            local alpha=if containing[p] then 1 else math.max(self.faded[p],.94)
            p.LocalTransparencyModifier=if containing[p] then alpha else
                p.LocalTransparencyModifier+(alpha-p.LocalTransparencyModifier)*(1-math.exp(-dt*15))
        end
    end
    for p,original in self.faded do
        if not p.Parent then self.faded[p]=nil
        elseif not active[p] then
            p.LocalTransparencyModifier+=(original-p.LocalTransparencyModifier)*(1-math.exp(-dt*12))
            if math.abs(p.LocalTransparencyModifier-original)<0.005 then p.LocalTransparencyModifier=original;self.faded[p]=nil end
        end
    end
end
return Visibility
