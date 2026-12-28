-- PP-LV01-VISUAL-002: compare actual pre/post templates; decorative replacement is explicit.
assert(game:GetService("RunService"):IsStudio())
local retired={HangingVine=true,VineLeaf=true,Cloudbank=true,DistantIsland=true,DistantRoot=true,DistantColumn=true,DistantLintel=true}
local shadowed={IvoryColumn=true,ColumnFoot=true,Capital=true}
return function(before,after,scenery)
    local result={checks={},protectedParts=0,retiredParts=0,decorativeParts=0,minimumSceneryClearance=math.huge}
    local function check(name,ok)assert(ok,name);table.insert(result.checks,name)end
    local function compare(a,b,gateway)
        assert(a.Name==b.Name and a.ClassName==b.ClassName,"Identity")
        for key,value in a:GetAttributes()do if key~="LevelVisualRevision" then assert(b:GetAttribute(key)==value,"Original metadata "..key)end end
        if a:IsA("BasePart")then
            result.protectedParts+=1
            for _,k in {"Size","CFrame","Shape","Anchored","CanCollide","CanTouch","CanQuery","CollisionGroup","Transparency","TopSurface","BottomSurface"}do assert(a[k]==b[k],a.Name.."."..k)end
            if not shadowed[a.Name] or gateway then assert(a.CastShadow==b.CastShadow,"Protected shadow")end
            if a.CanCollide then
                for _,k in {"Density","Friction","Elasticity","FrictionWeight","ElasticityWeight","AcousticAbsorption"}do
                    assert(a.CurrentPhysicalProperties[k]==b.CurrentPhysicalProperties[k],"Collider "..k)
                end
            end
            if gateway or a.Name=="AlignmentLight" then
                for _,k in {"Material","MaterialVariant","Color","Reflectance","CastShadow"}do assert(a[k]==b[k],"Protected appearance "..a.Name)end
            end
        elseif a:IsA("Light")then
            for _,k in {"Color","Brightness","Range","Shadows","Enabled"}do assert(a[k]==b[k],"Gateway light")end
        end
        local ac,bc=a:GetChildren(),b:GetChildren()
        -- Roblox may reorder siblings when a cosmetic sibling is removed.
        local filteredA,filteredB={},{}
        for _,c in ac do
            if a.Name=="CelestialRuins" and retired[c.Name] then result.retiredParts+=1 else table.insert(filteredA,c)end
        end
        for _,c in bc do if c.Name~="CelestialFoliage" and c.Name~="CelestialScenery"then table.insert(filteredB,c)end end
        assert(#filteredA==#filteredB,"Protected hierarchy")
        local used={}
        for _,c in filteredA do
            local found
            for i,q in filteredB do
                if not used[i] and c.Name==q.Name and c.ClassName==q.ClassName
                    and (not c:IsA("BasePart") or c.CFrame==q.CFrame) then
                    found=q;used[i]=true;break
                end
            end
            assert(found,"Missing or moved protected instance "..c:GetFullName())
            compare(c,found,gateway or c.Name=="ParallaxGateway")
        end
    end
    compare(before,after,false)
    check("Protected architecture, dimensions, transforms, markers and collision hierarchy exact",true)
    check("Five collider physical properties including acoustic absorption exact",true)
    check("Canonical Gateway and original cyan Neon alignment appearance exact",true)
    check("Only explicitly retired vegetation/cloud/distant scenery removed",result.retiredParts==104)
    for _,container in {after.CelestialFoliage,scenery}do for _,p in container:GetDescendants()do
        if p:IsA("BasePart")then
            assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery and not p.CastShadow,"Passive decoration")
            assert(p.Material~=Enum.Material.Neon,"Decorative Neon")
            result.decorativeParts+=1
            if container==scenery then
                result.minimumSceneryClearance=math.min(result.minimumSceneryClearance,(p.Position-after.CameraFocus.Position).Magnitude-p.Size.Magnitude/2)
            end
        else assert(not p:IsA("LuaSourceContainer") and not p:IsA("Light") and not p:IsA("ParticleEmitter"),"Active decoration")end
    end end
    check("All new decoration anchored, noncolliding, nontouching, nonqueryable and shadowless",true)
    check("No new scripts, lights, particles or decorative Neon",true)
    check("Entire background scenery outside original 155-stud movement envelope",result.minimumSceneryClearance>155)
    check("Private route still has exactly the original three children",#after.AlignmentRoute:GetChildren()==3)
    local p=require(game.ReplicatedStorage.ParallaxCelestialPopPalette)
    check("Requested exact color tokens",p.ivory:ToHex()=="fff1dc" and p.sky:ToHex()=="48b7f4" and p.royal:ToHex()=="345dc4" and p.gold:ToHex()=="ffc34d")
    check("Revision is opt-in Level 1",after:GetAttribute("LevelVisualRevision")=="PP-LV01-VISUAL-002")
    result.after={instances=#after:GetDescendants(),parts=0,meshes=0,colliders=0,neon=0,lights=0,particles=0}
    for _,p in after:GetDescendants()do
        if p:IsA("BasePart")then result.after.parts+=1;if p.CanCollide then result.after.colliders+=1 end;if p.Material==Enum.Material.Neon then result.after.neon+=1 end
        elseif p:IsA("DataModelMesh")then result.after.meshes+=1
        elseif p:IsA("Light")then result.after.lights+=1
        elseif p:IsA("ParticleEmitter")then result.after.particles+=1 end
    end
    return result
end
