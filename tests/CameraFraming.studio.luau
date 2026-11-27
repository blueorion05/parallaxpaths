-- Mathematical framing/pose regression, in Studio server Play with Level5 loaded.
local View=require(game.ReplicatedStorage.Continuous.CameraView)
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local F=require(game.ReplicatedStorage.Continuous.Framing)
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local room=workspace.ParallaxRooms.SharedStage5
local level=table.clone(require(game.ReplicatedStorage.ParallaxLevelRegistry)[5])
level.camera=table.clone(level.camera);level.camera.zones=nil
local root={Position=room.StartPad.Position+Vector3.yAxis*2.65,CollisionGroup="Default"}
local cases=0
for _,frame in {CFrame.identity,CFrame.Angles(0,0,math.pi/2),CFrame.Angles(math.pi,0,0),
    CFrame.Angles(.6,.3,.4),CFrame.Angles(math.pi/2,0,0)} do
    local v=View.new()
    local canonical,authored=Camera.pose(level,room.CameraFocus.Position,root.Position,frame)
    for _,optical in {true,false,true} do
        -- Context boundaries/dwell have their own installed integration test.
        v.context=function() return optical end
        for _,zoom in {F.minZoom,1,F.maxZoom} do
            v.target=zoom
            local pose,aim,fov
            for i=1,60 do pose,aim,fov=v:pose(level,canonical,authored,root,room,frame,1/60) end
            local expected=Camera.aim(canonical,aim,frame.UpVector)
            assert(O.angle(pose.Rotation,expected.Rotation)<.001,"Architecture steered sphere orientation")
            assert(v.target==zoom,"Context lost preferred zoom")
            if optical then assert((pose.Position-canonical.Position).Magnitude<.001)
            else assert(v.last.requestedDistance>=F.minDistance and v.last.requestedDistance<=F.maxDistance) end
            cases+=1
        end
    end
    v.context=function() return true end;v.target=1
    v:pose(level,canonical,authored,root,room,frame,1/60)
    local depth=v.opticalDepth
    root.Position+=Vector3.new(1,0,2)
    v:pose(level,canonical,authored,root,room,frame,1/60)
    assert(v.opticalDepth==depth,"Walking recalibrated optical zoom")
end
return {poseCases=cases,result="PASS: same sphere ray/roll, shared zoom, fixed origins, bounded boom, no walking autozoom"}
