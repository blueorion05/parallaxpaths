assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local storage=game.ServerStorage
local copy=game.ReplicatedStorage.ParallaxLevelRegistry:Clone();copy.Parent=game.ReplicatedStorage
local registry=require(copy);copy:Destroy()
assert(#registry==9 and registry[9].template=="Stage9" and not registry[9].objects)
local Progress=require(game.ServerScriptService.ParallaxProgression)
local completed={};for i=1,8 do completed[i]=true end
local progress={highest=8,completed=completed,skipped={},tutorials={}}
local unlocked,all=Progress.resolve(progress,registry)
assert(unlocked==9 and not all,"Previous latest clear must unlock9")
progress.completed[9]=true
local latest,done=Progress.resolve(progress,registry)
assert(latest==9 and done,"Level9 must be the latest playable clear")
local room=storage.ParallaxStages.Stage9
local Hazard=require(game.ServerScriptService.ParallaxHazardService)
local parts=Hazard.compile(room);assert(#parts==4)
assert(room.ParallaxGateway:GetAttribute("GatewayVersion")==2)
for i=1,8 do assert(storage.ParallaxStages:FindFirstChild("Stage"..i)) end
local checks=0
local box=Instance.new("Part");box.Size=Vector3.new(20,.32,3)
for _,frame in {CFrame.identity,CFrame.Angles(math.pi/2,0,0),CFrame.Angles(0,0,math.pi),CFrame.Angles(.63,.4,.82)} do
    box.CFrame=frame
    local function point(v) return frame:PointToWorldSpace(v) end
    assert(Hazard.contact(box,point(Vector3.new(0,2,0)),point(Vector3.new(0,2,0)),2));checks+=1
    assert(Hazard.contact(box,point(Vector3.new(0,8,0)),point(Vector3.new(0,-8,0)),2));checks+=1
    assert(Hazard.contact(box,point(Vector3.new(0,2,-20)),point(Vector3.new(0,2,20)),2));checks+=1
    assert(not Hazard.contact(box,point(Vector3.new(0,5,-8)),point(Vector3.new(0,5,8)),2));checks+=1
    assert(not Hazard.contact(box,point(Vector3.new(11.6,1.76,3.1)),point(Vector3.new(11.6,1.76,3.1)),2));checks+=1
end
box:Destroy()
local count,particles=0,0
for _,p in room:GetDescendants() do
    if p:IsA("BasePart") then assert(p.Anchored);count+=1 end
    if p:IsA("ParticleEmitter") then particles+=p.Rate;assert(p.Rate<=8) end
    assert(not p:IsA("Script") and not p:IsA("LocalScript"))
end
assert(particles==24 and #room.HazardVisuals:GetChildren()==4)
local direction=Vector3.new(8,0,20).Unit
for _,item in {{"Near",room.NearFragment,1},{"Far",room.FarFragment,-1}} do
    local center=item[2].Position+Vector3.yAxis*1.5+direction*5*item[3]
    for _,side in {"Left","Right"} do
        local marker=room[item[1]..side]
        local localPoint=item[2].CFrame:PointToObjectSpace(marker.Position)
        assert(math.abs(math.abs(localPoint.X)-6)<.001 and math.abs(math.abs(localPoint.Z)-5)<.001,"Landmark is not on actual path cut")
        assert(math.abs(localPoint.Y-1.5)<.001)
    end
end
assert(require(game.ServerScriptService.ParallaxPuzzleHints).get(9)==nil,"Missing authored hints must fail closed")
return {passed=true,hazardGeometryChecks=checks,hazards=#parts,parts=count,authoredEmbersPerSecond=particles,maximumEmbersPerSecond=32,levels=9}
