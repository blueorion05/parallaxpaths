-- Only the opt-in optical pilots use this catalogue. All dimensions are derived
-- from existing architecture; no camera angles or view indices are solutions.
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
            if level.id==2 then
                local roof=part(room,"RecessRoof")
                local deck=part(room,"GallerySpan")
                local floor=part(room,"ArchGallery")
                local width=math.huge
                for _,p in room[config.occluders]:GetChildren() do
                    if p.Name=="RecessWing" then width=math.min(width,math.abs(p.Position.Z-roof.Position.Z)-p.Size.Z/2) end
                end
                puzzle.gates={gate(deck,"Z",1,deck.Size.Z/2,"X",deck.Size.X/2,deck.Size.Y/2,math.huge),
                    gate(roof,"X",-1,-roof.Size.X/2,"Z",width,
                        floor.Position.Y+floor.Size.Y/2-roof.Position.Y,-roof.Size.Y/2)}
            elseif level.id==7 then
                local front,inner=part(room,"ForegroundHeader"),part(room,"InnerHeader")
                local foreWidth,innerWidth=math.huge,math.huge
                local frontDepth,innerDepth=0,0
                for _,p in room:GetDescendants() do
                    if p:IsA("BasePart") and (p.Name=="ForegroundPier" or p.Name=="RecessWing") then
                        if p.Name=="ForegroundPier" then
                            foreWidth=math.min(foreWidth,math.abs(p.Position.X-front.Position.X)-p.Size.X/2)
                            frontDepth=math.max(frontDepth,p.Size.Z/2)
                            table.insert(puzzle.boxes,p)
                        else innerWidth=math.min(innerWidth,math.abs(p.Position.X-inner.Position.X)-p.Size.X/2);innerDepth=math.max(innerDepth,p.Size.Z/2) end
                    elseif p:IsA("BasePart") and p.Name=="ForegroundHaunch" then table.insert(puzzle.boxes,p) end
                end
                local floor=part(room,"Forecourt")
                local top=floor.Position.Y+floor.Size.Y/2
                puzzle.gates={gate(front,"Z",1,frontDepth,"X",foreWidth,top-front.Position.Y,-front.Size.Y/2),
                    gate(inner,"Z",1,innerDepth,"X",innerWidth,top-inner.Position.Y,-inner.Size.Y/2)}
            elseif level.id==10 then
                local arch=room.Decor.FramingArch
                local lintel=arch.Lintel
                local pier=arch:FindFirstChild("Pier")
                local ceiling=math.huge
                for _,p in puzzle.boxes do ceiling=math.min(ceiling,p.Position.Y) end
                -- The retained lamps sit on the crest, not inside the lower arch.
                -- Sight both through its near silhouette and below the hanging
                -- lintels, in near-to-far order from the open end of the court.
                puzzle.gates={gate(lintel,"X",1,lintel.Size.X/2,"Z",
                    pier.Size.Z/2+puzzle.probes[1].Size.X/2,lintel.Size.Y/2,ceiling-lintel.Position.Y)}
                puzzle.gates.depthOrder=true
            else error("Continuous occlusion aperture not authored for level "..level.id) end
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
