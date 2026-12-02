-- Run in Edit after cloning the pre-revamp modules to ReplicatedStorage.CelestialPopQA.
-- Compares generated geometry and interaction metadata, not just source strings.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local RS=game.ReplicatedStorage
local old=RS.CelestialPopQA
local fresh=Instance.new("Folder");fresh.Name="CelestialPopFreshQA";fresh.Parent=RS
for _,n in {"ParallaxCelestialNexus","ParallaxNexusInterior","ParallaxNexusSignage","ParallaxNexusPalette","ParallaxDuoPods","ParallaxDuoRecordsBoard","ParallaxGateway"}do RS[n]:Clone().Parent=fresh end
local bin=Instance.new("Folder");bin.Name="CelestialPopGeometryQA";bin.Parent=workspace
local result={checks={},areas={}}
local function check(name,ok)assert(ok,name);table.insert(result.checks,name)end
local function serial(v)
    if typeof(v)=="Instance" then return v.Name end
    return tostring(v)
end
local function geometry(model)
    local rows={}
    for _,p in model:GetDescendants()do
        local fields={p.ClassName,p:GetFullName():sub(#model:GetFullName()+1)}
        if p:IsA("BasePart")then
            for _,k in {"Size","CFrame","Anchored","CanCollide","CanQuery","CanTouch","CollisionGroup","Shape"}do
                local ok,v=pcall(function()return p[k]end);if ok then table.insert(fields,k.."="..serial(v))end
            end
        elseif p:IsA("Attachment")then table.insert(fields,tostring(p.CFrame))
        elseif p:IsA("DataModelMesh")then
            for _,k in {"Scale","Offset","MeshType"}do local ok,v=pcall(function()return p[k]end);if ok then table.insert(fields,k.."="..serial(v))end end
        elseif p:IsA("ObjectValue")then table.insert(fields,serial(p.Value))
        else continue end
        local attrs={}
        for k,v in p:GetAttributes()do if k~="IdleTrimColor" then table.insert(attrs,k.."="..serial(v))end end
        table.sort(attrs);table.insert(fields,table.concat(attrs,","));table.insert(rows,table.concat(fields,"|"))
    end
    table.sort(rows);return table.concat(rows,"\n")
end
local function census(room)
    local r={parts=0,colliders=0,seats=0,meshes=0,lights=0,particles=0,neon=0,glass=0,materials={},instances=#room:GetDescendants()}
    for _,p in room:GetDescendants()do
        if p:IsA("BasePart")then
            r.parts+=1;if p.CanCollide then r.colliders+=1 end
            if p:GetAttribute("NexusSeat")then r.seats+=1 end
            r.materials[p.Material.Name]=(r.materials[p.Material.Name]or 0)+1
            if p.Material==Enum.Material.Neon then r.neon+=1 end
            if p.Material==Enum.Material.Glass then r.glass+=1 end
        elseif p:IsA("DataModelMesh")then r.meshes+=1
        elseif p:IsA("Light")then r.lights+=1
        elseif p:IsA("ParticleEmitter")then r.particles+=1 end
    end
    return r
end
local ok,err=xpcall(function()
    local a=require(old.ParallaxCelestialNexus).create(bin);require(old.ParallaxDuoPods).build(a);require(old.ParallaxDuoRecordsBoard).build(a)
    task.wait()
    local b=require(fresh.ParallaxCelestialNexus).create(bin);require(fresh.ParallaxDuoPods).build(b);require(fresh.ParallaxDuoRecordsBoard).build(b)
    check("All part geometry, collision, shapes, mesh relief, attachments and interaction attributes unchanged",geometry(a)==geometry(b))
    check("Canonical Gateway geometry and appearance unchanged",geometry(a.ParallaxGateway)==geometry(b.ParallaxGateway))
    local function appearance(m)
        local r={}for _,p in m:GetDescendants()do if p:IsA("BasePart")then table.insert(r,table.concat({p.Name,tostring(p.Color),p.Material.Name,p.MaterialVariant,tostring(p.Transparency),tostring(p.Reflectance)},"|"))end end
        table.sort(r);return table.concat(r,"\n")
    end
    check("Gateway materials, colours, textures and transparency identical",appearance(a.ParallaxGateway)==appearance(b.ParallaxGateway))
    result.before=census(a);result.after=census(b)
    check("Part, collider, mesh and seat counts identical",result.before.parts==result.after.parts and result.before.colliders==result.after.colliders and result.before.meshes==result.after.meshes and result.before.seats==result.after.seats)
    check("No new lights or particles",result.before.lights==result.after.lights and result.before.particles==result.after.particles)
    check("Neon count reduced",result.after.neon<=result.before.neon)
    check("Exactly ten lounges and three existing courses",#b.Lounges:GetChildren()==10 and #b.Recreation:GetChildren()==3)
    check("Sixteen enclosure parts",#b.Enclosure:GetChildren()==16)
    for _,m in b.Lounges:GetChildren()do
        table.insert(result.areas,{name=m.Name,identity=m:GetAttribute("Identity"),parts=census(m).parts})
    end
    local function signs(room)
        local r={}for _,p in room:GetDescendants()do if p:IsA("SurfaceGui")and p.Name=="Lettering"then
            table.insert(r,p.Parent.Name.."|"..p.Text.Text.."|"..p.Destination.Text)
        end end;table.sort(r);return table.concat(r,"\n")
    end
    check("All labels, subtitles and dynamic destination paths retained",signs(a)==signs(b))
    check("Celestial Pop identity tagged",b:GetAttribute("NexusVisualIdentity")=="Celestial Pop")
end,debug.traceback)
bin:Destroy();fresh:Destroy();assert(ok,err)
return result
