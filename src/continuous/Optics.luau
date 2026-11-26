-- Geometric evaluators take a server-reconstructed camera, never client scores.
local Optics={}
local function project(camera,point,fov)
    local p=camera:PointToObjectSpace(point)
    if p.Z>=-0.1 then return nil end
    local scale=-p.Z*math.tan(math.rad(fov/2))
    local uv=Vector2.new(p.X/scale,p.Y/scale)
    if math.abs(uv.X)>1.7 or math.abs(uv.Y)>1.2 then return nil end
    return uv,-p.Z
end
Optics.project=project

function Optics.alignment(pairs,camera,fov,tolerance,depthSigns)
    local maximum=0
    local nearPoints,farPoints={},{}
    for i,pair in pairs do
        local a,da=project(camera,pair[1].Position,fov)
        local b,db=project(camera,pair[2].Position,fov)
        if not a or not b then return math.huge end
        local sign=depthSigns and depthSigns[i] or 1
        -- Matching an unrelated/reversed layer is never sufficient.
        if sign*(db-da)<0.1 then return math.huge end
        maximum=math.max(maximum,(a-b).Magnitude/tolerance)
        nearPoints[i],farPoints[i]=a,b
    end
    if #pairs>=2 then
        local a,b=nearPoints[2]-nearPoints[1],farPoints[2]-farPoints[1]
        if a.Magnitude<0.005 or b.Magnitude<0.005 or a.Unit:Dot(b.Unit)<0.98 then return math.huge end
        -- Both edges must continue with compatible projected lengths.
        maximum=math.max(maximum,math.abs(a.Magnitude-b.Magnitude)/(2*tolerance))
    end
    return maximum
end

local function hitsBox(part,from,to)
    local origin=part.CFrame:PointToObjectSpace(from)
    local direction=part.CFrame:VectorToObjectSpace(to-from)
    local half=part.Size/2
    local enter,leave=0,1
    for _,axis in {"X","Y","Z"} do
        local o,d,h=origin[axis],direction[axis],half[axis]
        if math.abs(d)<1e-7 then if math.abs(o)>h then return false end
        else
            local a,b=(-h-o)/d,(h-o)/d
            enter,leave=math.max(enter,math.min(a,b)),math.min(leave,math.max(a,b))
            if enter>leave then return false end
        end
    end
    return true
end

function Optics.occlusion(probes,boxes,camera,fov,gates)
    -- Visibility alone admits broad side/back views in the old four-view
    -- architecture. Fail closed until an authored aperture is supplied.
    if not gates or #gates==0 then return math.huge end
    local score,legal=0,true
    local previousDepth
    for _,probe in probes do
        local uv,depth=project(camera,probe.Position,fov)
        if not uv or depth<=0.1 then return math.huge end
        -- Authored probes are ordered along the passage, never by camera index.
        if gates.depthOrder then
            local gate=gates[1]
            local axial=-(gate.sign or 1)*gate.part.CFrame:PointToObjectSpace(probe.Position)[gate.normal]
            if previousDepth and axial<previousDepth+0.1 then return math.huge end
            previousDepth=axial
        end
        for _,gate in ipairs(gates) do
            local from=gate.part.CFrame:PointToObjectSpace(camera.Position)
            local to=gate.part.CFrame:PointToObjectSpace(probe.Position)
            local offset=gate.offset or 0
            local axis=Vector3[gate.normal:lower().."Axis"]
            from-=axis*offset
            to-=axis*offset
            local sign=gate.sign or 1
            if sign*from[gate.normal]<=0.1 or sign*to[gate.normal]>=-0.1 then return math.huge end
            local t=-from[gate.normal]/(to[gate.normal]-from[gate.normal])
            local crossing=from:Lerp(to,t)
            local horizontal,vertical=math.abs(crossing[gate.horizontal]),crossing[gate.vertical]
            local inset=gate.inset or 0.08
            score=math.max(score,horizontal/math.max(0.01,gate.halfWidth-inset))
            if gate.bottom>-math.huge and gate.top<math.huge then
                local middle=(gate.bottom+gate.top)/2
                score=math.max(score,math.abs(vertical-middle)/math.max(0.01,(gate.top-gate.bottom)/2-inset))
            end
            if horizontal>gate.halfWidth or vertical<gate.bottom or vertical>gate.top then legal=false end
        end
        for _,box in boxes do if hitsBox(box,camera.Position,probe.Position) then return math.huge end end
    end
    -- Preview may approach the aperture from outside; hysteresis never enlarges
    -- the physical opening or permits a ray through solid architecture.
    return if legal then score else math.max(1.36,score)
end

function Optics.evaluate(puzzle,camera,fov,active)
    local score=if puzzle.pairs then Optics.alignment(puzzle.pairs,camera,fov,puzzle.tolerance,puzzle.depthSigns)
        else Optics.occlusion(puzzle.probes,puzzle.boxes,camera,fov,puzzle.gates)
    return score,score<=(if active then 1.35 else 1)
end

return Optics
