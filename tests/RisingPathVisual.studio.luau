-- PP-LV02-VISUAL-001. Exact installed-template audit, including the whole Gateway.
return function(before,after,allowFinish)
    local result={parts=0,colliders=0}
    local function compare(a,b,inGateway)
        assert(a.Name==b.Name and a.ClassName==b.ClassName,"Identity")
        inGateway=inGateway or a.Name=="ParallaxGateway"
        for k,v in a:GetAttributes()do assert(b:GetAttribute(k)==v,"Metadata "..k)end
        if a:IsA("BasePart")then
            result.parts+=1
            for _,k in {"CFrame","Size","Shape","Anchored","CanCollide","CanTouch","CanQuery","CollisionGroup","Transparency","CastShadow"}do
                assert(a[k]==b[k],a.Name.."."..k)
            end
            if inGateway or not allowFinish then
                for _,k in {"Color","Material","MaterialVariant","Reflectance"}do assert(a[k]==b[k],a.Name.."."..k)end
            end
            if a.CanCollide then
                result.colliders+=1
                for _,k in {"Density","Friction","Elasticity","FrictionWeight","ElasticityWeight","AcousticAbsorption"}do
                    assert(a.CurrentPhysicalProperties[k]==b.CurrentPhysicalProperties[k],"Physics "..k)
                end
            end
        elseif a:IsA("Light")then
            for _,k in {"Color","Brightness","Range","Shadows","Enabled"}do assert(a[k]==b[k],"Light "..k)end
        end
        local ac,bc=a:GetChildren(),b:GetChildren();assert(#ac==#bc,"Hierarchy "..a.Name)
        local used={}
        for _,c in ac do
            local match
            for i,q in bc do if not used[i] and c.Name==q.Name and c.ClassName==q.ClassName
                and (not c:IsA("BasePart")or c.CFrame==q.CFrame)then match=q;used[i]=true;break end end
            assert(match,"Missing "..c.Name);compare(c,match,inGateway)
        end
    end
    compare(before,after,false)
    return result
end
