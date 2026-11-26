-- Geometry-derived optical routes for future content; no legacy stage catalogue.
local Catalogue={}
local Optics=require(script.Parent.Optics)
local function part(room,name)
    local p=room:FindFirstChild(name,true)
    assert(p and p:IsA("BasePart") and p.Anchored,"Missing optical landmark "..name)
    return p
end
local function gate(p,normal,sign,offset,horizontal,width,bottom,top)
    return {part=p,normal=normal,sign=sign,offset=offset,horizontal=horizontal,
        vertical="Y",halfWidth=width,bottom=bottom,top=top,inset=0.08}
end
function Catalogue.compile(room,level)
    local routes={}
    for _,config in level.opticalBridges or (level.puzzle and {level.puzzle}) or {} do
        local puzzle={route=room[config.route],tolerance=config.tolerance,parts={},name=config.route,config=config}
        if config.pairs then
            puzzle.pairs={}
            for _,names in config.pairs do table.insert(puzzle.pairs,{part(room,names[1]),part(room,names[2])}) end
        else
            puzzle.probes,puzzle.boxes,puzzle.gates={},{},{}
            for _,name in config.probes do table.insert(puzzle.probes,part(room,name)) end
            for _,p in room[config.occluders]:GetDescendants() do
                if p:IsA("BasePart") then table.insert(puzzle.boxes,p) end
            end
            -- Apertures are authored geometry: local XY is the opening, +Z faces the camera.
            -- Unspecified apertures fail closed; no stage number selects landmarks.
            for _,name in config.apertures or {} do
                local opening=part(room,name)
                table.insert(puzzle.gates,gate(opening,"Z",1,0,"X",opening.Size.X/2,-opening.Size.Y/2,opening.Size.Y/2))
            end
            puzzle.gates.depthOrder=config.depthOrder==true
            for _,p in puzzle.probes do p:SetAttribute("OpticalClue",true) end
            for _,p in puzzle.boxes do p:SetAttribute("OpticalClue",true) end
        end
        for _,p in puzzle.route:GetChildren() do
            assert(p:IsA("BasePart") and p.Anchored)
            if p.CanCollide then puzzle.parts[p]=true end
        end
        table.insert(routes,puzzle)
    end
    return routes
end
function Catalogue.evaluate(puzzle,level,camera,dialTurned,dialMoving,active)
    local config=puzzle.config
    if config and config.dial then
        if not dialTurned or dialMoving then return math.huge,false end
        local rotor=puzzle.route.Parent[config.rotor]
        local pivot=puzzle.route.Parent:GetAttribute("ContinuousRotorBase") or rotor:GetPivot()
        local pose=pivot*CFrame.fromAxisAngle(Vector3.yAxis,math.rad(config.turn))
        local transformed=table.clone(puzzle)
        transformed.pairs={}
        local function point(marker)
            return {Position=if marker:IsDescendantOf(rotor) then pose:PointToWorldSpace(marker:GetAttribute("ContinuousRotorPoint")
                or pivot:PointToObjectSpace(marker.Position)) else marker.Position}
        end
        for _,pair in puzzle.pairs do table.insert(transformed.pairs,{point(pair[1]),point(pair[2])}) end
        return Optics.evaluate(transformed,camera,level.fov,active)
    end
    return Optics.evaluate(puzzle,camera,level.fov,active)
end
return Catalogue
