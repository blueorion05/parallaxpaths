-- Context selection checks using installed authored zones; no avatar mutation.
local View=require(game.ReplicatedStorage.Continuous.CameraView)
local levels=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local room=workspace.ParallaxRooms.SharedStage5
local v=View.new()
local zone=levels[5].camera.zones[1]
local cf=room[zone.reference].CFrame*zone.frame
local inside=cf.Position
local outside=cf:PointToWorldSpace(Vector3.new(0,0,-zone.size.Z/2-5))
assert(v:context(levels[5],room,outside,0))
assert(v:context(levels[5],room,inside,1))
assert(not v:context(levels[5],room,inside,1.3))
for i=1,20 do
    local edge=cf:PointToWorldSpace(Vector3.new(0,0,-zone.size.Z/2+(i%2==0 and .5 or -.5)))
    assert(not v:context(levels[5],room,edge,1.3+i*.1),"Boundary chatter")
end
assert(not v:context(levels[5],room,outside,4))
assert(v:context(levels[5],room,outside,4.3))
assert(v:context(levels[5],room,inside,5))
assert(not v:context(levels[5],room,inside,5.3))
for i=1,4 do
    local before=View.optical(levels[i])
    local other=View.new()
    assert(other:context(levels[i],room,inside,0)==before,"Existing level mode changed")
end
return "PASS: dwell, boundary retention, exit/re-entry, Levels1–4 context unchanged"
