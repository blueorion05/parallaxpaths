-- Read-only geometry audit of a proposed continuous migration. Uses temporary
-- clones so occlusion raycasts work without modifying the stored templates.
local registry=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local Rules=require(game.ServerScriptService.ParallaxPuzzleRules)
local results={}
for _,level in registry do
    local configs=level.opticalBridges or (level.puzzle and {level.puzzle})
    if not configs then continue end
    local room=game.ServerStorage.ParallaxStages[level.template]:Clone()
    room.Name="ContinuousCompatibilityProbe"
    room:PivotTo(room:GetPivot()+Vector3.new(2000,2000,2000))
    room.Parent=workspace
    local ok,err=xpcall(function()
        for _,config in configs do
            local puzzle=Rules.compile(room,config,level.opticalBridges~=nil)
            local count,first,last=0,nil,nil
            for i=0,719 do
                local angle=i*0.5
                local frame=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(angle))
                local pose=Camera.pose(level,room.CameraFocus.Position,room.StartPad.Position+Vector3.yAxis*4,frame)
                if Rules.matches(puzzle,level,pose,true) then count+=1; first=first or angle; last=angle end
            end
            table.insert(results,{level=level.id,kind=config.kind,route=config.route,
                halfDegreeSamples=count,first=first,last=last,
                needsAperture=config.kind=="Occlusion"})
        end
    end,debug.traceback)
    room:Destroy()
    if not ok then error(err) end
    task.wait()
end
return results
