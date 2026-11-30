-- Edit-mode architecture/preservation checks. Real traversal is a separate client test.
local RS=game:GetService("ReplicatedStorage")
local storage=game:GetService("ServerStorage")
local module=RS.ParallaxGateway:Clone();module.Parent=RS
local Gateway=require(module)
local results={}
for _,level in require(RS.ParallaxLevelRegistry) do
    if level.available then
        local room=storage.ParallaxStages[level.template]
        local gateway=assert(room:FindFirstChild("ParallaxGateway"))
        assert(gateway.PrimaryPart.CFrame.UpVector:Dot(room.GoalPad.CFrame.UpVector)>.9999)
        for _,p in gateway:GetDescendants() do
            if p:IsA("BasePart") then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery) end
        end
        local baseline=storage.ParallaxBeforePortal001[level.template]
        local preserved=0
        for _,p in baseline:GetDescendants() do
            if p:IsA("BasePart") and (p.CanCollide or p.Name=="GoalPad" or p.Name=="StartPad" or p.Name=="FallZone") then
                local found=false
                for _,q in room:GetDescendants() do
                    if q.Name==p.Name and q:IsA("BasePart") and q.CFrame==p.CFrame and q.Size==p.Size
                        and q.CanCollide==p.CanCollide and q.CanTouch==p.CanTouch and q.CanQuery==p.CanQuery then found=true;break end
                end
                assert(found,"Changed physical part: "..p:GetFullName())
                preserved+=1
            end
        end
        local copy=room:Clone()
        Gateway.install(copy);Gateway.install(copy)
        local count=0;for _,v in copy:GetChildren() do if v.Name=="ParallaxGateway" then count+=1 end end
        assert(count==1,"Non-idempotent gateway migration");copy:Destroy()
        table.insert(results,{level=level.id,physicalPartsPreserved=preserved,normal=tostring(gateway.PrimaryPart.CFrame.UpVector)})
    end
end
-- Future ceiling and diagonal frames retain their exact local basis.
for _,frame in {CFrame.Angles(math.pi,0,0),CFrame.Angles(.63,.42,.77)} do
    local model=Gateway.build(nil,frame,{platform=false,stoneMaterial=Enum.Material.Slate})
    assert(model.PrimaryPart.CFrame.UpVector:Dot(frame.UpVector)>.99999)
    assert(not model:FindFirstChild("ActivationInlay") and model.Column.Material==Enum.Material.Limestone)
    model:Destroy()
end
module:Destroy()
return results
