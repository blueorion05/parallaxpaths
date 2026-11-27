-- PP-GRAVITY-FIX-001. Read-only probes at the actual reproduced Level5 corner.
-- Run in Edit; no player/rig placement, geometry change or support injection.
assert(game:GetService("RunService"):IsStudio())
local source=game.ServerScriptService.ParallaxGravityController
local clone=source:Clone();clone.Parent=source.Parent
local Base=require(clone);clone:Destroy()
local room=game.ServerStorage.ParallaxStages.Stage5:Clone()
room.Name="GravityDomeSupportFixture";room.Parent=workspace
local ok,result=xpcall(function()
    local basis=CFrame.lookAt(Vector3.zero,Vector3.new(-.92,0,.392))
    local position=room.StartTerrace.Position+basis:VectorToWorldSpace(Vector3.new(22.64998,41.35005,143.34258))
    local query=RaycastParams.new()
    query.FilterType=Enum.RaycastFilterType.Include
    query.FilterDescendantsInstances={room}
    query.RespectCanCollide=true
    local up=Vector3.new(-.774450779,-.580031216,.252566665).Unit
    local probe=setmetatable({continuousSupport=true,height=2.6999993,
        root={Position=position},up=up,query=query},Base)
    local hit,normal=probe:probeSupport()
    assert(hit and normal and normal:Dot(up)>.999,"Acute three-face corner falsely airborne")
    probe.root.Position=position-Vector3.yAxis*8
    local _,unsupported=probe:probeSupport()
    assert(not unsupported or unsupported:Dot(up)<=.65,"Missing roof invented support")
    probe.up=Vector3.new(up.X,0,up.Z).Unit
    local pair,pairNormal=probe:probeSupport()
    assert(pair and pairNormal:Dot(probe.up)>.999,"Acute two-wall wedge falsely airborne")
    probe.root.Position=position+basis:VectorToWorldSpace(Vector3.new(-4,-8,-4))
    local _,distant=probe:probeSupport()
    assert(not distant or distant:Dot(probe.up)<=.65,"Distant walls invented support")
    return {"reproduced acute roof/wall/passage contact cone","unsupported vertical sliding stays airborne",
        "acute two-wall contact cone","distant surfaces cannot recharge suspension"}
end,debug.traceback)
room:Destroy()
assert(ok,result)
return result
