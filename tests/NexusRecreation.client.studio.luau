-- Run after the standard Nexus production-packet helper is initialized.
local Q=_G.NexusQA
function Q.constellationHop()
    local origin=Vector3.new(-720,0,0)
    local up=Vector3.new(-1,0,1).Unit
    Q.walk(Vector3.new(-70,0,15),Vector3.yAxis)
    Q.walk(Vector3.new(-30,0,15),Vector3.yAxis)
    Q.rotate(CFrame.fromMatrix(Vector3.zero,Vector3.new(1,0,1).Unit,up,-Vector3.yAxis));task.wait(1.8)
    local f=workspace.ParallaxRooms.SharedStage0.Lounges.Wall2Lounge.SurfaceAnchor.CFrame
    local x=29+math.sin(-.9)*10
    Q.walk(f*Vector3.new(x,0,-8)-origin,up)
    local Camera=require(game.ReplicatedStorage.Continuous.Camera)
    local level=require(game.ReplicatedStorage.ParallaxCelestialNexus).profile
    local R=game.ReplicatedStorage.ParallaxRemotes
    local direction=f.ZVector
    local function move()
        local forward=Camera.direction(Q.sphere.frame,level,Vector2.yAxis,up)
        R.Action:FireServer("GravityMove",Vector3.new(direction:Dot(forward:Cross(up)),0,direction:Dot(forward)))
    end
    local t=os.clock()
    repeat move();task.wait(.04)until f:PointToObjectSpace(Q.pos()+origin).Z>-2 or os.clock()-t>3
    R.Action:FireServer("MoveJump");t=os.clock()
    repeat move();task.wait(.04)until f:PointToObjectSpace(Q.pos()+origin).Z>6 or os.clock()-t>1
    R.Action:FireServer("StopMotion");task.wait(.7)
    Q.hop=Q.sample();assert(Q.hop.surface and Q.hop.surface:find("StarLanding"),"No authored landing: "..tostring(Q.hop.surface))
    assert(Q.hop.health==100);Q.phase="constellation-hop-passed"
end
return true
