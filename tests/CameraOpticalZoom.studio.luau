-- Rendered optical lens vs canonical server evaluator. No input/rig mutations.
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local View=require(game.ReplicatedStorage.Continuous.CameraView)
local Catalogue=require(game.ReplicatedStorage.Continuous.OpticalCatalogue)
local Optics=require(game.ReplicatedStorage.Continuous.Optics)
local levels=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local results={}
for _,id in {1,4,5} do
    local level=table.clone(levels[id]);level.camera=table.clone(level.camera);level.camera.zones=nil
    local room=game.ServerStorage.ParallaxStages["Stage"..id]
    local root={Position=room.StartPad.Position+Vector3.yAxis*2.65}
    local routes=Catalogue.compile(room,level)
    local checked,accepted=0,0
    for _,tilt in {CFrame.identity,CFrame.Angles(.15,0,.1),CFrame.Angles(0,0,math.pi)} do
        for yaw=-180,180,2 do
            local frame=tilt*CFrame.Angles(0,math.rad(yaw),0)
            local canonical,aim=Camera.pose(level,room.CameraFocus.Position,root.Position,frame)
            for _,zoom in {.75,1,1.25} do
                local v=View.new();v.target=zoom;v.value=zoom
                local pose,_,fov=v:pose(level,canonical,aim,root,room,frame,1/60)
                assert((pose.Position-canonical.Position).Magnitude<.001,"Optical origin moved")
                assert(fov<=level.fov+.001,"Lens compressed alignment errors")
                for _,route in routes do
                    for _,active in {false,true} do
                        local _,server=Catalogue.evaluate(route,level,canonical,false,false,active)
                        local _,visible=Optics.evaluate(route,pose,fov,active)
                        assert(not visible or server,"Visible alignment rejected by server at level "..id.." yaw "..yaw)
                        checked+=1
                        if server then accepted+=1 end
                    end
                end
            end
        end
    end
    table.insert(results,{level=id,comparisons=checked,serverAccepted=accepted})
end
return results
