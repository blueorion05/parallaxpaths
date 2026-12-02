-- Royal benchmark QA. Run after RoyalBenchmark.client.studio.luau, memory-only.
local R=game.ReplicatedStorage
local q=assert(_G.RoyalQA)
local Toon=require(R.Continuous.ToonSphere)
local Renderer=require(R.Continuous.Renderer)
local result={checks={},definitionCount=0}
local function check(name,ok)assert(ok,name);table.insert(result.checks,name)end
local function serialize(d)
    local rows={}for k,v in d do table.insert(rows,k.."="..tostring(v))end;table.sort(rows);return table.concat(rows,"|")
end
local old=require(R.RoyalBenchmarkBaseline.SphereVisuals)
for id,d in require(R.Continuous.SphereVisuals)do if id~="RoyalAmethyst"then
    check(id.." visual definition unchanged",serialize(d)==serialize(old[id]));result.definitionCount+=1
end end
check("Seventeen other official definitions unchanged",result.definitionCount==17)
local renderer=q.renderers[3];local sculpt=renderer.sculpted
local body=renderer.model
local crown=sculpt.layers.Floating
local orbit=sculpt.layers.Presentation
local reflection=sculpt.parts.ViewReflection
check("Floating crown outside body pivot",crown:IsDescendantOf(renderer.independent)and not crown:IsDescendantOf(body))
check("Presentation orbit outside body pivot",orbit:IsDescendantOf(renderer.independent)and not orbit:IsDescendantOf(body))
check("Body relief attached to rotating body",sculpt.parts.BodyRelief:IsDescendantOf(body))
check("Reflection outside rotating body",reflection:IsDescendantOf(renderer.independent))
local initialReflection=reflection.CFrame
local entry=sculpt.entry
local initialStats=Toon.stats()
for name,frame in {front=CFrame.identity,side=CFrame.Angles(0,math.pi/2,0),rear=CFrame.Angles(0,math.pi,0),oblique=CFrame.Angles(.55,.8,-.30)}do
    renderer:paint(frame,false,false,false)
    Toon.animate(sculpt,frame,1.3,3,false,"Idle")
    check(name.." body rotates",(body:GetPivot().Position-frame.Position).Magnitude<1e-5 and body:GetPivot().LookVector:Dot(frame.LookVector)>.99999)
    check(name.." crown stays upright",crown:GetPivot().UpVector:Dot(Vector3.yAxis)>.99999 and crown:GetPivot().RightVector:Dot(Vector3.xAxis)>.99999)
    check(name.." reflection fixed",reflection.CFrame==initialReflection)
    check(name.." orbit independent",orbit:GetPivot().UpVector:Dot(Vector3.yAxis)>.999)
end
Toon.animate(sculpt,CFrame.identity,0,3,false,"Idle");local crown0=crown:GetPivot()
Toon.animate(sculpt,CFrame.identity,1,3,false,"Idle")
check("Subtle independent crown float",(crown:GetPivot().Position-crown0.Position).Magnitude>.001 and crown:GetPivot().Position.Magnitude<=.0121)
local states={}
for i,p in sculpt.fx do states[i]=p.Transparency end
Toon.animate(sculpt,CFrame.Angles(.5,1,.3),4,3,false,"Idle")
local changed=false;for i,p in sculpt.fx do changed=changed or math.abs(states[i]-p.Transparency)>.001 end
check("Glints animate independently",changed)
for _,mode in {{name="Reduced Motion",quality=3,reduced=true},{name="Low Effects",quality=1,reduced=false}}do
    Toon.animate(sculpt,CFrame.Angles(.4,1.1,.3),2,mode.quality,mode.reduced,"Idle")
    local pose=crown:GetPivot();Toon.animate(sculpt,CFrame.identity,8,mode.quality,mode.reduced,"Idle")
    check(mode.name.." crown animation stops",crown:GetPivot()==pose and pose.Position==Vector3.zero)
    check(mode.name.." essential crown remains",sculpt.parts.FloatingCrown.Transparency==0 and sculpt.parts.FloatingCrown:GetAttribute("HasCrownJewels")==true)
    check(mode.name.." body and gold remain",sculpt.parts.ToonBody.Transparency==0 and sculpt.parts.Orbit.Transparency==0)
    for i,p in sculpt.fx do check(mode.name.." hides glint "..i,p.Transparency==1)end
    check(mode.name.." reflection retained",reflection.Transparency<1 and reflection.CFrame==initialReflection)
end
check("Animation reuses immutable content",sculpt.entry==entry and Toon.stats().triangles==initialStats.triangles and Toon.stats().editable==initialStats.editable)
local triangles,parts=0,0
for _,p in renderer.viewport:GetDescendants()do if p:IsA("BasePart")then
    parts+=1;triangles+=p:GetAttribute("Triangles")or 0
    check("Nonphysical "..p.Name,not p.CanCollide and not p.CanQuery and not p.CanTouch and p.Anchored and not p.CastShadow)
end end
check("Viewport cannot capture input",not renderer.viewport.Active and not renderer.viewport.Selectable)
check("Gameplay host size unchanged",q.renderers[4].parent.Size==UDim2.fromOffset(94,94))
-- Conservative projection samples for the authored crown and orbital envelope.
local tangent=math.tan(math.rad(renderer.viewport.CurrentCamera.FieldOfView/2))
local distance=renderer.viewport.CurrentCamera.CFrame.Position.Z
local maxNdc=0
local tilt=CFrame.Angles(0,0,math.rad(-20))*CFrame.Angles(math.rad(-68),0,0)
local function bound(p)maxNdc=math.max(maxNdc,math.abs(p.X)/(tangent*(distance-p.Z)),math.abs(p.Y)/(tangent*(distance-p.Z)))end
for i=0,255 do
    local a=i*math.pi*2/256
    bound(Vector3.new(math.sin(a)*.43,1.105+.205*(.5+.5*math.cos(a*6))^1.35+.012,math.cos(a)*.43))
    for j=0,15 do local b=j*math.pi/8;bound(tilt*Vector3.new(math.cos(a)*(1.135+.083*math.cos(b)),math.sin(a)*(1.135+.083*math.cos(b)),.079*math.sin(b)))end
end
check("Accessories stay inside unchanged viewport",maxNdc<1)
-- Exercise the real fallback path without changing Roblox API settings.
local oldMount=Toon.mount;local fallback
local host=Instance.new("Frame");host.Size=UDim2.fromOffset(94,94);host.Visible=false;host.Parent=q.gui
local ok,err=xpcall(function()
    Toon.mount=function()return nil,"Simulated mesh allocation failure"end
    fallback=Renderer.new(host,"sphere.royalamethyst.v1")
end,debug.traceback)
Toon.mount=oldMount;assert(ok,err)
check("Fallback retains functional body",fallback.sculpted==nil and fallback.model.PrimaryPart~=nil)
check("Fallback retains static crown",fallback.independent:FindFirstChild("FloatingCrownFallback")~=nil)
check("Fallback exposes diagnostic",host:GetAttribute("SphereMeshFallback")=="Simulated mesh allocation failure")
fallback:paint(CFrame.Angles(.1,.2,.3),true,true,true)
check("Fallback retains circular feedback",fallback.stroke.Transparency<1)
fallback:destroy();host:Destroy()
result.meshParts=parts;result.totalTriangles=triangles;result.maxProjectedEnvelope=maxNdc;result.stats=Toon.stats()
return result
