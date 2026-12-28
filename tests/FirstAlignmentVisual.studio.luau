-- Edit-only visual preservation audit. Call returned function with pre/post models.
assert(game:GetService("RunService"):IsStudio())
return function(before, after)
    local result = { checks = {}, before = {}, after = {} }
    local function check(name, value)
        assert(value, name)
        table.insert(result.checks, name)
    end
    local function physical(p)
        local v = p.CurrentPhysicalProperties
        return {v.Density, v.Friction, v.Elasticity, v.FrictionWeight, v.ElasticityWeight, v.AcousticAbsorption}
    end
    local function compare(a, b, gateway)
        assert(a.ClassName == b.ClassName and a.Name == b.Name, "Instance identity")
        assert(game.HttpService:JSONEncode(a:GetAttributes()) == game.HttpService:JSONEncode(b:GetAttributes()), "Descendant attributes")
        if a:IsA("BasePart") then
            for _, key in {"Size", "CFrame", "Anchored", "CanCollide", "CanTouch", "CanQuery", "CollisionGroup", "CastShadow", "Transparency", "TopSurface", "BottomSurface"} do
                assert(a[key] == b[key], a.Name .. " changed " .. key)
            end
            if a:IsA("Part") then assert(a.Shape == b.Shape, "Shape") end
            if a.CanCollide then
                local x, y = physical(a), physical(b)
                for i = 1, #x do assert(x[i] == y[i], "Collider physical properties") end
            end
            if gateway or a.Name == "AlignmentLight" then
                for _, key in {"Color", "Material", "MaterialVariant", "Reflectance"} do
                    assert(a[key] == b[key], "Protected appearance: " .. a.Name .. "." .. key)
                end
            end
        elseif a:IsA("DataModelMesh") then
            assert(a.Scale == b.Scale and a.Offset == b.Offset, "Mesh geometry")
        elseif a:IsA("Light") then
            for _, key in {"Color", "Brightness", "Range", "Enabled", "Shadows"} do assert(a[key] == b[key], "Gateway light") end
        end
        local ac, bc = a:GetChildren(), b:GetChildren()
        assert(#ac == #bc, "Child count")
        for i, child in ac do compare(child, bc[i], gateway or child.Name == "ParallaxGateway") end
    end
    -- Root has only the two new presentation metadata attributes.
    local ac, bc = before:GetChildren(), after:GetChildren()
    check("Root child count unchanged", #ac == #bc)
    for i, child in ac do compare(child, bc[i], child.Name == "ParallaxGateway") end
    check("Exact transforms, sizes, shapes, collision, query/touch, shadows and descendant attributes unchanged", true)
    check("All collider effective physical properties unchanged", true)
    check("Entire canonical Gateway, plinths, platform and light unchanged", true)
    check("Original cyan Neon alignment feedback unchanged", true)
    for label, model in {before = before, after = after} do
        local count = {instances = #model:GetDescendants(), parts = 0, colliders = 0, lights = 0, particles = 0, meshes = 0, neon = 0}
        for _, p in model:GetDescendants() do
            if p:IsA("BasePart") then count.parts += 1;if p.CanCollide then count.colliders += 1 end;if p.Material == Enum.Material.Neon then count.neon += 1 end
            elseif p:IsA("Light") then count.lights += 1
            elseif p:IsA("ParticleEmitter") then count.particles += 1
            elseif p:IsA("DataModelMesh") then count.meshes += 1 end
        end
        result[label] = count
    end
    for key, value in result.before do assert(result.after[key] == value, "Count changed: " .. key) end
    check("No added geometry, meshes, lights, particles or Neon", true)
    check("Original build metadata retained", before:GetAttribute("BuildId") == after:GetAttribute("BuildId"))
    check("Presentation metadata set", after:GetAttribute("LevelVisualRevision") == "PP-LV01-VISUAL-001")
    return result
end
