-- PP-PORTAL-002: approved architecture and local arch coverage, in Edit mode.
local storage=game.ServerStorage
local results={}
for i=1,8 do
    local model=storage.ParallaxStages["Stage"..i].ParallaxGateway
    local baseline=storage.ParallaxBeforePortal002["Stage"..i]
    local preserved=0
    for _,p in baseline:GetDescendants() do
        if p:IsA("BasePart") and p.Name~="EnergyField" then
            local matched=false
            for _,q in model:GetDescendants() do
                if q:IsA("BasePart") and q.Name==p.Name and q.CFrame==p.CFrame and q.Size==p.Size
                    and q.Color==p.Color and q.Material==p.Material and q.Transparency==p.Transparency
                    and q.CanCollide==p.CanCollide and q.CanTouch==p.CanTouch and q.CanQuery==p.CanQuery then matched=true;break end
            end
            assert(matched,p.Name);preserved+=1
        end
    end
    assert(#model.EnergyField:GetChildren()==96)
    for _,p in model.EnergyField:GetChildren() do
        assert(p.Material==Enum.Material.Neon and not p.CanCollide and not p.CanTouch and not p.CanQuery)
    end
    local samples=0
    for x=-4.3,4.3,.2 do
        local top=7.3+math.sqrt(4.45*4.45-x*x)
        for _,y in {.04,1,4,7.3,top-.03} do
            local point=model.PrimaryPart.CFrame:PointToWorldSpace(Vector3.new(x,y,0))
            local covered=false
            for _,p in model.EnergyField:GetChildren() do
                local v=p.CFrame:PointToObjectSpace(point)
                if math.abs(v.X)<=p.Size.X/2+.001 and math.abs(v.Y)<=p.Size.Y/2+.001 then covered=true;break end
            end
            assert(covered,"Opening gap "..x..","..y);samples+=1
        end
    end
    table.insert(results,{level=i,approvedPartsPreserved=preserved,openingSamples=samples})
end
return results
