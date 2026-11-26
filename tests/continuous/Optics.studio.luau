local Optics=require(game.ReplicatedStorage.Continuous.Optics)
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local parts={}
local function part(position,size)
    local p=Instance.new("Part")
    p.Position,p.Size=position,size or Vector3.one*0.1
    table.insert(parts,p)
    return p
end
local nearA,farA=part(Vector3.new(-1,0,-10)),part(Vector3.new(-2,0,-20))
local nearB,farB=part(Vector3.new(1,0,-10)),part(Vector3.new(2,0,-20))
local puzzle={pairs={{nearA,farA},{nearB,farB}},tolerance=0.015}
local score,active=Optics.evaluate(puzzle,CFrame.identity,50,false)
assert(active and score<1e-5,"aligned paired segments rejected")
local reverse={pairs={{farA,nearA},{farB,nearB}},tolerance=.015}
assert(not select(2,Optics.evaluate(reverse,CFrame.identity,50,false)),"reversed depth accepted")
local sawHysteresis=false
for i=1,200 do
    local pose=CFrame.new(i*.002,0,0)
    local _,enter=Optics.evaluate(puzzle,pose,50,false)
    local _,retain=Optics.evaluate(puzzle,pose,50,true)
    if retain and not enter then sawHysteresis=true end
end
assert(sawHysteresis,"activation/deactivation thresholds are identical")
local lintel=part(Vector3.new(0,2,-5),Vector3.new(8,1,1))
local probes={nearA,nearB}
assert(Optics.occlusion(probes,{lintel},CFrame.identity,50)==math.huge,"ungated visibility authorized traversal")
local gates={{part=lintel,normal="Z",sign=1,horizontal="X",vertical="Y",halfWidth=4,bottom=-4.5,top=-0.5}}
assert(Optics.occlusion(probes,{lintel},CFrame.identity,50,gates)==0,"clear aperture rejected")
assert(Optics.occlusion(probes,{lintel},CFrame.new(30,0,0),50,gates)==math.huge,"side bypass accepted")
assert(Optics.occlusion(probes,{lintel},CFrame.new(0,0,-30)*CFrame.fromAxisAngle(Vector3.yAxis,math.pi),50,gates)==math.huge,"back-face bypass accepted")
local blocker=part(Vector3.new(0,0,-5),Vector3.new(8,2,1))
assert(Optics.occlusion(probes,{lintel,blocker},CFrame.identity,50,gates)==math.huge,"solid occluder ignored")
for _,p in parts do p:Destroy() end
return "Continuous paired segments, depth ordering, hysteresis, aperture, side/back bypass and solid occlusion checks passed"
