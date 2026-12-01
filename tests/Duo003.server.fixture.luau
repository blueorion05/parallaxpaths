-- Append after Duo002.server.fixture only in Ephemeral Studio. No saved hooks.
do
    local probe=Instance.new("BindableFunction");probe.Name="ParallaxDuo003Test"
    probe.OnInvoke=function(action,args)
        args=args or {};local p=Players:FindFirstChild(args.player or "Player1");local d=p and playerStates[p]
        if action=="approach"then
            assert(RunService:IsStudio()and not studioPersistence)
            local pod=duo.pairs.NexusA.pods[args.role or "Pilot"]
            seating:clear(p);seating.samples[p]=nil
            local physical=d.continuous.physics;Continuous.reticket(d)
            local frame=args.frame or CFrame.identity;local root=p.Character.HumanoidRootPart
            physical.frame,physical.target=frame,frame;physical.base.up=frame.UpVector;d.continuous.protocol.frame=frame
            local offset=args.offset or Vector3.new(0,physical.base.height+.15,-4.4)
            if args.ceiling then offset=Vector3.new(0,pod.Parent.Crown.Position.Y-pod.Position.Y-.275-physical.base.height,-4.4)end
            root.CFrame=CFrame.new(pod.CFrame:PointToWorldSpace(offset))*frame;root.AssemblyLinearVelocity=args.velocity or pod.CFrame:VectorToWorldSpace(Vector3.new(0,0,12));root.AssemblyAngularVelocity=Vector3.zero
            root:SetAttribute("ParallaxContinuousUp",frame.UpVector);MovementGuard.reset(d,root);sendState(p)
            return {target=pod.CFrame:PointToWorldSpace(Vector3.new(0,offset.Y,1)),pod=pod.Position,up=frame.UpVector}
        elseif action=="state"then
            local out={players={},focusCount=0,members={},reservations={},audit=table.clone(duo.audit),lastEnd=duo.lastEnd}
            for _,v in workspace:GetChildren()do if v.Name=="DuoStreamingFocus"then out.focusCount+=1 end end
            for player,r in duo.reservations do out.reservations[player.Name]={role=r.role,ready=r.ready}end
            for player,s in duo.members do out.members[player.Name]={id=s.id,phase=s.phase,epoch=s.epoch,checkpoint=s.run.checkpoint,deaths=s.run.deaths,proof=s.run.proof,elapsed=s.run:elapsed(workspace:GetServerTimeNow()),recovering=s.recovering,readyPilot=s.ready[s.pilot],readyPath=s.ready[s.pathfinder]}end
            for player,data in playerStates do local physical=data.continuous and data.continuous.physics;local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                out.players[player.Name]={stage=data.stage,queued=data.duoQueued,capture=data.duoCapture and data.duoCapture.phase,
                    position=root and root.Position,velocity=root and root.AssemblyLinearVelocity,up=physical and physical.base.up,rootUp=root and root.CFrame.UpVector,
                    anchored=root and root.Anchored,bodyCollision=physical and physical.base.body.CanCollide,motor=physical and physical.base.motor.Enabled,
                    seated=seating:busy(player),support=data.gravitySupport and data.gravitySupport.Name,
                    progress=Progress.merge(nil,data.progress,levels),wallet=operations:public(data)}
            end
            return out
        end
    end
    probe.Parent=ServerStorage
end
