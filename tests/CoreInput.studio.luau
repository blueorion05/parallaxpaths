-- Screen-plane basis remains finite and screen-relative across gravity poles.
local copy=game.ReplicatedStorage.Continuous.Camera:Clone()
copy.Parent=game.ReplicatedStorage.Continuous
local Camera=require(copy);copy:Destroy()
local count=0
for _,up in {Vector3.yAxis,-Vector3.yAxis,Vector3.xAxis,Vector3.new(.3,.8,.5).Unit} do
    for _,pose in {CFrame.identity,CFrame.Angles(math.pi/2,0,0),CFrame.Angles(-math.pi/2,0,math.pi/2),CFrame.Angles(.7,1.3,2)} do
        local f,r=Camera.screenBasis(pose,up,Vector3.zAxis)
        assert(f.Magnitude==f.Magnitude and math.abs(f.Magnitude-1)<.001)
        assert(math.abs(f:Dot(up))<.001 and math.abs(r:Dot(up))<.001)
        assert(math.abs(f:Dot(r))<.001 and math.abs(r.Magnitude-1)<.001)
        assert(r:Dot(pose.RightVector)>-.001)
        local forward=pose.UpVector-up*pose.UpVector:Dot(up)
        if forward.Magnitude>.12 then assert(f:Dot(forward.Unit)>.999) end
        count+=1
    end
end
return {cases=count,result="PASS: normal/sideways/ceiling/diagonal/pole screen basis"}
