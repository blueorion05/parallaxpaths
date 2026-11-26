local O=require(game.ReplicatedStorage.Continuous.Orientation)
local Session=require(game.ServerScriptService.Continuous.Session)
local function close(a,b) assert(O.angle(a,b)<1e-4,"orientation mismatch") end
local identity=CFrame.identity
local Camera=require(game.ReplicatedStorage.Continuous.Camera)
local profile={radius=57,height=22,yaw=0,fov=48,camera={lockOrigin=true}}
for _,delta in {Vector2.new(0,-0.2),Vector2.new(0,0.2),Vector2.new(-0.2,0),Vector2.new(0.2,0)} do
    local frame=O.drag(identity,Vector2.zero,delta)
    local visible=O.sphere(frame)*Vector3.zAxis
    assert(Vector2.new(visible.X,-visible.Y):Dot(delta)>0,"visible ball opposes drag")
    local axis=O.controlArc(Vector2.zero,delta):ToAxisAngle()
    assert(math.abs(axis.Z)<1e-5,"ordinary drag introduced screen roll")
    close(O.drag(identity,Vector2.new(0.5,0.4),Vector2.new(0.5,0.4)+delta),frame)
    assert(math.abs(O.angle(identity,frame)-delta.Magnitude*O.dragSensitivity)<1e-4)
end
local orbit=Camera.drag(identity,profile,Vector2.zero,Vector2.new(3,0))
assert(math.abs((orbit*Camera.base(profile)).RightVector.Y)<1e-5,"horizontal orbit rolled")
assert(math.abs(Camera.pose(profile,Vector3.zero,Vector3.new(-2,5,21),orbit).RightVector.Y)<1e-5,"tracking pan rolled")
local slow=Camera.drag(identity,profile,Vector2.zero,Vector2.new(0.5,0),false,0.7)
assert(math.abs(O.angle(identity,slow)-0.5*O.dragSensitivity*0.7)<1e-4,"camera speed gain ignored")
for _,point in {Vector2.new(0.4,0),Vector2.new(0,0.4),Vector2.new(0.3,0.4)} do
    local frame=O.drag(identity,Vector2.zero,point,true)
    assert(O.angle(identity,frame)>0.1,"drag did not rotate")
    close(O.drag(frame,point,Vector2.zero,true),identity)
end
local frame=identity
local previous=Vector2.new(0.6,0)
for i=1,2400 do
    local point=Vector2.new(math.cos(i*math.pi/120),math.sin(i*math.pi/120))*0.6
    frame=O.drag(frame,previous,point,true)
    assert(O.valid(frame),"orientation drift")
    if i==240 then assert(O.angle(identity,frame)>0.1,"circular path lost rotation") end
    previous=point
end
local diagonal=CFrame.fromAxisAngle(Vector3.new(1,0,1).Unit,0.53)
assert(math.abs(diagonal.UpVector.X)>0.2 and math.abs(diagonal.UpVector.Z)>0.2)
local heading=CFrame.fromAxisAngle(Vector3.yAxis,0.7)
assert((heading.UpVector-Vector3.yAxis).Magnitude<1e-6)
assert(O.angle(identity,heading)>0.6)
local released=O.pose(diagonal,Vector3.new(1,2,3))
close(released.Rotation,O.pose(diagonal,Vector3.new(7,8,9)).Rotation)
local s=Session.new("test",0)
local function message(sequence,pose,epoch) return {epoch=epoch or "test",sequence=sequence,frame=pose} end
assert(s:accept(message(1,diagonal),0.1))
assert(not s:accept(message(1,diagonal),0.2),"duplicate accepted")
assert(not s:accept(message(2,diagonal,"stale"),0.2),"stale epoch accepted")
assert(not s:accept(message(2,CFrame.new(100,0,0)),0.2),"camera position accepted")
assert(not s:accept(message(2,CFrame.fromAxisAngle(Vector3.xAxis,math.pi)),0.2),"fast rotation accepted")
assert(not O.valid(CFrame.new(0/0,0,0)),"NaN accepted")
assert(not O.valid(CFrame.fromMatrix(Vector3.zero,Vector3.xAxis,Vector3.yAxis,-Vector3.zAxis)),"reflection accepted")
local successes=0
for i=2,100 do if s:accept(message(i,diagonal),0.2) then successes+=1 end end
assert(successes<=24,"packet flood accepted")
return "Continuous SO(3), drift, camera release, heading, epoch, replay, rate and malformed-data checks passed"
