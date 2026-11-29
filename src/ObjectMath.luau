-- Shared object angles and view-space conversion. Never mutates personal frames.
local Math={axes={"pitch","yaw","roll"}}
function Math.finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
function Math.copy(a) return {pitch=a.pitch or 0,yaw=a.yaw or 0,roll=a.roll or 0} end
function Math.valid(a,axes)
    if type(a)~="table" then return false end
    for _,key in Math.axes do
        local n=a[key]
        if not Math.finite(n) then return false end
        local limit=axes[key]
        if limit then
            if n<limit.min or n>limit.max then return false end
        elseif math.abs(n)>.001 then return false end
    end
    return true
end
function Math.rotation(a) return CFrame.Angles(math.rad(a.pitch),math.rad(a.yaw),math.rad(a.roll)) end
-- Blue navigation renders B^-1 F^-1 B. An object viewed through C must render
-- C^-1 P A P^-1 C, where P is its authored pivot basis and A its local rotation.
-- T=P^-1 C B^-1 converts those spaces; A=T F^-1 T^-1 (not F).
function Math.controlMapping(base,view,pivot)
    return (pivot or CFrame.identity).Rotation:Inverse()*(view or base).Rotation*base.Rotation:Inverse()
end
function Math.controlFrame(physical,mapping)
    return (mapping:Inverse()*physical:Inverse()*mapping):Orthonormalize()
end
function Math.objectFrame(control,mapping)
    return (mapping*control:Inverse()*mapping:Inverse()):Orthonormalize()
end
-- Nearest equivalent XYZ angles keep yaw continuous through +/-90 and 180.
-- Project the shared sphere gesture onto the authored object's allowed axes.
function Math.project(frame,reference,axes)
    local x,y,z=frame:ToEulerAnglesXYZ()
    local best,cost
    for _,v in {{math.deg(x),math.deg(y),math.deg(z)},
        {math.deg(x)+180,180-math.deg(y),math.deg(z)+180}} do
        local candidate,total={},0
        for i,key in Math.axes do
            local n=v[i]+360*math.floor((reference[key]-v[i])/360+.5)
            total+=(n-reference[key])^2
            candidate[key]=axes[key] and math.clamp(n,axes[key].min,axes[key].max) or 0
        end
        if not cost or total<cost then best,cost=candidate,total end
    end
    return best
end
function Math.step(a,target,rate,dt)
    local result=Math.copy(a)
    for _,key in Math.axes do result[key]+=math.clamp(target[key]-a[key],-rate*dt,rate*dt) end
    return result
end
function Math.connected(a,config)
    for _,yaw in config.connectedYaw or {} do
        local d=math.abs((a.yaw-yaw+180)%360-180)
        if d<=(config.tolerance or 3) and math.abs(a.pitch)<.1 and math.abs(a.roll)<.1 then return true end
    end
    return false
end
-- Conservative OBB overlap, using all face normals and edge cross products.
function Math.overlap(a,as,b,bs)
    local av={a.RightVector,a.UpVector,a.LookVector}
    local bv={b.RightVector,b.UpVector,b.LookVector}
    local ah,bh=as/2,bs/2
    local axes={av[1],av[2],av[3],bv[1],bv[2],bv[3]}
    for _,u in av do for _,v in bv do table.insert(axes,u:Cross(v)) end end
    local delta=b.Position-a.Position
    for _,axis in axes do if axis.Magnitude>.00001 then
        axis=axis.Unit
        local ar=math.abs(axis:Dot(av[1]))*ah.X+math.abs(axis:Dot(av[2]))*ah.Y+math.abs(axis:Dot(av[3]))*ah.Z
        local br=math.abs(axis:Dot(bv[1]))*bh.X+math.abs(axis:Dot(bv[2]))*bh.Y+math.abs(axis:Dot(bv[3]))*bh.Z
        if math.abs(delta:Dot(axis))>=ar+br-.025 then return false end
    end end
    return true
end
return Math
