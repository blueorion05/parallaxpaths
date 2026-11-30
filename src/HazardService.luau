-- Server-only stationary box hazards. Uses the production spherical collider,
-- including continuous contact between server samples; no client hit reports.
local Hazard = {}
local axes = {"X", "Y", "Z"}

function Hazard.contact(part, from, to, radius)
    local a = part.CFrame:PointToObjectSpace(from)
    local d = part.CFrame:VectorToObjectSpace(to-from)
    local half = part.Size/2
    local cuts = {0,1}
    for _,axis in axes do
        local low,high=math.min(a[axis],a[axis]+d[axis]),math.max(a[axis],a[axis]+d[axis])
        if low>half[axis]+radius or high< -half[axis]-radius then return false end
        if math.abs(d[axis])>1e-8 then
            for _,sign in {-1,1} do
                local t=(sign*half[axis]-a[axis])/d[axis]
                if t>0 and t<1 then table.insert(cuts,t) end
            end
        end
    end
    table.sort(cuts)
    -- Squared point/box distance is quadratic between each face crossing.
    -- Minimize every interval exactly, avoiding expanded-box corner false hits.
    for i=1,#cuts-1 do
        local lo,hi=cuts[i],cuts[i+1]
        local middle=(lo+hi)/2
        local aa,bb=0,0
        for _,axis in axes do
            local v=a[axis]+d[axis]*middle
            local edge=if v>half[axis] then half[axis] elseif v< -half[axis] then -half[axis] else nil
            if edge then aa+=d[axis]^2;bb+=d[axis]*(a[axis]-edge) end
        end
        local t=if aa>1e-12 then math.clamp(-bb/aa,lo,hi) else lo
        local q=a+d*t
        local squared=0
        for _,axis in axes do squared+=math.max(0,math.abs(q[axis])-half[axis])^2 end
        if squared<=radius^2 then return true end
    end
    return false
end

function Hazard.compile(room)
    local parts={}
    for _,p in room:GetDescendants() do
        if p:IsA("BasePart") and p:GetAttribute("ParallaxHazard")==true then
            assert(p.Anchored and p.Shape==Enum.PartType.Block,"Hazards must be stationary boxes")
            table.insert(parts,p)
        end
    end
    return parts
end

function Hazard.step(data,stage,controller)
    local body,root=controller.body,controller.root
    if not body or controller.humanoid.Health<=0 then return end
    local previous=data.hazardSample
    -- Entries, respawns and stage handoffs never sweep a teleport across a level.
    local from=if previous and previous.body==body and previous.stage==stage then previous.position else body.Position
    data.hazardSample={body=body,stage=stage,position=body.Position}
    for _,p in stage.hazards do
        if p.Parent and Hazard.contact(p,from,body.Position,body.Size.X/2+.035) then
            root:SetAttribute("ParallaxLastHazard",p.Name)
            controller.humanoid.Health=0 -- Existing Died/CharacterAdded lifecycle.
            return p
        end
    end
end

return Hazard
