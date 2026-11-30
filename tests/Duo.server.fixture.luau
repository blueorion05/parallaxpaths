-- Append to ParallaxServer only in ephemeral Studio tests. Never installed by Rojo.
do
    local probe=Instance.new("BindableFunction");probe.Name="ParallaxDuoTest"
    probe.OnInvoke=function(action,args)
        args=args or {};local p=Players:FindFirstChild(args.player or "Player1")
        local pair=duo.pairs.NexusA
        if action=="setup" then
            local root=p.Character.HumanoidRootPart
            root.CFrame=pair.pods[args.role].CFrame+Vector3.new(0,3,0)
            root.AssemblyLinearVelocity=Vector3.zero
            MovementGuard.reset(playerStates[p],root)
        elseif action=="reserve" then return duo:reserve(p,pair,args.role)
        elseif action=="release" then duo:release(p,"Fixture cancellation")
        elseif action=="end" then duo:finish(p,"Fixture end")
        elseif action=="raw" then duo:receive(p,args.action,args.packet)
        elseif action=="pose" then
            local data=playerStates[p];Continuous.release(data,os.clock())
            local root=p.Character.HumanoidRootPart;root.CFrame=args.pose
            root.AssemblyLinearVelocity=Vector3.zero;MovementGuard.reset(data,root)
        elseif action=="surface" then
            local d=playerStates[p];local cf=args.frame
            local part=workspace:FindFirstChild("DuoHoldFixture") or Instance.new("Part")
            part.Name="DuoHoldFixture";part.Anchored=true;part.Size=Vector3.new(35,2,35);part.CFrame=cf;part.Parent=workspace
            local root=p.Character.HumanoidRootPart
            root.CFrame=cf+cf.UpVector*3.7;root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
            MovementGuard.reset(d,root)
        elseif action=="target" then return completeLevel(p,playerStates[p].stage)
        elseif action=="snapshot" then
            local out={audit=table.clone(duo.audit),lastEnd=duo.lastEnd,members={},reservations={},players={}}
            for member,s in duo.members do out.members[member.Name]={id=s.id,epoch=s.epoch,pilot=s.pilot.Name,pathfinder=s.pathfinder.Name,cameraAt=s.cameraAt} end
            for member,r in duo.reservations do out.reservations[member.Name]=r.role end
            for member,d in playerStates do
                local root=member.Character and member.Character:FindFirstChild("HumanoidRootPart")
                out.players[member.Name]={stage=d.stage,duo=d.duoPrototype,isDriver=d.isDriver,holding=d.continuous and d.continuous.hold~=nil,
                    frame=d.continuous and d.continuous.protocol.frame,epoch=d.continuous and d.continuous.protocol.epoch,
                    position=root and root.Position,anchored=root and root.Anchored,up=root and root:GetAttribute("ParallaxContinuousUp"),
                    progress=Progress.merge(nil,d.progress,levels),wallet=operations:public(d),controllers=root and #root:GetChildren(),
                    jump=d.jumpUntil,move=d.gravityInput,attempt=d.performanceAttempt and d.performanceAttempt.reason}
            end
            return out
        end
        return true
    end
    probe.Parent=ServerStorage
    local remote=Instance.new("RemoteFunction");remote.Name="ParallaxDuoTestClient";remote.Parent=ReplicatedStorage
end
