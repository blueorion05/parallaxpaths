-- PP-LV02-VISUAL-FIX-001. Fresh module instances; all fixtures removed on failure.
local RS=game.ReplicatedStorage
local fixtures,envs={},{}
local function keep(instance)table.insert(fixtures,instance);return instance end
local modules=keep(Instance.new("Folder"));modules.Name="PPFixFreshModules";modules.Parent=RS
for _,name in {"Style","Mesh","Scenery","Foliage","Environment"}do
    local m=RS["ParallaxCelestialPop"..name]:Clone();m.Parent=modules
end
local palette=Instance.new("ModuleScript");palette.Name="ParallaxCelestialPopPalette";palette.Source="return require(game.ReplicatedStorage.ParallaxCelestialPopPalette)";palette.Parent=modules
RS.ParallaxCelestialPopBevel:Clone().Parent=modules
local ring=keep(RS.ParallaxSealedObservatoryStyle:Clone());ring.Parent=modules
local Ring=require(ring)
local Style=require(modules.ParallaxCelestialPopStyle)
local Mesh=require(modules.ParallaxCelestialPopMesh)
local standard=Instance.new("ModuleScript");standard.Name="ParallaxLightingStandard";standard.Source="return require(game.ReplicatedStorage.ParallaxLightingStandard)";standard.Parent=modules
local Environment=require(modules.ParallaxCelestialPopEnvironment)
local results={}
local ok,issue=xpcall(function()
    local root=keep(Instance.new("Model"));root.Name="PPFixVisibility";root.Parent=workspace
    local p=Instance.new("Part");p.Name="Old";p.Transparency=.2;p.Parent=root
    local a=Style.hideSources(root,function(part)return part.Name=="Old"end)
    local b=Style.hideSources(root,function(part)return part.Name=="Old"end)
    a();assert(p.Transparency==1,"Stale owner revealed active source")
    p.Transparency=.35;task.wait();assert(p.Transparency==1,"Replicated property bypassed visibility")
    local late=Instance.new("Part");late.Name="Old";late.Parent=root;task.wait();assert(late.Transparency==1,"Late source")
    b();assert(math.abs(p.Transparency-.35)<.000001 and late.Transparency==0,"Final restoration")
    table.insert(results,"Overlapping visibility leases, late replicas, property updates and exact final restoration")
    local first=keep(game.ServerStorage.ParallaxStages.Stage5:Clone());first.Name="PPFixFirst";first.Parent=workspace
    local originalTransparency={};for _,p in first:GetDescendants()do if p:IsA("BasePart")then originalTransparency[p]=p.Transparency end end
    local craft=Ring.craft(first)
    local reference={};local basis=first.CameraFocus.CFrame*CFrame.new(0,-8,60)
    for _,m in craft.model:GetChildren()do if m:IsA("MeshPart")then reference[m.Name]={frame=basis:ToObjectSpace(m.CFrame),size=m.Size}end end
    craft.clear()
    local second=keep(first:Clone());second.Name="PPFixReordered";second.Parent=workspace
    local children=second.CelestialRuins:GetChildren()
    for _,p in children do p.Parent=nil end
    for i=#children,1,-1 do children[i].Parent=second.CelestialRuins end
    second:PivotTo(CFrame.new(3000,200,0)*CFrame.Angles(.2,.5,.3)*second:GetPivot())
    craft=Ring.craft(second);basis=second.CameraFocus.CFrame*CFrame.new(0,-8,60)
    for _,m in craft.model:GetChildren()do if m:IsA("MeshPart")then
        local expected=reference[m.Name];local actual=basis:ToObjectSpace(m.CFrame)
        assert((actual.Position-expected.frame.Position).Magnitude<.002 and (m.Size-expected.size).Magnitude<.002,"Cache origin/order")
        assert(actual.RightVector:Dot(expected.frame.RightVector)>.99999 and actual.UpVector:Dot(expected.frame.UpVector)>.99999,"Cache orientation")
    end end
    craft.clear()
    craft=Ring.craft(first,function()return false end)
    assert(not craft.model.Parent,"Cancelled craft mounted")
    for _,p in first.CelestialRuins:GetChildren()do if p:IsA("BasePart")then assert(p.Transparency==originalTransparency[p],"Cancelled work changed sources")end end
    table.insert(results,"Cached shells retain position, size and orientation after reversed child order and rotated/translated room; cancelled craft never hides sources")
    local authors,finished=0,0
    for i=1,2 do task.spawn(function()
        local part=Mesh.cached("PPFixConcurrent",function(v,f)
            authors+=1;task.wait(.1);Mesh.box(v,f,CFrame.identity,Vector3.one,.1,Color3.new(1,1,1),false)
        end);part:Destroy();finished+=1
    end)end
    local deadline=os.clock()+8;repeat task.wait()until finished==2 or os.clock()>deadline
    assert(authors==1 and finished==2,"Duplicate mesh author")
    table.insert(results,"Two simultaneous mesh requests author one cached template")
    local staged=keep(Instance.new("Folder"));staged.Name="LV05StagedModules";staged.Parent=RS
    for _,source in modules:GetChildren()do source:Clone().Parent=staged end
    staged.ParallaxCelestialPopMesh.Source=staged.ParallaxCelestialPopMesh.Source:gsub("function Mesh.cached%(key,author%)","function Mesh.cached(key,author) task.wait(.12)")
    local closed,during=false,false
    task.delay(.03,function()
        during=true;closed=true
        assert(not first:FindFirstChild("CelestialCraft"),"Uncommitted model mounted")
        for _,p in first.CelestialRuins:GetChildren()do if p:IsA("BasePart")then assert(p.Transparency==originalTransparency[p],"Uncommitted visibility changed")end end
    end)
    local cancelled=require(staged.ParallaxSealedObservatoryStyle).craft(first,function()return not closed end)
    assert(during and not cancelled.model.Parent,"Stale revision committed");cancelled.clear()
    for _,p in first.CelestialRuins:GetChildren()do if p:IsA("BasePart")then assert(p.Transparency==originalTransparency[p],"Cancelled source hidden")end end
    table.insert(results,"Cancellation during yielding mesh construction retains originals and prevents stale commit")
    local env=Environment.new();table.insert(envs,env)
    for i=1,6 do env:apply(first,"SealedObservatory");task.wait();env:clear()end
    env:apply(first,"SealedObservatory")
    deadline=os.clock()+8;repeat task.wait(.05)until first:FindFirstChild("CelestialCraft")or os.clock()>deadline
    assert(first:FindFirstChild("CelestialCraft")and first:FindFirstChild("CelestialScenery"),"Final mount")
    local h=workspace:FindFirstChild("ParallaxHorizon")
    if h then
        late=keep(Instance.new("Part"));late.Name="PPFixLateHorizon";late.CanCollide=false;late.Parent=h;task.wait()
        assert(late.Transparency==1,"Late horizon reappeared")
    end
    env:clear();if late then assert(late.Transparency==0,"Late horizon restoration")end
    assert(not first:FindFirstChild("CelestialCraft")and not first:FindFirstChild("CelestialScenery"),"Stale model survived")
    table.insert(results,"Rapid apply/clear/reentry, late horizon hiding and complete teardown")
    local original=keep(Instance.new("Model"));original.Name="PPFixDelayedArchitecture";original.Parent=workspace
    env:apply(original,"SealedObservatory")
    local focus=Instance.new("Part");focus.Name="CameraFocus";focus.Parent=original
    task.wait(9) -- Exceeds the removed eight-second production abandonment.
    for _,child in first:GetChildren()do if child.Name~="CameraFocus"then child:Clone().Parent=original end end
    deadline=os.clock()+8;repeat task.wait(.05)until original:FindFirstChild("CelestialCraft")or os.clock()>deadline
    assert(original:FindFirstChild("CelestialCraft"),"Event-driven delayed readiness")
    env:clear()
    table.insert(results,"Architecture arriving after initial marker mounts through descendant readiness events")
end,debug.traceback)
for _,env in envs do env:clear()end
for i=#fixtures,1,-1 do fixtures[i]:Destroy()end
assert(ok,issue)
return results

