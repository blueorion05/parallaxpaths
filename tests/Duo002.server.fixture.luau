-- Append to the production server only for memory-only Studio verification.
do
    local probe=Instance.new("BindableFunction");probe.Name="ParallaxDuo002Test"
    probe.OnInvoke=function(action,args)
        args=args or {};local p=Players:FindFirstChild(args.player or "Player1")
        if action=="pod" then
            local pod=duo.pairs.NexusA.pods[args.role or "Pilot"];local root=p.Character.HumanoidRootPart
            root.CFrame=pod.CFrame+Vector3.new(0,3,0);root.AssemblyLinearVelocity=Vector3.zero;MovementGuard.reset(playerStates[p],root)
        elseif action=="snapshot" then
            local result={audit=table.clone(duo.audit),players={},members={},reservations={},focusCount=0}
            for _,v in workspace:GetChildren()do if v.Name=="DuoStreamingFocus"then result.focusCount+=1 end end
            for player,s in duo.members do result.members[player.Name]={id=s.id,epoch=s.epoch,phase=s.phase,checkpoint=s.run.checkpoint,node=s.run.node,deaths=s.run.deaths,elapsed=s.run:elapsed(workspace:GetServerTimeNow()),duration=s.run.duration,proof=s.run.proof}end
            for player,r in duo.reservations do result.reservations[player.Name]=r.role end
            for player,d in playerStates do local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                result.players[player.Name]={stage=d.stage,queued=d.duoQueued,frozen=d.duoFrozen,position=root and root.Position,up=d.gravityController and d.gravityController.up,
                    support=d.gravitySupport and d.gravitySupport:GetFullName(),frame=d.continuous and d.continuous.protocol.frame,mask=d.continuous and d.continuous.mask,
                    active=d.continuous and d.continuous.active,holding=d.continuous and d.continuous.hold~=nil,
                    progress=Progress.merge(nil,d.progress,levels),wallet=operations:public(d),anchored=root and root.Anchored,
                    speed=d.allowedSpeed,jumpMultiplier=d.allowedJump,guide=controlledBy[player]~=nil or controlling[player]~=nil,
                    watch=cameraRelay.watching[player]~=nil,holdConstraint=root and root:FindFirstChild("DuoPodHold")~=nil}
            end
            return result
        elseif action=="geometry" then
            local s=duo.members[p];if not s then return nil end
            local i=args.section or math.min(10,s.run.checkpoint+1);local d=s.run.definitions[i]
            local nodes={};for _,n in d.nodes do local t=table.clone(n);t.world=DuoCourse.ORIGIN+Vector3.new((i-1)*120,0,0)+n.point+n.up*2.65;table.insert(nodes,t)end
            return {index=i,nodes=nodes,origin=DuoCourse.ORIGIN+Vector3.new((i-1)*120,0,0),checkpoint=stages[-1].room[d.checkpoint].Position}
        elseif action=="optical" then
            local s=duo.members[p];local d=playerStates[s.pathfinder];local puzzle=d.duoRoutes[args.route or 1]
            local Cat=require(ReplicatedStorage.Continuous.OpticalCatalogue);local best,frame=math.huge,nil
            for yaw=-180,179 do local f=CFrame.fromAxisAngle(Vector3.yAxis,math.rad(yaw))
                local pose=ContinuousCamera.pose(d.duoProfile,d.duoFocus,s.pathfinder.Character.HumanoidRootPart.Position,f)
                local score=Cat.evaluate(puzzle,d.duoProfile,pose,false,false,false)
                if score<best then best,frame=score,f end
            end
            return {score=best,frame=frame}
        elseif action=="wrongCheckpoint" then local s=duo.members[p];return s.run:checkpointAt(args.index,playerStates[s.pathfinder],s.pathfinder.Character.HumanoidRootPart,workspace:GetServerTimeNow())
        elseif action=="raw" then return duo:receive(p,args.action,args.packet)
        elseif action=="reserve" then return duo:reserve(p,duo.pairs.NexusA,args.role)
        elseif action=="end" then duo:finish(p,"Fixture lifecycle end")
        elseif action=="kill" then p.Character.Humanoid.Health=0
        elseif action=="pose" then
            local root=p.Character.HumanoidRootPart;root.CFrame=args.pose;root.AssemblyLinearVelocity=Vector3.zero
            if args.reset then MovementGuard.reset(playerStates[p],root)end
        elseif action=="trial" then
            assert(RunService:IsStudio() and not studioPersistence,"Ephemeral fixture only")
            local d=playerStates[p];d.wallet.trials.Dual=os.time()+600
            operations:movement(p,d,p.Character.Humanoid)
        end
        return true
    end
    probe.Parent=ServerStorage
    local remote=Instance.new("RemoteFunction");remote.Name="ParallaxDuo002Client";remote.Parent=ReplicatedStorage
end
