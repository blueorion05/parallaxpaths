-- Focused preservation against the actual development357 snapshot.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local rooms=game.ServerStorage.ParallaxStages
local old=game.ServerStorage.PP_LV09_FIX001_Recovery.Stage9
local room=rooms.Stage9
local legacy={CorruptedStone=true,CorruptionEdge=true,CorruptedCrack=true}
local byName={}
for _,q in room:GetDescendants() do if q:IsA("BasePart") then
    byName[q.Name]=byName[q.Name] or {};table.insert(byName[q.Name],q)
end end
local preserved=0
for _,p in old:GetDescendants() do if p:IsA("BasePart") and not legacy[p.Name] then
    local found
    for _,q in byName[p.Name] or {} do
        if q:IsA("BasePart") and p.Name==q.Name and p.CFrame==q.CFrame and p.Size==q.Size then found=q;break end
    end
    assert(found,"Moved/missing geometry "..p.Name)
    for _,key in {"CanCollide","CanTouch","CanQuery","Material","Color","Transparency"} do assert(p[key]==found[key],p.Name..":"..key) end
    preserved+=1
end end
local a,b=rooms.Stage8.ParallaxGateway,room.ParallaxGateway
local gatewayParts=0
for _,p in a:GetDescendants() do if p:IsA("BasePart") then
    local frame=a.PrimaryPart.CFrame:ToObjectSpace(p.CFrame)
    local found
    for _,q in b:GetDescendants() do if q:IsA("BasePart") and p.Name==q.Name and p.Size==q.Size then
        local other=b.PrimaryPart.CFrame:ToObjectSpace(q.CFrame)
        if (frame.Position-other.Position).Magnitude<.001 and frame.LookVector:Dot(other.LookVector)>.999999 and frame.UpVector:Dot(other.UpVector)>.999999 then found=q;break end
    end end
    assert(found,p.Name)
    assert(p.Material==found.Material and p.Color==found.Color and p.Transparency==found.Transparency)
    gatewayParts+=1
end end
assert(gatewayParts==274 and #b.EnergyField:GetChildren()==96)
local H=require(game.ServerScriptService.ParallaxHazardService)
assert(#H.compile(room)==4 and room.GoalPad.CFrame==old.GoalPad.CFrame and room.GoalPad.Size==old.GoalPad.Size)
local visuals,neon,lights,emitters=0,0,0,0
for _,model in room.HazardVisuals:GetChildren() do
    visuals+=1;assert(model:GetAttribute("HazardVisualVersion")==1)
    for _,p in model:GetDescendants() do
        if p:IsA("BasePart") then
            assert(not p.CanCollide and not p.CanTouch and not p.CanQuery and p.Anchored)
            if p.Material==Enum.Material.Neon then neon+=1 end
        elseif p:IsA("PointLight") then lights+=1;assert(not p.Shadows and p.Range==11)
        elseif p:IsA("ParticleEmitter") then emitters+=1;assert(p.Rate==6 and p.LightEmission==1) end
    end
end
assert(visuals==4 and lights==4 and emitters==4)
return {preservedGeometryParts=preserved,identicalGatewayParts=gatewayParts,openingStrips=96,hazards=4,neonParts=neon,shadowlessLights=lights,emitters=emitters}
