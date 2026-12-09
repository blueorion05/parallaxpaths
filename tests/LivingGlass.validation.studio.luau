-- Deterministic cosmetic validation; no gameplay, entitlements or persistence writes.
local R = game.ReplicatedStorage
local Interior = require(R.Continuous.EncapsulatedInterior)
local Glass = require(R.Continuous.LivingGlassSphere)
local result = {checks=0,rates={},meshes={}}
local function check(ok,message)
    assert(ok,message)
    result.checks += 1
end
local axis=Vector3.new(1,2,-3).Unit
local frames={}
for _,fps in {30,60,144} do
    local state=Interior.new(Glass.natural)
    Interior.step(state,CFrame.identity,0,false,true)
    for i=1,fps*2 do Interior.step(state,CFrame.fromAxisAngle(axis,i/fps*3.2),1/fps,false,true) end
    check(state.tilt.Magnitude>.20 and state.tilt.Magnitude<.58,"Partial angular following")
    result.rates[tostring(fps)]={tilt=state.tilt.Magnitude,phase=state.phase}
    frames[fps]=state.frame
    local held=state.shell
    for i=1,fps*3 do Interior.step(state,held,1/fps,false,true) end
    check(state.shell==held,"Recovery must not change gameplay frame")
    check(state.tilt.Magnitude<1e-7 and state.velocity.Magnitude<1e-6,"Upright recovery while shell remains rotated")
    local previous=state.frame
    for i=1,fps*12 do
        local t=i/fps
        local shell=CFrame.fromAxisAngle(Vector3.xAxis,t*11)*CFrame.fromAxisAngle(Vector3.yAxis,math.sin(t*4)*4)*CFrame.fromAxisAngle(Vector3.zAxis,t*-7)
        Interior.step(state,shell,1/fps,false,true)
        local _,delta=(state.frame*previous:Inverse()):ToAxisAngle()
        check(delta<.55,"Continuous every-axis motion without snap")
        check(state.tilt.Magnitude<.60 and state.tilt.Magnitude==state.tilt.Magnitude,"Bounded finite spring")
        check(math.abs(state.frame.RightVector:Dot(state.frame.UpVector))<1e-5,"Orthonormal frame")
        previous=state.frame
    end
    Interior.step(state,state.shell,.8,false,true)
    check(state.tilt.Magnitude<.02,"Hitch recovery")
    local phase=state.phase
    local frame=Interior.step(state,CFrame.Angles(2,3,1),1/30,true,true)
    for i=1,60 do check(Interior.step(state,CFrame.Angles(i,2,3),1/30,true,true)==frame,"Reduced Motion static interior") end
    check(state.phase==phase,"Reduced Motion freezes ambient phase")
end
for _,fps in {30,144} do
    local _,difference=(frames[fps]*frames[60]:Inverse()):ToAxisAngle()
    check(difference<2e-5,"Frame-rate-independent critical spring")
end
local count=0
local current
local function factory()
    local spec={vertices=0,triangles=0,radius=0}
    current=spec
    local function vertex(p,n,color,uv,alpha)
        check(p.X==p.X and n.X==n.X,"Finite authored data")
        spec.vertices+=1
        spec.radius=math.max(spec.radius,p.Magnitude)
        return p
    end
    local function face()spec.triangles+=1 end
    local function finish(name)
        spec.name=name
        result.meshes[name]=spec
        check(spec.vertices<32768 and spec.triangles<=20000,"Conservative mesh serialization limits")
        return Instance.new("MeshPart")
    end
    return vertex,face,finish
end
Glass.build(function(p)
    local policy=p:GetAttribute("SphereFrame")
    if policy=="Interior" or policy=="InteriorDust" then
        check(current.radius<.87,"Galaxy fully contained under every orientation")
        result.maxInteriorRadius=math.max(result.maxInteriorRadius or 0,current.radius)
    end
    count+=1
    p:Destroy()
end,factory)
check(count==10,"Ten bounded mesh batches")
result.meshCount=count
result.minimumClearance=.965-result.maxInteriorRadius
return result
