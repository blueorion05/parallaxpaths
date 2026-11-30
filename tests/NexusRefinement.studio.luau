assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local RS=game.ReplicatedStorage
local sources=Instance.new("Folder");sources.Name="NexusRefinementAuditSources";sources.Parent=RS
for _,n in {"ParallaxGateway","ParallaxNexusSignage","ParallaxNexusInterior","ParallaxCelestialNexus"}do RS[n]:Clone().Parent=sources end
local old=game.ServerStorage.PP_LOBBY_FIX001_Recovery.ParallaxCelestialNexus:Clone();old.Name="Baseline";old.Parent=sources
local container=Instance.new("Folder");container.Name="NexusRefinementAudit";container.Parent=workspace
local result
local ok,err=xpcall(function()
    local current=require(sources.ParallaxCelestialNexus).create(container);task.wait()
    local baseline=require(old).create(container);task.wait()
    local function geometry(m)
        local r={}for _,p in m:GetDescendants()do if p:IsA("BasePart")then
            table.insert(r,table.concat({p.Name,tostring(p.Size),tostring(p.CFrame),tostring(p.CanCollide),tostring(p.CanQuery),tostring(p.CanTouch)},"|"))
        end end;table.sort(r);return table.concat(r,"\n")
    end
    assert(geometry(current.Enclosure)==geometry(baseline.Enclosure),"Enclosure geometry changed")
    assert(geometry(current.ParallaxGateway)==geometry(baseline.ParallaxGateway),"Canonical Gateway changed")
    assert(current.ContinueTrigger.CFrame==baseline.ContinueTrigger.CFrame and current.ContinueTrigger.Size==baseline.ContinueTrigger.Size)
    local count,colliders,seats,meshes=0,0,0,0
    for _,p in current:GetDescendants()do
        assert(not p:IsA("Seat")and not p:IsA("VehicleSeat"))
        if p:IsA("BasePart")then count+=1;assert(p.Anchored);if p.CanCollide then colliders+=1 end
            if p:GetAttribute("NexusSeat")then seats+=1;assert(p.StandingExit and not p.CanCollide)end
        elseif p:IsA("SpecialMesh")then meshes+=1 end
    end
    local names={};for _,area in current.Lounges:GetChildren()do assert(not names[area:GetAttribute("Identity")]);names[area:GetAttribute("Identity")]=true end
    local rays=0;local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={current.Enclosure}
    for i=0,63 do for j=-8,8 do local a=i*math.pi/32;assert(workspace:Raycast(Vector3.new(-720,100,0),Vector3.new(math.sin(a),j/8,math.cos(a)).Unit*500,params));rays+=1 end end
    assert(seats==24 and #current.Lounges:GetChildren()==10 and #current.Recreation:GetChildren()==3)
    assert(count<1600 and colliders<186)
    assert(current.Architecture.ContinueSign.Lettering.Destination and current.Architecture.ContinueSign.Lettering.Text.Text=="CONTINUE")
    result={parts=count,colliders=colliders,seats=seats,softMeshes=meshes,distinctAreas=10,optionalCourses=3,enclosureRays=rays,unchangedEnclosure=true,unchangedGateway=true,unchangedContinueTrigger=true}
end,debug.traceback)
container:Destroy();sources:Destroy();assert(ok,err);return result
