-- Edit-mode content audit; temporary architecture is always removed.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local module=game.ReplicatedStorage.ParallaxCelestialNexus:Clone();module.Parent=game.ReplicatedStorage
local N=require(module)
local container=Instance.new("Folder");container.Name="NexusContentAudit";container.Parent=workspace
local result
local ok,issue=xpcall(function()
    local room=N.create(container)
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={room.Enclosure};params.RespectCanCollide=true
    local rayCount=0
    for i=0,63 do for j=-8,8 do
        local a=i*math.pi/32
        local direction=Vector3.new(math.sin(a),j/8,math.cos(a)).Unit
        assert(workspace:Raycast(N.ORIGIN+Vector3.new(0,100,0),direction*500,params),"Enclosure leak")
        rayCount+=1
    end end
    local parts,colliders,lights,shadows=0,0,0,0
    for _,p in room:GetDescendants() do
        assert(not p:IsA("Seat") and not p:IsA("VehicleSeat"),"Unsupported native sitting")
        assert(not p:IsA("Script") and not p:IsA("LocalScript"),"Content contains executable scripts")
        if p:IsA("BasePart") then parts+=1;assert(p.Anchored and not p.CanTouch)
            if p.CanCollide then colliders+=1;assert(p.CanQuery) end
        elseif p:IsA("Light") then lights+=1;if p.Shadows then shadows+=1 end end
    end
    assert(#room.Lounges:GetChildren()==10 and #room.Recreation:GetChildren()==5)
    for _,lounge in room.Lounges:GetChildren() do
        assert(lounge.SurfaceAnchor.CFrame.UpVector:Dot(lounge:GetAttribute("WalkingUp"))>.999)
        for _,p in lounge:GetChildren() do if p:IsA("BasePart") then
            assert(p.CFrame.UpVector:Dot(lounge.SurfaceAnchor.CFrame.UpVector)>.70,"Misoriented furniture")
        end end
    end
    assert(room.ParallaxGateway:GetAttribute("GatewayVersion")==2)
    assert(math.abs(room.ParallaxGateway:GetScale()-2.4)<.001)
    local registry=require(game.ReplicatedStorage.ParallaxLevelRegistry)
    local P=require(game.ServerScriptService.ParallaxProgression)
    assert(#registry==9)
    local progress=P.read(nil);assert(P.resolve(progress,registry)==1)
    for i=1,9 do progress.completed[i]=true end
    local current,done=P.resolve(progress,registry);assert(current==9 and done)
    local future=table.clone(registry);table.insert(future,{id=10})
    local nextId,all=P.resolve(progress,future);assert(nextId==10 and not all,"New releases not recognized")
    local radius=math.sqrt((120/math.cos(math.pi/8))^2+100^2)
    assert(N.profile.movementRadius>radius+4)
    assert(N.profile.id==0 and N.profile.camera.lockOrigin==false)
    for i=1,9 do assert(game.ServerStorage.ParallaxStages:FindFirstChild("Stage"..i)) end
    result={parts=parts,colliders=colliders,lights=lights,shadowedLights=shadows,
        enclosureRays=rayCount,walkingFaces=10,recreationAreas=5,canonicalGateway=true,
        freshContinue=1,completedContinue=9,futureContinue=10,registeredPlayableLevels=9}
end,debug.traceback)
container:Destroy();module:Destroy();assert(ok,issue)
return result
