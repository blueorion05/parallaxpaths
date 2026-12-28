-- Installed source-envelope audit, independent of cached mesh child order.
local room=game.ServerStorage.ParallaxStages.Stage3:Clone()
room.Name="LV03BoundsFixture";room.Parent=workspace
local modules=Instance.new("Folder");modules.Name="LV03BoundsModules";modules.Parent=game.ReplicatedStorage
for _,name in {"ParallaxCelestialRingStyle","ParallaxCelestialPopStyle","ParallaxCelestialPopMesh","ParallaxCelestialPopFoliage"}do game.ReplicatedStorage[name]:Clone().Parent=modules end
local palette=Instance.new("ModuleScript");palette.Name="ParallaxCelestialPopPalette";palette.Source="return require(game.ReplicatedStorage.ParallaxCelestialPopPalette)";palette.Parent=modules
local craft
local ok,result=xpcall(function()
    craft=require(modules.ParallaxCelestialRingStyle).craft(room)
    local origin=room.CameraFocus.CFrame*CFrame.new(0,-24,0)
    local faces={Bottom={CFrame.identity,52},Right={CFrame.new(26,24,0)*CFrame.Angles(0,0,math.pi/2),48},
        Top={CFrame.new(0,48,0)*CFrame.Angles(0,0,math.pi),52},Left={CFrame.new(-26,24,0)*CFrame.Angles(0,0,-math.pi/2),48}}
    local count,maximum,hidden,triangles=0,0,0,0
    local function bounds(parts)
        local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
        for _,p in parts do for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
            local at=origin:PointToObjectSpace(p.CFrame*(p.Size*Vector3.new(x,y,z)/2));lo=lo:Min(at);hi=hi:Max(at)
        end end end end
        return lo,hi
    end
    for _,mesh in craft.model:GetChildren()do if mesh:IsA("MeshPart")then
        count+=1;triangles+=mesh:GetAttribute("CelestialPopTriangles")
        assert(not mesh.CanCollide and not mesh.CanTouch and not mesh.CanQuery and not mesh.CastShadow,"Active cosmetic")
        local selected={}
        for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")then
            local at=origin:PointToObjectSpace(p.Position)
            local match=false
            local face=faces[mesh.Name:gsub("Interior$","")]
            if face then
                local q=(origin*face[1]):PointToObjectSpace(p.Position)
                match=(p.Name=="AzureTile"or p.Name=="LimestoneTile"or p.Name=="RimMasonry")
                    and math.abs(q.X)<face[2]/2 and q.Y<.1 and q.Y> -2.1
            else
                for _,sign in {-1,1}do for _,side in {-1,1}do
                    if mesh.Name=="Facade"..sign.."Side"..side then match=p.Name=="FacadeLimestone"and at.Z*sign>0 and at.X*side>0 end
                    if mesh.Name=="Corners"..sign.."Side"..side then match=(p.Name=="CornerCapital"or p.Name=="CornerIvoryInset")and at.Z*sign>0 and at.X*side>0 end
                end
                for _,top in {false,true}do if mesh.Name=="Lintel"..sign..tostring(top)then match=p.Name=="FacadeSandstone"and at.Z*sign>0 and(at.Y>24)==top end end
                end
            end
            if match then table.insert(selected,p)end
        end end
        assert(#selected>0,"Empty shell")
        local lo,hi=bounds(selected);local ml,mh=bounds({mesh})
        local error=(lo-ml).Magnitude+(hi-mh).Magnitude;maximum=math.max(maximum,error)
        assert(error<.003,"Displaced or expanded shell "..mesh.Name..": "..error)
    end end
    for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")and p.Transparency==1 then hidden+=1 end end
    assert(count==16 and hidden==566,"Missing or overlapping source coverage")
    return {shells=count,hiddenSources=hidden,triangles=triangles,maxBoundsError=maximum}
end,debug.traceback)
if craft then craft.clear()end;room:Destroy();modules:Destroy();assert(ok,result)
return result
