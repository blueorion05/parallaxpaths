assert(game:GetService("RunService"):IsStudio())
local S=require(game.ServerScriptService.ParallaxObjectService)
local room=Instance.new("Model");room.Name="ObjectCollisionContract";room.Parent=workspace
local obstacle=Instance.new("Part");obstacle.Anchored=true;obstacle.Size=Vector3.one*2;obstacle.CFrame=CFrame.new(5,0,0);obstacle.Parent=room
local body=Instance.new("Part");body.Size=Vector3.one*4
local char=Instance.new("Model");local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Position=Vector3.new(50,0,0);root.Parent=char
local player={Character=char}
local entry={player=player,stage={room=room},config={},bounds=CFrame.identity,size=Vector3.one*4,
    solids={{part=body,localFrame=CFrame.identity}}}
local service=setmetatable({entries={}},{__index=S})
local ok,issue=xpcall(function()
    assert(S.clear(service,entry,CFrame.identity),"Clear space rejected")
    assert(not S.clear(service,entry,CFrame.new(4,0,0)),"Solid collision accepted")
    root.Position=Vector3.zero
    assert(not S.clear(service,entry,CFrame.identity),"Occupied object accepted")
    root.Position=Vector3.new(50,0,0)
    obstacle.Name="AuthoredSeam";obstacle.Size=Vector3.new(8,2,8);obstacle.CFrame=CFrame.new(0,1,0)
    entry.config.seams={"AuthoredSeam"}
    assert(S.clear(service,entry,CFrame.identity),"Coplanar authored floor connection rejected")
    assert(not S.clear(service,entry,CFrame.Angles(.4,0,0)),"Noncoplanar seam collision accepted")
end,debug.traceback)
room:Destroy();body:Destroy();char:Destroy();assert(ok,issue)
return "PASS: blocked physical poses, occupied volume and explicit coplanar seam handling"
