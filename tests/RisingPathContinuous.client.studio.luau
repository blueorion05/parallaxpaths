-- Read-only continuous instrumentation. Uses normal state/room/camera owners.
local q={entries={},states={},pendingLabel="Level1-completion",links={}}
_G.LV02Fix=q
local R=game.ReplicatedStorage.ParallaxRemotes
function q.observe(label)
    local row={label=label,start=os.clock(),samples={},violations={},maxBoundsError=0}
    table.insert(q.entries,row);q.observation=row
    local last=-1
    local function boundsAudit(room)
        local craft=room:FindFirstChild("CelestialCraft")
        if not craft then return 0 end
        local origin=room.StartTerrace.CFrame*CFrame.new(0,2,12)
        local maximum=0
        for _,mesh in craft:GetChildren()do if mesh:IsA("MeshPart")then
            local lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
            local wall=mesh.Name:sub(1,4)=="Wall";local floor=mesh.Name:sub(1,5)=="Floor"
            local side=if mesh.Name:find("-1")then -1 else 1
            local function include(p,frame,size)
                for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
                    local pos=origin:PointToObjectSpace(frame*(size*Vector3.new(x,y,z)/2));lo=lo:Min(pos);hi=hi:Max(pos)
                end end end
            end
            for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")then
                local at=origin:PointToObjectSpace(p.Position)
                local selected
                if wall or floor then selected=(p.Name=="AzureTile"or p.Name=="LimestoneTile"or p.Name=="WallMasonry"or p.Name=="EdgeMasonry")and ((at.X>=0)==(side==1))and ((at.Y>.5)==wall)
                else selected=at.X*side>0 and (if mesh.Name:find("Ceramic")then p.Name=="IvoryColumn"else p.Name=="Capital"or p.Name=="ColumnFoot")end
                if selected then include(p,p.CFrame,p.Size)end
            end end
            local expectedLo,expectedHi=lo,hi;lo,hi=Vector3.one*math.huge,-Vector3.one*math.huge
            include(mesh,mesh.CFrame,mesh.Size)
            maximum=math.max(maximum,(expectedLo-lo).Magnitude+(expectedHi-hi).Magnitude)
        end end
        return maximum
    end
    row.link=game:GetService("RunService").Heartbeat:Connect(function()
        if row.done then return end
        local elapsed=os.clock()-row.start
        local room=workspace.ParallaxRooms:FindFirstChild("SharedStage2")
        local s={t=elapsed,stage=q.state and q.state.stage,horizon=0,horizonVisible=0,obsolete=0,craft=0,scenery=0,overlap=0}
        local horizon=workspace:FindFirstChild("ParallaxHorizon")
        if horizon then for _,p in horizon:GetDescendants()do if p:IsA("BasePart")then s.horizon+=1;if p.Transparency<1 and p.LocalTransparencyModifier<.99 then s.horizonVisible+=1 end end end end
        if room then
            for _,m in room:GetChildren()do if m.Name=="CelestialCraft"then s.craft+=1 elseif m.Name=="CelestialScenery"then s.scenery+=1 end end
            for _,p in room.CelestialRuins:GetChildren()do if p:IsA("BasePart")and p.Transparency<1 then
                if p.Name:sub(1,7)=="Distant"or p.Name=="HangingVine"or p.Name=="VineLeaf"then s.obsolete+=1 end
                if s.craft>0 and (p.Name=="IvoryColumn"or p.Name=="ColumnFoot"or p.Name=="Capital"or p.Name=="AzureTile"or p.Name=="LimestoneTile"or p.Name=="WallMasonry"or p.Name=="EdgeMasonry")then s.overlap+=1 end
            end end
            s.error=room:GetAttribute("CelestialPresentationError")
        end
        if s.horizonVisible>0 or s.obsolete>0 or s.overlap>0 or s.craft>1 or s.scenery>1 or s.error then
            if #row.violations<30 then table.insert(row.violations,s)end
        end
        if math.floor(elapsed)>last then
            last=math.floor(elapsed)
            local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then s.up=tostring(root:GetAttribute("ParallaxContinuousUp"));s.cameraDistance=(workspace.CurrentCamera.CFrame.Position-root.Position).Magnitude end
            if room and s.craft==1 then s.boundsError=boundsAudit(room);row.maxBoundsError=math.max(row.maxBoundsError,s.boundsError)end
            table.insert(row.samples,s)
        end
        if elapsed>=65 then row.duration=elapsed;row.done=true;row.link:Disconnect();row.link=nil end
    end)
end
table.insert(q.links,R.State.OnClientEvent:Connect(function(s)
    q.state=s;table.insert(q.states,{t=os.clock(),stage=s.stage,entered=s.entered,completed=s.completed})
    if s.stage==2 and s.entered then q.observe(q.pendingLabel or "extra-entry");q.pendingLabel=nil end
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
    if q.state and q.state.stage==2 then q.observe(q.pendingLabel or "Respawn");q.pendingLabel=nil end
end))
R.Action:FireServer("Sync")
return "Continuous observer installed; no camera override or lifecycle fixture"
