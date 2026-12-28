-- PP-LV01-VISUAL-003: compare actual version-509 and revised installed templates.
assert(game:GetService("RunService"):IsStudio())
return function(before,after)
    local result={checks={},parts=0,optimizedVeins=0}
    local function compare(a,b)
        assert(a.Name==b.Name and a.ClassName==b.ClassName,"Instance identity")
        for k,v in a:GetAttributes()do if k~="LevelVisualRevision"then assert(b:GetAttribute(k)==v,"Metadata")end end
        if a:IsA("BasePart")then
            result.parts+=1
            for _,k in {"CFrame","Size","Shape","CanCollide","CanQuery","CanTouch","Anchored","CollisionGroup","Color","Material","MaterialVariant","Transparency","Reflectance","CastShadow"}do
                assert(a[k]==b[k],a:GetFullName().."."..k)
            end
            if a.CanCollide then for _,k in {"Density","Friction","Elasticity","FrictionWeight","ElasticityWeight","AcousticAbsorption"}do
                assert(a.CurrentPhysicalProperties[k]==b.CurrentPhysicalProperties[k],"Physical "..k)
            end end
        elseif a:IsA("Light")then for _,k in {"Color","Brightness","Range","Shadows","Enabled"}do assert(a[k]==b[k],"Gateway light")end end
        local ac,bc=a:GetChildren(),b:GetChildren()
        if a.Name=="LeafVein"then
            assert(#ac==1 and ac[1]:IsA("SpecialMesh") and #bc==0,"Only vein sphere optimized")
            result.optimizedVeins+=1;return
        end
        assert(#ac==#bc,"Hierarchy")
        local used={}
        for _,c in ac do
            local found
            for i,q in bc do
                if not used[i] and c.Name==q.Name and c.ClassName==q.ClassName
                    and (not c:IsA("BasePart")or c.CFrame==q.CFrame)then found=q;used[i]=true;break end
            end
            assert(found,"Missing/moved part "..c:GetFullName());compare(c,found)
        end
    end
    compare(before,after)
    assert(result.parts==784 and result.optimizedVeins==144)
    result.checks={"All 784 original part transforms, dimensions and collision properties exact",
        "Five collider effective properties including acoustic absorption exact",
        "Entire Gateway and alignment route/landmarks unchanged",
        "Leaves, blossoms, curved stems and original palette exact",
        "Only 144 tiny vein SpecialMeshes replaced by ridges; part bounds/finish unchanged"}
    return result
end
