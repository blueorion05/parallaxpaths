-- PP-LV04-VISUAL-001: source envelopes, passive cosmetics and physical foliage roots.
local room=game.ServerStorage.ParallaxStages.Stage4:Clone();room.Name="LV04BoundsFixture";room.Parent=workspace
local modules=Instance.new("Folder");modules.Name="LV04BoundsModules";modules.Parent=game.ReplicatedStorage
for _,name in {"ParallaxBrokenAqueductStyle","ParallaxCelestialPopStyle","ParallaxCelestialPopMesh","ParallaxCelestialPopFoliage"}do game.ReplicatedStorage[name]:Clone().Parent=modules end
local palette=Instance.new("ModuleScript");palette.Name="ParallaxCelestialPopPalette";palette.Source="return require(game.ReplicatedStorage.ParallaxCelestialPopPalette)";palette.Parent=modules
local craft=require(modules.ParallaxBrokenAqueductStyle).craft(room)
local origin=room.CameraFocus.CFrame*CFrame.new(0,-12,20)
local terraces={"StartTerrace","FirstWalkway","SecondWalkway","DestinationTerrace"}
local function bounds(parts)
    local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
    for _,p in parts do for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
        local q=origin:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2));lo=lo:Min(q);hi=hi:Max(q)
    end end end end
    return lo,hi
end
local ok,result=xpcall(function()
    local count,triangles,maximum,roots=0,0,0,0
    for _,m in craft.model:GetChildren()do if m:IsA("MeshPart")then
        count+=1;triangles+=m:GetAttribute("CelestialPopTriangles")
        assert(not m.CanCollide and not m.CanTouch and not m.CanQuery and not m.CastShadow)
        local selected={}
        if m.Name=="TowerWall"then selected={room.TowerWall}
        elseif table.find(terraces,m.Name)then selected={room[m.Name]}
        else
            for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")then
                local at=origin:PointToObjectSpace(p.Position);local match=false
                if m.Name=="TowerLane"then match=p.Name=="AzureTile"and at.Y>1
                elseif m.Name:sub(1,9)=="TowerTrim"then
                    local side=tonumber(m.Name:sub(10));match=p.Name=="TowerMasonry"and at.X*side>0
                else
                    for _,name in terraces do
                        local z=origin:PointToObjectSpace(room[name].Position).Z
                        if m.Name==name.."Lane"then match=p.Name=="AzureTile"and math.abs(at.Z-z)<10 and at.Y<1
                        elseif m.Name:sub(1,#name+7)==name.."Support"then
                            local side=tonumber(m.Name:sub(#name+8))
                            match=math.abs(at.Z-z)<11 and at.X*side>0 and
                                table.find({"ArchVoussoir","ArchCapital","PillarFoot","CorniceBlock","SandstonePillar"},p.Name)~=nil
                        end
                    end
                end
                if match then table.insert(selected,p)end
            end end
        end
        assert(#selected>0,"Empty source group "..m.Name)
        local lo,hi=bounds(selected);local ml,mh=bounds({m})
        local error=(lo-ml).Magnitude+(hi-mh).Magnitude;maximum=math.max(maximum,error)
        assert(error<.004,"Expanded/displaced shell "..m.Name.." "..error)
    elseif m.Name=="HangingSpray"then
        local stem=m:GetChildren()[1]
        local a=stem.Position+stem.CFrame.RightVector*stem.Size.X/2
        local b=stem.Position-stem.CFrame.RightVector*stem.Size.X/2
        local tip=if a.Y>b.Y then a else b
        local attached=false
        for _,p in room.CelestialRuins:GetChildren()do if p.Name=="ArchCapital"then
            local delta=p.CFrame:PointToObjectSpace(tip):Abs()-p.Size/2
            if math.max(delta.X,delta.Y,delta.Z)<.04 then attached=true end
        end end
        assert(attached,"Detached foliage root");roots+=1
    end end
    local hidden=0
    for _,p in room:GetDescendants()do if p:IsA("BasePart")and not p:IsDescendantOf(craft.model)and p.Transparency==1 and
        (p.Parent==room.CelestialRuins or table.find(terraces,p.Name)or p.Name=="TowerWall")then hidden+=1 end end
    assert(count==20 and triangles==6160 and roots==4 and hidden==376,"Coverage")
    return {shells=count,triangles=triangles,maxBoundsError=maximum,attachedRoots=roots,hiddenSources=hidden}
end,debug.traceback)
craft.clear();room:Destroy();modules:Destroy();assert(ok,result);return result
