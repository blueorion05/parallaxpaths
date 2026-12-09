-- Memory-only renderer regression and allocation-failure tests.
local R=game.ReplicatedStorage
local Renderer=require(R.Continuous.Renderer)
local baseline=require(R.LivingGlassBaseline.Renderer)
local result={checks=0,unchangedSkins=0}
local function check(ok,why)assert(ok,why);result.checks+=1 end
local host=Instance.new("Frame");host.Size=UDim2.fromOffset(94,94);host.Visible=false
host.Parent=game.Players.LocalPlayer.PlayerGui.ParallaxHUD
local a=Renderer.new(host,"sphere.singularity.v1")
local b=Renderer.new(host,"sphere.singularity.v1")
check(a.sculpted.entry==b.sculpted.entry,"Shared mesh contents")
check(a.sculpted.interior~=b.sculpted.interior,"Independent motion state")
local frame=CFrame.fromAxisAngle(Vector3.new(1,2,3).Unit,2.8)
a:paint(frame,true,false,true)
b:paint(CFrame.identity,false,false,false)
local _,angle=(a.model:GetPivot()*frame:Inverse()):ToAxisAngle()
check(angle<1e-5,"Immediate outer-shell input")
check(b.sculpted.interior.tilt.Magnitude==0,"Preview independent from HUD input")
check(#a.sculpted.fx==0,"No exterior clutter")
check(a.sculpted.parts.ToonBody.Transparency>.9,"Clear outer shell")
for _,p in a.viewport:GetDescendants()do
    if p:IsA("BasePart")then check(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery and not p.CastShadow,"Passive cosmetics")end
end
a.reduceMotion=true;a:paint(frame,false,false,false)
local frozen=a.sculpted.layers.Interior:GetPivot()
for i=1,10 do a:paint(CFrame.Angles(i,2,1),false,false,false)end
check(a.sculpted.layers.Interior:GetPivot()==frozen,"Reduced Motion upright static identity")
a:destroy();b:destroy()
for _,item in require(R.ParallaxSphereCatalogue).items do
    if not item.official or item.art=="Singularity"then continue end
    local old,new=baseline.new(host,item.key),Renderer.new(host,item.key)
    check(old.sculpted~=nil and new.sculpted~=nil,item.name.." mounts")
    local oldCount,newCount=0,0
    for name,p in old.sculpted.parts do
        oldCount+=1
        local q=new.sculpted.parts[name]
        check(q~=nil,item.name..name)
        check(q.Size==p.Size and q.CFrame==p.CFrame and q.Color==p.Color and q.Transparency==p.Transparency
            and q:GetAttribute("Triangles")==p:GetAttribute("Triangles") and q:GetAttribute("SphereFrame")==p:GetAttribute("SphereFrame"),item.name.." exact mesh properties")
    end
    for _ in new.sculpted.parts do newCount+=1 end
    check(oldCount==newCount and #old.sculpted.fx==#new.sculpted.fx,item.name.." exact part cardinality")
    old:destroy();new:destroy();result.unchangedSkins+=1
end
local failure=R.Continuous:Clone();failure.Name="LivingGlassFailure";failure.Parent=R
local source=failure.ToonSphere.Source
local needle="local function builder(scratch, reuseNormals)"
local start=assert(source:find(needle,1,true))
failure.ToonSphere.Source=source:sub(1,start-1)..needle..'\n    error("Injected mesh allocation failure")'..source:sub(start+#needle)
local fallback=require(failure.Renderer).new(host,"sphere.singularity.v1")
check(not fallback.sculpted,"Functional allocation fallback")
check(fallback.independent:FindFirstChild("ContainedCore")~=nil,"Fallback contains core")
check(math.abs(fallback.model.PrimaryPart.Transparency-.90)<1e-6,"Fallback remains transparent")
check(fallback.model:FindFirstChild("Part")~=nil,"Fallback retains body and controls")
fallback:paint(frame,true,false,true)
fallback:destroy();failure:Destroy();host:Destroy()
result.cache=require(R.Continuous.ToonSphere).stats()
return result
