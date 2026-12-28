-- Read-only continuous instrumentation. Uses normal state/room/camera owners.
local q={entries={},states={},pendingLabel="Normal-entry",links={}}
_G.LV03Visual=q
local R=game.ReplicatedStorage.ParallaxRemotes
function q.observe(label)
    local row={label=label,start=os.clock(),samples={},violations={},maxBoundsError=0}
    table.insert(q.entries,row);q.observation=row
    local last=-1
    local function boundsAudit(room)
        local craft=room:FindFirstChild("CelestialCraft")
        if not craft then return 0 end
        local origin=room.CameraFocus.CFrame*CFrame.new(0,-24,0)
        q.meshReference=q.meshReference or {}
        local maximum=0
        for _,mesh in craft:GetChildren()do if mesh:IsA("MeshPart")then
            local pose=origin:ToObjectSpace(mesh.CFrame)
            local reference=q.meshReference[mesh.Name]
            if not reference then q.meshReference[mesh.Name]={pose=pose,size=mesh.Size}
            else maximum=math.max(maximum,(pose.Position-reference.pose.Position).Magnitude+(mesh.Size-reference.size).Magnitude)end
        end end
        return maximum
    end
    row.link=game:GetService("RunService").Heartbeat:Connect(function()
        if row.done then return end
        local elapsed=os.clock()-row.start
        if q.state and q.state.stage~=3 then row.interrupted=true;row.duration=elapsed;row.done=true;row.link:Disconnect();row.link=nil;return end
        local room=workspace.ParallaxRooms:FindFirstChild("SharedStage3")
        local s={t=elapsed,stage=q.state and q.state.stage,horizon=0,horizonVisible=0,obsolete=0,craft=0,scenery=0,overlap=0}
        local horizon=workspace:FindFirstChild("ParallaxHorizon")
        if horizon then for _,p in horizon:GetDescendants()do if p:IsA("BasePart")then s.horizon+=1;if p.Transparency<1 and p.LocalTransparencyModifier<.99 then s.horizonVisible+=1 end end end end
        if room then
            for _,m in room:GetChildren()do if m.Name=="CelestialCraft"then s.craft+=1 elseif m.Name=="CelestialScenery"then s.scenery+=1 end end
            for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")and p.Transparency<1 then
                if p.Name:sub(1,7)=="Distant"or p.Name=="HangingVine"or p.Name=="VineLeaf"then s.obsolete+=1 end
                if s.craft>0 and (p.Name=="AzureTile"or p.Name=="LimestoneTile"or p.Name=="RimMasonry"or p.Name=="FacadeLimestone"or p.Name=="FacadeSandstone"or p.Name=="CornerCapital"or p.Name=="CornerIvoryInset")then s.overlap+=1 end
            end end
            s.error=room:GetAttribute("CelestialPresentationError")
        end
        if s.horizonVisible>0 or s.obsolete>0 or s.overlap>0 or s.craft>1 or s.scenery>1 or s.error then
            if #row.violations<30 then table.insert(row.violations,s)end
        end
        if math.floor(elapsed)>last then
            last=math.floor(elapsed)
            local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then s.up=tostring(root:GetAttribute("ParallaxContinuousUp"));s.cameraDistance=(workspace.CurrentCamera.CFrame.Position-root.Position).Magnitude;s.position=tostring(root.Position) end
            if room and s.craft==1 then s.boundsError=boundsAudit(room);row.maxBoundsError=math.max(row.maxBoundsError,s.boundsError);if s.boundsError>.01 then table.insert(row.violations,{displacement=s.boundsError})end end
            table.insert(row.samples,s)
        end
        if elapsed>=65 then row.duration=elapsed;row.done=true;row.link:Disconnect();row.link=nil end
    end)
end
table.insert(q.links,R.State.OnClientEvent:Connect(function(s)
    q.state=s;table.insert(q.states,{t=os.clock(),stage=s.stage,entered=s.entered,completed=s.completed})
    if s.stage==3 and s.entered then q.observe(q.pendingLabel or "extra-entry");q.pendingLabel=nil end
end))
table.insert(q.links,R.SphereState.OnClientEvent:Connect(function(s)q.sphere=s end))
function q.rotate(target)
    local from=q.sphere.frame;local sequence,epoch=q.sphere.sequence,q.sphere.epoch
    local function send(action,frame)
        sequence+=1;R.Action:FireServer("Sphere",{action=action,frame=frame,sequence=sequence,epoch=epoch})
        local deadline=os.clock()+2
        repeat task.wait()until q.sphere.sequence>=sequence or os.clock()>deadline
        assert(q.sphere.sequence>=sequence and q.sphere.epoch==epoch and not q.sphere.rejected,"Sphere acknowledgement")
        task.wait(.08)
    end
    send("Begin",from)
    for i=1,12 do send("Update",from:Lerp(target,i/12):Orthonormalize())end
    send("End",target)
end
table.insert(q.links,game.Players.LocalPlayer.CharacterAdded:Connect(function()
    if q.state and q.state.stage==3 then q.observe(q.pendingLabel or "Respawn");q.pendingLabel=nil end
end))
R.Action:FireServer("Sync")
return "Continuous observer installed; no camera override or lifecycle fixture"
